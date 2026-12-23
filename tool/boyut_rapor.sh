#!/usr/bin/env bash
# Paket boyutu raporu (A7 Parça 7 madde 4, docs/arastirma/a7-performans.md).
#
#   bash tool/boyut_rapor.sh <apk|aab> ...
#
# Verilen paketi listeler, sıkıştırılmış alt bütçeleri denetler:
# ses ≤ 3 MB, yazı tipi ≤ 1,5 MB, görsel ≤ 1,5 MB, içerik ≤ 1 MB (1 MB =
# 1.000.000 bayt). Yerel kod mimari başına, "tek mimari" satırı o mimarinin
# APK'sının yaklaşık boyudur; ikisi de rapordur, sınır değildir.
# Derleme yapmaz.
# Çıkış: 0 bütçe içinde, 1 aşım ya da okunamayan paket, 64 kullanım.
set -u

[ "$#" -gt 0 ] || { echo "kullanım: boyut_rapor.sh <apk|aab> ..." >&2; exit 64; }

hata=0
for paket in "$@"; do
  echo "== Boyut: $paket"
  if [ ! -f "$paket" ]; then
    echo "HATA: paket yok: $paket"
    hata=1
    continue
  fi
  if ! liste="$(unzip -v "$paket" 2>/dev/null)"; then
    echo "HATA: paket okunamadı: $paket"
    hata=1
    continue
  fi
  toplam="$(wc -c < "$paket")"
  # unzip -v: uzunluk, yöntem, sıkıştırılmış, oran, tarih, saat, crc, ad.
  # Satır sayısı ve son satırdaki toplam da tutmalı: biçim değişirse sessizce
  # "0 bayt" denmez.
  printf '%s\n' "$liste" | LC_ALL=C awk -v toplam="$toplam" '
    function mb(b) { return sprintf("%.2f MB", b / 1000000) }
    function butce(ad, tur, sinir) {
      durum = boy[tur] > sinir ? "AŞILDI" : "uygun"
      if (boy[tur] > sinir) asim = 1
      printf "  %-12s %9s  sınır %s  %3d dosya  %s\n", \
        ad, mb(boy[tur]), mb(sinir), adet[tur], durum
      if (adet[tur] == 0) printf "  UYARI: pakette %s yok\n", ad
    }
    $1 ~ /^[0-9]+$/ && $3 ~ /^[0-9]+$/ && $4 ~ /%$/ && NF >= 8 {
      ad = $8
      for (i = 9; i <= NF; i++) ad = ad " " $i
      if (ad ~ /\/$/) next
      say++
      okunan += $3
      kucuk = tolower(ad)
      if (kucuk ~ /\.(wav|mp3|ogg|opus|m4a|aac|flac)$/) tur = "ses"
      else if (kucuk ~ /\.(ttf|otf|ttc|woff2?)$/) tur = "yazi"
      else if (kucuk ~ /\.(png|jpe?g|webp|gif|bmp|svg)$/) tur = "gorsel"
      else if (kucuk ~ /flutter_assets\/assets\/content\//) tur = "icerik"
      else if (match(ad, /(^|\/)lib\/[^\/]+\//)) {
        tur = "yerel"
        n = split(ad, yol, "/")
        abi = yol[n - 1]
        yerel[abi] += $3
      }
      else if (kucuk ~ /\.dex$/) tur = "dex"
      else tur = "diger"
      boy[tur] += $3
      adet[tur]++
      next
    }
    END {
      if (say == 0) { print "  HATA: pakette dosya okunamadı"; exit 1 }
      printf "  Paket: %s, %d dosya (sıkıştırılmış içerik %s)\n", \
        mb(toplam), say, mb(okunan)
      butce("ses", "ses", 3000000)
      butce("yazı tipi", "yazi", 1500000)
      butce("görsel", "gorsel", 1500000)
      butce("içerik", "icerik", 1000000)
      for (a in yerel) {
        printf "  yerel kod %-12s %9s  (tek mimari paket ≈ %s)\n", \
          a, mb(yerel[a]), mb(toplam - boy["yerel"] + yerel[a])
      }
      printf "  dex %s, diğer %s\n", mb(boy["dex"]), mb(boy["diger"])
      exit asim
    }' || hata=1
done

if [ "$hata" -ne 0 ]; then
  echo "Boyut raporu: DÜŞTÜ"
  exit 1
fi
echo "Boyut raporu: geçti"
