#!/usr/bin/env bash
# tool/magaza_metin_kontrol.sh öz testi (geçici sahte ağaç). Herhangi bir
# senaryo FAIL ise 1 ile çıkar.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/magaza_metin_kontrol.sh"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/magaza_oz.XXXXXX")" || exit 1
# Boşluk ve Türkçe karakter içeren yol da sınanır.
tmp="$kok/kök dizin"

temizle() {
  case "$kok" in
    "$GECICI_TABAN"/magaza_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0

tekrar() { local i s=""; for ((i = 0; i < $2; i++)); do s="$s$1"; done; printf '%s' "$s"; }
yaz() { printf '%s\n' "$2" > "$tmp/$1"; }

kur() {
  if [ -d "$tmp" ]; then rm -r -- "$tmp"; fi
  mkdir -p "$tmp/play" "$tmp/appstore"
  for d in play/ad play/kisa-aciklama play/uzun-aciklama appstore/ad \
    appstore/alt-baslik appstore/aciklama appstore/anahtar-kelimeler \
    appstore/tanitim; do
    yaz "$d.txt" "kısa"
  done
}

# bekle <ad> <beklenen çıkış> <çıktıda aranan>
bekle() {
  local cikti kod
  cikti="$(MAGAZA_METIN_KOK="$tmp" bash "$BETIK" 2>&1)"
  kod=$?
  if [ "$kod" -eq "$2" ] && printf '%s' "$cikti" | grep -qF -- "$3"; then
    echo "PASS $1"
  else
    echo "FAIL $1 (çıkış $kod)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

kur; bekle "temiz ağaç" 0 "tamam: play/ad.txt 4/30 karakter (4 karakter, 5 bayt)"

# Türkçe harfler tek karakter: 30 "ğ" 60 bayttır ama sınırda geçer.
kur; yaz play/ad.txt "$(tekrar ğ 30)"
bekle "30 Türkçe harf sınırda" 0 "30/30 karakter (30 karakter, 60 bayt)"
kur; yaz play/ad.txt "$(tekrar İ 31)"
bekle "31 karakter düşer" 1 "play/ad.txt 31 karakter > 30"

# Yerel ayar C olsa da aynı sayım.
kur; yaz play/ad.txt "$(tekrar ş 30)"
LC_ALL=C bekle "C yerel ayarında sayım" 0 "30/30 karakter"

# Anahtar kelimelerde sınır bayttır.
kur; yaz appstore/anahtar-kelimeler.txt "$(tekrar ı 50)"
bekle "100 bayt sınırda" 0 "100/100 bayt"
kur; yaz appstore/anahtar-kelimeler.txt "$(tekrar ı 50)a"
bekle "101 bayt düşer" 1 "101 bayt > 100"

# Satır sonu: sondaki sayılmaz, aradaki sayılır, CR sayılmaz.
kur; printf 'ab\r\ncd\r\n' > "$tmp/play/ad.txt"
bekle "CRLF" 0 "play/ad.txt 5/30 karakter"

kur; yaz appstore/tanitim.txt "$(tekrar a 171)"
bekle "tanıtım 171 düşer" 1 "appstore/tanitim.txt 171 karakter > 170"
kur; yaz play/kisa-aciklama.txt "$(tekrar ö 81)"
bekle "kısa açıklama 81 düşer" 1 "81 karakter > 80"
kur; rm -- "$tmp/appstore/ad.txt"
bekle "eksik dosya" 1 "appstore/ad.txt yok"
kur; : > "$tmp/play/uzun-aciklama.txt"
bekle "boş dosya" 1 "play/uzun-aciklama.txt boş"
kur; printf 'I\xcc\x87lim\n' > "$tmp/appstore/ad.txt"
bekle "NFD harf" 1 "birleşik işaret"

exit "$basarisiz"
