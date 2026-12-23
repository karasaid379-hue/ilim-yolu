# Android araçlarını bulan ortak işlevler (yayın betikleri `source` eder).
# ILIM_ANDROID_DIZINI: Gradle projesi (varsayılan apps/ilim_yolu/android);
# tool/yayin_derle.sh ayrı kopyadakini verir.

# Windows araçlarına verilecek yol.
yol() {
  if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else printf '%s' "$1"; fi
}

_flutter_ayari() {
  flutter config --machine 2>/dev/null | tr -d '\r' \
    | grep -oE "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" \
    | sed -E "s/^\"$1\"[[:space:]]*:[[:space:]]*\"(.*)\"$/\1/; s/\\\\\\\\/\\//g"
}

# ANDROID_SDK (POSIX yol) ve JAVA_HOME. Bulunamazsa 1.
android_araclari_kur() {
  local d="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
  [ -n "$d" ] || d="$(_flutter_ayari android-sdk)"
  if [ -n "$d" ] && command -v cygpath >/dev/null 2>&1; then d="$(cygpath -u "$d")"; fi
  if [ -z "$d" ] || [ ! -d "$d" ]; then
    echo "HATA: Android SDK bulunamadı"
    return 1
  fi
  ANDROID_SDK="$d"
  if [ -z "${JAVA_HOME:-}" ]; then
    JAVA_HOME="$(_flutter_ayari jdk-dir)"
  fi
  if [ -z "$JAVA_HOME" ] && command -v java >/dev/null 2>&1; then
    JAVA_HOME="$(dirname "$(dirname "$(command -v java)")")"
  fi
  if [ -z "$JAVA_HOME" ]; then
    echo "HATA: JDK bulunamadı (JAVA_HOME)"
    return 1
  fi
  export JAVA_HOME
}

# $1: build-tools aracı (zipalign, apksigner, aapt2).
build_araci() {
  local surum aday
  surum="$(ls "$ANDROID_SDK/build-tools" 2>/dev/null | sort -V | tail -n 1)"
  for aday in "$ANDROID_SDK/build-tools/$surum/$1"{,.exe,.bat}; do
    [ -f "$aday" ] && { printf '%s' "$aday"; return 0; }
  done
  echo "HATA: build-tools aracı yok: $1" >&2
  return 1
}

java_araci() {
  local aday
  for aday in "$JAVA_HOME/bin/$1"{,.exe}; do
    [ -f "$aday" ] && { printf '%s' "$aday"; return 0; }
  done
  echo "HATA: JDK aracı yok: $1" >&2
  return 1
}

# AGP'nin kullandığı (Gradle önbelleğindeki) bundletool'u çalıştırır; indirme yok.
bundletool() {
  if [ -z "${BUNDLETOOL_CP:-}" ]; then
    local proje="${ILIM_ANDROID_DIZINI:-$ARACLAR_KOK/apps/ilim_yolu/android}"
    local liste gradlew
    if [ ! -f "$proje/gradlew" ]; then
      echo "HATA: $proje/gradlew yok (önce bir Android derlemesi gerekir)" >&2
      return 1
    fi
    liste="$(mktemp)"
    case "$(uname -s 2>/dev/null)" in
      MINGW* | MSYS* | CYGWIN*) gradlew="./gradlew.bat" ;;
      *) gradlew="sh ./gradlew" ;;
    esac
    # shellcheck disable=SC2086
    if ! (cd "$proje" && env -u ILIM_DERLEME $gradlew :app:ilimBundletoolSinifYolu \
      --offline -q "-PilimCikti=$(yol "$liste")") >&2; then
      rm -f -- "${liste:?}"
      echo "HATA: bundletool Gradle önbelleğinden çözülemedi (AGP önbelleğinde yok mu?)" >&2
      return 1
    fi
    local ayirac=':'
    command -v cygpath >/dev/null 2>&1 && ayirac=';'
    BUNDLETOOL_CP="$(tr -d '\r' < "$liste" | paste -sd "$ayirac" -)"
    rm -f -- "${liste:?}"
    export BUNDLETOOL_CP
  fi
  "$(java_araci java)" -cp "$BUNDLETOOL_CP" com.android.tools.build.bundletool.BundleToolMain "$@"
}
