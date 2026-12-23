#!/usr/bin/env bash
# Bağımlılık raporunun eskimesini yakalar (A7):
# docs/arastirma/a7-bagimlilik.md, pubspec.lock ve (varsa) APK ile karşılaştırılır.
#
#   bash tool/bagimlilik_kontrol.sh
#
# Düşen durumlar: kilitteki bir paket (ad + sürüm) raporda yok; rapordaki satır
# kilitte yok; Dal 1 uygulamasının bağımlılık grafiğindeki paket raporun Dal 1
# tablosunda değil; APK verilirse içindeki bir .so dosyası raporda yok.
#
# Ortam değişkenleri:
#   BAGIMLILIK_KOK   depo kökü (öz test)
#   BAGIMLILIK_DEPS  `dart pub deps --json` çıktısı dosyadan (öz test)
#   BAGIMLILIK_APK   denetlenecek APK ya da AAB; verilmezse .so denetimi yapılmaz
set -u
ROOT="${BAGIMLILIK_KOK:-$(cd "$(dirname "$0")/.." && pwd)}"
cd "$ROOT" || exit 1

RAPOR=docs/arastirma/a7-bagimlilik.md
KILIT=pubspec.lock
for f in "$RAPOR" "$KILIT"; do
  [ -f "$f" ] || { echo "HATA: $f yok"; exit 1; }
done

hata=0
bildir() { echo "HATA: $1"; hata=1; }

# "| ad | sürüm |" satırları; $1 verilirse yalnız o işaretli bölüm.
rapor_paketleri() {
  tr -d '\r' < "$RAPOR" | awk -F'|' -v bolum="${1:-}" '
    $0 ~ /<!-- paketler:bitir -->/ { acik = 0; next }
    $0 ~ /<!-- paketler:[a-z0-9]+ -->/ { acik = (bolum == "" || index($0, "paketler:" bolum " ")); next }
    acik && /^\|/ {
      ad = $2; surum = $3
      gsub(/[ `]/, "", ad); gsub(/[ `]/, "", surum)
      if (surum ~ /^[0-9]+\.[0-9]+\.[0-9]+/) print ad " " surum
    }' | sort -u
}

kilit="$(tr -d '\r' < "$KILIT" | awk '
  /^  [a-z0-9_]+:$/ { ad = $1; sub(/:$/, "", ad) }
  /^    version: / { v = $2; gsub(/"/, "", v); if (ad != "") print ad " " v; ad = "" }
' | sort -u)"
[ -n "$kilit" ] || bildir "kilit dosyasından paket okunamadı"

rapor="$(rapor_paketleri)"
[ -n "$rapor" ] || bildir "raporda işaretli paket tablosu yok"

eksik="$(comm -23 <(printf '%s\n' "$kilit") <(printf '%s\n' "$rapor"))"
fazla="$(comm -13 <(printf '%s\n' "$kilit") <(printf '%s\n' "$rapor"))"
while read -r satir; do
  [ -n "$satir" ] && bildir "kilitteki paket raporda yok: $satir"
done <<< "$eksik"
while read -r satir; do
  [ -n "$satir" ] && bildir "rapordaki satır kilitte yok (eski): $satir"
done <<< "$fazla"

# Dal 1 uygulamasının (dev hariç) bağımlılık grafiği: Dal 2 alt ağacına girilmez.
if [ -n "${BAGIMLILIK_DEPS:-}" ]; then
  deps="$(cat "$BAGIMLILIK_DEPS")"
else
  deps="$(dart pub deps --json)" || { echo "HATA: dart pub deps başarısız"; exit 1; }
fi
# Çıktıda her paket: "name", "version", ..., "directDependencies": [...].
dal1="$(printf '%s\n' "$deps" | tr -d '\r' | awk '
  /^ *"name": / { split($0, p, "\""); ad = p[4] }
  /^ *"directDependencies": \[/ { liste = 1; if ($0 ~ /\]/) liste = 0; next }
  liste && /\]/ { liste = 0; next }
  liste { split($0, p, "\""); if (ad != "") kenar[ad] = kenar[ad] " " p[2] }
  END {
    n = 1; kuyruk[1] = "ilim_yolu"
    while (n > 0) {
      s = kuyruk[n--]
      m = split(kenar[s], alt, " ")
      for (i = 1; i <= m; i++) {
        d = alt[i]
        if (d ~ /^(ilim_online_|ilim_server)/ || gorulen[d]++) continue
        kuyruk[++n] = d
        if (d !~ /^ilim_/) print d
      }
    }
  }' | sort -u)"
[ -n "$dal1" ] || bildir "Dal 1 bağımlılık grafiği okunamadı"

dal1_rapor="$(rapor_paketleri dal1 | cut -d' ' -f1 | sort -u)"
while read -r ad; do
  [ -n "$ad" ] && bildir "Dal 1 paketi raporun Dal 1 tablosunda değil: $ad"
done <<< "$(comm -23 <(printf '%s\n' "$dal1") <(printf '%s\n' "$dal1_rapor"))"

# Pakete giren yerel kitaplıklar.
if [ -n "${BAGIMLILIK_APK:-}" ]; then
  if [ ! -f "$BAGIMLILIK_APK" ]; then
    bildir "APK yok: $BAGIMLILIK_APK"
  else
    sol="$(unzip -Z1 "$BAGIMLILIK_APK" | grep -E '\.so$' | sed 's#.*/##' | sort -u)"
    [ -n "$sol" ] || bildir "APK'da .so bulunamadı"
    for so in $sol; do
      grep -qF "\`$so\`" "$RAPOR" || bildir "açıklanamayan yerel kitaplık: $so"
    done
  fi
fi

if [ "$hata" -eq 0 ]; then
  echo "Bağımlılık raporu güncel ($(printf '%s\n' "$kilit" | wc -l | tr -d ' ') paket)"
fi
exit "$hata"
