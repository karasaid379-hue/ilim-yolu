#!/usr/bin/env bash
# Birleşik (eklenti manifestleri dahil) release manifestini denetler (Dal 1
# yayın yapısı; ADR 0016, ADR 0018, A7):
#   - izinler yalnız tool/android_izin_tablosu.txt'deki "İzinli" satırlar;
#     bilinmeyen izinde onu ekleyen bağımlılık birleştirme raporundan yazılır;
#   - hedef API >= 36, en düşük API 24 (build.gradle.kts'te açık sabit);
#   - debuggable ve pageSizeCompat yok;
#   - yedek ayarları (tool/yedek_kurallari.sh) duruyor.
# Kaynak manifestleri tool/sinir_kontrol.sh denetler; bu betik, eklentilerin
# manifestleriyle birleşmiş SON sonucu denetler. Öz testi:
# tool/test/manifest_kontrol_test.sh.
#
# Kullanım:
#   bash tool/manifest_kontrol.sh
#
# Ortam değişkenleri:
#   KAPI_MANIFEST=1   Zorunlu çalıştır: Android SDK yoksa ya da derleme
#                     başarısızsa HATA (çıkış 1).
#   KAPI_MANIFEST=0   Hiç çalıştırma ("atlandı", çıkış 3).
#   (boş)             Android SDK varsa çalıştır; yoksa "atlandı" yaz ve çıkış 3.
#   MANIFEST_DOSYASI  Derleme yapmadan bu birleşik manifest dosyasını denetle
#                     (öz test için; SDK gerekmez).
#   YEDEK_KURAL_DOSYASI  data_extraction_rules.xml yerine bu dosya (öz test).
#   BLAME_RAPORU      Gradle manifest birleştirme raporu (bilinmeyen izin).
#   IZIN_TABLOSU, GRADLE_DOSYASI  izin tablosu ve build.gradle.kts (öz test).
#
# Çıkış kodları: 0 temiz, 1 ihlal ya da üretim hatası, 3 atlandı.
# tool/kapi.sh 3'ü "atlandı" olarak gösterir. Tam release APK'sı derlenmez (çok
# yavaş); yalnız birleşik manifest üretilir (bkz. aşağıdaki açıklama).
set -u
BETIK_DIZINI="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$BETIK_DIZINI")"
APP="$ROOT/apps/ilim_yolu"
IZIN_TABLOSU="${IZIN_TABLOSU:-$BETIK_DIZINI/android_izin_tablosu.txt}"
GRADLE_DOSYASI="${GRADLE_DOSYASI:-$APP/android/app/build.gradle.kts}"
HEDEF_API_EN_AZ=36
MIN_API=24

# XML'i tek satıra indirir ve yorumları atar (tool/sinir_kontrol.sh ile aynı).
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

. "$BETIK_DIZINI/yedek_kurallari.sh"
YEDEK_KURALLARI="${YEDEK_KURAL_DOSYASI:-$APP/android/app/src/main/res/xml/data_extraction_rules.xml}"

