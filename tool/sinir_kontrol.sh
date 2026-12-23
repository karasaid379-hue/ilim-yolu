#!/usr/bin/env bash
# İlim Yolu sınır kontrolü:
#  - Dal 1 paketleri (packages/* ve tools/* altındaki, Dal 2 adı taşımayan her klasör)
#    Dal 2 paketlerini import edemez ve pubspec'te bağımlılık olarak alamaz.
#  - Dal 1 paketlerinde ve uygulamada ağ, analitik ve reklam paketleri yasaktır
#    (liste: tool/yasak_paketler.txt).
#  - Uygulamada Dal 2 ve çevrimiçi kod importu yalnızca lib/main_online.dart ve
#    lib/online/ altında olabilir.
#  - Dal 2 kodu ilim_features'tan yalnızca package:ilim_features/module_api.dart
#    import edebilir (uygulamanın test/ klasörü muaf).
#  - Yayın Android manifestleri (main, release, offline) yalnızca izin beyaz
#    listesindeki izinleri isteyebilir (tool/izinli_android_izinleri.txt);
#    INTERNET ve RECORD_AUDIO listede olsa da yasaktır (ADR 0016). Ana manifest
#    yedeklemeyi üç ayarla kapatır ve data_extraction_rules.xml bulut ile
#    cihazdan cihaza aktarımda bütün alanları dışlar (tool/yedek_kurallari.sh).
#  - Sözleşme ve istemci paketleri (ilim_online_contracts, ilim_online_client) sunucu
#    paketlerini (serverpod, serverpod_database, serverpod_test, postgres, relic ...)
#    alamaz; contracts'ın çalışma zamanı bağımlılığı yalnız serverpod_serialization'dır.
#    Her ikisi de yasak_paketler.txt'in "# [izleme]" bölümündeki analitik, reklam ve
#    çökme raporlayıcı paketlerini (firebase_*, sentry*, posthog* ...) alamaz; genel ağ
#    paketleri (http, dio) yalnız istemcide serbesttir.
# Geçişli bağımlılık grafiği ayrıca tool/sinir_gecisli.dart ile denetlenir.
# macOS, Linux ve Windows (Git Bash) üzerinde çalışır.
# Öz testi: bash tool/test/sinir_kontrol_test.sh (SINIR_KOK ile taranan kök değiştirilir).
set -u
BETIK_DIZINI="$(cd "$(dirname "$0")" && pwd)"
ROOT="${SINIR_KOK:-$(dirname "$BETIK_DIZINI")}"

# Dal 2 paket adları kalıpla yakalanır; yeni paket eklemek betiği değiştirmeyi gerektirmez.
DAL2="ilim_online_[a-z0-9_]+|ilim_server[a-z0-9_]*"
YASAK="$(tr -d '\r' < "$BETIK_DIZINI/yasak_paketler.txt" | grep -vE '^[[:space:]]*(#|$)' | paste -sd '|' -)"
if [ -z "$YASAK" ]; then
  echo "HATA: yasaklı paket listesi okunamadı"
  exit 1
