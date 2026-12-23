#!/usr/bin/env bash
# tool/ios_kontrol.sh öz testi (geçici kopya ağaç). Herhangi bir senaryo
# FAIL ise 1 ile çıkar.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/ios_kontrol.sh"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/ios_oz.XXXXXX")" || exit 1
tmp="$kok/kök dizin"

temizle() {
  case "$kok" in
    "$GECICI_TABAN"/ios_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0
RUNNER="apps/ilim_yolu/ios/Runner"
PBX="apps/ilim_yolu/ios/Runner.xcodeproj/project.pbxproj"

kur() {
  if [ -d "$tmp" ]; then rm -r -- "$tmp"; fi
  mkdir -p "$tmp/$RUNNER" "$tmp/$(dirname "$PBX")" "$tmp/apps/ilim_yolu/lib/data"
  cp "$DEPO/$RUNNER/Info.plist" "$DEPO/$RUNNER/PrivacyInfo.xcprivacy" \
    "$DEPO/$RUNNER/AppDelegate.swift" "$tmp/$RUNNER/"
  cp "$DEPO/$PBX" "$tmp/$PBX"
  cp "$DEPO/apps/ilim_yolu/lib/data/"*.dart "$tmp/apps/ilim_yolu/lib/data/"
}

# bekle <beklenen çıkış> <ad> <çıktıda aranan>
bekle() {
  local beklenen="$1" senaryo="$2" aranan="$3" cikti durum
  cikti="$(IOS_KOK="$tmp" bash "$BETIK" 2>&1)"
  durum=$?
  if [ "$durum" -eq "$beklenen" ] && printf '%s\n' "$cikti" | grep -qF -- "$aranan"; then
    echo "PASS: $senaryo"
  else
    echo "FAIL: $senaryo (çıkış $durum, beklenen $beklenen)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

plist_ekle() { sed -i "s#<key>LSRequiresIPhoneOS</key>#<key>$1</key><string>x</string>&#" "$tmp/$RUNNER/Info.plist"; }

kur
bekle 0 "depodaki proje temiz" "temiz"

for anahtar in NSMicrophoneUsageDescription NSSpeechRecognitionUsageDescription \
  NSUserTrackingUsageDescription NSAppTransportSecurity; do
  kur
  plist_ekle "$anahtar"
  bekle 1 "$anahtar reddedilir" "$anahtar"
done

kur
rm -- "$tmp/$RUNNER/PrivacyInfo.xcprivacy"
bekle 1 "manifest yok" "yok ya da boş"

kur
sed -i 's#</plist>##' "$tmp/$RUNNER/PrivacyInfo.xcprivacy"
bekle 1 "bozuk XML" "geçerli XML değil"

kur
sed -i '0,/<false\/>/s##<true/>#' "$tmp/$RUNNER/PrivacyInfo.xcprivacy"
bekle 1 "izleme açık" "NSPrivacyTracking false"

kur
sed -i 's#<string>C617.1</string>##' "$tmp/$RUNNER/PrivacyInfo.xcprivacy"
bekle 1 "gerekçesiz API kategorisi" "gerekçe kodu"

kur
sed -i '/PrivacyInfo\.xcprivacy in Resources \*\/,/d' "$tmp/$PBX"
bekle 1 "manifest Runner kaynaklarından çıkarılmış" "kaynaklarında değil"

kur
sed -i '/PrivacyInfo/d' "$tmp/$PBX"
bekle 1 "manifest projede hiç yok" "kaynak olarak ekli değil"

kur
sed -i 's#values.isExcludedFromBackup = true#// values.isExcludedFromBackup = true#' "$tmp/$RUNNER/AppDelegate.swift"
bekle 1 "yedek hariç tutma yorum yapılmış" "isExcludedFromBackup"

kur
sed -i '/registerBackupChannel(engineBridge/d' "$tmp/$RUNNER/AppDelegate.swift"
bekle 1 "yedek kanalı kaydedilmiyor" "registerBackupChannel"

kur
sed -i "s#'haricTut'#'baska'#" "$tmp/apps/ilim_yolu/lib/data/"*.dart
bekle 1 "Dart çağrısı kaldırılmış" "haricTut"

exit "$basarisiz"