# $1: izin adı, $2: uygulama kimliği. Tablodaki satırın durumunu yazar.
izin_durumu() {
  tr -d '\r' < "$IZIN_TABLOSU" | awk -F'|' -v ad="$1" -v kimlik="$2" '
    /^[ \t]*(#|$)/ { next }
    {
      izin = $1
      sub(/\$\{applicationId\}/, kimlik, izin)
      if (izin == ad) { print $5; exit }
    }'
}

# $1: izin adı. Birleştirme raporunda izni ekleyen kaynağı yazar.
izin_kaynagi() {
  local rapor="${BLAME_RAPORU:-}"
  if [ -z "$rapor" ] || [ ! -f "$rapor" ]; then
    echo "  kaynak: birleştirme raporu yok (BLAME_RAPORU)"
    return
  fi
  echo "  kaynak (birleştirme raporu):"
  # Raporda her kayıt "tür#ad" satırıyla başlar.
  awk -v ad="#$1" '
    /^[A-Za-z-]+(#.*)?$/ { yaz = (index($0, ad) > 0 && $0 ~ /^uses-permission/) }
    yaz { print "    " $0 }' "$rapor" | head -n 8
}

# $1: öznitelik adı, $2: düzleştirilmiş manifest.
ozellik() {
  printf '%s\n' "$2" | grep -oE "$1[[:space:]]*=[[:space:]]*[\"'][^\"']*[\"']" \
    | head -n 1 | sed -E "s/^[^\"']*[\"']//; s/[\"']$//"
}

# $1: birleşik manifest dosyası. İstenen izinleri yazar; ihlal varsa 1 döner.
manifest_denetle() {
  local manifest="$1" duz istenen izin durum kimlik hedef en_az hata=0
  if [ ! -s "$manifest" ]; then
    echo "HATA: birleşik manifest okunamadı: $manifest"
    return 1
  fi
  if [ ! -s "$IZIN_TABLOSU" ]; then
    echo "HATA: izin tablosu okunamadı: $IZIN_TABLOSU"
    return 1
  fi
  duz="$(xml_duz "$manifest")"
  kimlik="$(ozellik package "$duz")"
  # tools:node="remove" izni birleşik manifestten siler; ihlal değildir.
  istenen="$(printf '%s\n' "$duz" \
    | grep -oE "<uses-permission[^>]*>" \
    | grep -vE "tools:node[[:space:]]*=[[:space:]]*[\"']remove[\"']" \
    | grep -oE "android:name[[:space:]]*=[[:space:]]*[\"'][^\"']*[\"']" \
    | sed -E "s/^android:name[[:space:]]*=[[:space:]]*[\"']([^\"']*)[\"']$/\1/" \
    | sort -u)"
  for izin in $istenen; do
    durum="$(izin_durumu "$izin" "$kimlik")"
    case "$durum" in
      İzinli) ;;
      Yasak)
        echo "HATA: birleşik release manifesti ${izin#android.permission.} izni istiyor (Dal 1 yayın yapısında yasak)"
        izin_kaynagi "$izin"
        hata=1
        ;;
      *)
        echo "HATA: izin tabloda yok, ayrı onay ister: $izin (tool/android_izin_tablosu.txt)"
        izin_kaynagi "$izin"
        hata=1
        ;;
    esac
  done

  hedef="$(ozellik android:targetSdkVersion "$duz")"
  en_az="$(ozellik android:minSdkVersion "$duz")"
  # Sayı olmayan değer ("CANARY", boş) karşılaştırmayı atlatmasın.
  if ! [[ "$hedef" =~ ^[0-9]+$ ]] || [ "$hedef" -lt "$HEDEF_API_EN_AZ" ]; then
    echo "HATA: hedef API ${hedef:-yok}; en az $HEDEF_API_EN_AZ olmalı"
    hata=1
  else
    echo "Hedef API: $hedef"
  fi
  if ! [[ "$en_az" =~ ^[0-9]+$ ]] || [ "$en_az" -ne "$MIN_API" ]; then
    echo "HATA: en düşük API ${en_az:-yok}; $MIN_API olmalı (değiştirmek kullanıcı kararıdır)"
    hata=1
  else
    echo "En düşük API: $en_az"
  fi
  if printf '%s\n' "$duz" | grep -qE "android:debuggable[[:space:]]*=[[:space:]]*[\"']true[\"']"; then
    echo "HATA: manifest debuggable=true (yayın yapısında yasak)"
    hata=1
  fi
  if printf '%s\n' "$duz" | grep -qE "android:pageSizeCompat[[:space:]]*="; then
    echo "HATA: manifestte pageSizeCompat var (16 KB uyumluluk kipi istenmez)"
    hata=1
  fi

  yedek_manifest_denetle "$duz" "birleşik release manifesti" || hata=1
  if [ -s "$YEDEK_KURALLARI" ]; then
    yedek_kural_denetle "$(xml_duz "$YEDEK_KURALLARI")" || hata=1
  else
    echo "HATA: data_extraction_rules.xml okunamadı: $YEDEK_KURALLARI"; hata=1
  fi
  if [ "$hata" -eq 0 ]; then
    echo "Birleşik release manifesti: INTERNET ve RECORD_AUDIO yok; yedek kapalı"
    if [ -n "$istenen" ]; then
      echo "İstenen izinler (hepsi tabloda izinli):"
      printf '  %s\n' $istenen
    else
      echo "İstenen izin yok"
    fi
  fi
  return "$hata"
}

# Hedef ve en düşük API Flutter varsayılanına bırakılmaz.
gradle_sabitleri() {
  local hata=0 satir
  for satir in "targetSdk = $HEDEF_API_EN_AZ" "minSdk = $MIN_API"; do
    if ! tr -d '\r' < "$GRADLE_DOSYASI" 2>/dev/null \
      | grep -qE "^[[:space:]]*$satir[[:space:]]*$"; then
      echo "HATA: build.gradle.kts'te açık sabit yok: $satir"
      hata=1
    fi
  done
  return "$hata"
}

if [ -n "${MANIFEST_DOSYASI:-}" ]; then
  durum=0
  gradle_sabitleri || durum=1
  manifest_denetle "$MANIFEST_DOSYASI" || durum=1
  exit "$durum"
fi