fi
# "# [izleme]" bölümü (analitik, reklam, çökme raporlayıcı): Dal 2 veri paketlerine de uygulanır.
IZLEME="$(tr -d '\r' < "$BETIK_DIZINI/yasak_paketler.txt" | awk '
  /^#[ \t]*\[[a-z0-9_]+\]/ { b = ($0 ~ /^#[ \t]*\[izleme\]/); next }
  /^[ \t]*(#|$)/ { next }
  b { print }' | paste -sd '|' -)"
if [ -z "$IZLEME" ]; then
  echo "HATA: yasak_paketler.txt içinde '# [izleme]' bölümü okunamadı"
  exit 1
fi

# Tırnak içindeki .dart yolu: package: ya da göreli yol ile bir Dal 2 klasörüne ulaşan.
DAL2_IMPORT="['\"](package:|[^'\":]*/)?($DAL2)/[^'\"]*\\.dart['\"]"
# Uygulamanın çevrimiçi koduna (online/ klasörü veya main_online.dart) ulaşan yol.
CEVRIMICI_IMPORT="['\"](package:ilim_yolu/([^'\"]*/)?|([^'\":]*/)?)(online/[^'\"]*|main_online)\\.dart['\"]"

# Yayın manifestlerinde izin verilen Android izinleri (öz test SINIR_IZIN_LISTESI ile değiştirir).
IZIN_LISTESI="${SINIR_IZIN_LISTESI:-$BETIK_DIZINI/izinli_android_izinleri.txt}"
if [ ! -f "$IZIN_LISTESI" ]; then
  echo "HATA: izin beyaz listesi okunamadı"
  exit 1
fi
IZINLI="$(tr -d '\r' < "$IZIN_LISTESI" | grep -vE '^[[:space:]]*(#|$)' | sed -E 's/^[[:space:]]+|[[:space:]]+$//g')"
# Beyaz listeye yazılsa da Dal 1'de yasak izinler.
YASAK_IZINLER="android.permission.INTERNET android.permission.RECORD_AUDIO"

hata=0

pubspec_denetle() {
  # $1: depo köküne göre klasör, $2: paket adı kalıbı, $3: hata metni
  local pubspec="$ROOT/$1/pubspec.yaml"
  [ -f "$pubspec" ] || return 0
  if grep -nE "^[[:space:]]+[\"']?($2)[\"']?[[:space:]]*:" "$pubspec"; then
    echo "HATA: $1 pubspec'inde $3"; hata=1
  fi
}

for yol in "$ROOT"/packages/*/ "$ROOT"/tools/*/; do
  [ -d "$yol" ] || continue
  yol="${yol%/}"
  case "${yol##*/}" in
    ilim_online_* | ilim_server*) continue ;;
  esac
  d="${yol#"$ROOT"/}"
  dizinler=()
  for alt in lib test bin integration_test hook tool example; do
    [ -d "$yol/$alt" ] && dizinler+=("$yol/$alt")
  done
  # grep, var olmayan dizinde hata koduyla döner; bu yüzden yalnızca var olan dizinlere bakılır.
  if [ "${#dizinler[@]}" -gt 0 ] && grep -rnE --include='*.dart' "$DAL2_IMPORT" "${dizinler[@]}"; then
    echo "HATA: $d Dal 2 paketini import ediyor"; hata=1
  fi
  pubspec_denetle "$d" "$DAL2" "Dal 2 bağımlılığı"
  pubspec_denetle "$d" "$YASAK" "yasaklı paket"
done

# Uygulamada Dal 2 paket bağımlılığı serbesttir (main_online), yasaklı paketler değildir.
pubspec_denetle "apps/ilim_yolu" "$YASAK" "yasaklı paket"

# Sözleşme (ilim_online_contracts) ve istemci (ilim_online_client) paketleri ana
# workspace üyesidir ve uygulamaya girebilir; sunucuya ait paketleri (serverpod,
# serverpod_database, serverpod_test, postgres, relic, ilim_server ...) alamaz.
# İzinli serverpod paketleri: contracts yalnız serverpod_serialization, istemci
# serverpod_client ve serverpod_serialization. Contracts'ın ÇALIŞMA ZAMANI
# (dependencies) bağımlılığı yalnız serverpod_serialization olabilir; ayrıca saf veri
# paketi olduğu için tool/yasak_paketler.txt'nin tamamı (serverpod* izinlileri hariç)
# onun için de geçerlidir. Backend (ilim_server) bilerek burada denetlenmez.
SUNUCU_PAKETI="serverpod[a-z0-9_]*|postgres[a-z0-9_]*|relic[a-z0-9_]*|ilim_server[a-z0-9_]*"

