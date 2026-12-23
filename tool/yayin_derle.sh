#!/usr/bin/env bash
# Dal 1 yayın derlemesi (A7, docs/15-yayin.md).
#
#   bash tool/yayin_derle.sh --deneme        yapay içerik, test anahtarı,
#                                            `.deneme` kimliği; yayına GİRMEZ.
#                                            Ağaçtaki sesler kullanılır, yalnız
#                                            eksik olana yapay ton üretilir
#   bash tool/yayin_derle.sh --paket-surumu 1.0.0
#                                            gerçek yayın; eksik varsa durur
#   bash tool/yayin_derle.sh --on-denetim [--paket-surumu 1.0.0]
#                                            gerçek yayının önkoşulları, derlemesiz
#
# İçerik paketi sürümü (Hakkında ekranında görünür) gerçek yayında zorunludur;
# deneme paketi hep 0.0.0-deneme taşır.
#
# Derleme, çalışma ağacının ayrı bir kopyasında yapılır (ILIM_DERLEME_DIZINI;
# varsayılan deponun yanında ilim_yolu_derleme). Çalışma ağacındaki assets/
# değişmez. Git'in yok saydığı dosyalar (gizli dosyalar dahil) kopyalanmaz.
#
# Gerçek yayın anahtarı yalnız ortam değişkeniyle, depo dışındaki dosyadan:
#   ILIM_UPLOAD_KEYSTORE, ILIM_UPLOAD_KEYSTORE_PASSWORD,
#   ILIM_UPLOAD_KEY_ALIAS, ILIM_UPLOAD_KEY_PASSWORD
# Deneme anahtarı ilk koşuda ILIM_DENEME_ANAHTAR_DIZINI (varsayılan
# ~/.ilim_yolu/deneme) içinde üretilir.
#
# Çıktı: build/yayin/<deneme|gercek>/ (ILIM_YAYIN_CIKTI). Klasöre yalnız bütün
# denetimleri geçen aday konur; önceki koşunun çıktısı başta kaldırılır.
# Çıkış: 0 başarılı, 1 eksik ya da denetim hatası, 64 kullanım.
set -u
set -o pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ARACLAR_KOK="$ROOT"
. "$ROOT/tool/android_araclari.sh"
. "$ROOT/tool/yayin_kurallari.sh"
cd "$ROOT" || exit 1

kip=gercek
yalniz_denetim=0
paket_surumu=""
kullanim() {
  echo "kullanım: yayin_derle.sh --deneme | [--on-denetim] [--paket-surumu X.Y.Z]" >&2
  exit 64
}
while [ "$#" -gt 0 ]; do
  case "$1" in
    --deneme) kip=deneme ;;
    --on-denetim) yalniz_denetim=1 ;;
    --paket-surumu)
      [ "$#" -ge 2 ] || kullanim
      paket_surumu="$2"
      shift
      ;;
    *) kullanim ;;
  esac
  shift
done
if [ "$kip" = "deneme" ]; then
  { [ "$yalniz_denetim" -eq 0 ] && [ -z "$paket_surumu" ]; } || kullanim
  paket_surumu="0.0.0-deneme"
fi

cikti="${ILIM_YAYIN_CIKTI:-$ROOT/build/yayin/$kip}"
# Eski ya da reddedilmiş paket teslim klasöründe kalmasın.
if [ "$yalniz_denetim" -eq 0 ]; then
  teslim_temizle "$cikti" "$kip" || exit 1
fi

android_araclari_kur || exit 1
keytool="$(java_araci keytool)" || exit 1

taban="${TMPDIR:-/tmp}"
taban="${taban%/}"
gecici="$(mktemp -d "$taban/yayin_derle.XXXXXX")" || exit 1
temizle() {
  case "$gecici" in
    "$taban"/yayin_derle.*) rm -r -- "${gecici:?}" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

mutlak() { (cd "$(dirname "$1")" 2>/dev/null && printf '%s/%s' "$(pwd -P)" "$(basename "$1")"); }

# $1: anahtar deposu, $2: parolayı taşıyan değişkenin adı, $3: takma ad.
sertifika_dokumu() {
  "$keytool" -J-Duser.language=en -list -v -keystore "$(yol "$1")" \
    "-storepass:env" "$2" -alias "$3" 2>&1
}
parmak_izi() { grep -E 'SHA256:' | head -n 1 | sed -E 's/.*SHA256: *//' | tr -d ':\r' | tr 'A-F' 'a-f'; }

deneme_dizini="${ILIM_DENEME_ANAHTAR_DIZINI:-$HOME/.ilim_yolu/deneme}"