mod="${KAPI_MANIFEST:-}"
if [ "$mod" = "0" ]; then
  echo "Birleşik manifest denetimi atlandı (KAPI_MANIFEST=0)"
  exit 3
fi

# Android SDK var mı: ortam değişkenleri ya da Flutter'ın bildirdiği yol.
android_sdk_var_mi() {
  local d yol
  for d in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}"; do
    if [ -n "$d" ] && [ -d "$d" ]; then return 0; fi
  done
  command -v flutter >/dev/null 2>&1 || return 1
  yol="$(flutter config --machine 2>/dev/null | tr -d '\r' \
    | grep -oE '"android-sdk"[[:space:]]*:[[:space:]]*"[^"]*"' \
    | sed -E 's/^"android-sdk"[[:space:]]*:[[:space:]]*"(.*)"$/\1/; s/\\\\/\\/g')"
  [ -n "$yol" ] || return 1
  if command -v cygpath >/dev/null 2>&1; then
    yol="$(cygpath -u "$yol" 2>/dev/null || printf '%s' "$yol")"
  fi
  [ -d "$yol" ]
}

if [ "$mod" != "1" ] && ! android_sdk_var_mi; then
  echo "Birleşik manifest denetimi atlandı: Android SDK bulunamadı (zorlamak için KAPI_MANIFEST=1)"
  exit 3
fi
if [ "$mod" = "1" ] && ! android_sdk_var_mi; then
  echo "HATA: KAPI_MANIFEST=1 ama Android SDK bulunamadı"
  exit 1
fi

# Birleşik manifesti yalnız manifest birleştirme görevini çalıştırarak üretir.
# Tam `flutter build apk --release` soğuk durumda 10 dakikayı aşar (flutter_soloud
# yerel C++ kodunu her ABI için derler); manifest birleştirme yalnız manifestlere
# bağlıdır, derleme hedefinden (lib/main_offline.dart) bağımsızdır ve 10–40 sn sürer.
echo "Birleşik release manifesti üretiliyor (Gradle :app:processReleaseManifest) ..."
if ! (cd "$APP" && flutter pub get >/dev/null); then
  echo "HATA: flutter pub get başarısız (eklenti listesi güncellenemedi)"
  exit 1
fi
if [ -z "${JAVA_HOME:-}" ]; then
  jdk="$(flutter config --machine 2>/dev/null | tr -d '\r' \
    | grep -oE '"jdk-dir"[[:space:]]*:[[:space:]]*"[^"]*"' \
    | sed -E 's/^"jdk-dir"[[:space:]]*:[[:space:]]*"(.*)"$/\1/; s/\\\\/\\/g')"
  [ -n "$jdk" ] && export JAVA_HOME="$jdk"
fi
# gradlew ve gradle-wrapper.jar Flutter'ın ürettiği dosyalardır (android/.gitignore
# bunları yok sayar); temiz bir klonda (CI) yoktur. `--config-only` APK derlemeden
# yalnızca bu yapılandırma dosyalarını üretir.
if [ ! -f "$APP/android/gradlew" ] || [ ! -f "$APP/android/gradle/wrapper/gradle-wrapper.jar" ]; then
  if ! (cd "$APP" && flutter build apk --config-only --release -t lib/main_offline.dart >/dev/null 2>&1); then
    echo "HATA: Gradle sarmalayıcısı üretilemedi (flutter build apk --config-only başarısız)"
    exit 1
  fi
fi
case "$(uname -s 2>/dev/null)" in
  MINGW* | MSYS* | CYGWIN*) gradlew="./gradlew.bat" ;;
  *) gradlew="sh ./gradlew" ;;
esac
gunluk="$(mktemp)"
# shellcheck disable=SC2086
if ! (cd "$APP/android" && env -u ILIM_DERLEME $gradlew :app:processReleaseManifest -q >"$gunluk" 2>&1); then
  cat "$gunluk"
  rm -f -- "$gunluk"
  echo "HATA: birleşik manifest üretilemedi (Gradle başarısız)"
  exit 1
fi
rm -f -- "$gunluk"

# AGP sürümüne göre yol değişebilir: önce bilinen yol, sonra arama.
birlesik="$APP/build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml"
if [ ! -s "$birlesik" ]; then
  birlesik="$(find "$APP/build/app/intermediates/merged_manifests/release" -name AndroidManifest.xml 2>/dev/null | head -n 1)"
fi
BLAME_RAPORU="${BLAME_RAPORU:-$APP/build/app/outputs/logs/manifest-merger-release-report.txt}"
durum=0
gradle_sabitleri || durum=1
manifest_denetle "${birlesik:-$APP/build/app/intermediates/merged_manifests/release/AndroidManifest.xml}" || durum=1
exit "$durum"
