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

# --- Sözleşme ve istemci paketleri: sunucu paketleri yasak (B0) ---
sunucu_paketi="pubspec'inde sunucu paketi"
contracts=packages/ilim_online_contracts/pubspec.yaml
client=packages/ilim_online_client/pubspec.yaml

kur
yaz "$contracts" "name: ilim_online_contracts" "dependencies:" "  serverpod_serialization: 4.2.0" \
  "dev_dependencies:" "  ilim_core: any" "  test: ^1.32.0"
yaz "$client" "name: ilim_online_client" "dependencies:" "  serverpod_client: 4.2.0" \
  "  ilim_online_contracts: any" "dev_dependencies:" "  test: ^1.32.0"
bekle "contracts ve istemci temiz pubspec" 0 "$temiz" sahte

kur
yaz "$client" "dependencies:" "  serverpod_client: 4.2.0" "  serverpod_serialization: 4.2.0"
bekle "istemci serverpod_serialization alabilir" 0 "$temiz" sahte

for paket in serverpod serverpod_database serverpod_test serverpod_shared relic postgres \
  serverpod_cloud_storage_s3_compat '"serverpod"' ilim_server; do
  kur
  yaz "$contracts" "dependencies:" "  serverpod_serialization: 4.2.0" "  $paket: any"
  bekle "contracts çalışma zamanında sunucu paketi alamaz: $paket" 1 \
    "packages/ilim_online_contracts $sunucu_paketi" sahte
done

for paket in serverpod serverpod_test postgres relic serverpod_database; do
  kur
  yaz "$contracts" "dependencies:" "  serverpod_serialization: 4.2.0" \
    "dev_dependencies:" "  $paket: any"
  bekle "contracts dev bağımlılığında da sunucu paketi alamaz: $paket" 1 \
    "packages/ilim_online_contracts $sunucu_paketi" sahte
done

for paket in meta collection ilim_core; do
  kur
  yaz "$contracts" "dependencies:" "  serverpod_serialization: 4.2.0" "  $paket: any"
  bekle "contracts çalışma zamanı bağımlılığı yalnız serverpod_serialization: $paket" 1 \
    "çalışma zamanı bağımlılığı yalnız serverpod_serialization olabilir: $paket" sahte
done

kur
yaz "$contracts" "dependencies:" "  serverpod_serialization: 4.2.0" "dev_dependencies:" "  dio: ^5.0.0"
bekle "contracts dev bağımlılığında yasaklı paket" 1 "packages/ilim_online_contracts pubspec'inde yasaklı paket" sahte

for paket in postgres serverpod serverpod_test serverpod_database relic '"postgres"'; do
  kur
  yaz "$client" "dependencies:" "  serverpod_client: 4.2.0" "  $paket: any"
  bekle "istemci sunucu paketi alamaz: $paket" 1 "packages/ilim_online_client $sunucu_paketi" sahte
done

kur
yaz "$client" "dependencies:" "  serverpod_client: 4.2.0" "dev_dependencies:" "  serverpod_test: 4.2.0"
bekle "istemci dev bağımlılığında sunucu paketi alamaz" 1 "packages/ilim_online_client $sunucu_paketi" sahte

kur
yaz "$client" "dependencies:" "  serverpod_client: 4.2.0" "  ilim_online_contracts: any" "  meta: ^1.0.0"
bekle "istemci sunucu dışı paket alabilir (yalnız sunucu paketleri yasak)" 0 "$temiz" sahte

# Girinti ve biçim çeşitleri: 4 boşluk, akış biçimi, çok satırlı akış, tırnaklı anahtar.
kur
yaz "$contracts" "dependencies:" "    serverpod_serialization: 4.2.0" "    postgres: any"
bekle "contracts 4 boşluk girintiyle de denetlenir" 1 "packages/ilim_online_contracts $sunucu_paketi: postgres" sahte

