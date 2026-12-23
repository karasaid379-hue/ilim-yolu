#!/usr/bin/env bash
# Ses dosyalarının varlık ve lisans denetimi (A7).
#
#   bash tool/ses_kontrol.sh             # eksik dosya raporlanır, düşürmez
#   bash tool/ses_kontrol.sh --zorunlu   # gerçek yayın: eksik dosya ya da
#                                        # doldurulmamış lisans satırı düşürür
#
# Beklenen 21 ad `SoundAssets` içinden okunur. Her kipte düşenler: ad sayısı
# 21 değil, design/LISANSLAR.md'de satırı olmayan ad, asset klasöründe
# beklenmeyen ya da çift dosya, var olan dosyanın lisans satırı boş ya da
# ticari kullanıma kapalı lisans, pubspec'te asset klasörü bildirimi yok, boş
# ya da başlığı uzantısına uymayan ses dosyası.
# SES_KOK ortam değişkeni depo kökünü değiştirir (öz test).
set -u
ROOT="${SES_KOK:-$(cd "$(dirname "$0")/.." && pwd)}"
cd "$ROOT" || exit 1

zorunlu=0
case "${1:-}" in
  "") ;;
  --zorunlu) zorunlu=1 ;;
  *)
    echo "kullanım: ses_kontrol.sh [--zorunlu]" >&2
    exit 64
    ;;
esac

KAYNAK=packages/ilim_audio/lib/src/sound_assets.dart
KLASOR=packages/ilim_audio/assets/sounds
LISANS=design/LISANSLAR.md
BEKLENEN_SAYI=21

for f in "$KAYNAK" "$LISANS" packages/ilim_audio/pubspec.yaml; do
  [ -f "$f" ] || { echo "HATA: $f yok"; exit 1; }
done

hata=0
bildir() { echo "HATA: $1"; hata=1; }

# "SoundEvent.x: 'ad'," efekt (wav); "BackgroundMode.x: 'ad'," döngü (mp3/wav).
# Enstrümansız alternatif tablosu boştur; dolarsa sayı denetimi düşer.
efektler="$(tr -d '\r' < "$KAYNAK" | sed -nE "s/^[[:space:]]*SoundEvent\.[A-Za-z0-9]+: '([a-z0-9_]+)',.*/\1/p")"
donguler="$(tr -d '\r' < "$KAYNAK" | sed -nE "s/^[[:space:]]*BackgroundMode\.[A-Za-z0-9]+: '([a-z0-9_]+)',.*/\1/p")"
sayi="$(printf '%s\n%s\n' "$efektler" "$donguler" | grep -c .)"
[ "$sayi" -eq "$BEKLENEN_SAYI" ] ||
  bildir "$KAYNAK içinde $BEKLENEN_SAYI ses adı bekleniyordu, $sayi bulundu"

grep -qE '^[[:space:]]*-[[:space:]]*assets/sounds/' packages/ilim_audio/pubspec.yaml ||
  bildir "packages/ilim_audio/pubspec.yaml assets/sounds/ klasörünü bildirmiyor"

# Lisans tablosu satırı: | `ad.wav` | olay | kaynak | lisans | atıf | durum |
# Çıktı: "dolu" | "bos" | "yasak" | "yok"
lisans_durumu() {
  tr -d '\r' < "$LISANS" | awk -F'|' -v ad="$1" '
    function kirp(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    $0 ~ "^\\| `" ad "(\\.wav)?`" {
      kaynak = kirp($4); lisans = kirp($5); atif = kirp($6); durum = kirp($7)
      bulundu = 1
      if (lisans ~ /(^|[^A-Za-z])NC([^A-Za-z]|$)/) { print "yasak"; exit }
      bos = "^(|-|–|—|\\?)$"
      if (kaynak ~ bos || lisans ~ bos || atif ~ bos || durum ~ bos ||
          durum ~ /bekliyor/) print "bos"
      else print "dolu"
      exit
    }
    END { if (!bulundu) print "yok" }'
}

# Başlık denetimi (içerik çözülmez): WAV "RIFF....WAVE", MP3 "ID3" ya da
# çerçeve eşitlemesi (11 bir bit).
baslik_gecerli() {
  local hex
  hex="$(od -An -tx1 -N12 -- "$1" | tr -d ' \n')"
  case "$2" in
    wav) [[ "$hex" =~ ^52494646[0-9a-f]{8}57415645$ ]] ;;
    mp3) [[ "$hex" =~ ^(494433|ff[ef]) ]] ;;
  esac
}

