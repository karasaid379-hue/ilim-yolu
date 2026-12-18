#!/usr/bin/env bash
# Birleşik (eklenti manifestleri dahil) release manifestinde INTERNET ve
# RECORD_AUDIO izinlerinin bulunmadığını denetler (Dal 1 yayın yapısı, ADR 0016
# ve ADR 0018). Kaynak manifestleri tool/sinir_kontrol.sh denetler; bu betik,
# eklentilerin (flutter_soloud, flutter_tts, audio_session ...) manifestleriyle
# birleşmiş SON sonucu denetler.
#
# Kullanım:
#   bash tool/manifest_kontrol.sh
#
# Ortam değişkenleri:
#   KAPI_MANIFEST=1   Zorunlu çalıştır: Android SDK yoksa ya da derleme
#                     başarısızsa HATA (çıkış 1).
#   KAPI_MANIFEST=0   Hiç çalıştırma ("atlandı", çıkış 3).
#   (boş)             Android SDK varsa çalıştır; yoksa "atlandı" yaz ve çıkış 3.
#   MANIFEST_DOSYASI  Derleme yapmadan bu birleşik manifest dosyasını denetle
#                     (öz test için; SDK gerekmez).
#
# Çıkış kodları: 0 temiz, 1 ihlal ya da üretim hatası, 3 atlandı.
# tool/kapi.sh 3'ü "atlandı" olarak gösterir. Tam release APK'sı derlenmez (çok
# yavaş); yalnız birleşik manifest üretilir (bkz. aşağıdaki açıklama).
set -u
BETIK_DIZINI="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$BETIK_DIZINI")"
APP="$ROOT/apps/ilim_yolu"
YASAK_IZINLER="android.permission.INTERNET android.permission.RECORD_AUDIO"

# XML'i tek satıra indirir ve yorumları atar (tool/sinir_kontrol.sh ile aynı).
xml_duz() {
  tr '\r\n' '  ' < "$1" | awk '{
    s = $0; out = ""
    while ((i = index(s, "<!--")) > 0) {
      out = out substr(s, 1, i - 1); s = substr(s, i + 4)
      j = index(s, "-->")
      if (j == 0) { s = ""; break }
      s = substr(s, j + 3)
    }
    print out s
  }'
}

# $1: birleşik manifest dosyası. İstenen izinleri yazar; yasak izin varsa 1 döner.
manifest_denetle() {
  local manifest="$1" duz istenen izin hata=0
  if [ ! -s "$manifest" ]; then
    echo "HATA: birleşik manifest okunamadı: $manifest"
    return 1
  fi
  duz="$(xml_duz "$manifest")"
  # tools:node="remove" izni birleşik manifestten siler; ihlal değildir.
  istenen="$(printf '%s\n' "$duz" \
    | grep -oE "<uses-permission[^>]*>" \
    | grep -vE "tools:node[[:space:]]*=[[:space:]]*[\"']remove[\"']" \
    | grep -oE "android:name[[:space:]]*=[[:space:]]*[\"'][^\"']*[\"']" \
    | sed -E "s/^android:name[[:space:]]*=[[:space:]]*[\"']([^\"']*)[\"']$/\1/" \
    | sort -u)"
  for izin in $istenen; do
    for y in $YASAK_IZINLER; do
      if [ "$izin" = "$y" ]; then
        echo "HATA: birleşik release manifesti ${izin#android.permission.} izni istiyor (Dal 1 yayın yapısında yasak)"
        hata=1
      fi
    done
  done
  if [ "$hata" -eq 0 ]; then
    echo "Birleşik release manifesti: INTERNET ve RECORD_AUDIO yok"
    if [ -n "$istenen" ]; then
      echo "İstenen izinler (bilgi):"
      printf '  %s\n' $istenen
    else
      echo "İstenen izin yok"
    fi
  fi
  return "$hata"
}

if [ -n "${MANIFEST_DOSYASI:-}" ]; then
  manifest_denetle "$MANIFEST_DOSYASI"
  exit $?
fi

mod="${KAPI_MANIFEST:-}"
if [ "$mod" = "0" ]; then
  echo "Birleşik manifest denetimi atlandı (KAPI_MANIFEST=0)"
  exit 3
fi