# --- Gerçek yayın önkoşulları: bütün eksikler tek seferde ---
anahtar_sorunlari() {
  local eksik="" ad dosya dokum
  for ad in ILIM_UPLOAD_KEYSTORE ILIM_UPLOAD_KEYSTORE_PASSWORD ILIM_UPLOAD_KEY_ALIAS ILIM_UPLOAD_KEY_PASSWORD; do
    [ -n "${!ad:-}" ] || eksik="$eksik $ad"
  done
  if [ -n "$eksik" ]; then
    echo "HATA: upload key yok; tanımsız ortam değişkenleri:$eksik"
    return 1
  fi
  if [ ! -f "$ILIM_UPLOAD_KEYSTORE" ]; then
    echo "HATA: upload key dosyası yok (ILIM_UPLOAD_KEYSTORE)"
    return 1
  fi
  dosya="$(mutlak "$ILIM_UPLOAD_KEYSTORE")"
  case "$dosya" in
    "$(cd "$ROOT" && pwd -P)"/*)
      echo "HATA: upload key depo içinde olamaz"
      return 1
      ;;
  esac
  case "${dosya##*/}" in
    key.properties) echo "HATA: ILIM_UPLOAD_KEYSTORE anahtar deposu olmalı"; return 1 ;;
  esac
  export ILIM_UPLOAD_KEYSTORE_PASSWORD
  if ! dokum="$(sertifika_dokumu "$dosya" ILIM_UPLOAD_KEYSTORE_PASSWORD "$ILIM_UPLOAD_KEY_ALIAS")"; then
    echo "HATA: upload key açılamadı (parola ya da takma ad yanlış)"
    return 1
  fi
  imza_denetle gercek "$dokum" || return 1
  ILIM_BEKLENEN_SHA256="$(printf '%s\n' "$dokum" | parmak_izi)"
  export ILIM_BEKLENEN_SHA256
  if ! tam_ozet "$ILIM_BEKLENEN_SHA256"; then
    echo "HATA: upload key sertifika parmak izi okunamadı"
    return 1
  fi
}

on_denetim() {
  local hata=0 adet=0 eksikler=""
  echo "== Önkoşul: içerik paketi sürümü (--paket-surumu)"
  if printf '%s' "$paket_surumu" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+$'; then
    echo "  sürüm $paket_surumu"
  else
    echo "HATA: --paket-surumu X.Y.Z gerekli (verilen: ${paket_surumu:-yok})"
    hata=1
    adet=$((adet + 1))
    eksikler="$eksikler paket-sürümü"
  fi
  echo "== Önkoşul: temiz çalışma ağacı"
  if agac_temiz "$ROOT"; then
    echo "  temiz"
  else
    hata=1
    adet=$((adet + 1))
    eksikler="$eksikler ağaç"
  fi
  echo "== Önkoşul: içerik (onaylı sorular ve yayın eşikleri)"
  if dart run tools/icerik_cli/bin/icerik_cli.dart build --release --out "$(yol "$gecici/icerik")" >"$gecici/icerik.log" 2>&1; then
    echo "  içerik tamam"
  else
    grep -E "^HATA|yayın koşulu|paket üretilmedi" "$gecici/icerik.log" || cat "$gecici/icerik.log"
    hata=1
    adet=$((adet + 1))
    eksikler="$eksikler içerik"
  fi
  echo "== Önkoşul: ses (21 gerçek dosya ve lisans satırı)"
  # SES_KOK yalnız öz test içindir; derleyen koşuda başka ağaç denetlenmez.
  [ "$yalniz_denetim" -eq 1 ] || unset SES_KOK
  if ! bash tool/ses_kontrol.sh --zorunlu; then
    hata=1
    adet=$((adet + 1))
    eksikler="$eksikler ses"
  fi
  echo "== Önkoşul: upload key"
  if anahtar_sorunlari; then
    echo "  anahtar tamam"
  else
    hata=1
    adet=$((adet + 1))
    eksikler="$eksikler anahtar"
  fi
  if [ "$hata" -ne 0 ]; then
    echo "GERÇEK YAYIN DURDU: $adet eksik:$eksikler"
  fi
  return "$hata"
}

if [ "$kip" = "gercek" ]; then
  on_denetim || exit 1
  [ "$yalniz_denetim" -eq 1 ] && { echo "Gerçek yayın önkoşulları tamam"; exit 0; }
fi