eksik=""
doldurulmamis=""
denetle() {
  ad="$1"
  shift
  bulunan=0
  for uzanti in "$@"; do
    [ -f "$KLASOR/$ad.$uzanti" ] || continue
    bulunan=$((bulunan + 1))
    baslik_gecerli "$KLASOR/$ad.$uzanti" "$uzanti" ||
      bildir "\`$ad.$uzanti\` boş ya da geçerli bir ${uzanti} dosyası değil"
  done
  [ "$bulunan" -gt 1 ] && bildir "$ad için birden çok dosya var (yalnız biri konur)"
  [ "$bulunan" -eq 0 ] && eksik="$eksik $ad"
  case "$(lisans_durumu "$ad")" in
    yok) bildir "$LISANS ses tablosunda \`$ad\` satırı yok" ;;
    yasak) bildir "\`$ad\`: ticari kullanıma kapalı (NC) lisans kullanılamaz" ;;
    bos)
      doldurulmamis="$doldurulmamis $ad"
      [ "$bulunan" -gt 0 ] &&
        bildir "\`$ad\` dosyası var ama kaynak/lisans/atıf satırı dolu değil"
      ;;
  esac
}
for ad in $efektler; do denetle "$ad" wav; done
for ad in $donguler; do denetle "$ad" mp3 wav; done

# Klasöre yalnız beklenen ses dosyaları girer (her dosya pakete girer).
# Alt klasör pakete girmez; boş klasör git'te onunla tutulur.
if [ -d "$KLASOR" ]; then
  for yol in "$KLASOR"/* "$KLASOR"/.[!.]*; do
    [ -f "$yol" ] || continue
    dosya="${yol##*/}"
    ad="${dosya%.*}"
    uzanti="${dosya##*.}"
    if printf '%s\n' "$efektler" | grep -qxF -- "$ad" && [ "$uzanti" = wav ]; then
      continue
    fi
    if printf '%s\n' "$donguler" | grep -qxF -- "$ad" &&
      { [ "$uzanti" = wav ] || [ "$uzanti" = mp3 ]; }; then
      continue
    fi
    bildir "beklenmeyen dosya pakete girer: $KLASOR/$dosya"
  done
else
  bildir "$KLASOR klasörü yok (pubspec bildirimi derlemeyi bozar)"
fi

say() { printf '%s\n' $1 | grep -c .; }
if [ -n "$eksik" ]; then
  echo "ses: $(say "$eksik")/$BEKLENEN_SAYI dosya EKSİK:$eksik"
fi
if [ -n "$doldurulmamis" ]; then
  echo "ses: $(say "$doldurulmamis") lisans satırı doldurulmamış"
fi
if [ "$zorunlu" -eq 1 ] && { [ -n "$eksik" ] || [ -n "$doldurulmamis" ]; }; then
  bildir "gerçek yayın için $BEKLENEN_SAYI ses dosyası ve lisans satırı gerekir"
fi

if [ "$hata" -eq 0 ]; then
  if [ -n "$eksik" ]; then
    echo "ses kontrolü: geçti (dosyalar bekleniyor; --zorunlu düşer)"
  else
    echo "ses kontrolü: $BEKLENEN_SAYI dosya ve lisans satırı tam"
  fi
fi
exit "$hata"