# "bölüm ad" çiftleri: dependencies, dev_dependencies ve dependency_overrides altındaki adlar.
# Tanınan biçimler: blok biçimi herhangi bir girintiyle (bölümün ilk anahtarı girintiyi
# belirler; daha derin satırlar bağımlılığın alt alanıdır), tırnaklı anahtar ve akış biçimi
# (`dependencies: {a: 1, b: {path: ..}}`, birden çok satıra yayılabilir).
bagimlilik_listesi() {
  tr -d '\r' < "$1" | awk '
    function tara(s,   i, c, n) {
      n = length(s)
      for (i = 1; i <= n; i++) {
        c = substr(s, i, 1)
        if (q != "") {
          if (c == q) q = ""
          else if (derinlik == 1 && anahtar_bekle) anahtar = anahtar c
          continue
        }
        if (c == "\"" || c == "\047") { q = c; continue }
        if (c == "{" || c == "[") {
          derinlik++
          if (derinlik == 1) { anahtar_bekle = 1; anahtar = "" }
          continue
        }
        if (c == "}" || c == "]") { derinlik--; continue }
        if (derinlik == 1) {
          if (c == ":" && anahtar_bekle) {
            gsub(/[ \t]/, "", anahtar)
            if (anahtar != "") print sec " " anahtar
            anahtar_bekle = 0
          } else if (c == ",") { anahtar_bekle = 1; anahtar = "" }
          else if (anahtar_bekle && c != " " && c != "\t") anahtar = anahtar c
        }
      }
    }
    /^[ \t]*(#|$)/ { next }
    /^[A-Za-z_]+[ \t]*:/ {
      sec = $0; sub(/[ \t]*:.*/, "", sec)
      girinti = -1; derinlik = 0; q = ""
      if (sec == "dependencies" || sec == "dev_dependencies" || sec == "dependency_overrides") {
        kalan = $0; sub(/^[^:]*:/, "", kalan)
        tara(kalan)
      }
      next
    }
    !(sec == "dependencies" || sec == "dev_dependencies" || sec == "dependency_overrides") { next }
    derinlik > 0 { tara($0); next }
    match($0, /^[ \t]+/) {
      if (girinti < 0) girinti = RLENGTH
      if (RLENGTH != girinti) next
      if (match($0, /^[ \t]+["\047]?[A-Za-z0-9_]+["\047]?[ \t]*:/)) {
        k = substr($0, 1, RLENGTH)
        gsub(/[ \t:"\047]/, "", k)
        print sec " " k
      }
    }'
}

sozlesme_denetle() {
  # $1: klasör, $2: izinli sunucu paketleri (boşlukla), $3: "kati" ise çalışma zamanı
  # bağımlılıkları yalnız izinlilerden oluşur ve yasak paket listesinin tamamı uygulanır;
  # "serbest" ise yalnız listenin "# [izleme]" bölümü uygulanır.
  local pubspec="$ROOT/$1/pubspec.yaml" bolum ad izinli i
  [ -f "$pubspec" ] || return 0
  while read -r bolum ad; do
    [ -n "$ad" ] || continue
    izinli=0
    for i in $2; do
      [ "$ad" = "$i" ] && izinli=1
    done
    [ "$izinli" = "1" ] && continue
    if printf '%s\n' "$ad" | grep -qxE "$SUNUCU_PAKETI"; then
      echo "HATA: $1 pubspec'inde sunucu paketi: $ad ($bolum); izinli sunucu paketleri: $2"; hata=1
    elif [ "$3" = "kati" ] && [ "$bolum" = "dependencies" ]; then
      echo "HATA: $1 çalışma zamanı bağımlılığı yalnız $2 olabilir: $ad"; hata=1
    elif [ "$3" = "kati" ] && printf '%s\n' "$ad" | grep -qxE "$YASAK"; then
      echo "HATA: $1 pubspec'inde yasaklı paket: $ad ($bolum)"; hata=1
    elif [ "$3" != "kati" ] && printf '%s\n' "$ad" | grep -qxE "$IZLEME"; then
      echo "HATA: $1 pubspec'inde yasaklı paket (analitik, reklam ya da çökme raporlayıcı): $ad ($bolum)"; hata=1
    fi
  done < <(bagimlilik_listesi "$pubspec")
}

sozlesme_denetle "packages/ilim_online_contracts" "serverpod_serialization" kati
sozlesme_denetle "packages/ilim_online_client" "serverpod_client serverpod_serialization" serbest

# Geliştirme aracı (tools/svg_kod): vector_graphics_compiler ve svg_kod yalnızca
# araç paketinin kendisinde olabilir; uygulamaya ve paketlere bağımlılık olarak girmez.
ARAC_ONLY="svg_kod|vector_graphics_compiler|vector_graphics_codec"
for yol in "$ROOT"/packages/*/ "$ROOT"/apps/*/ "$ROOT"/tools/*/; do
  [ -d "$yol" ] || continue
  yol="${yol%/}"
  [ "${yol##*/}" = "svg_kod" ] && continue
  pubspec_denetle "${yol#"$ROOT"/}" "$ARAC_ONLY" "yalnızca tools/svg_kod'a ait geliştirme aracı bağımlılığı"
done

APP="$ROOT/apps/ilim_yolu"
dizinler=()
for alt in lib test integration_test; do
  [ -d "$APP/$alt" ] && dizinler+=("$APP/$alt")
done
if [ "${#dizinler[@]}" -gt 0 ]; then
  ihlal=""
  while IFS= read -r satir; do
    # Yalnızca dosya yolu önekine bakılır; satır içeriği muafiyet vermez.
    case "$satir" in
      "") ;;
      "$APP/lib/main_online.dart:"* | "$APP/lib/online/"*) ;;
      *) ihlal="$ihlal$satir