kur
yaz "$client" "dependencies:" "    serverpod_client: 4.2.0" "    serverpod_test: 4.2.0"
bekle "istemci 4 boşluk girintiyle de denetlenir" 1 "packages/ilim_online_client $sunucu_paketi: serverpod_test" sahte

kur
yaz "$contracts" "dependencies: {serverpod_serialization: 4.2.0, postgres: any}"
bekle "contracts akış biçimi (dependencies: {...})" 1 "packages/ilim_online_contracts $sunucu_paketi: postgres" sahte

kur
yaz "$contracts" "dependencies:" "  serverpod_serialization: 4.2.0" "dev_dependencies: {test: ^1.0.0, 'serverpod_test': {version: any}}"
bekle "contracts dev_dependencies akış biçimi, tırnaklı anahtar" 1 "packages/ilim_online_contracts $sunucu_paketi: serverpod_test" sahte

kur
yaz "$client" "dependencies: {" "  serverpod_client: 4.2.0," "  relic: {path: ../relic}" "}"
bekle "istemci çok satırlı akış biçimi" 1 "packages/ilim_online_client $sunucu_paketi: relic" sahte

kur
yaz "$contracts" "dependencies:" "  serverpod_serialization: 4.2.0" "  \"postgres\": any"
bekle "contracts tırnaklı anahtar (çift tırnak)" 1 "packages/ilim_online_contracts $sunucu_paketi: postgres" sahte

kur
yaz "$contracts" "dependencies: {serverpod_serialization: 4.2.0}" "dev_dependencies:" "  ilim_core:" "    path: ../ilim_core" "  test: ^1.0.0"
bekle "bağımlılığın alt alanı (path:) paket adı sayılmaz" 0 "$temiz" sahte

# Analitik, reklam ve çökme raporlayıcı: Dal 2 veri paketlerinde de yasak (yasak_paketler.txt [izleme]).
izleme_yasak="pubspec'inde yasaklı paket (analitik, reklam ya da çökme raporlayıcı)"
for paket in firebase_analytics firebase_core firebase_crashlytics sentry sentry_flutter \
  posthog_flutter google_mobile_ads onesignal_flutter amplitude_flutter mixpanel_flutter \
  appsflyer_sdk facebook_app_events '"firebase_analytics"'; do
  kur
  yaz "$client" "dependencies:" "  serverpod_client: 4.2.0" "  $paket: any"
  bekle "istemcide analitik/reklam/çökme paketi yasak: $paket" 1 "packages/ilim_online_client $izleme_yasak" sahte
done

kur
yaz "$client" "dependencies:" "  serverpod_client: 4.2.0" "dev_dependencies:" "  sentry_flutter: any"
bekle "istemcinin dev bağımlılığında da izleme paketi yasak" 1 "packages/ilim_online_client $izleme_yasak" sahte

kur
yaz "$client" "dependencies: {serverpod_client: 4.2.0, firebase_analytics: any}"
bekle "istemci akış biçiminde izleme paketi yasak" 1 "packages/ilim_online_client $izleme_yasak" sahte

for paket in http dio; do
  kur
  yaz "$client" "dependencies:" "  serverpod_client: 4.2.0" "  $paket: any"
  bekle "istemci genel ağ paketini alabilir: $paket" 0 "$temiz" sahte
done

for paket in firebase_analytics posthog_flutter; do
  kur
  yaz "$contracts" "dependencies:" "  serverpod_serialization: 4.2.0" "dev_dependencies:" "  $paket: any"
  bekle "contracts dev bağımlılığında izleme paketi yasak: $paket" 1 "packages/ilim_online_contracts pubspec'inde yasaklı paket" sahte
done

kur
yaz backend/ilim_server/pubspec.yaml "dependencies:" "  serverpod: 4.2.0" "  postgres: ^3.0.0"
bekle "backend/ilim_server kendi sunucu paketlerini alabilir" 0 "$temiz" sahte

