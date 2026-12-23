# Yayın politikası kuralları (A7). tool/yayin_derle.sh ve tool/yayin_denetle.sh
# `source` eder; öz testi tool/test/yayin_test.sh. Her işlev ihlalde HATA
# satırı yazıp 1 döner.

UYGULAMA_KIMLIGI="org.ilimyolu.ilim_yolu"
DENEME_KIMLIGI="$UYGULAMA_KIMLIGI.deneme"
DENEME_IMZA_ADI="Ilim Yolu Deneme"
DENEME_ISARETI="ILIM_DENEME_YAPISI"
# Yayın ikilisinde bulunmaması gerekenler: Dal 2 kodu, galeri, geliştirici
# belirteci.
YASAK_IZLER="ilim_online /galeri GalleryScreen ASSISTANT_DEV_ACCESS_TOKEN"
# Tarama boşa geçmesin: ikilide mutlaka bulunan metin.
OLUMLU_IZ="package:ilim_features"

# $1: kip (deneme|gercek), $2: uygulama kimliği.
kimlik_denetle() {
  local beklenen="$UYGULAMA_KIMLIGI"
  [ "$1" = "deneme" ] && beklenen="$DENEME_KIMLIGI"
  if [ "$2" != "$beklenen" ]; then
    echo "HATA: uygulama kimliği ${2:-okunamadı}; $1 kipinde $beklenen olmalı"
    return 1
  fi
}

# $1: kip, $2: sertifika dökümü (apksigner --print-certs ya da keytool).
imza_denetle() {
  if ! printf '%s' "$2" | grep -q "CN="; then
    echo "HATA: imza sertifikası okunamadı"
    return 1
  fi
  if printf '%s' "$2" | grep -q "CN=Android Debug"; then
    echo "HATA: debug imzası ($1 kipinde yasak)"
    return 1
  fi
  if printf '%s' "$2" | grep -qF "CN=$DENEME_IMZA_ADI"; then
    [ "$1" = "deneme" ] && return 0
    echo "HATA: test (deneme) imzası gerçek yayında yasak"
    return 1
  fi
  if [ "$1" = "deneme" ]; then
    echo "HATA: deneme kipi ayrı test anahtarıyla imzalanmalı"
    return 1
  fi
}

# $1: kip, $2: APK/AAB'nin açıldığı klasör.
ikili_tara() {
  local kip="$1" kok="$2" hata=0 ikili iz adet=0
  while IFS= read -r ikili; do
    adet=$((adet + 1))
    if ! grep -aqF -- "$OLUMLU_IZ" "$ikili"; then
      echo "HATA: ${ikili#"$kok"/} içinde '$OLUMLU_IZ' yok; tarama güvenilmez"
      hata=1
    fi
    for iz in $YASAK_IZLER; do
      if grep -aqF -- "$iz" "$ikili"; then
        echo "HATA: ${ikili#"$kok"/} içinde yasak iz: $iz"
        hata=1
      fi
    done
    if grep -aqF -- "$DENEME_ISARETI" "$ikili"; then
      if [ "$kip" = "gercek" ]; then
        echo "HATA: ${ikili#"$kok"/} deneme paketini kabul ediyor ($DENEME_ISARETI)"
        hata=1
      fi
    elif [ "$kip" = "deneme" ]; then
      echo "HATA: ${ikili#"$kok"/} içinde deneme işareti yok"
      hata=1
    fi
  done < <(find "$kok" -name libapp.so | sort)
  if [ "$adet" -eq 0 ]; then
    echo "HATA: libapp.so yok (debug yapısı mı?)"
    hata=1
  fi
  # Debug (JIT) yapısının varlıkları.
  if [ -n "$(find "$kok" \( -name kernel_blob.bin -o -name vm_snapshot_data -o -name isolate_snapshot_data \) | head -n 1)" ]; then
    echo "HATA: debug (kernel) varlıkları pakette"
    hata=1
  fi
  # Dal 2 sınıfı ya da varlığı (dex, AssetManifest).
  if grep -rlaF "ilim_online" "$kok" >/dev/null 2>&1; then
    echo "HATA: pakette ilim_online izi:"
    grep -rlaF "ilim_online" "$kok" | sed "s#^$kok/#  #" | head -n 5
    hata=1
  fi
  return "$hata"
}

# $1: sertifika SHA-256 özeti; tam 64 onaltılık hane olmalı.
tam_ozet() { [[ "${1:-}" =~ ^[0-9a-f]{64}$ ]]; }

# $1: kip, $2: paketin sertifika özeti, $3: beklenen özet. Gerçek yayında
# beklenen özet zorunludur; verilmişse iki kipte de eşleşmelidir.
beklenen_imza_denetle() {
  if ! tam_ozet "${3:-}"; then
    if [ "$1" = "gercek" ] || [ -n "${3:-}" ]; then
      echo "HATA: beklenen sertifika özeti (ILIM_BEKLENEN_SHA256) 64 onaltılık hane değil"
      return 1
    fi
  elif [ "${2:-}" != "$3" ]; then
    echo "HATA: imza, verilen anahtarın sertifikasıyla eşleşmiyor"
    return 1
  fi
}

# $1: depo. Gerçek yayın yalnız temiz ağaçtan derlenir (commit = paket).
agac_temiz() {
  local durum
  if ! durum="$(git -C "$1" status --porcelain 2>&1)"; then
    echo "HATA: çalışma ağacının durumu okunamadı"
    return 1
  fi
  if [ -n "$durum" ]; then
    echo "HATA: çalışma ağacı temiz değil ($(printf '%s\n' "$durum" | wc -l | tr -d ' ') dosya); önce commit edin"
    return 1
  fi
}

# $1: kaynak kök, $2: hedef kök, $3: satır satır göreli dosya listesi.
# Kopyalar ve her dosyanın özetini karşılaştırır: okunamayan (kilitli) ya da
# kopyada eski kalan dosya derlemeyi durdurur.
kopyala_dogrula() {
  local kaynak="$1" hedef="$2" liste="$3" ozetler sonuc=0
  if ! (set -o pipefail; tar -C "$kaynak" -cf - -T "$liste" | tar -C "$hedef" -xf -); then
    echo "HATA: kopyalanamadı"
    return 1
  fi
  ozetler="$(mktemp)" || return 1
  if ! { (set -o pipefail; cd "$kaynak" && tr '\n' '\0' <"$liste" | xargs -0 sha256sum --) >"$ozetler" &&
    (cd "$hedef" && sha256sum --quiet -c "$ozetler" >/dev/null 2>&1); }; then
    echo "HATA: derleme kopyası çalışma ağacıyla aynı değil"
    sonuc=1
  fi
  rm -f -- "${ozetler:?}"
  return "$sonuc"
}

# Teslim klasöründe yalnız bu betiğin adıyla bilinen çıktıları kaldırır.
# $1: klasör, $2: kip.
teslim_temizle() {
  rm -f -- "${1:?}/ilim_yolu-${2:?}.apk" "${1:?}/ilim_yolu-${2:?}.aab" "${1:?}/kayit.txt"
}

# $1: aday klasörü, $2: teslim klasörü, $3: kip, $4: denetim sonucu (0 yeşil).
# Yalnız yeşil aday son adına taşınır.
teslim_et() {
  local ad
  teslim_temizle "$2" "$3"
  [ "$4" -eq 0 ] || return 1
  for ad in "ilim_yolu-$3.apk" "ilim_yolu-$3.aab" kayit.txt; do
    mv -- "$1/$ad" "$2/$ad" || { teslim_temizle "$2" "$3"; return 1; }
  done
}
