#!/usr/bin/env bash
# Soğuk açılış ölçümü (A7 Parça 7 madde 1; kabul ölçümü B7'de telefonda).
#
#   bash tool/acilis_olc.sh [--paket AD] [--tekrar 30] [--cihaz SERİ]
#                           [--medyan 2000] [--p95 3000]
#
# Kurulu release (`--deneme`) yapısını her seferinde öldürüp yeniden açar ve
# Android'in "Fully drawn" süresini toplar: dokunuştan (başlatma niyeti)
# Flutter'ın ilk karesine. Uygulama ilk kareyi veri açıldıktan sonra çizer;
# profil varsa bu kare ana ekrandır. Kurmaz, silmez, veriye dokunmaz.
# Önce uygulamada bir profil oluşturulmuş olmalıdır.
#
# Emülatör sayısı telefon sonucu değildir; betik bunu yazar.
# ADB: adb yolu (varsayılan Android SDK'daki ya da PATH'teki).
# ACILIS_BEKLEME: açılışlar arası bekleme (sn, varsayılan 3).
# Çıkış: 0 sınırlar içinde, 1 aşım ya da ölçüm hatası, 64 kullanım.
set -u
ARACLAR_KOK="$(cd "$(dirname "$0")/.." && pwd)"
paket=org.ilimyolu.ilim_yolu.deneme
tekrar=30
cihaz=""
medyan_sinir=2000
p95_sinir=3000

kullanim() {
  echo "kullanım: acilis_olc.sh [--paket AD] [--tekrar N] [--cihaz SERİ] [--medyan MS] [--p95 MS]" >&2
  exit 64
}
sayi() { case "$1" in '' | *[!0-9]* | 0) kullanim ;; esac; }
while [ "$#" -gt 0 ]; do
  [ "$#" -ge 2 ] || kullanim
  case "$1" in
    --paket) paket="$2" ;;
    --tekrar) sayi "$2"; tekrar="$2" ;;
    --cihaz) cihaz="$2" ;;
    --medyan) sayi "$2"; medyan_sinir="$2" ;;
    --p95) sayi "$2"; p95_sinir="$2" ;;
    *) kullanim ;;
  esac
  shift 2
done

if [ -z "${ADB:-}" ]; then
  if command -v adb >/dev/null 2>&1; then
    ADB=adb
  else
    . "$ARACLAR_KOK/tool/android_araclari.sh"
    android_araclari_kur || exit 1
    ADB="$ANDROID_SDK/platform-tools/adb"
  fi
fi
# Git Bash cihaz yollarını (/data) Windows yoluna çevirmesin.
export MSYS_NO_PATHCONV=1

if [ -z "$cihaz" ]; then
  bagli="$("$ADB" devices | tr -d '\r' | awk '$2 == "device" { print $1 }')"
  if [ "$(printf '%s\n' "$bagli" | grep -c .)" -ne 1 ]; then
    echo "HATA: tam bir cihaz bağlı olmalı (ya da --cihaz SERİ):"
    printf '%s\n' "$bagli"
    exit 1
  fi
  cihaz="$bagli"
fi
kabuk() { "$ADB" -s "$cihaz" shell "$@" </dev/null | tr -d '\r'; }

surum="$(kabuk dumpsys package "$paket" | awk -F= '/versionName=/ { print $2; exit }')"
if [ -z "$surum" ]; then
  echo "HATA: $paket cihazda kurulu değil"
  exit 1
fi
etkinlik="$(kabuk cmd package resolve-activity --brief -c android.intent.category.LAUNCHER "$paket" | grep / | tail -n 1)"
if [ -z "$etkinlik" ]; then
  echo "HATA: $paket için başlatılacak ekran bulunamadı"
  exit 1
fi

echo "== Soğuk açılış: $paket $surum, $tekrar tekrar"
echo "  Cihaz: $(kabuk getprop ro.product.model), Android $(kabuk getprop ro.build.version.release)"
echo "  RAM: $(kabuk cat /proc/meminfo | awk '/MemTotal/ { printf "%.1f GB", $2 / 1048576 }'), boş depolama: $(kabuk df -h /data | awk 'NR == 2 { print $4 }')"
echo "  Pil tasarrufu: $(kabuk settings get global low_power)  Yenileme hızı: $(kabuk dumpsys display | grep -oE 'mActiveRenderFrameRate=[0-9.]+|renderFrameRate [0-9.]+' | head -n 1)"
commit="$(cd "$ARACLAR_KOK" && git rev-parse --short HEAD 2>/dev/null)"
echo "  Depo: $commit"
if [ "$(kabuk getprop ro.kernel.qemu)" = 1 ]; then
  echo "  UYARI: emülatör; bu sayılar telefon sonucu DEĞİLDİR."
fi

sureler=""
for i in $(seq 1 "$tekrar"); do
  kabuk am force-stop "$paket" >/dev/null
  sleep "${ACILIS_BEKLEME:-3}"
  "$ADB" -s "$cihaz" logcat -c </dev/null
  kabuk am start -W -n "$etkinlik" >/dev/null
  ms=""
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    # "Fully drawn org.x/.MainActivity: +1s234ms"
    ms="$("$ADB" -s "$cihaz" logcat -d -s ActivityTaskManager:I </dev/null | tr -d '\r' \
      | awk -v p="$paket/" '
        index($0, "Fully drawn " p) {
          t = $0
          sub(/.*: \+/, "", t)
          sub(/[^0-9ms].*/, "", t)
          dk = 0; sn = 0
          if (match(t, /^[0-9]+m[0-9]/)) { dk = t + 0; sub(/^[0-9]+m/, "", t) }
          if (match(t, /^[0-9]+s/)) { sn = t + 0; sub(/^[0-9]+s/, "", t) }
          son = dk * 60000 + sn * 1000 + (t + 0)
        }
        END { if (son) print son }')"
    [ -n "$ms" ] && break
    sleep 1
  done
  if [ -z "$ms" ]; then
    echo "HATA: $i. açılışta \"Fully drawn\" kaydı gelmedi"
    exit 1
  fi
  echo "  $i. $ms ms"
  sureler="$sureler$ms
"
done
kabuk am force-stop "$paket" >/dev/null

printf '%s' "$sureler" | sort -n | awk -v m="$medyan_sinir" -v s="$p95_sinir" '
  { v[NR] = $1 }
  END {
    medyan = NR % 2 ? v[(NR + 1) / 2] : (v[NR / 2] + v[NR / 2 + 1]) / 2
    k = int(NR * 0.95); if (k < NR * 0.95) k++
    printf "  Medyan %d ms (sınır < %d), p95 %d ms (sınır < %d), en az %d, en çok %d\n", \
      medyan, m, v[k], s, v[1], v[NR]
    if (medyan >= m || v[k] >= s) { print "Açılış ölçümü: DÜŞTÜ"; exit 1 }
    print "Açılış ölçümü: geçti"
  }'