# Android SDK var mı: ortam değişkenleri ya da Flutter'ın bildirdiği yol.
android_sdk_var_mi() {
  local d yol
  for d in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}"; do
    if [ -n "$d" ] && [ -d "$d" ]; then return 0; fi
  done
  command -v flutter >/dev/null 2>&1 || return 1
  yol="$(flutter config --machine 2>/dev/null | tr -d '\r' \
    | grep -oE '"android-sdk"[[:space:]]*:[[:space:]]*"[^"]*"' \
    | sed -E 's/^"android-sdk"[[:space:]]*:[[:space:]]*"(.*)"$/\1/; s/\\\\/\\/g')"
  [ -n "$yol" ] || return 1
  if command -v cygpath >/dev/null 2>&1; then
    yol="$(cygpath -u "$yol" 2>/dev/null || printf '%s' "$yol")"
  fi
  [ -d "$yol" ]
}

if [ "$mod" != "1" ] && ! android_sdk_var_mi; then
  echo "Birleşik manifest denetimi atlandı: Android SDK bulunamadı (zorlamak için KAPI_MANIFEST=1)"
  exit 3
fi
if [ "$mod" = "1" ] && ! android_sdk_var_mi; then
  echo "HATA: KAPI_MANIFEST=1 ama Android SDK bulunamadı"
  exit 1
fi

# Birleşik manifesti yalnız manifest birleştirme görevini çalıştırarak üretir.
# Tam `flutter build apk --release` soğuk durumda 10 dakikayı aşar (flutter_soloud
# yerel C++ kodunu her ABI için derler); manifest birleştirme yalnız manifestlere
# bağlıdır, derleme hedefinden (lib/main_offline.dart) bağımsızdır ve 10–40 sn sürer.
echo "Birleşik release manifesti üretiliyor (Gradle :app:processReleaseManifest) ..."
if ! (cd "$APP" && flutter pub get >/dev/null); then
  echo "HATA: flutter pub get başarısız (eklenti listesi güncellenemedi)"
  exit 1
fi
if [ -z "${JAVA_HOME:-}" ]; then
  jdk="$(flutter config --machine 2>/dev/null | tr -d '\r' \
    | grep -oE '"jdk-dir"[[:space:]]*:[[:space:]]*"[^"]*"' \
    | sed -E 's/^"jdk-dir"[[:space:]]*:[[:space:]]*"(.*)"$/\1/; s/\\\\/\\/g')"
  [ -n "$jdk" ] && export JAVA_HOME="$jdk"
fi
# gradlew ve gradle-wrapper.jar Flutter'ın ürettiği dosyalardır (android/.gitignore
# bunları yok sayar); temiz bir klonda (CI) yoktur. `--config-only` APK derlemeden
# yalnızca bu yapılandırma dosyalarını üretir.
if [ ! -f "$APP/android/gradlew" ] || [ ! -f "$APP/android/gradle/wrapper/gradle-wrapper.jar" ]; then
  if ! (cd "$APP" && flutter build apk --config-only --release -t lib/main_offline.dart >/dev/null 2>&1); then
    echo "HATA: Gradle sarmalayıcısı üretilemedi (flutter build apk --config-only başarısız)"
    exit 1
  fi
fi
case "$(uname -s 2>/dev/null)" in
  MINGW* | MSYS* | CYGWIN*) gradlew="./gradlew.bat" ;;
  *) gradlew="sh ./gradlew" ;;
esac
gunluk="$(mktemp)"
# shellcheck disable=SC2086
if ! (cd "$APP/android" && $gradlew :app:processReleaseManifest -q >"$gunluk" 2>&1); then
  cat "$gunluk"
  rm -f -- "$gunluk"
  echo "HATA: birleşik manifest üretilemedi (Gradle başarısız)"
  exit 1
fi
rm -f -- "$gunluk"

# AGP sürümüne göre yol değişebilir: önce bilinen yol, sonra arama.
birlesik="$APP/build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml"
if [ ! -s "$birlesik" ]; then
  birlesik="$(find "$APP/build/app/intermediates/merged_manifests/release" -name AndroidManifest.xml 2>/dev/null | head -n 1)"
fi
manifest_denetle "${birlesik:-$APP/build/app/intermediates/merged_manifests/release/AndroidManifest.xml}"
exit $?
