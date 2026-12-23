#!/usr/bin/env bash
# Deneme paketiyle emülatör akışı (A7 Parça 5, docs/15-yayin.md).
#
#   bash tool/emulator_akisi.sh [16kb|37|24] [--testler <smoke.apk> ...]
#
#   16kb (varsayılan)  android-37.0/google_apis_playstore_ps16k; sayfa boyu
#                      16384 olmalı, uyumluluk kipi kapatılır
#   37                 android-37.0/google_apis_playstore (4 KB)
#   24                 android-24/default (minSdk)
#
# İmaj kurulu değilse İNDİRMEZ; çıkış 3. Gerekirse kendi AVD'sini
# (ilim_a7_<tür>) oluşturur, emülatörü 5580 portunda açar, yalnız onu kapatır.
# ILIM_DENEME_APK: release deneme APK'sı (varsayılan build/yayin/deneme).
# ILIM_EMULATOR_GPU: emülatör -gpu kipi (varsayılan host; swiftshader bu
# bilgisayarda akış sırasında çöktü).
# --testler: önceden derlenmiş offline_smoke_test APK'ları; `flutter drive
# --use-application-binary` ile koşar, emülatör açıkken derleme yapılmaz.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ARACLAR_KOK="$ROOT"
. "$ROOT/tool/android_araclari.sh"
cd "$ROOT" || exit 1

tur="16kb"
case "${1:-}" in
  16kb | 37 | 24) tur="$1"; shift ;;
esac
testler=()
if [ "${1:-}" = "--testler" ]; then
  shift
  testler=("$@")
elif [ "$#" -gt 0 ]; then
  echo "kullanım: emulator_akisi.sh [16kb|37|24] [--testler <apk> ...]" >&2
  exit 64
fi
case "$tur" in
  16kb) imaj="android-37.0/google_apis_playstore_ps16k/x86_64" ;;
  37) imaj="android-37.0/google_apis_playstore/x86_64" ;;
  24) imaj="android-24/default/x86_64" ;;
esac
paket="system-images;${imaj//\//;}"

android_araclari_kur || exit 1
if [ ! -f "$ANDROID_SDK/system-images/$imaj/system.img" ]; then
  echo "KOŞULMADI: imaj kurulu değil: $paket"
  echo "İndirme kullanıcı onayı ister: sdkmanager \"$paket\""
  exit 3
fi
apk="${ILIM_DENEME_APK:-$ROOT/build/yayin/deneme/ilim_yolu-deneme.apk}"
[ -f "$apk" ] || { echo "HATA: deneme APK'sı yok: $apk (tool/yayin_derle.sh --deneme)"; exit 1; }
adb="$ANDROID_SDK/platform-tools/adb"
[ -f "$adb" ] || adb="$adb.exe"
emulator="$ANDROID_SDK/emulator/emulator"
[ -f "$emulator" ] || emulator="$emulator.exe"
port=5580
seri="emulator-$port"
if "$adb" devices | grep -q "^$seri"; then
  echo "HATA: $seri zaten açık; bu betik başkasının emülatörüne dokunmaz"
  exit 1
fi

avd="ilim_a7_$([ "$tur" = 37 ] && echo api37 || { [ "$tur" = 24 ] && echo api24 || echo 16kb; })"
if ! "$emulator" -list-avds | tr -d '\r' | grep -qx "$avd"; then
  yonetici=""
  for d in "$ANDROID_SDK"/cmdline-tools/*/bin/avdmanager{,.bat}; do
    [ -f "$d" ] && yonetici="$d"
  done
  [ -n "$yonetici" ] || { echo "HATA: avdmanager yok"; exit 1; }
  echo no | "$yonetici" create avd -n "$avd" -k "$paket" -d medium_phone >/dev/null || exit 1
fi

gunluk="$(mktemp)"
"$emulator" -avd "$avd" -port "$port" -no-window -no-boot-anim -no-snapshot \
  -wipe-data -no-metrics -gpu "${ILIM_EMULATOR_GPU:-host}" -memory 2048 >"$gunluk" 2>&1 &
emulator_pid=$!
kapat() {
  "$adb" -s "$seri" emu kill >/dev/null 2>&1
  wait "$emulator_pid" 2>/dev/null
  rm -f -- "${gunluk:?}"
}
trap kapat EXIT
trap 'exit 1' INT TERM

echo "== Emülatör: $avd ($paket)"
acildi=0
for _ in $(seq 1 120); do
  if ! kill -0 "$emulator_pid" 2>/dev/null; then break; fi
  if [ "$("$adb" -s "$seri" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; then
    acildi=1
    break
  fi
  sleep 5
done
if [ "$acildi" -ne 1 ]; then
  echo "HATA: emülatör açılmadı:"
  tail -n 30 "$gunluk"
  exit 1
fi
"$adb" -s "$seri" shell input keyevent KEYCODE_MENU >/dev/null 2>&1
sayfa="$("$adb" -s "$seri" shell getconf PAGE_SIZE 2>/dev/null | tr -d '\r')"
echo "API $("$adb" -s "$seri" shell getprop ro.build.version.sdk | tr -d '\r'), PAGE_SIZE=${sayfa:-okunamadı}"
if [ "$tur" = "16kb" ]; then
  [ "$sayfa" = "16384" ] || { echo "HATA: PAGE_SIZE 16384 olmalı"; exit 1; }
  "$adb" -s "$seri" shell setprop bionic.linker.16kb.app_compat.enabled false
  "$adb" -s "$seri" shell setprop pm.16kb.app_compat.disabled true
  for ozellik in bionic.linker.16kb.app_compat.enabled pm.16kb.app_compat.disabled; do
    deger="$("$adb" -s "$seri" shell getprop "$ozellik" | tr -d '\r')"
    echo "  $ozellik=$deger"
    case "$ozellik=$deger" in
      bionic.*=false | pm.*=true) ;;
      *) echo "HATA: 16 KB uyumluluk kipi kapatılamadı"; exit 1 ;;
    esac
  done
fi

sonuc=0
dart tool/emulator_akisi.dart "$(yol "$adb")" "$seri" "$(yol "$apk")" || sonuc=1
for test_apk in ${testler[@]+"${testler[@]}"}; do
  echo "== offline_smoke_test: ${test_apk##*/}"
  (cd apps/ilim_yolu && flutter drive -d "$seri" --no-pub \
    --driver=test_driver/integration_test.dart \
    --target=integration_test/offline_smoke_test.dart \
    "--use-application-binary=$(yol "$(cd "$ROOT" && realpath "$test_apk")")") || sonuc=1
done
if [ "$sonuc" -eq 0 ]; then
  echo "emulator_akisi ($tur): geçti"
else
  echo "emulator_akisi ($tur): BAŞARISIZ"
fi
exit "$sonuc"
