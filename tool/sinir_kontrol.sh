#!/usr/bin/env bash
# İlim Yolu sınır kontrolü:
#  - Dal 1 paketleri Dal 2 paketlerini import edemez ve pubspec'te bağımlılık olarak alamaz.
#  - Dal 1 paketlerinde ağ, analitik ve reklam paketleri yasaktır.
#  - Uygulamada Dal 2 importu yalnızca lib/main_online.dart ve lib/online/ altında olabilir.
# macOS ve Linux'ta çalışır (yalnızca POSIX grep ifadeleri).
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

DAL1="packages/ilim_core packages/ilim_ui packages/ilim_offline_data packages/ilim_features packages/ilim_audio tools/icerik_cli"
DAL2="ilim_online_contracts ilim_online_data ilim_online_features ilim_server ilim_server_client"
YASAK="http dio web_socket_channel serverpod_client firebase_core firebase_analytics firebase_crashlytics supabase_flutter google_mobile_ads sentry_flutter amplitude_flutter mixpanel_flutter appsflyer_sdk facebook_app_events"

hata=0

for d in $DAL1; do
  [ -d "$ROOT/$d" ] || continue
  dizinler=""
  for alt in lib test bin; do
    [ -d "$ROOT/$d/$alt" ] && dizinler="$dizinler $ROOT/$d/$alt"
  done
  for p in $DAL2; do
    # grep, var olmayan dizinde hata koduyla döner; bu yüzden yalnızca var olan dizinlere bakılır.
    if [ -n "$dizinler" ] && grep -rnE "package:$p/" $dizinler; then
      echo "HATA: $d Dal 2 paketini import ediyor: $p"; hata=1
    fi
    if [ -f "$ROOT/$d/pubspec.yaml" ] && grep -nE "^[[:space:]]+$p:" "$ROOT/$d/pubspec.yaml"; then
      echo "HATA: $d pubspec'inde Dal 2 bağımlılığı: $p"; hata=1
    fi
  done
  for y in $YASAK; do
    if [ -f "$ROOT/$d/pubspec.yaml" ] && grep -nE "^[[:space:]]+$y:" "$ROOT/$d/pubspec.yaml"; then
      echo "HATA: $d pubspec'inde yasaklı paket: $y"; hata=1
    fi
  done
done

APP="$ROOT/apps/ilim_yolu/lib"
if [ -d "$APP" ]; then
  for p in $DAL2; do
    ihlal=$(grep -rnE "package:$p/" "$APP" --include=*.dart 2>/dev/null | grep -v "/main_online.dart:" | grep -v "/online/")
    if [ -n "$ihlal" ]; then
      echo "$ihlal"
      echo "HATA: uygulamanın çevrimdışı kodu Dal 2 importu içeriyor: $p (yalnızca main_online.dart ve lib/online/ olabilir)"; hata=1
    fi
  done
fi

if [ "$hata" -eq 0 ]; then
  echo "Sınır kontrolü: temiz"
fi
exit "$hata"
