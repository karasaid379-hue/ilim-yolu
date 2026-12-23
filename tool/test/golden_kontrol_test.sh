#!/usr/bin/env bash
# tool/golden_kontrol.sh öz testi (geçici sahte ağaç). Herhangi bir senaryo
# FAIL ise 1 ile çıkar.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/golden_kontrol.sh"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/golden_oz.XXXXXX")" || exit 1
# Boşluk ve Türkçe karakter içeren yol da sınanır.
tmp="$kok/kök dizin"
durum="$kok/durum klasörü"

temizle() {
  case "$kok" in
    "$GECICI_TABAN"/golden_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0

# yaz <göreli yol> <satırlar...>
yaz() {
  local hedef="$tmp/$1"; shift
  mkdir -p "$(dirname "$hedef")"
  printf '%s\n' "$@" > "$hedef"
}

kos() { GOLDEN_KOK="$tmp" bash "$BETIK" "$@"; }

# Temiz ağaç kurar ve 'baslat' çalıştırır.
kur() {
  if [ -d "$tmp" ]; then rm -r -- "$tmp"; fi
  if [ -d "$durum" ]; then rm -r -- "$durum"; fi
  yaz packages/ilim_ui/test/goldens/kart/oyun.png "a"
  yaz packages/ilim_ui/test/goldens/kart/cam.png "b"
  yaz apps/ilim_yolu/test/goldens/galeri.png "c"
  yaz packages/ilim_online_features/test/goldens/yz.png "d"
}

basla() { kos baslat "$durum" >/dev/null; }

# Testlerin karşılaştırdığı golden'ları kayda yazar (Windows biçimli yol dahil).
kullan() {
  local f
  for f in "$@"; do
    printf '%s\n' "$tmp/$f" >> "$durum/kullanim/1.txt"
  done
}

hepsini_kullan() {
  kullan packages/ilim_ui/test/goldens/kart/oyun.png \
    apps/ilim_yolu/test/goldens/galeri.png
  printf '%s\n' 'C:\x\y\packages\ilim_ui\test\goldens\kart\cam.png' \
    >> "$durum/kullanim/2.txt"
}

# bekle <senaryo adı> <beklenen çıkış kodu> <beklenen mesaj> <komut...>
bekle() {
  local ad="$1" kod="$2" mesaj="$3"; shift 3
  local cikti gelen
  cikti="$("$@" 2>&1)"
  gelen=$?
  if [ "$gelen" = "$kod" ] && printf '%s' "$cikti" | grep -qF -- "$mesaj"; then
    echo "OK   $ad"
  else
    echo "FAIL $ad (beklenen kod $kod, gelen $gelen)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

temiz="golden kontrolü: temiz"

kur; basla; hepsini_kullan
bekle "temiz ağaç" 0 "$temiz" kos denetle "$durum"

kur; basla; hepsini_kullan
yaz packages/ilim_ui/test/goldens/kart/oyun.png "degisti"
bekle "koşu golden'ı değiştirdi" 1 "packages/ilim_ui/test/goldens/kart/oyun.png" \
  kos denetle "$durum"

kur; basla; hepsini_kullan
yaz packages/ilim_online_features/test/goldens/yz.png "degisti"
bekle "Dal 2 golden'ı da değişemez" 1 "golden dosyalarını değiştirdi" \
  kos denetle "$durum"

kur; basla; hepsini_kullan
rm -- "$tmp/apps/ilim_yolu/test/goldens/galeri.png"
bekle "koşu golden sildi" 1 "golden dosyalarını değiştirdi" kos denetle "$durum"

kur; basla; hepsini_kullan
yaz packages/ilim_ui/test/goldens/yeni.png "e"
kullan packages/ilim_ui/test/goldens/yeni.png
bekle "koşu golden ekledi" 1 "golden dosyalarını değiştirdi" kos denetle "$durum"

# Koşudan önce var olan değişiklik (geliştiricinin bilinçli güncellemesi).
kur
yaz packages/ilim_ui/test/goldens/kart/oyun.png "elle guncellendi"
basla; hepsini_kullan
bekle "önceden var olan değişiklik sayılmaz" 0 "$temiz" kos denetle "$durum"

kur
yaz packages/ilim_ui/test/goldens/eski.png "f"
basla; hepsini_kullan
bekle "sahipsiz golden" 1 "packages/ilim_ui/test/goldens/eski.png" \
  kos denetle "$durum"
bekle "golden koşmadıysa sahipsiz denetimi atlanır" 0 "$temiz" \
  kos denetle "$durum" --kullanim-atla

kur; basla
bekle "kayıt hiç yoksa bütün golden'lar sahipsiz" 1 "kullanmadığı golden (3)" \
  kos denetle "$durum"

kur
yaz tool/kapi.sh "flutter test --update-goldens"
basla; hepsini_kullan
bekle "kapı betiğinde güncelleme bayrağı" 1 "tool/kapi.sh" kos denetle "$durum"

kur
yaz .github/workflows/kapi.yml "      - run: flutter test --update-goldens"
basla; hepsini_kullan
bekle "CI'da güncelleme bayrağı" 1 ".github/workflows/kapi.yml" \
  kos denetle "$durum"

kur
yaz tool/kapi.sh "# Güncellemek için: flutter test --update-goldens"
basla; hepsini_kullan
bekle "yorum satırı sayılmaz" 0 "$temiz" kos denetle "$durum"

kur
yaz packages/ilim_ui/test/a_test.dart "  autoUpdateGoldenFiles = true;"
basla; hepsini_kullan
bekle "testte kendiliğinden güncelleme" 1 "autoUpdateGoldenFiles" \
  kos denetle "$durum"

kur
rm -r -- "$tmp/packages" "$tmp/apps"
mkdir -p "$tmp/packages/ilim_ui/test"
bekle "hiç golden yoksa baslat düşer" 1 "hiç golden" kos baslat "$durum"

kur; basla; hepsini_kullan
rm -r -- "$tmp/packages" "$tmp/apps"
bekle "koşuda bütün golden'lar kaybolursa denetle düşer" 1 "hiç golden" \
  kos denetle "$durum"

kur
bekle "baslat çalışmadan denetle" 1 "önce 'baslat'" kos denetle "$durum"
bekle "eksik bağımsız değişken" 64 "kullanım:" kos denetle

exit "$basarisiz"
