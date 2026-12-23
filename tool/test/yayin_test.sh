#!/usr/bin/env bash
# Yayın politikası kuralları (tool/yayin_kurallari.sh) ve gerçek yayının
# önkoşul denetimi (tool/yayin_derle.sh --on-denetim) öz testi. Kurallar sahte
# girdilerle sınanır; derleme yapılmaz. Önkoşul testi Android SDK ve JDK
# varsa koşar.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
. "$DEPO/tool/yayin_kurallari.sh"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/yayin_oz.XXXXXX")" || exit 1
temizle() {
  case "$kok" in
    "$GECICI_TABAN"/yayin_oz.*) rm -r -- "${kok:?}" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0

# bekle <beklenen çıkış> <ad> <çıktıda aranan> <komut...>
bekle() {
  local beklenen="$1" ad="$2" aranan="$3" cikti durum
  shift 3
  cikti="$("$@" 2>&1)"
  durum=$?
  # Boş "aranan": çıktı da boş olmalı (kural sessiz geçer).
  if [ "$durum" -eq "$beklenen" ] &&
    { [ -n "$aranan" ] || [ -z "$cikti" ]; } &&
    printf '%s\n' "$cikti" | grep -qF -- "$aranan"; then
    echo "ok   $ad"
  else
    echo "FAIL $ad (çıkış $durum, beklenen $beklenen, aranan: $aranan)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

bekle 0 "gerçek kimlik" "" kimlik_denetle gercek org.ilimyolu.ilim_yolu
bekle 1 "gerçek yayında .deneme kimliği" "gercek kipinde" kimlik_denetle gercek org.ilimyolu.ilim_yolu.deneme
bekle 0 "deneme kimliği" "" kimlik_denetle deneme org.ilimyolu.ilim_yolu.deneme
bekle 1 "denemede gerçek kimlik" "deneme kipinde" kimlik_denetle deneme org.ilimyolu.ilim_yolu

debug="Signer #1 certificate DN: C=US, O=Android, CN=Android Debug"
deneme="Signer #1 certificate DN: CN=$DENEME_IMZA_ADI, O=Yalniz test"
yayin="Signer #1 certificate DN: CN=Ornek Yayinci"
bekle 0 "gerçek imza" "" imza_denetle gercek "$yayin"
bekle 1 "gerçek yayında debug imzası" "debug imzası" imza_denetle gercek "$debug"
bekle 1 "gerçek yayında test imzası" "test (deneme) imzası" imza_denetle gercek "$deneme"
bekle 0 "deneme imzası" "" imza_denetle deneme "$deneme"
bekle 1 "denemede debug imzası" "debug imzası" imza_denetle deneme "$debug"
bekle 1 "denemede başka imza" "ayrı test anahtarı" imza_denetle deneme "$yayin"
bekle 1 "imzasız" "okunamadı" imza_denetle gercek "DOES NOT VERIFY"

# agac <ad> <libapp içeriği>
agac() {
  mkdir -p "$kok/$1/lib/arm64-v8a"
  printf '%s\n' "$2" > "$kok/$1/lib/arm64-v8a/libapp.so"
}
agac temiz "package:ilim_features/x.dart"
bekle 0 "temiz gerçek ikili" "" ikili_tara gercek "$kok/temiz"
bekle 1 "denemede işaret yok" "deneme işareti yok" ikili_tara deneme "$kok/temiz"
agac isaretli "package:ilim_features/x.dart $DENEME_ISARETI"
bekle 0 "temiz deneme ikilisi" "" ikili_tara deneme "$kok/isaretli"
bekle 1 "gerçek yayında trial kabulü" "deneme paketini kabul ediyor" ikili_tara gercek "$kok/isaretli"
for iz in $YASAK_IZLER; do
  agac iz "package:ilim_features/x.dart $iz"
  bekle 1 "yasak iz: $iz" "yasak iz: $iz" ikili_tara gercek "$kok/iz"
done
agac olumsuz "bambaşka"
bekle 1 "olumlu iz yoksa tarama güvenilmez" "güvenilmez" ikili_tara gercek "$kok/olumsuz"
agac debug "package:ilim_features/x.dart"
mkdir -p "$kok/debug/assets/flutter_assets"
: > "$kok/debug/assets/flutter_assets/kernel_blob.bin"
bekle 1 "debug varlığı" "debug (kernel)" ikili_tara gercek "$kok/debug"
agac dal2 "package:ilim_features/x.dart"
echo "Lorg/ilim_online/Plugin;" > "$kok/dal2/classes.dex"
bekle 1 "dex içinde Dal 2 izi" "ilim_online izi" ikili_tara gercek "$kok/dal2"
mkdir -p "$kok/bos"
bekle 1 "libapp.so yok" "libapp.so yok" ikili_tara gercek "$kok/bos"

# Deneme sesleri: var olan dosyaya dokunulmaz, yalnız eksikler üretilir.
mkdir -p "$kok/sesler"
printf 'gercek-wav' > "$kok/sesler/correct.wav"
yerel() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else printf '%s' "$1"; fi; }
ilk_dongu="$(sed -nE "s/^[[:space:]]*BackgroundMode\.[A-Za-z0-9]+: '([a-z0-9_]+)',.*/\1/p" \
  "$DEPO/packages/ilim_audio/lib/src/sound_assets.dart" | head -n 1)"
