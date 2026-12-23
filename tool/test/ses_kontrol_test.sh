#!/usr/bin/env bash
# tool/ses_kontrol.sh öz testi (geçici sahte ağaç). Herhangi bir senaryo
# FAIL ise 1 ile çıkar.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/ses_kontrol.sh"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/ses_oz.XXXXXX")" || exit 1
# Boşluk ve Türkçe karakter içeren yol da sınanır.
tmp="$kok/kök dizin"

temizle() {
  case "$kok" in
    "$GECICI_TABAN"/ses_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0
KLASOR="packages/ilim_audio/assets/sounds"

# Gerçek kaynak ve lisans dosyasından kurulan temiz ağaç (ses dosyası yok).
kur() {
  if [ -d "$tmp" ]; then rm -r -- "$tmp"; fi
  mkdir -p "$tmp/packages/ilim_audio/lib/src" "$tmp/$KLASOR/yer-tutucu" "$tmp/design"
  cp "$DEPO/packages/ilim_audio/lib/src/sound_assets.dart" "$tmp/packages/ilim_audio/lib/src/"
  cp "$DEPO/packages/ilim_audio/pubspec.yaml" "$tmp/packages/ilim_audio/"
  : > "$tmp/$KLASOR/yer-tutucu/.gitkeep"
  # Depodaki satırlar ileride dolsa da öz test "bekliyor" hâlinden başlar.
  sed -E 's/^(\| `[^|]+\|[^|]+\|).*/\1 – | – | – | bekliyor |/' \
    "$DEPO/design/LISANSLAR.md" > "$tmp/design/LISANSLAR.md"
}

adlar() {
  sed -nE "s/^[[:space:]]*(SoundEvent|BackgroundMode)\.[A-Za-z0-9]+: '([a-z0-9_]+)',.*/\2/p" \
    "$tmp/packages/ilim_audio/lib/src/sound_assets.dart"
}

# Yalnız başlığı olan küçük geçerli dosyalar.
wav_yaz() { printf 'RIFF\044\000\000\000WAVEfmt ' > "$1"; }
mp3_yaz() { printf 'ID3\004\000\000\000\000\000\000' > "$1"; }

# Bütün dosyaları koyar ve lisans satırlarını doldurur.
tamamla() {
  for ad in $(adlar); do wav_yaz "$tmp/$KLASOR/$ad.wav"; done
  sed -i -E 's/^(\| `[^|]+\|[^|]+\|).*bekliyor \|/\1 Kenney | CC0 | hayır | hazır |/' \
    "$tmp/design/LISANSLAR.md"
}

# bekle <beklenen çıkış> <ad> <çıktıda aranan> [betik seçenekleri...]
bekle() {
  local beklenen="$1" senaryo="$2" aranan="$3"
  shift 3
  local cikti durum
  cikti="$(SES_KOK="$tmp" bash "$BETIK" "$@" 2>&1)"
  durum=$?
  if [ "$durum" -eq "$beklenen" ] && printf '%s\n' "$cikti" | grep -qF -- "$aranan"; then
    echo "PASS: $senaryo"
  else
    echo "FAIL: $senaryo (çıkış $durum, beklenen $beklenen)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

kur
bekle 0 "dosya yokken normal kip geçer ve raporlar" "21/21 dosya EKSİK"
bekle 1 "dosya yokken zorunlu kip düşer" "gerçek yayın için" --zorunlu

kur
tamamla
bekle 0 "21 dosya ve lisans tam: zorunlu kip geçer" "tam" --zorunlu

kur
tamamla
rm -- "$tmp/$KLASOR/correct.wav"
bekle 1 "tek dosya eksik: zorunlu kip düşer" "correct" --zorunlu

kur
tamamla
sed -i -E 's/^(\| `wrong\.wav`[^|]*\|[^|]*\|).*/\1 – | – | – | bekliyor |/' "$tmp/design/LISANSLAR.md"
bekle 1 "dosya var, lisans satırı boş: normal kip de düşer" "satırı dolu değil"

kur
sed -i '/^| `start\.wav`/d' "$tmp/design/LISANSLAR.md"
bekle 1 "lisans satırı hiç yok" "satırı yok"

kur
tamamla
sed -i -E 's/^(\| `start\.wav`[^|]*\|[^|]*\|[^|]*\|) CC0 /\1 CC BY-NC /' "$tmp/design/LISANSLAR.md"
bekle 1 "NC lisans reddedilir" "NC"

kur
: > "$tmp/$KLASOR/OKU-BENI.md"
bekle 1 "asset klasöründe belge" "beklenmeyen dosya"

kur
: > "$tmp/$KLASOR/.gitkeep"
bekle 1 "asset klasöründe gizli dosya" "beklenmeyen dosya"

kur
tamamla
mp3_yaz "$tmp/$KLASOR/background_nature.mp3"
bekle 1 "aynı döngünün iki biçimi" "birden çok dosya"

kur
tamamla
rm -- "$tmp/$KLASOR/background_nature.wav"
mp3_yaz "$tmp/$KLASOR/background_nature.mp3"
bekle 0 "ID3 başlıklı mp3 geçer" "tam" --zorunlu
printf '\377\373\220\000' > "$tmp/$KLASOR/background_nature.mp3"
bekle 0 "çerçeve eşitlemeli mp3 geçer" "tam" --zorunlu
printf 'bozuk' > "$tmp/$KLASOR/background_nature.mp3"
bekle 1 "bozuk mp3 reddedilir" "geçerli bir mp3" --zorunlu

kur
tamamla
: > "$tmp/$KLASOR/correct.wav"
bekle 1 "boş dosya reddedilir" "geçerli bir wav" --zorunlu
bekle 1 "boş dosya normal kipte de düşer" "geçerli bir wav"
printf 'RIFF\044\000\000\000AVI LIST' > "$tmp/$KLASOR/correct.wav"
bekle 1 "başlığı bozuk wav reddedilir" "geçerli bir wav" --zorunlu

kur
sed -i '/assets\/sounds/d' "$tmp/packages/ilim_audio/pubspec.yaml"
bekle 1 "pubspec bildirimi silinmiş" "bildirmiyor"

kur
sed -i "/SoundEvent.badgeEarned: /d" "$tmp/packages/ilim_audio/lib/src/sound_assets.dart"
bekle 1 "beklenen ad sayısı değişmiş" "21 ses adı bekleniyordu"

exit "$basarisiz"