# --- Anahtarlar ---
if [ "$kip" = "deneme" ]; then
  mkdir -p "$deneme_dizini"
  case "$(cd "$deneme_dizini" && pwd -P)/" in
    "$(cd "$ROOT" && pwd -P)"/*) echo "HATA: deneme anahtarı depo dışında olmalı"; exit 1 ;;
  esac
  if [ ! -f "$deneme_dizini/deneme.jks" ]; then
    (umask 077 && openssl rand -hex 16 | tr -d '\r\n' > "$deneme_dizini/parola") || exit 1
  fi
  ILIM_DENEME_KEYSTORE_PASSWORD="$(cat "$deneme_dizini/parola")" || exit 1
  export ILIM_DENEME_KEYSTORE_PASSWORD
  export ILIM_DENEME_KEY_PASSWORD="$ILIM_DENEME_KEYSTORE_PASSWORD"
  export ILIM_DENEME_KEY_ALIAS=deneme
  if [ ! -f "$deneme_dizini/deneme.jks" ]; then
    "$keytool" -genkeypair -keystore "$(yol "$deneme_dizini/deneme.jks")" -alias deneme \
      -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=$DENEME_IMZA_ADI, O=Yalniz test" \
      -storepass:env ILIM_DENEME_KEYSTORE_PASSWORD -keypass:env ILIM_DENEME_KEY_PASSWORD || exit 1
    echo "Deneme anahtarı üretildi: $deneme_dizini"
  fi
  ILIM_DENEME_KEYSTORE="$(yol "$deneme_dizini/deneme.jks")"
  export ILIM_DENEME_KEYSTORE
  ILIM_BEKLENEN_SHA256="$(sertifika_dokumu "$deneme_dizini/deneme.jks" ILIM_DENEME_KEYSTORE_PASSWORD deneme | parmak_izi)"
  export ILIM_BEKLENEN_SHA256
else
  ILIM_UPLOAD_KEYSTORE="$(yol "$(mutlak "$ILIM_UPLOAD_KEYSTORE")")"
  export ILIM_UPLOAD_KEYSTORE ILIM_UPLOAD_KEY_ALIAS ILIM_UPLOAD_KEY_PASSWORD
fi

if ! tam_ozet "${ILIM_BEKLENEN_SHA256:-}"; then
  echo "HATA: imza sertifikası parmak izi okunamadı"
  exit 1
fi

# --- Ayrı kopya ---
kopya="${ILIM_DERLEME_DIZINI:-$(dirname "$ROOT")/ilim_yolu_derleme}"
isaret=".ilim_derleme_kopyasi"
mkdir -p "$kopya" || exit 1
kopya="$(cd "$kopya" && pwd -P)"
case "$kopya/" in
  "$(cd "$ROOT" && pwd -P)"/*) echo "HATA: derleme kopyası depo dışında olmalı"; exit 1 ;;
esac
if LC_ALL=C grep -q '[^ -~]' <<<"$kopya"; then
  echo "HATA: derleme kopyasının yolu ASCII olmalı (sqlite3 hook): ILIM_DERLEME_DIZINI verin"
  exit 1
fi
if [ ! -f "$kopya/$isaret" ] && [ -n "$(ls -A "$kopya")" ]; then
  echo "HATA: $kopya boş değil ve derleme kopyası değil; dokunulmuyor"
  exit 1
fi
: > "$kopya/$isaret"
echo "== Derleme kopyası: $kopya"
# İzlenen ve yok sayılmayan dosyalar; gizli dosya adları ayrıca dışlanır.
git -C "$ROOT" ls-files -z --cached --others --exclude-standard |
  while IFS= read -r -d '' dosya; do
    case "/$dosya" in
      */key.properties | */.env | */secrets/* | */passwords.yaml) continue ;;
      */.env.example) ;;
      */.env.*) continue ;;
    esac
    if [ -f "$ROOT/$dosya" ]; then printf '%s\n' "$dosya"; fi
  done | LC_ALL=C sort -u > "$gecici/liste" || { echo "HATA: dosya listesi alınamadı"; exit 1; }
[ -s "$gecici/liste" ] || { echo "HATA: dosya listesi boş"; exit 1; }
# Depodan silinen dosyalar kopyadan da silinir.
if [ -f "$kopya/.kopya_listesi" ]; then
  LC_ALL=C comm -23 "$kopya/.kopya_listesi" "$gecici/liste" |
    while IFS= read -r eski; do
      if [ -n "$eski" ]; then rm -f -- "${kopya:?}/${eski:?}"; fi
    done || { echo "HATA: silinen dosyalar kopyadan kaldırılamadı"; exit 1; }