" ;;
    esac
  done <<SATIRLAR
$(grep -rnE --include='*.dart' -e "$DAL2_IMPORT" -e "$CEVRIMICI_IMPORT" "${dizinler[@]}")
SATIRLAR
  if [ -n "$ihlal" ]; then
    printf '%s' "$ihlal"
    echo "HATA: uygulamanın çevrimdışı kodu Dal 2 veya çevrimiçi kod import ediyor (yalnızca lib/main_online.dart ve lib/online/ olabilir)"; hata=1
  fi
fi

# Dal 2 kodu (ilim_online_*, ilim_server*, backend/, uygulamanın lib/main_online.dart
# ve lib/online/ klasörü) ilim_features'tan yalnızca module_api.dart'ı import
# edebilir (ADR 0009). Uygulamanın test/ klasörü muaftır (çevrimiçi testler).
OZELLIK_IMPORT="['\"](package:ilim_features/|[^'\":]*/ilim_features/lib/)[^'\"]*['\"]"
dal2_dosyalari=()
for yol in "$ROOT"/packages/ilim_online_*/ "$ROOT"/packages/ilim_server*/ "$ROOT"/backend/; do
  [ -d "$yol" ] && dal2_dosyalari+=("${yol%/}")
done
[ -f "$APP/lib/main_online.dart" ] && dal2_dosyalari+=("$APP/lib/main_online.dart")
[ -d "$APP/lib/online" ] && dal2_dosyalari+=("$APP/lib/online")
if [ "${#dal2_dosyalari[@]}" -gt 0 ]; then
  ihlal=""
  while IFS= read -r satir; do
    [ -n "$satir" ] || continue
    # Satırdaki her ilim_features importu module_api.dart olmalıdır.
    icerik="${satir#*:}"; icerik="${icerik#*:}"
    if printf '%s\n' "$icerik" \
      | grep -oE "$OZELLIK_IMPORT" \
      | grep -qvE "(package:ilim_features/|/ilim_features/lib/)module_api\.dart['\"]\$"; then
      ihlal="$ihlal$satir
"
    fi
  done <<SATIRLAR
$(grep -rnHE --include='*.dart' -e "$OZELLIK_IMPORT" "${dal2_dosyalari[@]}")
SATIRLAR
  if [ -n "$ihlal" ]; then
    printf '%s' "$ihlal"
    echo "HATA: Dal 2 kodu ilim_features'tan module_api.dart dışında bir dosya import ediyor (ADR 0009)"; hata=1
  fi
