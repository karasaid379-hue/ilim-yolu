#!/usr/bin/env bash
# tool/sinir_kontrol.sh ve tool/sinir_gecisli.dart öz testi. Geçici sahte
# ağaçlarda ve gerçek depoda ihlallerin yakalandığını doğrular.
# Herhangi bir senaryo FAIL ise 1 ile çıkar.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/sinir_kontrol.sh"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/sinir_oz.XXXXXX")" || exit 1
# Boşluk ve Türkçe karakter içeren yol da sınanır.
tmp="$kok/kök dizin"
ihlal_dosyasi="$DEPO/packages/ilim_core/lib/src/_sinir_gecici_ihlal.dart"
ihlal_olusturuldu=0

temizle() {
  if [ "$ihlal_olusturuldu" = "1" ]; then rm -f -- "$ihlal_dosyasi"; fi
  case "$kok" in
    "$GECICI_TABAN"/sinir_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0

# Temiz, en küçük sahte ağacı yeniden kurar.
kur() {
  if [ -d "$tmp" ]; then rm -r -- "$tmp"; fi
  mkdir -p "$tmp"
  yaz packages/ilim_core/lib/a.dart "import 'dart:async';"
  yaz packages/ilim_core/pubspec.yaml "name: ilim_core"
}

# yaz <göreli yol> <satırlar...>
yaz() {
  local hedef="$tmp/$1"; shift
  mkdir -p "$(dirname "$hedef")"
  printf '%s\n' "$@" > "$hedef"
}

# bekle <senaryo adı> <beklenen çıkış kodu> <beklenen mesaj> <komut...>
bekle() {
  local ad="$1" kod="$2" mesaj="$3"; shift 3
  local cikti gelen
  cikti="$("$@" 2>&1)"
  gelen=$?
  if [ "$gelen" = "$kod" ] && printf '%s' "$cikti" | grep -qF -- "$mesaj"; then
    echo "OK   $ad"
  else
    echo "FAIL $ad (beklenen kod $kod, gelen $gelen)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

sahte() { SINIR_KOK="$tmp" bash "$BETIK"; }
temiz="Sınır kontrolü: temiz"
dal1_import="Dal 2 paketini import ediyor"
app_import="uygulamanın çevrimdışı kodu Dal 2"

kur
bekle "temiz ağaç" 0 "$temiz" sahte

# --- Dal 1 importları ve bağımlılıkları ---
kur
yaz packages/ilim_core/lib/b.dart "import 'package:ilim_online_data/x.dart';"
bekle "Dal 1'de Dal 2 importu" 1 "$dal1_import" sahte

for ad in ilim_online_yeni ilim_server_client; do
  kur
  yaz packages/ilim_core/lib/b.dart "export 'package:$ad/x.dart';"
  bekle "kalıpla yakalanan Dal 2 adı: $ad" 1 "$dal1_import" sahte
done

kur
yaz packages/ilim_core/lib/src/b.dart "import '../../../ilim_online_data/lib/x.dart';"
bekle "göreli importla Dal 2'ye ulaşma" 1 "$dal1_import" sahte

for alt in test bin integration_test hook tool example; do
  kur
  yaz "packages/ilim_core/$alt/b.dart" "import 'package:ilim_online_data/x.dart';"
  bekle "Dal 1 $alt/ taranır" 1 "$dal1_import" sahte
done

kur
yaz packages/ilim_yeni/lib/b.dart "import 'package:ilim_online_data/x.dart';"
bekle "listede olmayan yeni paket Dal 1 sayılır" 1 "packages/ilim_yeni Dal 2 paketini" sahte

kur
yaz tools/yeni_arac/pubspec.yaml "dependencies:" "  http: ^1.0.0"
bekle "yeni araç Dal 1 sayılır" 1 "tools/yeni_arac pubspec'inde yasaklı paket" sahte

for paket in vector_graphics_compiler svg_kod; do
  kur
  yaz apps/ilim_yolu/pubspec.yaml "dependencies:" "  $paket: any"
  bekle "uygulamada geliştirme aracı bağımlılığı: $paket" 1 "geliştirme aracı bağımlılığı" sahte
done
kur
yaz tools/svg_kod/pubspec.yaml "dependencies:" "  vector_graphics_compiler: ^1.3.8"
bekle "tools/svg_kod kendi bağımlılığını alabilir" 0 "$temiz" sahte

kur
yaz packages/ilim_online_data/lib/b.dart "import 'package:ilim_online_contracts/x.dart';"
yaz packages/ilim_online_data/pubspec.yaml "dependencies:" "  http: ^1.0.0"
bekle "Dal 2 paketi Dal 1 sayılmaz" 0 "$temiz" sahte

for paket in ilim_online_contracts ilim_server_client '"ilim_online_data"'; do
  kur
  yaz packages/ilim_features/pubspec.yaml "dependencies:" "  $paket: any"
  bekle "Dal 1 pubspec'inde Dal 2 bağımlılığı: $paket" 1 "Dal 2 bağımlılığı" sahte
done

# --- Yasaklı paketler ---
for paket in http dio firebase_messaging google_fonts cloud_firestore webview_flutter \
  cached_network_image posthog_flutter onesignal_flutter grpc graphql_flutter \
  socket_io_client cronet_http flutter_cache_manager '"http"' "'dio'"; do
  kur
  yaz packages/ilim_ui/pubspec.yaml "dependencies:" "  $paket: ^1.0.0"
  bekle "yasaklı paket: $paket" 1 "packages/ilim_ui pubspec'inde yasaklı paket" sahte
done

kur
yaz packages/ilim_ui/pubspec.yaml "dependencies:" "  http_parser: ^4.0.0"
bekle "http_parser yasaklı değil" 0 "$temiz" sahte

kur
yaz apps/ilim_yolu/pubspec.yaml "dependencies:" "  dio: ^5.0.0"
bekle "uygulama pubspec'inde yasaklı paket" 1 "apps/ilim_yolu pubspec'inde yasaklı paket" sahte

# --- Uygulama importları ---
ice_aktar="import 'package:ilim_online_features/x.dart';"
for dosya in lib/src/x.dart test/x_test.dart integration_test/x_test.dart; do
  kur
  yaz "apps/ilim_yolu/$dosya" "$ice_aktar"
  bekle "uygulamada Dal 2 importu: $dosya" 1 "$app_import" sahte
done

kur
yaz apps/ilim_yolu/lib/src/x.dart "import 'package:ilim_online_data/online/x.dart';"
bekle "import yolundaki online/ muafiyet vermez" 1 "$app_import" sahte

for yol in "online/x.dart" "../online/x.dart" "package:ilim_yolu/online/x.dart" \
  "main_online.dart" "package:ilim_yolu/main_online.dart"; do
  kur
  yaz apps/ilim_yolu/lib/main_offline.dart "import '$yol';"
  bekle "çevrimdışı koddan çevrimiçi import: $yol" 1 "$app_import" sahte
done

for dosya in lib/main_online.dart lib/online/x.dart; do
  kur
  yaz "apps/ilim_yolu/$dosya" "$ice_aktar" "import 'online/y.dart';" \
    "import 'package:ilim_yolu/online/z.dart';"
  bekle "Dal 2 importu serbest: $dosya" 0 "$temiz" sahte
done

# --- Android manifestleri ---
izin='<uses-permission android:name="android.permission.INTERNET"/>'
silme='<uses-permission android:name="android.permission.INTERNET" tools:node="remove"/>'
yedeksiz='<application android:allowBackup="false"/>'
src=apps/ilim_yolu/android/app/src
# manifest <tür> <satırlar...>
manifest() {
  local tur="$1"; shift
  yaz "$src/$tur/AndroidManifest.xml" "<manifest>" "$@" "</manifest>"
}

kur
manifest main "$yedeksiz"
bekle "yedeklemesiz, izinsiz manifest" 0 "$temiz" sahte

kur
manifest main "$izin" "$yedeksiz"
bekle "ana manifestte INTERNET" 1 "main AndroidManifest.xml INTERNET" sahte

kur
manifest main "<uses-permission" '    android:name="android.permission.INTERNET"/>' "$yedeksiz"
bekle "ana manifestte çok satırlı INTERNET" 1 "INTERNET izni istiyor" sahte

kur
manifest main "$silme" "$yedeksiz"
bekle "tools:node=remove ihlal değil" 0 "$temiz" sahte

kur
manifest main "$silme" "$izin" "$yedeksiz"
bekle "remove öğesi ayrı izni gizlemez" 1 "INTERNET izni istiyor" sahte

for tur in release offline; do
  kur
  manifest main "$yedeksiz"
  manifest "$tur" "$izin"
  bekle "$tur manifestinde INTERNET" 1 "$tur AndroidManifest.xml INTERNET" sahte
done

kur
manifest main "$yedeksiz"
manifest debug "$izin"
manifest profile "$izin"
bekle "yalnızca debug ve profile manifestlerinde INTERNET" 0 "$temiz" sahte

kur
manifest main "<application/>"
bekle "allowBackup eksik" 1 'android:allowBackup="false" yok' sahte

kur
manifest main "<!-- $yedeksiz -->" "<application/>"
bekle "yorumdaki allowBackup sayılmaz" 1 'android:allowBackup="false" yok' sahte

kur
manifest main "$yedeksiz"
manifest release '<application android:allowBackup="true"/>'
bekle "release manifesti yedeklemeyi açamaz" 1 "yedeklemeyi açıyor" sahte

# --- Geçişli bağımlılık grafiği ---
# paket <ad> <tür> <doğrudan bağımlılıklar (JSON listesi içeriği)>
paket() { printf '{"name":"%s","kind":"%s","directDependencies":[%s]}' "$1" "$2" "$3"; }
# grafik <paket JSON'ları...>
grafik() {
  local IFS=,
  printf '{"root":"w","packages":[%s]}\n' "$*" \
    | dart "$DEPO/tool/sinir_gecisli.dart"
}
gecisli_temiz="Geçişli sınır kontrolü: temiz"

bekle "geçişli: temiz grafik" 0 "$gecisli_temiz" grafik \
  "$(paket ilim_yolu root '"ilim_ui"')" \
  "$(paket ilim_ui root '"a"')" \
  "$(paket a transitive '"http_parser"')" \
  "$(paket http_parser transitive '')"

bekle "geçişli: üçüncü taraf üzerinden http" 1 "ilim_ui > a > http" grafik \
  "$(paket ilim_yolu root '')" \
  "$(paket ilim_ui root '"a"')" \
  "$(paket a transitive '"http"')" \
  "$(paket http transitive '')"

bekle "geçişli: Dal 1'den Dal 2'ye" 1 "ilim_ui > ilim_online_data" grafik \
  "$(paket ilim_yolu root '')" \
  "$(paket ilim_ui root '"ilim_online_data"')" \
  "$(paket ilim_online_data root '')"

bekle "geçişli: uygulamanın Dal 2 alt ağacı serbest" 0 "$gecisli_temiz" grafik \
  "$(paket ilim_yolu root '"ilim_online_data"')" \
  "$(paket ilim_online_data root '"http"')" \
  "$(paket http transitive '')"

bekle "geçişli: uygulamadan üçüncü taraf dio" 1 "ilim_yolu > b > dio" grafik \
  "$(paket ilim_yolu root '"b"')" \
  "$(paket b transitive '"dio"')" \
  "$(paket dio transitive '')"

# Gerçek depo: geçici bir ihlal dosyası betiği kırmızıya çevirmeli.
gercek() { env -u SINIR_KOK bash "$BETIK"; }
if [ -e "$ihlal_dosyasi" ]; then
  echo "FAIL gerçek depo: $ihlal_dosyasi zaten var"
  basarisiz=1
else
  ihlal_olusturuldu=1
  printf '%s\n' "import 'package:ilim_online_data/x.dart';" > "$ihlal_dosyasi"
  bekle "gerçek depoda geçici ihlal" 1 "packages/ilim_core $dal1_import" gercek
  rm -f -- "$ihlal_dosyasi"
  ihlal_olusturuldu=0
fi

if [ "$basarisiz" -eq 0 ]; then
  echo "Sınır öz testi: geçti"
else
  echo "Sınır öz testi: BAŞARISIZ"
fi
exit "$basarisiz"
