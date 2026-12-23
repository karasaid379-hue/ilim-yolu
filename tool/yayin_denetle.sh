#!/usr/bin/env bash
# Derlenmiş APK ve AAB'nin yayın politikasına uygunluğu (A7, docs/15-yayin.md).
#
#   bash tool/yayin_denetle.sh <deneme|gercek> <apk> <aab>
#
# Son çıktının kendisini denetler: manifest (izin, hedef API, debuggable),
# kimlik, imza, debug/galeri/belirteç/Dal 2 taraması, içerik paketi, ses
# dosyaları ve 16 KB. Bütün ihlaller tek seferde listelenir.
# ILIM_BEKLENEN_SHA256 (64 onaltılık; gerçek kipte zorunlu) imza sertifikası
# özetiyle eşleşmelidir.
# ILIM_ANDROID_DIZINI: derlemenin Gradle projesi (bundletool, birleştirme raporu).
set -u
ARACLAR_KOK="$(cd "$(dirname "$0")/.." && pwd)"
. "$ARACLAR_KOK/tool/android_araclari.sh"
. "$ARACLAR_KOK/tool/yayin_kurallari.sh"

kip="${1:-}"
apk="${2:-}"
aab="${3:-}"
case "$kip" in
  deneme | gercek) ;;
  *) echo "kullanım: yayin_denetle.sh <deneme|gercek> <apk> <aab>" >&2; exit 64 ;;
esac
[ -f "$apk" ] && [ -f "$aab" ] || { echo "HATA: APK ya da AAB yok: $apk $aab" >&2; exit 64; }
android_araclari_kur || exit 1
apk="$(cd "$(dirname "$apk")" && pwd)/$(basename "$apk")"
aab="$(cd "$(dirname "$aab")" && pwd)/$(basename "$aab")"
cd "$ARACLAR_KOK" || exit 1

taban="${TMPDIR:-/tmp}"
taban="${taban%/}"
gecici="$(mktemp -d "$taban/yayin_denetle.XXXXXX")" || exit 1
temizle() {
  case "$gecici" in
    "$taban"/yayin_denetle.*) rm -r -- "${gecici:?}" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

hata=0
dene() { "$@" || hata=1; }

proje="${ILIM_ANDROID_DIZINI:-$ARACLAR_KOK/apps/ilim_yolu/android}"
rapor="$proje/../build/app/outputs/logs/manifest-merger-release-report.txt"
# apkanalyzer cmdline-tools altında.
analizci=""
for d in "$ANDROID_SDK"/cmdline-tools/*/bin/apkanalyzer{,.bat}; do
  [ -f "$d" ] && analizci="$d"
done
[ -n "$analizci" ] || { echo "HATA: apkanalyzer yok (cmdline-tools)"; exit 1; }
apksigner="$(build_araci apksigner)" || exit 1
keytool="$(java_araci keytool)" || exit 1

"$analizci" manifest print "$(yol "$apk")" > "$gecici/apk.xml" || { echo "HATA: APK manifesti okunamadı"; hata=1; }
# Derlenmiş APK manifesti kaynakları numarayla gösterir (@ref/0x7f...); kaynak
# tablosundaki ada çevrilir.
"$(build_araci aapt2)" dump resources "$(yol "$apk")" 2>/dev/null | tr -d '\r' \
  | sed -nE 's/^ *resource (0x7f[0-9a-fA-F]+) ([A-Za-z]+\/[A-Za-z0-9_.]+).*/s#@ref\/\1([^0-9a-fA-F])#@\2\\1#gI/p' > "$gecici/adlar.sed"
if ! sed -E -f "$gecici/adlar.sed" "$gecici/apk.xml" > "$gecici/apk.adli.xml"; then
  echo "HATA: APK manifestindeki kaynak adları çözülemedi"
  hata=1
fi
mv "$gecici/apk.adli.xml" "$gecici/apk.xml"
bundletool dump manifest "--bundle=$(yol "$aab")" > "$gecici/aab.xml" || { echo "HATA: AAB manifesti okunamadı"; hata=1; }

for tur in apk aab; do
  dosya="$apk"
  [ "$tur" = "aab" ] && dosya="$aab"
  echo "== $kip $tur: ${dosya##*/}"

  echo "-- manifest (izin, hedef API)"
  dene env MANIFEST_DOSYASI="$gecici/$tur.xml" BLAME_RAPORU="$rapor" bash tool/manifest_kontrol.sh

  echo "-- kimlik ve imza"
  kimlik="$(tr '\r\n' '  ' < "$gecici/$tur.xml" | grep -oE 'package="[^"]*"' | head -n 1 | cut -d'"' -f2)"
  dene kimlik_denetle "$kip" "$kimlik"
  if [ "$tur" = "apk" ]; then
    sertifika="$("$apksigner" verify --print-certs "$(yol "$dosya")" 2>&1)"
    ozet="$(printf '%s\n' "$sertifika" | grep -iE 'certificate SHA-256' | head -n 1 | sed -E 's/.*: *//' | tr -d ':\r' | tr 'A-F' 'a-f')"
  else
    sertifika="$("$keytool" -J-Duser.language=en -printcert -jarfile "$(yol "$dosya")" 2>&1)"
    ozet="$(printf '%s\n' "$sertifika" | grep -E 'SHA256:' | head -n 1 | sed -E 's/.*SHA256: *//' | tr -d ':\r' | tr 'A-F' 'a-f')"
  fi
  dene imza_denetle "$kip" "$sertifika"
  printf '%s\n' "$sertifika" | grep -E "CN=" | head -n 1 | sed 's/^ */  /'
  echo "  sertifika SHA-256: ${ozet:-okunamadı}"
  dene beklenen_imza_denetle "$kip" "$ozet" "${ILIM_BEKLENEN_SHA256:-}"

  echo "-- debug, galeri, belirteç ve Dal 2 taraması"
  mkdir -p "$gecici/$tur"
  unzip -q -o "$dosya" -d "$gecici/$tur" || { echo "HATA: $tur açılamadı"; hata=1; }
  if ikili_tara "$kip" "$gecici/$tur"; then echo "  temiz"; else hata=1; fi

  echo "-- ses dosyaları"
  sesler="$(find "$gecici/$tur" -path '*packages/ilim_audio/assets/sounds/*' -type f \( -name '*.wav' -o -name '*.mp3' \) | wc -l | tr -d ' ')"
  if [ "$sesler" -eq 21 ]; then echo "  21 ses dosyası"; else echo "HATA: pakette $sesler ses dosyası var, 21 olmalı"; hata=1; fi

  echo "-- içerik paketi"
  secenek=""
  [ "$kip" = "deneme" ] && secenek="--deneme"
  # shellcheck disable=SC2086
  dene dart run tools/icerik_cli/bin/icerik_cli.dart verify-pack $secenek "$(yol "$dosya")"
done

dene bash tool/16kb_kontrol.sh "$apk" "$aab"

if [ "$hata" -eq 0 ]; then
  echo "Yayın denetimi ($kip): geçti"
else
  echo "Yayın denetimi ($kip): BAŞARISIZ"
fi
exit "$hata"