printf 'gercek-mp3' > "$kok/sesler/$ilk_dongu.mp3"
bekle 0 "deneme sesleri yalnız eksikleri üretir" "ses: gerçek 2, yapay 19" \
  dart "$(yerel "$DEPO/tool/deneme_sesleri.dart")" "$(yerel "$kok/sesler")"
bekle 0 "gerçek dosyaların üzerine yazılmaz" "gercek-wavgercek-mp3" \
  cat "$kok/sesler/correct.wav" "$kok/sesler/$ilk_dongu.mp3"
bekle 1 "döngünün yanına yapay wav eklenmez" "" test -e "$kok/sesler/$ilk_dongu.wav"

# Ses eksikliği yolu için dosyasız sahte ağaç (ses_kontrol.sh SES_KOK).
sessiz="$kok/sessiz"
mkdir -p "$sessiz/packages/ilim_audio/lib/src" "$sessiz/packages/ilim_audio/assets/sounds" "$sessiz/design"
cp "$DEPO/packages/ilim_audio/lib/src/sound_assets.dart" "$sessiz/packages/ilim_audio/lib/src/"
cp "$DEPO/packages/ilim_audio/pubspec.yaml" "$sessiz/packages/ilim_audio/"
cp "$DEPO/design/LISANSLAR.md" "$sessiz/design/"

# Sertifika özeti: gerçek yayında zorunlu ve tam.
ozet="$(printf 'a%.0s' $(seq 1 64))"
bekle 0 "eşleşen sertifika özeti" "" beklenen_imza_denetle gercek "$ozet" "$ozet"
bekle 1 "gerçek yayında beklenen özet boş" "64 onaltılık" beklenen_imza_denetle gercek "$ozet" ""
bekle 1 "beklenen özet kısa" "64 onaltılık" beklenen_imza_denetle deneme "$ozet" "abc"
bekle 1 "özet eşleşmiyor" "eşleşmiyor" beklenen_imza_denetle gercek "${ozet/a/b}" "$ozet"
bekle 1 "boş parmak izi" "" tam_ozet ""

# Temiz ağaç şartı.
git init -q "$kok/depo"
git -C "$kok/depo" -c user.name=oz -c user.email=oz@example.invalid commit -q --allow-empty -m ilk
bekle 0 "temiz ağaç" "" agac_temiz "$kok/depo"
: > "$kok/depo/yeni.txt"
bekle 1 "kirli ağaç" "temiz değil (1 dosya)" agac_temiz "$kok/depo"
bekle 1 "depo olmayan yol" "okunamadı" agac_temiz "$kok/yok"

# Kopya: okunamayan ya da eski kalan dosya durdurur.
mkdir -p "$kok/kaynak" "$kok/hedef"
printf 'yeni' > "$kok/kaynak/a.dart"
printf 'a.dart\n' > "$kok/liste"
bekle 0 "kopya doğrulanır" "" kopyala_dogrula "$kok/kaynak" "$kok/hedef" "$kok/liste"
printf 'a.dart\nyok.dart\n' > "$kok/liste_eksik"
bekle 1 "okunamayan kaynak dosyası durdurur" "kopyalanamadı" \
  kopyala_dogrula "$kok/kaynak" "$kok/hedef" "$kok/liste_eksik"
# Açma adımı dosyayı yazamamış gibi: eski içerik kalır, hata yutulmaz.
eski_kalir() (
  tar() { case " $* " in *" -xf "*) cat >/dev/null ;; *) command tar "$@" ;; esac; }
  printf 'eski' > "$kok/hedef/a.dart"
  kopyala_dogrula "$kok/kaynak" "$kok/hedef" "$kok/liste"
)
bekle 1 "kopyada eski kalan dosya durdurur" "aynı değil" eski_kalir
bekle 0 "yayın betiği pipefail ile koşar" "set -o pipefail" grep -x "set -o pipefail" "$DEPO/tool/yayin_derle.sh"