fi
# Önceki koşunun yapay tonları gerçek dosya sayılmasın: kopyalamadan ÖNCE silinir.
rm -f -- "${kopya:?}"/packages/ilim_audio/assets/sounds/*.wav \
  "${kopya:?}"/packages/ilim_audio/assets/sounds/*.mp3
kopyala_dogrula "$ROOT" "$kopya" "$gecici/liste" || exit 1
cp "$gecici/liste" "$kopya/.kopya_listesi"
# Önceki koşunun paketi kalmasın.
rm -f -- "${kopya:?}/apps/ilim_yolu/assets/content/content.db" \
  "${kopya:?}/apps/ilim_yolu/assets/content/manifest.json"

cd "$kopya" || exit 1
echo "== Bağımlılıklar"
flutter pub get --offline >"$gecici/pub.log" 2>&1 || { cat "$gecici/pub.log"; exit 1; }

echo "== İçerik paketi"
if [ "$kip" = "deneme" ]; then
  dart run tools/icerik_cli/bin/icerik_cli.dart build-trial --pack-version "$paket_surumu" \
    --out apps/ilim_yolu/assets/content || exit 1
  dart tool/deneme_sesleri.dart packages/ilim_audio/assets/sounds >"$gecici/ses.log" || exit 1
  ses_ozeti="$(tr -d '\r' <"$gecici/ses.log" | tail -n 1)"
  echo "$ses_ozeti"
  export ILIM_DERLEME=deneme
  tanim=(--dart-define=ILIM_DENEME=true)
else
  dart run tools/icerik_cli/bin/icerik_cli.dart build --release --pack-version "$paket_surumu" \
    --out apps/ilim_yolu/assets/content || exit 1
  ses_ozeti="ses: gerçek 21, yapay 0"
  export ILIM_DERLEME=yayin
  tanim=()
fi

cd "$kopya/apps/ilim_yolu" || exit 1
derle() {
  echo "== flutter build $1 --release ($kip)"
  flutter build "$1" --release -t lib/main_offline.dart ${tanim[@]+"${tanim[@]}"} >"$gecici/$1.log" 2>&1 || {
    tail -n 80 "$gecici/$1.log"
    echo "HATA: $1 derlenemedi"
    exit 1
  }
}
derle apk
derle appbundle
unset ILIM_DERLEME
cd "$ROOT" || exit 1

# Aday geçici klasörde denetlenir; teslim klasörüne yalnız yeşilse taşınır.
aday="$gecici/aday"
mkdir -p "$cikti" "$aday" || exit 1
apk="$aday/ilim_yolu-$kip.apk"
aab="$aday/ilim_yolu-$kip.aab"
cp "$kopya/apps/ilim_yolu/build/app/outputs/flutter-apk/app-release.apk" "$apk" || exit 1
cp "$kopya/apps/ilim_yolu/build/app/outputs/bundle/release/app-release.aab" "$aab" || exit 1

export ILIM_ANDROID_DIZINI="$kopya/apps/ilim_yolu/android"
sonuc=0
bash tool/yayin_denetle.sh "$kip" "$apk" "$aab" || sonuc=1
# Pakete giren her .so bağımlılık raporunda olmalı; alt boyut bütçeleri aşılmamalı.
for f in "$apk" "$aab"; do
  echo "== Bağımlılık raporu: ${f##*/}"
  BAGIMLILIK_APK="$f" bash tool/bagimlilik_kontrol.sh || sonuc=1
done
echo "== Boyut raporu"
bash tool/boyut_rapor.sh "$apk" "$aab" || sonuc=1

# --- Kayıt ---
boyut() { wc -c < "$1" | tr -d ' '; }
{
  echo "kip: $kip"
  if [ "$kip" = "deneme" ]; then echo "YAYINA GİRMEZ: yapay içerik; boyutlar gerçek yayını temsil etmez"; fi
  echo "$ses_ozeti"
  echo "denetim: $([ "$sonuc" -eq 0 ] && echo geçti || echo BAŞARISIZ)"
  echo "içerik paketi sürümü: $paket_surumu"
  echo "tarih: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "commit: $(git -C "$ROOT" rev-parse HEAD)"
  echo "commit edilmemiş dosya: $(git -C "$ROOT" status --porcelain | wc -l | tr -d ' ')"
  echo "flutter: $(flutter --version 2>/dev/null | head -n 1)"
  echo "imza sertifikası SHA-256: ${ILIM_BEKLENEN_SHA256:-}"
  for f in "$apk" "$aab"; do
    echo "${f##*/}: $(boyut "$f") bayt, sha256 $(sha256sum "$f" | cut -d' ' -f1)"
  done
  if bundletool build-apks "--bundle=$(yol "$aab")" "--output=$(yol "$gecici/boyut.apks")" \
    "--aapt2=$(yol "$(build_araci aapt2)")" >/dev/null 2>&1; then
    echo "cihaza indirme tahmini (bundletool, bayt):"
    bundletool get-size total "--apks=$(yol "$gecici/boyut.apks")" --dimensions=ABI | tr -d '\r' | sed 's/^/  /'
  fi
} | tee "$aday/kayit.txt" || sonuc=1

if ! teslim_et "$aday" "$cikti" "$kip" "$sonuc"; then
  sonuc=1
  echo "Reddedilen paket teslim klasörüne konmadı: $cikti"
fi
if [ "$sonuc" -eq 0 ]; then
  echo "Çıktı: $cikti"
  echo "yayin_derle ($kip): YEŞİL"
else
  echo "yayin_derle ($kip): BAŞARISIZ"
fi
exit "$sonuc"
