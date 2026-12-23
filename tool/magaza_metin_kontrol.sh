#!/usr/bin/env bash
# Mağaza metinlerinin (docs/magaza/metin) karakter ve bayt sınırı denetimi.
# Karakter = Unicode kod noktası (Türkçe harfler tek sayılır); yerel ayardan
# bağımsız olarak UTF-8 devam baytları atılıp sayılır. Apple anahtar kelime
# sınırı BAYTtır (Türkçe harf 2 bayt). Sondaki satır sonu sayılmaz; metin
# içindeki satır sonları sayılır. Boş, eksik ya da birleşik işaretli (NFD)
# dosya hatadır.
# Sınır kaynakları: docs/magaza/magaza-metinleri.md.
# Kullanım: bash tool/magaza_metin_kontrol.sh  (MAGAZA_METIN_KOK: test için)
set -u
KOK="${MAGAZA_METIN_KOK:-$(cd "$(dirname "$0")/.." && pwd)/docs/magaza/metin}"

# dosya | sınır | birim
SINIRLAR="play/ad.txt 30 karakter
play/kisa-aciklama.txt 80 karakter
play/uzun-aciklama.txt 4000 karakter
appstore/ad.txt 30 karakter
appstore/alt-baslik.txt 30 karakter
appstore/aciklama.txt 4000 karakter
appstore/anahtar-kelimeler.txt 100 bayt
appstore/tanitim.txt 170 karakter"

sonuc=0
while read -r dosya sinir birim; do
  yol="$KOK/$dosya"
  if [ ! -f "$yol" ]; then
    echo "HATA: $dosya yok"
    sonuc=1
    continue
  fi
  # CR atılır; komut ikamesi sondaki satır sonlarını kırpar.
  metin="$(tr -d '\r' < "$yol")"
  bayt=$(printf '%s' "$metin" | LC_ALL=C wc -c | tr -d ' ')
  karakter=$(printf '%s' "$metin" | LC_ALL=C tr -d '\200-\277' | LC_ALL=C wc -c | tr -d ' ')
  if [ "$bayt" -eq 0 ]; then
    echo "HATA: $dosya boş"
    sonuc=1
    continue
  fi
  # U+0300–U+036F: ayrık yazılmış (NFD) harfler sayımı şişirir.
  if printf '%s' "$metin" | LC_ALL=C grep -q $'\xcc[\x80-\xbf]\|\xcd[\x80-\xaf]'; then
    echo "HATA: $dosya birleşik işaret (NFD) içeriyor"
    sonuc=1
    continue
  fi
  if [ "$birim" = "bayt" ]; then olcu=$bayt; else olcu=$karakter; fi
  if [ "$olcu" -gt "$sinir" ]; then
    echo "HATA: $dosya $olcu $birim > $sinir"
    sonuc=1
  else
    echo "tamam: $dosya $olcu/$sinir $birim ($karakter karakter, $bayt bayt)"
  fi
done <<< "$SINIRLAR"
exit "$sonuc"
