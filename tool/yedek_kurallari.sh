# Android yedek kuralları (A7). Kaynak olarak yüklenir; tool/sinir_kontrol.sh
# (kaynak manifest) ve tool/manifest_kontrol.sh (birleşik manifest) kullanır.
# Öz testi: tool/test/sinir_kontrol_test.sh.
#
# Profil ve tur verisi ne buluta yedeklenir ne cihazdan cihaza aktarılır:
# üç manifest ayarı ve kural dosyasında iki bölümün bütün dışlamaları gerekir.

YEDEK_ALANLARI="root file database sharedpref external device_root device_file device_database device_sharedpref"

# $1: tek satıra indirilmiş, yorumsuz manifest; $2: hata iletisindeki ad.
# Eksik ayar varsa iletileri yazar ve 1 döner.
yedek_manifest_denetle() {
  local uygulama ayar hata=0
  uygulama="$(printf '%s\n' "$1" | grep -oE "<application[^>]*>" | head -n 1)"
  for ayar in 'android:allowBackup="false"' 'android:fullBackupContent="false"' \
    'android:dataExtractionRules="@xml/data_extraction_rules"'; do
    if ! printf '%s\n' "$uygulama" | tr "'" '"' \
      | grep -qE "(^|[[:space:]])${ayar/=/[[:space:]]*=[[:space:]]*}([[:space:]/>]|$)"; then
      echo "HATA: $2 application öğesinde $ayar yok"
      hata=1
    fi
  done
  return "$hata"
}

# $1: tek satıra indirilmiş, yorumsuz data_extraction_rules.xml.
yedek_kural_denetle() {
  local duz bolum govde alan hata=0
  duz="$(printf '%s' "$1" | tr "'" '"')"
  if printf '%s\n' "$duz" | grep -qE "<include([[:space:]/>])"; then
    echo "HATA: data_extraction_rules.xml <include> içeremez"
    hata=1
  fi
  for bolum in cloud-backup device-transfer; do
    govde="$(printf '%s\n' "$duz" \
      | sed -nE "s/.*<${bolum}([[:space:]][^>]*)?>(.*)<\/${bolum}>.*/\2/p")"
    for alan in $YEDEK_ALANLARI; do
      if ! printf '%s\n' "$govde" | grep -oE "<exclude[^>]*>" \
        | grep -E "domain[[:space:]]*=[[:space:]]*\"${alan}\"" \
        | grep -qE "path[[:space:]]*=[[:space:]]*\"\.\""; then
        echo "HATA: data_extraction_rules.xml $bolum altında $alan dışlaması yok"
        hata=1
      fi
    done
  done
  return "$hata"
}
