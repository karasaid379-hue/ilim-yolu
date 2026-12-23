#!/usr/bin/env bash
# 16 KB sayfa boyu denetimi (A7, docs/15-yayin.md).
#
#   bash tool/16kb_kontrol.sh <apk|aab|klasör> ...
#
# APK ve AAB içindeki BÜTÜN .so dosyaları tool/elf_16kb.dart ile denetlenir
# (bilinen ad listesi yoktur). APK: zipalign -c -P 16 4. AAB: yapılandırmada
# PAGE_ALIGNMENT_16K ve bundletool'un ürettiği cihaz paketlerinin her biri.
# Klasör verilirse yalnız ELF denetimi yapılır (öz test).
# Çıkış: 0 uyumlu, 1 ihlal ya da araç hatası, 64 kullanım.
set -u
ARACLAR_KOK="$(cd "$(dirname "$0")/.." && pwd)"
. "$ARACLAR_KOK/tool/android_araclari.sh"

[ "$#" -gt 0 ] || { echo "kullanım: 16kb_kontrol.sh <apk|aab|klasör> ..." >&2; exit 64; }

taban="${TMPDIR:-/tmp}"
taban="${taban%/}"
gecici="$(mktemp -d "$taban/kb16.XXXXXX")" || exit 1
temizle() {
  case "$gecici" in
    "$taban"/kb16.*) rm -r -- "$gecici" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

hata=0
elf() { (cd "$ARACLAR_KOK" && dart tool/elf_16kb.dart "$(yol "$1")") || hata=1; }

hizalama() {
  if "$zipalign" -c -P 16 4 "$(yol "$1")" >/dev/null 2>&1; then
    echo "  zipalign -P 16: $2 uyumlu"
  else
    echo "HATA: zipalign -P 16: $2 hizasız"
    hata=1
  fi
}

sayac=0
for hedef in "$@"; do
  sayac=$((sayac + 1))
  echo "== 16 KB: $hedef"
  if [ -d "$hedef" ]; then
    elf "$hedef"
    continue
  fi
  if [ ! -f "$hedef" ]; then
    echo "HATA: hedef yok: $hedef"
    hata=1
    continue
  fi
  android_araclari_kur || exit 1
  zipalign="$(build_araci zipalign)" || exit 1
  is="$gecici/$sayac"
  mkdir -p "$is/so"
  if ! unzip -q -o "$hedef" '**.so' -d "$is/so"; then
    echo "HATA: $hedef içinde .so çıkarılamadı"
    hata=1
    continue
  fi
  elf "$is/so"
  case "$hedef" in
    *.apk) hizalama "$hedef" "${hedef##*/}" ;;
    *.aab)
      if bundletool dump config "--bundle=$(yol "$hedef")" | grep -q 'PAGE_ALIGNMENT_16K'; then
        echo "  AAB yapılandırması: PAGE_ALIGNMENT_16K"
      else
        echo "HATA: AAB yapılandırmasında PAGE_ALIGNMENT_16K yok"
        hata=1
      fi
      if ! bundletool build-apks "--bundle=$(yol "$hedef")" "--output=$(yol "$is/cihaz.apks")" \
        "--aapt2=$(yol "$(build_araci aapt2)")" >/dev/null; then
        echo "HATA: bundletool cihaz paketlerini üretemedi"
        hata=1
        continue
      fi
      unzip -q -o "$is/cihaz.apks" '**.apk' -d "$is/apks" || { hata=1; continue; }
      adet=0
      while IFS= read -r apk; do
        adet=$((adet + 1))
        hizalama "$apk" "${apk##*/}"
        if unzip -Z1 "$apk" | grep -q '\.so$'; then
          if ! unzip -q -o "$apk" '**.so' -d "$is/bolum_$adet"; then hata=1; fi
          if ! (cd "$ARACLAR_KOK" && dart tool/elf_16kb.dart "$(yol "$is/bolum_$adet")" >"$is/bolum.log"); then
            # Bölüm paketi tek ABI taşır; ELF satırları yeter.
            cat "$is/bolum.log"
            hata=1
          fi
        fi
      done < <(find "$is/apks" -name '*.apk' | sort)
      [ "$adet" -gt 0 ] || { echo "HATA: cihaz paketi üretilmedi"; hata=1; }
      ;;
    *)
      echo "HATA: tanınmayan hedef: $hedef"
      hata=1
      ;;
  esac
done

if [ "$hata" -eq 0 ]; then echo "16 KB kontrolü: geçti"; else echo "16 KB kontrolü: BAŞARISIZ"; fi
exit "$hata"
