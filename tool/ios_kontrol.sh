#!/usr/bin/env bash
# iOS projesinin cihazsız (metin düzeyinde) gizlilik denetimi (A7).
#
#   bash tool/ios_kontrol.sh
#
# Düşen durumlar: mikrofon, konuşma tanıma ya da izleme açıklaması; ATS
# istisnası; PrivacyInfo.xcprivacy yok, bozuk, izleme/veri toplama bildiriyor,
# gerekçesiz API kategorisi taşıyor ya da Runner hedefinin kaynaklarında değil;
# yedekten hariç tutma kodu (AppDelegate ve Dart çağrısı) eksik.
#
# Derleme, IPA ve Apple'ın gizlilik raporu burada denetlenmez (B7, macOS).
# IOS_KOK ortam değişkeni depo kökünü değiştirir (öz test).
set -u
ROOT="${IOS_KOK:-$(cd "$(dirname "$0")/.." && pwd)}"
cd "$ROOT" || exit 1

IOS=apps/ilim_yolu/ios
PLIST="$IOS/Runner/Info.plist"
MANIFEST="$IOS/Runner/PrivacyInfo.xcprivacy"
PBX="$IOS/Runner.xcodeproj/project.pbxproj"
DELEGE="$IOS/Runner/AppDelegate.swift"

hata=0
bildir() { echo "HATA: $1"; hata=1; }

for f in "$PLIST" "$MANIFEST" "$PBX" "$DELEGE"; do
  [ -s "$f" ] || bildir "$f yok ya da boş"
done
[ "$hata" -eq 0 ] || exit 1

# XML yorumlarını atıp tek satıra indirir.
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

# Etiketler doğru iç içe mi (plutil gerektirmeyen geçerlilik denetimi).
xml_dengeli() {
  printf '%s' "$1" | awk '{
    s = $0; n = 0
    while (match(s, /<[^<>]*>/)) {
      tag = substr(s, RSTART + 1, RLENGTH - 2); s = substr(s, RSTART + RLENGTH)
      if (tag ~ /^[?!]/ || tag ~ /\/$/) continue
      closing = sub(/^\//, "", tag); sub(/[ \t].*$/, "", tag)
      if (!closing) stack[++n] = tag
      else if (n == 0 || stack[n--] != tag) exit 1
    }
    if (n != 0 || index(s, "<") > 0) exit 1
  }'
}

# 1) İzin açıklamaları: Info.plist, yerelleştirilmiş InfoPlist.strings ve
#    Xcode yapı ayarları (INFOPLIST_KEY_*).
for anahtar in NSMicrophoneUsageDescription NSSpeechRecognitionUsageDescription \
  NSUserTrackingUsageDescription; do
  if grep -rqF "$anahtar" "$IOS/Runner" "$PBX" 2>/dev/null; then
    bildir "$anahtar tanımlı (Dal 1'de mikrofon, konuşma tanıma ve izleme yok)"
  fi
done

# 2) ATS istisnası.
if grep -rqF NSAppTransportSecurity "$IOS/Runner" "$PBX" 2>/dev/null; then
  bildir "NSAppTransportSecurity tanımlı (Dal 1'de ATS istisnası yok)"
fi

# 3) Gizlilik manifesti.
m="$(xml_duz "$MANIFEST")"
if ! xml_dengeli "$m"; then
  bildir "$MANIFEST geçerli XML değil"
fi
printf '%s' "$m" | grep -qE '<plist[^>]*>[[:space:]]*<dict>' \
  || bildir "manifest kök yapısı plist > dict değil"
printf '%s' "$m" | grep -qE '<key>NSPrivacyTracking</key>[[:space:]]*<false[[:space:]]*/>' \
  || bildir "NSPrivacyTracking false olmalı"
for anahtar in NSPrivacyTrackingDomains NSPrivacyCollectedDataTypes; do
  printf '%s' "$m" | grep -qE "<key>$anahtar</key>[[:space:]]*(<array[[:space:]]*/>|<array>[[:space:]]*</array>)" \
    || bildir "$anahtar boş dizi olmalı"
done
turler="$(printf '%s' "$m" | grep -oF '<key>NSPrivacyAccessedAPIType</key>' | wc -l)"
gerekceler="$(printf '%s' "$m" \
  | grep -oE '<key>NSPrivacyAccessedAPITypeReasons</key>[[:space:]]*<array>[[:space:]]*<string>[0-9A-Z]{4}\.[0-9]</string>' \
  | wc -l)"
printf '%s' "$m" | grep -qF '<key>NSPrivacyAccessedAPITypes</key>' \
  || bildir "NSPrivacyAccessedAPITypes yok"
[ "$turler" -eq "$gerekceler" ] \
  || bildir "her API kategorisinin geçerli gerekçe kodu olmalı ($turler kategori, $gerekceler gerekçe)"

# 4) Manifest Runner hedefinin "Resources" aşamasında.
pbx="$(tr -d '\r' < "$PBX")"
asama="$(printf '%s\n' "$pbx" | awk '
  /isa = PBXNativeTarget;/ { hedef = 1; kaynak = "" }
  hedef && /\/\* Resources \*\/,/ { kaynak = $1 }
  hedef && /name = Runner;/ { print kaynak; exit }
  hedef && /^[[:space:]]*};/ { hedef = 0 }
')"
dosya="$(printf '%s\n' "$pbx" \
  | awk '/isa = PBXBuildFile;/ && /PrivacyInfo\.xcprivacy in Resources/ { print $1; exit }')"
if [ -z "$asama" ]; then
  bildir "Runner hedefinin Resources aşaması bulunamadı"
elif [ -z "$dosya" ]; then
  bildir "PrivacyInfo.xcprivacy projeye kaynak olarak ekli değil"
else
  printf '%s\n' "$pbx" | awk -v asama="$asama" -v dosya="$dosya" '
    $1 == asama && /= \{[[:space:]]*$/ { icinde = 1 }
    icinde && $1 == dosya { bulundu = 1 }
    icinde && /^[[:space:]]*};/ { exit }
    END { exit !bulundu }
  ' || bildir "PrivacyInfo.xcprivacy Runner hedefinin kaynaklarında değil"
fi

# 5) Kullanıcı verisi iCloud/bilgisayar yedeğinden hariç (yorum satırları
#    sayılmaz).
kod() { sed -E 's#^[[:space:]]*//.*##' "$1"; }
swift="$(kod "$DELEGE")"
for parca in 'isExcludedFromBackup = true' 'setResourceValues(' '"ilim_yolu/yedek"' \
  'registerBackupChannel(engineBridge'; do
  printf '%s\n' "$swift" | grep -qF -- "$parca" \
    || bildir "AppDelegate.swift yedekten hariç tutma kodu eksik: $parca"
done
for parca in "'ilim_yolu/yedek'" "'haricTut'"; do
  cat apps/ilim_yolu/lib/data/*.dart 2>/dev/null | sed -E 's#^[[:space:]]*//.*##' \
    | grep -qF -- "$parca" || bildir "Dart yedekten hariç tutma çağrısı eksik: $parca"
done

if [ "$hata" -eq 0 ]; then
  echo "iOS gizlilik denetimi: temiz (cihazsız; derleme doğrulaması B7)"
fi
exit "$hata"
