#!/usr/bin/env bash
# tool/kapsam.dart öz testi: sahte lcov ağaçlarında eşik kuralları, sonda küçük
# bir gerçek pakette "hiç yüklenmeyen dosya %0" yolu. Herhangi bir senaryo FAIL
# ise 1 ile çıkar.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/kapsam.dart"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/kapsam_oz.XXXXXX")" || exit 1
tmp="$kok/kök dizin"

temizle() {
  case "$kok" in
    "$GECICI_TABAN"/kapsam_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0

PAKETLER="packages/ilim_core packages/ilim_ui packages/ilim_offline_data
packages/ilim_features packages/ilim_audio packages/ilim_l10n
tools/icerik_cli apps/ilim_yolu"

# yaz <göreli yol> <satırlar...>
yaz() {
  local hedef="$tmp/$1"; shift
  mkdir -p "$(dirname "$hedef")"
  printf '%s\n' "$@" > "$hedef"
}

# kayit <lcov> <kaynak> <satır sayısı> <vurulan> [dal sayısı] [vurulan dal]
kayit() {
  local hedef="$tmp/$1" i dal="${5:-10}" vdal="${6:-${5:-10}}"
  mkdir -p "$(dirname "$hedef")"
  {
    echo "SF:$2"
    for ((i = 1; i <= $3; i++)); do
      echo "DA:$i,$((i <= $4 ? 1 : 0))"
    done
    for ((i = 1; i <= dal; i++)); do
      echo "BRDA:$i,0,0,$((i <= vdal ? 1 : 0))"
    done
    echo end_of_record
  } >> "$hedef"
}

# Her pakette tamamı kapsanan tek dosya; kritik listede ilim_core'unki.
kur() {
  local p
  if [ -d "$tmp" ]; then rm -r -- "$tmp"; fi
  for p in $PAKETLER; do
    yaz "$p/lib/a.dart" "int a() => 1;"
    kayit "$p/coverage/lcov.info" 'lib\a.dart' 100 100
  done
  yaz tool/kapsam_kritik.txt "# yorum" "" packages/ilim_core/lib/a.dart
}

# Bir paketin lcov'unu baştan yazar.
sifirla() { rm -- "$tmp/$1/coverage/lcov.info"; }

degerlendir() { dart "$BETIK" --degerlendir --kok "$tmp"; }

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

tamam="Kapsam: eşikler sağlandı"

kur
bekle "temiz ağaç" 0 "$tamam" degerlendir

kur; sifirla packages/ilim_core
kayit packages/ilim_core/coverage/lcov.info lib/a.dart 100 100
kayit packages/ilim_core/coverage/lcov.info lib/b.dart 100 70
yaz packages/ilim_core/lib/b.dart "int b() => 1;"
bekle "ilim_core %90 altı" 1 "eşik %90 altında" degerlendir

kur; sifirla packages/ilim_ui
kayit packages/ilim_ui/coverage/lcov.info lib/a.dart 100 69
bekle "öteki paket %70 altı" 1 "eşik %70 altında" degerlendir

kur
yaz packages/ilim_core/lib/b.dart "int b() => 1;"
# Yükleyici koşusundaki isabetler kapsam sayılmaz.
kayit packages/ilim_core/coverage/yukleyici.info lib/b.dart 100 100
bekle "hiç yüklenmeyen dosya %0 girer" 1 "(100/200), eşik %90" degerlendir

kur
yaz packages/ilim_core/lib/x.g.dart "int x() => 1;"
kayit packages/ilim_core/coverage/lcov.info lib/x.g.dart 100 0
bekle "üretilen kod net hesap dışı" 0 "$tamam" degerlendir
bekle "ham oran üretilen kodu sayar" 0 "%50.0 (100/200) | %100.0 (100/100)" \
  degerlendir

kur; sifirla packages/ilim_l10n
kayit packages/ilim_l10n/coverage/lcov.info lib/a.dart 100 0
bekle "ilim_l10n muaf" 0 "$tamam" degerlendir

kur
yaz apps/ilim_yolu/lib/main_online.dart "void main() {}"
yaz apps/ilim_yolu/lib/online/m.dart "int m() => 1;"
kayit apps/ilim_yolu/coverage/yukleyici.info lib/main_online.dart 500 0
kayit apps/ilim_yolu/coverage/lcov.info lib/online/m.dart 500 0
bekle "Dal 2 kaynakları ölçüme girmez" 0 "$tamam" degerlendir

kur; sifirla packages/ilim_core
kayit packages/ilim_core/coverage/lcov.info lib/a.dart 100 94
bekle "kritik dosya satır %95 altı" 1 "eksik satırlar: 95 96" degerlendir

kur; sifirla packages/ilim_core
kayit packages/ilim_core/coverage/lcov.info lib/a.dart 100 100 10 8
bekle "kritik dosya dal %90 altı" 1 "eksik dal satırları: 9 10" degerlendir

kur
yaz tool/kapsam_kritik.txt packages/ilim_core/lib/yok.dart
bekle "kritik dosya bulunamadı" 1 "kritik dosya bulunamadı" degerlendir

kur
yaz packages/ilim_core/lib/b.dart "export 'a.dart';"
yaz tool/kapsam_kritik.txt packages/ilim_core/lib/b.dart
bekle "kritik dosyanın verisi yok" 1 "kapsam verisi yok" degerlendir

kur
yaz tool/kapsam_kritik.txt "# boş"
bekle "kritik liste boş" 1 "yok ya da boş" degerlendir

kur
yaz packages/ilim_core/lib/a.dart "// coverage:ignore-file"
bekle "coverage:ignore yasak" 1 "coverage:ignore" degerlendir

kur; sifirla packages/ilim_core
kayit packages/ilim_core/coverage/lcov.info lib/a.dart 100 100 0
bekle "dal verisi toplanmamışsa hata" 1 "dal verisi yok" degerlendir

kur; sifirla packages/ilim_audio
bekle "lcov yoksa hata" 1 "lcov.info yok" degerlendir

bekle "ölçülmeyen paket" 64 "Ölçüm listesinde olmayan" \
  dart "$BETIK" --kos packages/ilim_online_data

# --- Gerçek küçük paket: yükleyici yolu (çevrimdışı pub get) ---
rm -r -- "$tmp"
yaz packages/ilim_core/pubspec.yaml "name: ilim_core" "publish_to: none" \
  "environment:" "  sdk: ^3.14.0" "dev_dependencies:" "  test: ^1.0.0"
yaz packages/ilim_core/lib/a.dart "int a() => 1;"
yaz packages/ilim_core/lib/b.dart "int b(int x) {" "  if (x > 0) {" \
  "    return x;" "  }" "  return -x;" "}"
yaz packages/ilim_core/test/a_test.dart "import 'package:ilim_core/a.dart';" \
  "import 'package:test/test.dart';" \
  "void main() => test('a', () => expect(a(), 1));"
if (cd "$tmp/packages/ilim_core" && dart pub get --offline >/dev/null 2>&1); then
  bekle "gerçek paket koşusu" 0 "All tests passed" \
    dart "$BETIK" --kok "$tmp" --kos packages/ilim_core
  bekle "yükleyici hiç yüklenmeyen dosyayı listeler" 0 "b.dart" \
    grep "^SF:" "$tmp/packages/ilim_core/coverage/yukleyici.info"
  if [ -e "$tmp/packages/ilim_core/test/_kapsam_yukleyici_test.dart" ]; then
    echo "FAIL geçici yükleyici testi silinmedi"
    basarisiz=1
  else
    echo "OK   geçici yükleyici testi silinir"
  fi
  # Yalnız core koşuldu: öteki paketler eksik, core satırı %0'ı içermeli.
  bekle "yüklenmeyen satırlar paydada" 1 "eşik %90 altında" degerlendir
else
  echo "FAIL gerçek paket: dart pub get --offline düştü"
  basarisiz=1
fi

exit "$basarisiz"