# Teslim klasörü: yalnız yeşil aday; eski çıktı kalmaz, başka dosyaya dokunulmaz.
teslim_kur() {
  rm -r -- "${kok:?}/aday" "${kok:?}/teslim" 2>/dev/null
  mkdir -p "$kok/aday" "$kok/teslim"
  for f in ilim_yolu-gercek.apk ilim_yolu-gercek.aab kayit.txt; do
    echo yeni > "$kok/aday/$f"
    echo eski > "$kok/teslim/$f"
  done
  echo baska > "$kok/teslim/notum.txt"
}
teslim_kur
bekle 1 "reddedilen aday teslim edilmez" "" teslim_et "$kok/aday" "$kok/teslim" gercek 1
bekle 0 "yabancı dosya durur" "notum.txt" ls "$kok/teslim"
bekle 1 "eski apk kalmaz" "" test -e "$kok/teslim/ilim_yolu-gercek.apk"
bekle 1 "eski kayıt kalmaz" "" test -e "$kok/teslim/kayit.txt"
teslim_kur
bekle 0 "yeşil aday teslim edilir" "" teslim_et "$kok/aday" "$kok/teslim" gercek 0
bekle 0 "teslim edilen yeni dosya" "yeni" cat "$kok/teslim/ilim_yolu-gercek.apk"

# Gerçek yayın bugün düşer ve her eksiği ayrı ayrı yazar (içerik onaysız,
# anahtar ve paket sürümü yok). İçerik tamamlanınca bu senaryo güncellenir.
cd "$DEPO" || exit 1
ARACLAR_KOK="$DEPO"
. "$DEPO/tool/android_araclari.sh"
if android_araclari_kur >/dev/null 2>&1; then
  # Ağaç kirliyse ayrı eksik sayılır.
  if [ -n "$(git -C "$DEPO" status --porcelain)" ]; then
    agac=" ağaç"
    ek=1
  else
    agac=""
    ek=0
  fi
  cikti="$(env -u ILIM_UPLOAD_KEYSTORE -u ILIM_UPLOAD_KEYSTORE_PASSWORD \
    -u ILIM_UPLOAD_KEY_ALIAS -u ILIM_UPLOAD_KEY_PASSWORD \
    bash tool/yayin_derle.sh --on-denetim 2>&1)"
  durum=$?
  for aranan in "yayın koşulu karşılanmıyor" "ses kontrolü: 21 dosya ve lisans satırı tam" \
    "upload key yok" "--paket-surumu X.Y.Z gerekli" \
    "GERÇEK YAYIN DURDU: $((3 + ek)) eksik: paket-sürümü$agac içerik anahtar"; do
    bekle 1 "gerçek yayın önkoşulu: $aranan" "$aranan" \
      sh -c 'printf "%s" "$1"; exit "$2"' _ "$cikti" "$durum"
  done

  bekle 1 "paket sürümü verilince o eksik sayılmaz" \
    "GERÇEK YAYIN DURDU: $((2 + ek)) eksik:$agac içerik anahtar" \
    env -u ILIM_UPLOAD_KEYSTORE bash tool/yayin_derle.sh --on-denetim --paket-surumu 1.0.0
  bekle 1 "ses eksikse ayrı eksik olarak listelenir" \
    "GERÇEK YAYIN DURDU: $((3 + ek)) eksik:$agac içerik ses anahtar" \
    env -u ILIM_UPLOAD_KEYSTORE SES_KOK="$sessiz" \
    bash tool/yayin_derle.sh --on-denetim --paket-surumu 1.0.0
  bekle 1 "geçersiz paket sürümü" "--paket-surumu X.Y.Z gerekli (verilen: bir)" \
    env -u ILIM_UPLOAD_KEYSTORE bash tool/yayin_derle.sh --on-denetim --paket-surumu bir
  bekle 64 "denemede paket sürümü verilmez" "kullanım" \
    bash tool/yayin_derle.sh --deneme --paket-surumu 1.0.0

  # Debug anahtarı upload key olarak verilemez (anahtar bu testte üretilir).
  keytool="$(java_araci keytool)" || exit 1
  "$keytool" -genkeypair -keystore "$(yol "$kok/debug.jks")" -alias a -keyalg RSA \
    -keysize 2048 -validity 1 -dname "CN=Android Debug, O=Android, C=US" \
    -storepass ozdeneme1 -keypass ozdeneme1 >/dev/null 2>&1 || exit 1
  bekle 1 "upload key olarak debug anahtarı" "debug imzası" \
    env ILIM_UPLOAD_KEYSTORE="$kok/debug.jks" ILIM_UPLOAD_KEYSTORE_PASSWORD=ozdeneme1 \
    ILIM_UPLOAD_KEY_ALIAS=a ILIM_UPLOAD_KEY_PASSWORD=ozdeneme1 \
    bash tool/yayin_derle.sh --on-denetim
else
  echo "atlandı: gerçek yayın önkoşulu (Android SDK ya da JDK yok)"
fi

if [ "$basarisiz" -eq 0 ]; then
  echo "Yayın öz testi: geçti"
else
  echo "Yayın öz testi: BAŞARISIZ"
fi
exit "$basarisiz"