# --- Dal 2 → ilim_features: yalnızca module_api.dart (ADR 0009) ---
api="import 'package:ilim_features/module_api.dart';"
modul_api="module_api.dart dışında"
for yer in packages/ilim_online_features/lib/a.dart \
  packages/ilim_server_client/lib/a.dart backend/ilim_server/lib/a.dart \
  apps/ilim_yolu/lib/main_online.dart apps/ilim_yolu/lib/online/a.dart; do
  kur
  yaz "$yer" "$api"
  bekle "Dal 2 module_api.dart import edebilir: $yer" 0 "$temiz" sahte
  for yasak in "import 'package:ilim_features/ilim_features.dart';" \
    "import \"package:ilim_features/src/assistant/assistant_sheet.dart\";" \
    "export 'package:ilim_features/src/x.dart';"; do
    kur
    yaz "$yer" "$api" "$yasak"
    bekle "Dal 2 ilim_features içini import edemez: $yer" 1 "$modul_api" sahte
  done
done

kur
yaz packages/ilim_online_features/lib/a.dart \
  "import '../../ilim_features/lib/src/home/home_screen.dart';"
bekle "Dal 2 göreli yolla ilim_features içine giremez" 1 "$modul_api" sahte

kur
yaz packages/ilim_online_features/lib/a.dart \
  "import 'package:ilim_features/module_api.dart'; import 'package:ilim_features/ilim_features.dart';"
bekle "aynı satırdaki ikinci import da denetlenir" 1 "$modul_api" sahte

kur
yaz apps/ilim_yolu/test/online_test.dart \
  "import 'package:ilim_features/ilim_features.dart';"
bekle "uygulamanın test/ klasörü module_api kuralından muaf" 0 "$temiz" sahte

kur
yaz apps/ilim_yolu/lib/app.dart "import 'package:ilim_features/ilim_features.dart';"
bekle "uygulamanın çevrimdışı kodu ilim_features'ı serbestçe import eder" 0 "$temiz" sahte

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

# Konuşma tanıma (ADR 0016): Dal 1'de ve uygulama pubspec'inde yasak,
# Dal 2 paketinde serbest.
for paket in speech_to_text speech_to_text_platform_interface \
  flutter_speech_recognition google_speech vosk_flutter sherpa_onnx \
  whisper_flutter_new; do
  kur
  yaz packages/ilim_features/pubspec.yaml "dependencies:" "  $paket: ^1.0.0"
  bekle "konuşma tanıma paketi Dal 1'de yasak: $paket" 1 \
    "packages/ilim_features pubspec'inde yasaklı paket" sahte
done
kur
yaz apps/ilim_yolu/pubspec.yaml "dependencies:" "  speech_to_text: ^7.0.0"
bekle "uygulama pubspec'inde konuşma tanıma yasak" 1 \
  "apps/ilim_yolu pubspec'inde yasaklı paket" sahte
for paket in sherpa_onnx vosk_flutter; do
  kur
  yaz packages/ilim_online_features/pubspec.yaml "dependencies:" "  $paket: ^1.0.0"
  bekle "gömülü motor Dal 2 paketinde serbest: $paket" 0 "$temiz" sahte
