#!/usr/bin/env bash
# tool/manifest_kontrol.sh öz testi: hedef/en düşük API, debuggable,
# pageSizeCompat, izin tablosu ve birleştirme raporu (yedek ayarları ve temel
# izin yasakları tool/test/sinir_kontrol_test.sh içindedir). SDK gerekmez.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/manifest_kontrol.sh"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/manifest_oz.XXXXXX")" || exit 1
temizle() {
  case "$kok" in
    "$GECICI_TABAN"/manifest_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0

# yaz <hedef> <en düşük> <application ek özniteliği> [ek satırlar...]
yaz() {
  local hedef="$1" en_az="$2" ek="$3"
  shift 3
  printf '%s\n' \
    '<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="a.b.deneme">' \
    "<uses-sdk android:minSdkVersion=\"$en_az\" android:targetSdkVersion=\"$hedef\"/>" \
    "$@" \
    "<application android:allowBackup=\"false\" android:fullBackupContent=\"false\" android:dataExtractionRules=\"@xml/data_extraction_rules\" $ek/>" \
    '</manifest>' > "$kok/m.xml"
}

izin() { printf '<uses-permission android:name="%s"/>' "$1"; }

bekle() {
  local beklenen="$1" ad="$2" aranan="$3" cikti durum
  shift 3
  cikti="$(env MANIFEST_DOSYASI="$kok/m.xml" "$@" bash "$BETIK" 2>&1)"
  durum=$?
  if [ "$durum" -eq "$beklenen" ] && printf '%s' "$cikti" | grep -qF -- "$aranan"; then
    echo "ok   $ad"
  else
    echo "FAIL $ad (çıkış $durum, beklenen $beklenen, aranan: $aranan)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

yaz 36 24 "" "$(izin a.b.deneme.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION)"
bekle 0 "temiz manifest, soneki kimliğe uyan iç izin" "hepsi tabloda izinli"
bekle 0 "en düşük API ayrı satırda" "En düşük API: 24"

yaz 37 24 ""
bekle 0 "hedef API 37 kabul" "Hedef API: 37"
yaz 35 24 ""
bekle 1 "hedef API 35" "hedef API 35; en az 36"
yaz CANARY 24 ""
bekle 1 "hedef API sayı değil" "hedef API CANARY; en az 36"
yaz "" 24 ""
bekle 1 "hedef API boş" "hedef API yok; en az 36"
yaz 36 CANARY ""
bekle 1 "en düşük API sayı değil" "en düşük API CANARY; 24 olmalı"
yaz 36 "" ""
bekle 1 "en düşük API boş" "en düşük API yok; 24 olmalı"
yaz 36 23 ""
bekle 1 "en düşük API 23" "en düşük API 23; 24 olmalı"
yaz 36 26 ""
bekle 1 "en düşük API yükseltilmiş" "kullanıcı kararıdır"
yaz 36 24 'android:debuggable="true"'
bekle 1 "debuggable" "debuggable=true"
yaz 36 24 'android:pageSizeCompat="enabled"'
bekle 1 "pageSizeCompat" "pageSizeCompat var"

yaz 36 24 "" "$(izin android.permission.VIBRATE)"
bekle 1 "tabloda olmayan izin" "tabloda yok, ayrı onay ister: android.permission.VIBRATE"
yaz 36 24 "" "$(izin a.b.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION)"
bekle 1 "başka kimliğin iç izni" "tabloda yok"
yaz 36 24 "" "$(izin com.google.android.gms.permission.AD_ID)"
bekle 1 "AD_ID yasak" "AD_ID izni istiyor"

cat > "$kok/rapor.txt" <<'RAPOR'
uses-permission#android.permission.WAKE_LOCK
ADDED from [ornek.kutuphane:reklam:1.0.0] /x/AndroidManifest.xml:5:5-68
	android:name
		ADDED from [ornek.kutuphane:reklam:1.0.0] /x/AndroidManifest.xml:5:22-65
RAPOR
yaz 36 24 "" "$(izin android.permission.WAKE_LOCK)"
bekle 1 "bilinmeyen iznin kaynağı yazılır" "ornek.kutuphane:reklam:1.0.0" BLAME_RAPORU="$kok/rapor.txt"

yaz 36 24 ""
printf 'targetSdk = flutter.targetSdkVersion\nminSdk = 24\n' > "$kok/build.gradle.kts"
bekle 1 "hedef API açık sabit değil" "açık sabit yok: targetSdk = 36" GRADLE_DOSYASI="$kok/build.gradle.kts"
printf '  targetSdk = 36\n  minSdk = flutter.minSdkVersion\n' > "$kok/build.gradle.kts"
bekle 1 "en düşük API açık sabit değil" "açık sabit yok: minSdk = 24" GRADLE_DOSYASI="$kok/build.gradle.kts"

if [ "$basarisiz" -eq 0 ]; then
  echo "Manifest öz testi: geçti"
else
  echo "Manifest öz testi: BAŞARISIZ"
fi
exit "$basarisiz"
