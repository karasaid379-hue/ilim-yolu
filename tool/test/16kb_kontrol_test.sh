#!/usr/bin/env bash
# tool/16kb_kontrol.sh ve tool/elf_16kb.dart öz testi (sahte ELF dosyaları).
# zipalign olumsuz testi Android SDK ve JDK varsa koşar.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/16kb_kontrol.sh"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/kb16_oz.XXXXXX")" || exit 1
temizle() {
  case "$kok" in
    "$GECICI_TABAN"/kb16_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM
cd "$DEPO" || exit 1
ARACLAR_KOK="$DEPO"
. "$DEPO/tool/android_araclari.sh"

basarisiz=0
ornek() { dart tool/elf_16kb.dart --ornek "$1" "$(yol "$2")" || exit 1; }

# agac <ad> <arm64 libapp türü>: iki ABI'li tam bir lib ağacı.
agac() {
  mkdir -p "$kok/$1/lib/arm64-v8a" "$kok/$1/lib/armeabi-v7a"
  ornek hizali "$kok/$1/lib/arm64-v8a/libflutter.so"
  ornek "$2" "$kok/$1/lib/arm64-v8a/libapp.so"
  ornek 32bit "$kok/$1/lib/armeabi-v7a/libflutter.so"
  ornek 32bit "$kok/$1/lib/armeabi-v7a/libapp.so"
}

bekle() {
  local beklenen="$1" ad="$2" aranan="$3" cikti durum
  shift 3
  cikti="$(bash "$BETIK" "$@" 2>&1)"
  durum=$?
  if [ "$durum" -eq "$beklenen" ] && printf '%s' "$cikti" | grep -qF -- "$aranan"; then
    echo "ok   $ad"
  else
    echo "FAIL $ad (çıkış $durum, beklenen $beklenen, aranan: $aranan)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

agac temiz hizali
bekle 0 "hizalı ağaç geçer" "16 KB kontrolü: geçti" "$kok/temiz"
bekle 0 "32 bit yalnız raporlanır" "rapor (32 bit)" "$kok/temiz"
agac hizasiz hizasiz
bekle 1 "hizasız LOAD düşer" "LOAD hizası 0x1000" "$kok/hizasiz"
agac relro relro
bekle 1 "RELRO sınırı düşer" "RELRO sonu" "$kok/relro"
agac yarim hizali
mkdir -p "$kok/yarim/lib/x86_64"
ornek x86_64 "$kok/yarim/lib/x86_64/libdartjni.so"
bekle 1 "yarım ABI klasörü düşer" "yarım ABI klasörü x86_64" "$kok/yarim"
agac bozuk hizali
echo "elf değil" > "$kok/bozuk/lib/arm64-v8a/libapp.so"
bekle 1 "ELF olmayan dosya düşer" "ELF değil" "$kok/bozuk"
# ELF sınıfı ve mimarisi ABI klasörüne uymalı.
agac sinif hizali
ornek 32bit "$kok/sinif/lib/arm64-v8a/libapp.so"
bekle 1 "arm64 klasöründe 32 bit düşer" "arm64-v8a/libapp.so HATA: ELF 32 bit" "$kok/sinif"
agac ters hizali
ornek hizali "$kok/ters/lib/armeabi-v7a/libapp.so"
bekle 1 "armeabi klasöründe 64 bit düşer" "armeabi-v7a/libapp.so HATA: ELF 64 bit" "$kok/ters"
agac mimari hizali
ornek x86_64 "$kok/mimari/lib/arm64-v8a/libapp.so"
bekle 1 "yanlış e_machine düşer" "e_machine 62" "$kok/mimari"
agac tanimsiz hizali
mkdir -p "$kok/tanimsiz/lib/mips"
ornek hizali "$kok/tanimsiz/lib/mips/libapp.so"
bekle 1 "tanınmayan ABI düşer" "tanınmayan ABI" "$kok/tanimsiz"
agac kisa hizali
head -c 56 "$kok/kisa/lib/arm64-v8a/libflutter.so" > "$kok/kisa/lib/arm64-v8a/libapp.so"
bekle 1 "kısa dosya anlaşılır hata verir" "dosya kısa" "$kok/kisa"
agac kesik hizali
head -c 80 "$kok/kesik/lib/arm64-v8a/libflutter.so" > "$kok/kesik/lib/arm64-v8a/libapp.so"
bekle 1 "kesik program başlığı" "program başlığı tablosu bozuk" "$kok/kesik"
agac gecersiz hizali
printf '\177ELF\007' > "$kok/gecersiz/lib/arm64-v8a/libapp.so"
head -c 80 /dev/zero >> "$kok/gecersiz/lib/arm64-v8a/libapp.so"
bekle 1 "geçersiz ELF sınıfı" "ELF sınıfı geçersiz" "$kok/gecersiz"
mkdir -p "$kok/bos"
bekle 1 "hiç .so yoksa düşer" "hiç .so dosyası yok" "$kok/bos"
bekle 64 "hedefsiz çağrı" "kullanım"

# Paket hizası: sıkıştırılmadan saklanmış ama 16 KB sınırına oturmayan .so.
if android_araclari_kur >/dev/null 2>&1 && build_araci zipalign >/dev/null 2>&1 &&
  jar="$(java_araci jar 2>/dev/null)"; then
  (cd "$kok/temiz" && "$jar" --create --no-compress --no-manifest --file ../hizasiz.apk lib) || exit 1
  bekle 1 "hizasız paket zipalign'da düşer" "hizasız" "$kok/hizasiz.apk"
else
  echo "atlandı: zipalign olumsuz testi (Android SDK ya da JDK yok)"
fi

if [ "$basarisiz" -eq 0 ]; then
  echo "16 KB öz testi: geçti"
else
  echo "16 KB öz testi: BAŞARISIZ"
fi
exit "$basarisiz"