done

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
yedeksiz='<application android:allowBackup="false" android:fullBackupContent="false" android:dataExtractionRules="@xml/data_extraction_rules"/>'
src=apps/ilim_yolu/android/app/src
kural_yolu="$src/main/res/xml/data_extraction_rules.xml"
# Gerçek kural dosyası: öz test onun satırlarını tek tek siler.
gercek_kurallar="$DEPO/$kural_yolu"
# manifest <tür> <satırlar...>; ana manifestle birlikte kural dosyası da kurulur.
manifest() {
  local tur="$1"; shift
  yaz "$src/$tur/AndroidManifest.xml" "<manifest>" "$@" "</manifest>"
  if [ "$tur" = "main" ]; then
    mkdir -p "$(dirname "$tmp/$kural_yolu")"
    cp "$gercek_kurallar" "$tmp/$kural_yolu"
  fi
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

# --- Yedek kuralları (A7): her satırın silinmesi düşmeli ---
ayar_bir='android:allowBackup="false"'
ayar_iki='android:fullBackupContent="false"'
ayar_uc='android:dataExtractionRules="@xml/data_extraction_rules"'
kur
manifest main "<application" "  $ayar_bir" "  $ayar_iki" "  $ayar_uc/>"
bekle "yedek ayarları satır satır tam" 0 "$temiz" sahte
for eksik in "$ayar_bir" "$ayar_iki" "$ayar_uc"; do
  kur
  satirlar=()
  for ayar in "$ayar_bir" "$ayar_iki" "$ayar_uc"; do
    [ "$ayar" = "$eksik" ] || satirlar+=("  $ayar")
  done
  manifest main "<application" "${satirlar[@]}" "/>"
  bekle "manifestte ${eksik%%=*} eksik" 1 "application öğesinde $eksik yok" sahte
done

kur
manifest main "$yedeksiz"
rm -f -- "$tmp/$kural_yolu"
bekle "kural dosyası yok" 1 "data_extraction_rules.xml yok" sahte

exclude_sayisi="$(grep -c '<exclude ' "$gercek_kurallar")"
if [ "$exclude_sayisi" -ne 18 ]; then
  echo "FAIL gerçek kural dosyasında 18 dışlama satırı bekleniyor: $exclude_sayisi"
  basarisiz=1
fi
n=0
while IFS=: read -r satir_no _; do
  n=$((n + 1))
  kur
  manifest main "$yedeksiz"
  sed "${satir_no}d" "$gercek_kurallar" > "$tmp/$kural_yolu"
  bekle "kural satırı $satir_no silinince" 1 "dışlaması yok" sahte
done < <(grep -n '<exclude ' "$gercek_kurallar")

kur
manifest main "$yedeksiz"
sed 's#<cloud-backup>#<cloud-backup><include domain="file" path="."/>#' \
  "$gercek_kurallar" > "$tmp/$kural_yolu"
bekle "kural dosyasında include" 1 "<include> içeremez" sahte

kur
manifest main "$yedeksiz"
sed 's#domain="database" path="."#domain="database" path="x"#' \
  "$gercek_kurallar" > "$tmp/$kural_yolu"
bekle "daraltılmış yol dışlama sayılmaz" 1 "database dışlaması yok" sahte

kur
manifest main "$yedeksiz"
yaz "$src/release/res/xml/data_extraction_rules.xml" "<data-extraction-rules/>"
bekle "release kaynak kümesi kuralları ezemez" 1 "ana yedek kurallarını eziyor" sahte

# --- İzin beyaz listesi (ADR 0016) ---
ses='<uses-permission android:name="android.permission.RECORD_AUDIO"/>'
titresim='<uses-permission android:name="android.permission.VIBRATE"/>'
liste="$kok/izinler.txt"
# listeli: sahte ağacı $liste beyaz listesiyle tarar.
listeli() { SINIR_IZIN_LISTESI="$liste" SINIR_KOK="$tmp" bash "$BETIK"; }

kur
manifest main "$ses" "$yedeksiz"
bekle "ana manifestte RECORD_AUDIO" 1 "main AndroidManifest.xml RECORD_AUDIO izni istiyor" sahte

kur
manifest main '<uses-permission-sdk-23' '    android:name = "android.permission.RECORD_AUDIO" />' "$yedeksiz"
bekle "uses-permission-sdk-23 ile çok satırlı RECORD_AUDIO" 1 "RECORD_AUDIO izni istiyor" sahte

for tur in release offline; do
  kur
  manifest main "$yedeksiz"
  manifest "$tur" "$ses"
  bekle "$tur manifestinde RECORD_AUDIO" 1 "$tur AndroidManifest.xml RECORD_AUDIO" sahte
done

kur
manifest main '<uses-permission android:name="android.permission.RECORD_AUDIO" tools:node="remove"/>' "$yedeksiz"
bekle "RECORD_AUDIO tools:node=remove ihlal değil" 0 "$temiz" sahte

kur
manifest main "$yedeksiz"
manifest debug "$ses"
bekle "yalnızca debug manifestinde RECORD_AUDIO" 0 "$temiz" sahte

kur
manifest main "$titresim" "$yedeksiz"
bekle "beyaz listede olmayan izin" 1 "beyaz listede olmayan izin istiyor: android.permission.VIBRATE" sahte

kur
manifest main "$titresim" "$yedeksiz"
printf '%s\n' "# yorum" "android.permission.VIBRATE" > "$liste"
bekle "beyaz listedeki izin serbest" 0 "$temiz" listeli

kur
manifest main "$izin" "$ses" "$yedeksiz"
printf '%s\n' "android.permission.INTERNET" "android.permission.RECORD_AUDIO" > "$liste"
bekle "listeye yazılan INTERNET yine yasak" 1 "INTERNET izni istiyor" listeli
bekle "listeye yazılan RECORD_AUDIO yine yasak" 1 "RECORD_AUDIO izni istiyor" listeli

kur
manifest main "$yedeksiz"
bekle "beyaz liste yoksa hata" 1 "izin beyaz listesi okunamadı" \
  env SINIR_IZIN_LISTESI="$kok/olmayan.txt" SINIR_KOK="$tmp" bash "$BETIK"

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

# flutter_soloud > http: gerekçeli DAR kenar istisnası (ADR 0018).
bekle "geçişli: flutter_soloud > http istisnası temiz" 0 "$gecisli_temiz" grafik \
  "$(paket ilim_yolu root '"ilim_audio"')" \
  "$(paket ilim_audio root '"flutter_soloud"')" \
  "$(paket flutter_soloud transitive '"http"')" \
  "$(paket http transitive '')"

bekle "geçişli: istisna kullanıldığı yazılır" 0 "flutter_soloud > http" grafik \
  "$(paket ilim_yolu root '"flutter_soloud"')" \
  "$(paket flutter_soloud transitive '"http"')" \
  "$(paket http transitive '')"

bekle "geçişli: http başka bir üst paketten gelirse kırmızı" 1 "ilim_audio > b > http" grafik \
  "$(paket ilim_yolu root '')" \
  "$(paket ilim_audio root '"flutter_soloud","b"')" \
  "$(paket flutter_soloud transitive '"http"')" \
  "$(paket b transitive '"http"')" \
  "$(paket http transitive '')"

bekle "geçişli: istisna ziyaret sırasından bağımsız (b önce gelse de)" 1 "ilim_audio > b > http" grafik \
  "$(paket ilim_yolu root '')" \
  "$(paket ilim_audio root '"b","flutter_soloud"')" \
  "$(paket flutter_soloud transitive '"http"')" \
  "$(paket b transitive '"http"')" \
  "$(paket http transitive '')"

bekle "geçişli: http doğrudan bağımlılıksa kırmızı" 1 "ilim_audio > http" grafik \
  "$(paket ilim_yolu root '')" \
  "$(paket ilim_audio root '"flutter_soloud","http"')" \
  "$(paket flutter_soloud transitive '"http"')" \
  "$(paket http transitive '')"

bekle "geçişli: istisna yalnız flutter_soloud'a özel" 1 "ilim_audio > x_audio > http" grafik \
  "$(paket ilim_yolu root '')" \
  "$(paket ilim_audio root '"x_audio"')" \
  "$(paket x_audio transitive '"http"')" \
  "$(paket http transitive '')"

bekle "geçişli: flutter_soloud'dan başka yasaklı paket kırmızı" 1 "flutter_soloud > dio" grafik \
  "$(paket ilim_yolu root '"flutter_soloud"')" \
  "$(paket flutter_soloud transitive '"http","dio"')" \
  "$(paket http transitive '')" \
  "$(paket dio transitive '')"

bekle "geçişli: istisnalı http'nin altındaki yasaklı paket kırmızı" 1 "flutter_soloud > http > dio" grafik \
  "$(paket ilim_yolu root '"flutter_soloud"')" \
  "$(paket flutter_soloud transitive '"http"')" \
  "$(paket http transitive '"dio"')" \
  "$(paket dio transitive '')"

# --- Birleşik release manifesti denetimi (tool/manifest_kontrol.sh) ---
birlesik="$kok/birlesik.xml"
# Verilen satırların yanına yedek ayarları tam bir application öğesi konur.
api='<uses-sdk android:minSdkVersion="24" android:targetSdkVersion="36"/>'
birlesik_yaz() { printf '%s\n' "$yedeksiz" "$api" "$@" > "$birlesik"; }
birlesik_denetle() { MANIFEST_DOSYASI="$birlesik" bash "$DEPO/tool/manifest_kontrol.sh"; }
birlesik_temiz="INTERNET ve RECORD_AUDIO yok"

birlesik_yaz '<manifest package="a.b">' '<uses-permission android:name="a.b.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION"/>' '<application/>' '</manifest>'
bekle "birleşik manifest: izinler temiz" 0 "$birlesik_temiz" birlesik_denetle

birlesik_yaz '<manifest>' '<uses-permission' '  android:name="android.permission.INTERNET"/>' '</manifest>'
bekle "birleşik manifest: INTERNET (çok satırlı)" 1 "INTERNET izni istiyor" birlesik_denetle

birlesik_yaz '<manifest>' '<uses-permission-sdk-23 android:name="android.permission.INTERNET"/>' '</manifest>'
bekle "birleşik manifest: uses-permission-sdk-23 INTERNET" 1 "INTERNET izni istiyor" birlesik_denetle

birlesik_yaz '<manifest>' '<uses-permission android:name="android.permission.RECORD_AUDIO"/>' '</manifest>'
bekle "birleşik manifest: RECORD_AUDIO" 1 "RECORD_AUDIO izni istiyor" birlesik_denetle

birlesik_yaz '<manifest>' '<!-- <uses-permission android:name="android.permission.INTERNET"/> -->' '</manifest>'
bekle "birleşik manifest: yorumdaki INTERNET sayılmaz" 0 "$birlesik_temiz" birlesik_denetle

birlesik_yaz '<manifest>' '<uses-permission android:name="android.permission.INTERNET" tools:node="remove"/>' '</manifest>'
bekle "birleşik manifest: tools:node=remove ihlal değil" 0 "$birlesik_temiz" birlesik_denetle

for eksik in "$ayar_bir" "$ayar_iki" "$ayar_uc"; do
  satir="<application"
  for ayar in "$ayar_bir" "$ayar_iki" "$ayar_uc"; do
    [ "$ayar" = "$eksik" ] || satir="$satir $ayar"
  done
  printf '%s\n' "<manifest>" "$api" "$satir/>" "</manifest>" > "$birlesik"
  bekle "birleşik manifest: ${eksik%%=*} eksik" 1 "application öğesinde $eksik yok" birlesik_denetle
done

printf '%s\n' "<manifest>" "$api" "$yedeksiz" "</manifest>" > "$birlesik"
while IFS=: read -r satir_no _; do
  sed "${satir_no}d" "$gercek_kurallar" > "$kok/kurallar.xml"
  bekle "birleşik denetim: kural satırı $satir_no silinince" 1 "dışlaması yok" \
    env MANIFEST_DOSYASI="$birlesik" YEDEK_KURAL_DOSYASI="$kok/kurallar.xml" \
    bash "$DEPO/tool/manifest_kontrol.sh"
done < <(grep -n '<exclude ' "$gercek_kurallar")

rm -f -- "$birlesik"
bekle "birleşik manifest: dosya yoksa hata" 1 "okunamadı" birlesik_denetle

bekle "birleşik manifest: KAPI_MANIFEST=0 atlar (çıkış 3)" 3 "atlandı" \
  env KAPI_MANIFEST=0 bash "$DEPO/tool/manifest_kontrol.sh"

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