fi

# XML'i tek satıra indirir ve yorumları atar (öğeler birden çok satıra bölünebilir).
xml_duz() {
  tr '\r\n' '  ' < "$1" | awk '{
    s = $0; out = ""
    while ((i = index(s, "<!--")) > 0) {
      out = out substr(s, 1, i - 1); s = substr(s, i + 4)
      j = index(s, "-->")
      if (j == 0) { s = ""; break }
      s = substr(s, j + 3)
    }
    print out s
  }'
}

# Yedek kuralları (tool/yedek_kurallari.sh).
. "$BETIK_DIZINI/yedek_kurallari.sh"

# debug ve profile bilerek dışarıda: hot reload ve DevTools için izin gerekir.
for tur in main release offline; do
  manifest="$APP/android/app/src/$tur/AndroidManifest.xml"
  [ -f "$manifest" ] || continue
  duz="$(xml_duz "$manifest")"
  # İstenen izinler (uses-permission ve uses-permission-sdk-23). tools:node="remove"
  # izni birleşik manifestten siler; ihlal değildir.
  istenen="$(printf '%s\n' "$duz" \
    | grep -oE "<uses-permission[^>]*>" \
    | grep -vE "tools:node[[:space:]]*=[[:space:]]*[\"']remove[\"']" \
    | grep -oE "android:name[[:space:]]*=[[:space:]]*[\"'][^\"']*[\"']" \
    | sed -E "s/^android:name[[:space:]]*=[[:space:]]*[\"']([^\"']*)[\"']$/\1/" \
    | sort -u)"
  for izin in $istenen; do
    yasak=0
    for y in $YASAK_IZINLER; do
      [ "$izin" = "$y" ] && yasak=1
    done
    if [ "$yasak" = "1" ]; then
      echo "HATA: $tur AndroidManifest.xml ${izin#android.permission.} izni istiyor (Dal 1 yayın yapısında yasak)"; hata=1
    elif ! printf '%s\n' "$IZINLI" | grep -qxF -- "$izin"; then
      echo "HATA: $tur AndroidManifest.xml beyaz listede olmayan izin istiyor: $izin (tool/izinli_android_izinleri.txt)"; hata=1
    fi
  done
  if printf '%s\n' "$duz" | grep -qE "android:allowBackup=[\"']true[\"']"; then
    echo "HATA: $tur AndroidManifest.xml yedeklemeyi açıyor (allowBackup=\"true\")"; hata=1
  fi
  if [ "$tur" = "main" ]; then
    yedek_manifest_denetle "$duz" "main AndroidManifest.xml" || hata=1
    kurallar="$APP/android/app/src/main/res/xml/data_extraction_rules.xml"
    if [ -f "$kurallar" ]; then
      yedek_kural_denetle "$(xml_duz "$kurallar")" || hata=1
    else
      echo "HATA: data_extraction_rules.xml yok (main/res/xml)"; hata=1
    fi
  else
    # Başka kaynak kümesi kural dosyasını ezemez.
    if [ -f "$APP/android/app/src/$tur/res/xml/data_extraction_rules.xml" ]; then
      echo "HATA: $tur/res/xml/data_extraction_rules.xml ana yedek kurallarını eziyor"; hata=1
    fi
  fi
done
# Manifesti olmayan bir kaynak kümesi de kuralları ezebilir.
for tur in release offline; do
  if [ ! -f "$APP/android/app/src/$tur/AndroidManifest.xml" ] \
    && [ -f "$APP/android/app/src/$tur/res/xml/data_extraction_rules.xml" ]; then
    echo "HATA: $tur/res/xml/data_extraction_rules.xml ana yedek kurallarını eziyor"; hata=1
  fi
done

if [ "$hata" -eq 0 ]; then
  echo "Sınır kontrolü: temiz"
fi
exit "$hata"
