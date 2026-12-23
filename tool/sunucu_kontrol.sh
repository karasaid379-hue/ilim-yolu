#!/usr/bin/env bash
# İlim Yolu sunucu kapısı (Dal 2, B0). Beş adım, ilk hatada durur ve 1 ile çıkar:
#   (a) Sürüm tutarlılığı: bütün serverpod* bağımlılıkları tam aynı sürümde.
#   (b) Üretilen kod güncel mi (serverpod generate öncesi/sonrası özet karşılaştırması)
#       ve en son göçte app_version_policy tohum satırı var mı.
#   (c) backend: dart pub get, dart analyze, dart test (unit + integration, gömülü PG).
#   (d) Sıfırdan göç iki ayrı boş kümede, ikinci koşu aynı kümede.
#   (e) Duman testi: sunucu başlar, /livez /readyz /startupz 200 ve boş gövde, POST /version,
#       B5 Rehber ucu ve B6 avatar ucu (sahte sağlayıcı; politika → onay → öneri → geri
#       çekme → aynı yetkiyle ret) ve stdout/stderr sızıntı denetimi.
#
# Gömülü PostgreSQL'i yalnız bu betik başlatır ve (trap EXIT içinde) yalnız kendi
# başlattığını durdurur; kendi dataPath'lerine pg_ctl stop -m fast uygular.
#
# Eşzamanlı koşu: betik başında atomik bir kilit alır (mkdir
# backend/ilim_server/.serverpod/.sunucu_kontrol.lock, içinde pid). Kilit başka canlı bir
# koşudaysa betik "başka bir sunucu_kontrol koşusu sürüyor" diyerek 1 ile çıkar; sahibi
# ölmüş (bayat) kilit kaldırılır. Kilit trap EXIT içinde en son bırakılır. Kilit sayesinde
# betik, ortak test kümesini (.serverpod/test/pgdata) aynı anda yalnız bir koşunun
# başlatıp durdurmasını garanti eder.
#
# Ortam:
#  - SERVERPOD_PG_CACHE_DIR ASCII bir klasör olmalı (Windows'ta kullanıcı yolunda İ gibi
#    harf varsa zorunlu; öneri C:\serverpod-pg).
#  - serverpod CLI (4.2.0) yoksa (a)'nın CLI sürümü ve (b)'nin üretim karşılaştırması
#    "atlandı" yazar. Windows'ta CLI için C:\pub-cache\bin PATH'te olmalı.
#  - Gizli değerler: SERVERPOD_DATABASE_PASSWORD boşsa ve config/passwords.yaml yoksa
#    betik geçici rastgele değerler üretir; hiçbir yere yazmaz ve yazdırmaz.
#    SUNUCU_KONTROL_GECICI_GIZLI=1 verilirse (passwords.yaml olsa da) boş olan değerler
#    yine geçici üretilir: CI'daki "passwords.yaml yok" yolunu yerelde sınamak içindir.
#    Ortam değişkeni passwords.yaml'ın üstüne yazılır; dosyaya dokunulmaz.
#    Kalıcı test kümesi (.serverpod/test/pgdata) ile uyuşmazlık olmaz: initdb yerel
#    (UDS) bağlantıyı trust, TCP'yi scram-sha-256 yapar ve serverpod_embedded_postgres
#    4.2.0 var olan kümede her açılışta (postgres --single ile) süper kullanıcı parolasını
#    o koşunun parolasına yeniden yazar; testler zaten UDS (trust) kullanır.
#
# Duman testi kipi: `--mode test`. Gerekçe: test.yaml'ın kendi veri klasörü ve
# port 0 varsayılanı var; geliştirme verisine (.serverpod/development) ve 8080/8081/8090
# portlarına dokunmaz. Portlar SERVERPOD_API_SERVER_PORT ile boş bir portla geçersiz kılınır.
#
# Windows (Git Bash) ve Linux için çalışır. Tek başına çalıştırılabilir:
#   bash tool/sunucu_kontrol.sh
set -euo pipefail

KOK="$(cd "$(dirname "$0")/.." && pwd)"
BACKEND="$KOK/backend"
SUNUCU="$BACKEND/ilim_server"
BASLANGIC=$SECONDS

case "$(uname -s 2>/dev/null)" in
  MINGW* | MSYS* | CYGWIN*) WINDOWS=1 ;;
  *) WINDOWS=0 ;;
esac

GECICI=""
SUNUCU_PID=""
PG_DIZINLERI=()   # yalnız bu betiğin başlattığı gömülü PG'lerin pgdata klasörleri (mutlak)
SILINECEK=()      # betiğin oluşturduğu geçici küme klasörleri (mutlak)
KULLANILAN_PORTLAR=" "
PG_ONBELLEK=""    # pg_ctl aramak için (POSIX biçimi)
KILIT="$SUNUCU/.serverpod/.sunucu_kontrol.lock"
KILIT_BENIM=0     # kilidi bu süreç aldıysa 1

# ---------------------------------------------------------------- yardımcılar

baslik() { echo; echo "== Sunucu kontrolü: $1"; }
bilgi() { echo "   $*"; }
hata() { echo "HATA: $*" >&2; exit 1; }

yol_posix() { if command -v cygpath >/dev/null 2>&1; then cygpath -u "$1"; else printf '%s' "$1"; fi; }
yol_yerel() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else printf '%s' "$1"; fi; }

ascii_mi() { ! printf '%s' "$1" | LC_ALL=C grep -q '[^ -~]'; }

rastgele() {
  if command -v openssl >/dev/null 2>&1; then
    openssl rand -hex 24
  else
    od -An -N24 -tx1 /dev/urandom | tr -d ' \n'
  fi
}

# GitHub Actions'ta üretilen değer, loga düşerse maskelensin (değer yazdırılmaz; runner
# ::add-mask:: komutunu yutar). Başka ortamda hiçbir şey yapmaz.
maskele() {
  if [ "${GITHUB_ACTIONS:-}" = "true" ]; then echo "::add-mask::$1"; fi
}

# Boş bir TCP portu: 127.0.0.1'e bağlantı reddedilirse boştur (/dev/tcp, bash).
# Sonuç BOS_PORT değişkenine yazılır ($(...) içinde çağrılmaz; aynı portu iki kez vermemek için).
BOS_PORT=""
bos_port() {
  local deneme port
  for deneme in $(seq 1 200); do
    port=$((20000 + RANDOM % 20000))
    case "$KULLANILAN_PORTLAR" in *" $port "*) continue ;; esac
    if ! (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null; then
      KULLANILAN_PORTLAR="$KULLANILAN_PORTLAR$port "
      BOS_PORT="$port"
      return 0
    fi
  done
  return 1
}

serverpod_komutu() {
  local ad dizin
  for ad in serverpod serverpod.bat; do
    if command -v "$ad" >/dev/null 2>&1; then printf '%s' "$ad"; return 0; fi
  done
  dizin="${PUB_CACHE:-$HOME/.pub-cache}"
  [ "$WINDOWS" = 1 ] && dizin="$(yol_posix "$dizin")"
  for ad in serverpod serverpod.bat; do
    if [ -f "$dizin/bin/$ad" ]; then printf '%s' "$dizin/bin/$ad"; return 0; fi
  done
  return 1
}

# pgdata klasörünün PG sürümüne uyan pg_ctl yolunu bulur (platform adı sabit değildir).
pg_ctl_bul() {
  local pgdata="$1" major="" f surum ilk=""
  [ -f "$pgdata/PG_VERSION" ] && major="$(tr -d '\r\n ' < "$pgdata/PG_VERSION")"
  for f in "$PG_ONBELLEK"/*/*/bin/pg_ctl "$PG_ONBELLEK"/*/*/bin/pg_ctl.exe; do
    [ -f "$f" ] || continue
    [ -n "$ilk" ] || ilk="$f"
    surum="${f#"$PG_ONBELLEK"/}"; surum="${surum%%/*}"
    if [ -n "$major" ]; then
      case "$surum" in "$major".* | "$major") printf '%s' "$f"; return 0 ;; esac
    fi
  done
  [ -n "$ilk" ] || return 1
  printf '%s' "$ilk"
}

# Kendi başlattığımız gömülü PG'yi durdurur (başka sürece dokunmaz).
pg_durdur() {
  local pgdata="$1" ctl
  [ -f "$pgdata/postmaster.pid" ] || return 0
  ctl="$(pg_ctl_bul "$pgdata")" || { echo "UYARI: pg_ctl bulunamadı; $pgdata durdurulamadı" >&2; return 0; }
  "$ctl" stop -D "$(yol_yerel "$pgdata")" -m fast -w -t 30 >/dev/null 2>&1 || true
}

pg_kapali_mi() { [ ! -f "$1/postmaster.pid" ]; }

# pgdata için bir postmaster gerçekten çalışıyor mu (pid dosyası bayat olabilir).
pg_calisiyor_mu() {
  local ctl
  [ -f "$1/postmaster.pid" ] || return 1
  ctl="$(pg_ctl_bul "$1")" || return 1
  "$ctl" status -D "$(yol_yerel "$1")" >/dev/null 2>&1
}

# Betiğin sahip olduğu geçici küme klasörünü siler. Kesin izin listesi: yalnız bu betiğin
# kendi oluşturduğu üç klasör; ".." içeren yol her koşulda reddedilir.
kume_sil() {
  local d="$1" deneme
  case "$d" in *..*) echo "UYARI: '..' içeren yol silinmedi: $d" >&2; return 0 ;; esac
  case "$d" in
    "$SUNUCU/.serverpod/migcheck-a" | "$SUNUCU/.serverpod/migcheck-b" | "$SUNUCU/.serverpod/smoke") ;;
    *) echo "UYARI: izin listesinde olmayan yol silinmedi: $d" >&2; return 0 ;;
  esac
  [ -d "$d" ] || return 0
  for deneme in 1 2 3 4 5; do
    if rm -r -- "$d" 2>/dev/null; then return 0; fi
    sleep 1
  done
  echo "UYARI: $d silinemedi" >&2
}

sunucuyu_durdur() {
  local winpid
  [ -n "$SUNUCU_PID" ] || return 0
  if [ "$WINDOWS" = 1 ]; then
    # Yalnız kendi başlattığımız sürecin ağacı (dart.bat/cmd, dart VM, gömülü PG çocukları).
    # Windows PID'i öldürme anında okunur (başlatma anında /proc henüz hazır olmayabilir).
    winpid="$(cat "/proc/$SUNUCU_PID/winpid" 2>/dev/null || true)"
    if [ -n "$winpid" ]; then
      taskkill //F //T //PID "$winpid" >/dev/null 2>&1 || true
    else
      kill -f "$SUNUCU_PID" 2>/dev/null || true
    fi
  else
    agac_oldur "$SUNUCU_PID"
  fi
  # Süreç gerçekten bitene kadar kısa bekle (takılırsa sonsuza dek beklemez).
  for _ in $(seq 1 20); do
    kill -0 "$SUNUCU_PID" 2>/dev/null || { wait "$SUNUCU_PID" 2>/dev/null || true; break; }
    sleep 1
  done
  kill -0 "$SUNUCU_PID" 2>/dev/null && echo "UYARI: sunucu süreci ($SUNUCU_PID) sonlanmadı" >&2
  SUNUCU_PID=""
}

agac_oldur() {
  local c
  if command -v pgrep >/dev/null 2>&1; then
    for c in $(pgrep -P "$1" 2>/dev/null || true); do agac_oldur "$c"; done
  fi
  kill "$1" 2>/dev/null || true
}

# Atomik kilit: mkdir yarış durumunda yalnız bir süreçte başarılır. İçine pid yazılır.
# Sahibi ölmüş (bayat) kilit, atomik mv ile kaldırılır; taşınan klasörün pid'i okunandan
# farklıysa (başkası araya girip taze kilit aldıysa) geri konur ve koşu reddedilir.
kilit_al() {
  local deneme pid tasinan
  mkdir -p "$SUNUCU/.serverpod"
  for deneme in 1 2 3; do
    if mkdir "$KILIT" 2>/dev/null; then
      printf '%s\n' "$$" >"$KILIT/pid"
      KILIT_BENIM=1
      return 0
    fi
    pid="$(tr -d '\r\n ' <"$KILIT/pid" 2>/dev/null || true)"
    if [ -z "$pid" ]; then
      # mkdir yapılmış, pid henüz yazılmamış olabilir: kısa bekle, yeniden oku.
      sleep 1
      pid="$(tr -d '\r\n ' <"$KILIT/pid" 2>/dev/null || true)"
    fi
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
      hata "başka bir sunucu_kontrol koşusu sürüyor (PID $pid). Bitmesini bekleyin; ortak test kümesini (.serverpod/test/pgdata) aynı anda iki koşu kullanamaz."
    fi
    # Bayat kilit: sahibi yok.
    tasinan="$KILIT.bayat.$$"
    if mv "$KILIT" "$tasinan" 2>/dev/null; then
      if [ "$(tr -d '\r\n ' <"$tasinan/pid" 2>/dev/null || true)" = "$pid" ]; then
        echo "UYARI: bayat kilit kaldırıldı (PID ${pid:-?} yaşamıyor)" >&2
        rm -r -- "$tasinan" 2>/dev/null || true
      else
        mv "$tasinan" "$KILIT" 2>/dev/null || true
        hata "başka bir sunucu_kontrol koşusu sürüyor (kilit az önce başkasınca alındı)."
      fi
    fi
  done
  hata "kilit alınamadı: $KILIT (elle kontrol edin; başka koşu yoksa klasörü silin)."
}

kilit_birak() {
  if [ "$KILIT_BENIM" = 1 ]; then
    rm -r -- "$KILIT" 2>/dev/null || true
    KILIT_BENIM=0
  fi
}

temizle() {
  local kod=$? d
  set +e
  sunucuyu_durdur
  for d in ${PG_DIZINLERI[@]+"${PG_DIZINLERI[@]}"}; do pg_durdur "$d"; done
  for d in ${SILINECEK[@]+"${SILINECEK[@]}"}; do kume_sil "$d"; done
  [ -n "$GECICI" ] && [ -d "$GECICI" ] && rm -r -- "$GECICI" 2>/dev/null
  kilit_birak
  if [ "$kod" -ne 0 ]; then
    echo >&2
    echo "Sunucu kontrolü: BAŞARISIZ (çıkış $kod, $((SECONDS - BASLANGIC)) sn)" >&2
  fi
  exit "$kod"
}
trap temizle EXIT
trap 'exit 1' INT TERM

# Bu betiğin başlatacağı bir pgdata'yı kaydeder. Kendi geçici kümeleri için önceki
# koşudan kalanı durdurur ve siler; paylaşılan klasörlerde (zaten çalışıyorsa) kaydetmez.
kume_kaydet_gecici() {
  local pgdata="$1"
  pg_durdur "$pgdata"
  kume_sil "$(dirname "$pgdata")"
  PG_DIZINLERI+=("$pgdata")
  SILINECEK+=("$(dirname "$pgdata")")
}

# ----------------------------------------------------------------- ortam

ortam_hazirla() {
  [ -f "$BACKEND/pubspec.yaml" ] || hata "backend/pubspec.yaml yok; sunucu iskeleti kurulmamış."
  [ -d "$SUNUCU" ] || hata "backend/ilim_server yok."
  kilit_al

  # SERVERPOD_PG_CACHE_DIR ASCII olmalı (gömülü PG ikilileri ve sqlite3 hook'u).
  if [ -n "${SERVERPOD_PG_CACHE_DIR:-}" ]; then
    ascii_mi "$SERVERPOD_PG_CACHE_DIR" \
      || hata "SERVERPOD_PG_CACHE_DIR ASCII dışı karakter içeriyor. ASCII bir klasör verin (ör. C:\\serverpod-pg)."
    PG_ONBELLEK="$(yol_posix "$SERVERPOD_PG_CACHE_DIR")"
  elif [ "$WINDOWS" = 1 ]; then
    if [ -z "${LOCALAPPDATA:-}" ] || ! ascii_mi "$LOCALAPPDATA"; then
      hata "SERVERPOD_PG_CACHE_DIR boş ve LOCALAPPDATA ASCII değil (kullanıcı yolunda İ gibi bir harf olabilir); gömülü PostgreSQL ikilileri buraya inemez. SERVERPOD_PG_CACHE_DIR ortam değişkenini ASCII bir klasöre ayarlayın (öneri: C:\\serverpod-pg)."
    fi
    PG_ONBELLEK="$(yol_posix "$LOCALAPPDATA")/serverpod/Cache/pg-binaries"
  elif [ "$(uname -s)" = Darwin ]; then
    PG_ONBELLEK="$HOME/Library/Caches/serverpod/pg-binaries"
  else
    PG_ONBELLEK="${XDG_CACHE_HOME:-$HOME/.cache}/serverpod/pg-binaries"
  fi

  # Gizli değerler: yalnız bellekte, geçici ve rastgele. Yazdırılmaz, dosyaya yazılmaz.
  # passwords.yaml varsa dokunulmaz (okunmaz); SUNUCU_KONTROL_GECICI_GIZLI=1 ile yine de
  # geçici değerler üretilir ve ortam değişkeni olarak dosyanın üstüne yazılır.
  if [ ! -f "$SUNUCU/config/passwords.yaml" ] || [ "${SUNUCU_KONTROL_GECICI_GIZLI:-}" = 1 ]; then
    if [ -z "${SERVERPOD_DATABASE_PASSWORD:-}" ]; then
      SERVERPOD_DATABASE_PASSWORD="$(rastgele)"; export SERVERPOD_DATABASE_PASSWORD
      maskele "$SERVERPOD_DATABASE_PASSWORD"
      bilgi "geçici rastgele SERVERPOD_DATABASE_PASSWORD üretildi (config/passwords.yaml yok ya da SUNUCU_KONTROL_GECICI_GIZLI=1)"
    fi
    if [ -z "${SERVERPOD_SERVICE_SECRET:-}" ]; then
      SERVERPOD_SERVICE_SECRET="$(rastgele)"; export SERVERPOD_SERVICE_SECRET
      maskele "$SERVERPOD_SERVICE_SECRET"
      bilgi "geçici rastgele SERVERPOD_SERVICE_SECRET üretildi (config/passwords.yaml yok ya da SUNUCU_KONTROL_GECICI_GIZLI=1)"
    fi
  fi

  GECICI="$(mktemp -d)"
}

# ------------------------------------------------------- (a) sürüm tutarlılığı

# "ad değer" çiftleri: dependencies/dev_dependencies/dependency_overrides altındaki serverpod*.
# Girinti herhangi bir boşluk sayısı olabilir (bölümün ilk anahtarı girintiyi belirler; daha
# derin satırlar bağımlılığın alt alanıdır); anahtar tırnaklı olabilir ("serverpod":).
serverpod_bagimliliklari() {
  tr -d '\r' <"$1" | awk '
    /^[ \t]*(#|$)/ { next }
    /^[A-Za-z_]+[ \t]*:/ { sec = $0; sub(/[ \t]*:.*/, "", sec); ind = -1; next }
    (sec == "dependencies" || sec == "dev_dependencies" || sec == "dependency_overrides") \
      && match($0, /^[ \t]+/) {
      if (ind < 0) ind = RLENGTH
      if (RLENGTH != ind) next
      if (match($0, /^[ \t]+["\047]?serverpod[A-Za-z0-9_]*["\047]?[ \t]*:/)) {
        ad = substr($0, 1, RLENGTH - 1)
        deger = substr($0, RLENGTH + 1)
        gsub(/[ \t"\047]/, "", ad)
        sub(/[ \t]+#.*$/, "", deger)
        gsub(/^[ \t]+|[ \t]+$/, "", deger)
        gsub(/["\047]/, "", deger)
        print ad " " deger
      }
    }'
}

# pubspec.lock içindeki serverpod* paketlerinin sürümleri ("ad sürüm").
kilit_surumleri() {
  awk '
    /^  [A-Za-z0-9_]+:[ \t\r]*$/ {
      ad = $1; sub(/:$/, "", ad)
      if (ad !~ /^serverpod/) ad = ""
      next
    }
    ad != "" && /^    version:/ { v = $2; gsub(/["\r]/, "", v); print ad " " v; ad = "" }
  ' "$1"
}

adim_a() {
  baslik "(a) Sürüm tutarlılığı"
  local beklenen satir ad deger dosya say
  beklenen="$(serverpod_bagimliliklari "$SUNUCU/pubspec.yaml" | awk '$1 == "serverpod" { print $2 }')"
  [ -n "$beklenen" ] || hata "backend/ilim_server/pubspec.yaml içinde 'serverpod' bağımlılığı bulunamadı."
  bilgi "beklenen sürüm (backend/ilim_server serverpod): $beklenen"

  for dosya in backend/ilim_server/pubspec.yaml packages/ilim_online_contracts/pubspec.yaml \
    packages/ilim_online_client/pubspec.yaml; do
    [ -f "$KOK/$dosya" ] || hata "$dosya yok."
    say=0
    while read -r ad deger; do
      [ -n "$ad" ] || continue
      say=$((say + 1))
      case "$deger" in
        "" | *[!0-9.]*) hata "$dosya: $ad sürümü tam ve caret'siz olmalı (örn. $beklenen); bulunan: '${deger:-<boş>}'" ;;
      esac
      [ "$deger" = "$beklenen" ] \
        || hata "$dosya: $ad $deger, ama $beklenen olmalı (bütün serverpod* paketleri aynı sürümde; ADR 0019)."
    done < <(serverpod_bagimliliklari "$KOK/$dosya")
    [ "$say" -gt 0 ] || hata "$dosya içinde serverpod* bağımlılığı bulunamadı."
    bilgi "$dosya: $say serverpod* bağımlılığı, hepsi $beklenen"
  done

  # Kilit dosyaları: bağımsız sürümlü yardımcı paketler (serverpod_logging, serverpod_tui) hariç.
  for dosya in pubspec.lock backend/pubspec.lock; do
    [ -f "$KOK/$dosya" ] || continue
    while read -r ad deger; do
      [ -n "$ad" ] || continue
      case "$ad" in serverpod_logging | serverpod_logging_cli | serverpod_tui) continue ;; esac
      [ "$deger" = "$beklenen" ] \
        || hata "$dosya: $ad kilitte $deger, ama $beklenen olmalı. 'dart pub get' ile kilidi yenileyin."
    done < <(kilit_surumleri "$KOK/$dosya")
    bilgi "$dosya: serverpod* kilit sürümleri $beklenen"
  done

  # CI iş akışındaki CLI sürümü.
  if [ -f "$KOK/.github/workflows/kapi.yml" ]; then
    while read -r deger; do
      [ "$deger" = "$beklenen" ] \
        || hata ".github/workflows/kapi.yml: serverpod_cli $deger, ama $beklenen olmalı."
    done < <(grep -oE 'serverpod_cli[[:space:]]+[0-9]+\.[0-9]+\.[0-9]+' "$KOK/.github/workflows/kapi.yml" | awk '{ print $2 }')
  fi

  local cli
  if cli="$(serverpod_komutu)"; then
    deger="$("$cli" --no-analytics --no-interactive version 2>&1 | grep -oE 'Serverpod version: [0-9]+\.[0-9]+\.[0-9]+' | head -n 1 | awk '{ print $3 }' || true)"
    [ -n "$deger" ] || hata "serverpod CLI sürümü okunamadı ('$cli version')."
    [ "$deger" = "$beklenen" ] \
      || hata "serverpod CLI $deger, ama $beklenen olmalı: dart pub global activate serverpod_cli $beklenen"
    bilgi "serverpod CLI: $deger"
  else
    bilgi "serverpod CLI sürümü: atlandı (serverpod komutu bulunamadı)"
  fi
}

# --------------------------------------------------------- (b) üretilen kod

URETILEN_DIZINLER=(
  packages/ilim_online_contracts/lib/src/generated
  packages/ilim_online_client/lib/src/protocol
  backend/ilim_server/lib/src/generated
  backend/ilim_server/test/integration/test_tools
  backend/ilim_server/migrations
)

# Her dosya için "sha256  göreli yol" satırları (sıralı).
ozet_cikar() {
  local d
  for d in "${URETILEN_DIZINLER[@]}"; do
    if [ ! -d "$KOK/$d" ]; then echo "YOK  $d"; continue; fi
    (
      cd "$KOK"
      find "$d" -type f | LC_ALL=C sort | while IFS= read -r f; do
        printf '%s  %s\n' "$(sha256sum < "$f" | cut -d' ' -f1)" "$f"
      done
    )
  done
}

pub_get_backend() { (cd "$BACKEND" && dart pub get); }

adim_b() {
  baslik "(b) Üretilen kod güncel mi"
  local cli onceki="$GECICI/uretilen-once.txt" sonraki="$GECICI/uretilen-sonra.txt"
  if cli="$(serverpod_komutu)"; then
    [ -f "$BACKEND/.dart_tool/package_config.json" ] || pub_get_backend >"$GECICI/pubget-b.log" 2>&1 \
      || { cat "$GECICI/pubget-b.log" >&2; hata "backend 'dart pub get' başarısız (generate için gerekli)."; }
    ozet_cikar >"$onceki"
    bilgi "serverpod generate çalışıyor ($(wc -l <"$onceki" | tr -d ' ') dosya özeti alındı)"
    if ! (cd "$SUNUCU" && "$cli" --no-analytics --no-interactive generate >"$GECICI/generate.log" 2>&1); then
      cat "$GECICI/generate.log" >&2
      hata "serverpod generate başarısız."
    fi
    ozet_cikar >"$sonraki"
    if ! diff -u "$onceki" "$sonraki" >"$GECICI/uretilen.diff"; then
      grep -E '^[+-][^+-]' "$GECICI/uretilen.diff" >&2 || true
      hata "üretilen kod güncel değil: 'serverpod generate' dosyaları değiştirdi (yukarıdaki satırlar). backend/ilim_server içinde 'serverpod generate' çalıştırıp sonucu ekleyin."
    fi
    bilgi "üretilen dizinler ve migrations/ generate sonrası değişmedi"
  else
    bilgi "üretim karşılaştırması: atlandı (serverpod komutu bulunamadı)"
  fi

  # En son göçte app_version_policy tohumu (Serverpod sıfır DB'de en son göçün definition.sql'ini uygular).
  local registry="$SUNUCU/migrations/migration_registry.txt" son dosya
  [ -f "$registry" ] || hata "migrations/migration_registry.txt yok."
  son="$(tr -d '\r' <"$registry" | grep -vE '^[[:space:]]*(#|$)' | tail -n 1)"
  [ -n "$son" ] || hata "migration_registry.txt boş: göç yok."
  for dosya in migration.sql definition.sql; do
    f="$SUNUCU/migrations/$son/$dosya"
    [ -f "$f" ] || hata "migrations/$son/$dosya yok."
    # SQL satır yorumları (-- ...) çıkarıldıktan sonra aranır: yorumdaki tohum sayılmaz.
    sed 's/--.*$//' "$f" | tr -d '\r' | tr '\n' ' ' \
      | grep -qE 'INSERT INTO "app_version_policy".*ON CONFLICT \("singletonKey"\) DO NOTHING' \
      || hata "migrations/$son/$dosya içinde app_version_policy tohum satırı (INSERT ... ON CONFLICT (\"singletonKey\") DO NOTHING) yok. Yeni göçte tohum satırı elle taşınmalıdır (bkz. migrations/$son/NOT.md)."
  done
  bilgi "en son göç ($son): migration.sql ve definition.sql tohum satırını içeriyor"
}

# ------------------------------------------------- (c) analiz ve testler

adim_c() {
  baslik "(c) backend: pub get, analiz, test"
  pub_get_backend || hata "backend 'dart pub get' başarısız."

  (cd "$SUNUCU" && dart analyze --fatal-infos) || hata "backend/ilim_server 'dart analyze' başarısız."

  # Testlerin gömülü PG'si: yalnız bu betik başlatırsa durdurulur.
  local test_pg="$SUNUCU/.serverpod/test/pgdata"
  if pg_calisiyor_mu "$test_pg"; then
    bilgi "test PostgreSQL'i betikten önce çalışıyordu; betik onu durdurmaz"
  else
    PG_DIZINLERI+=("$test_pg")
  fi
  (cd "$SUNUCU" && dart test) || hata "backend/ilim_server 'dart test' başarısız (unit + integration)."
}

# ---------------------------------------------------- (d) sıfırdan göç ×2

# bakim_kos <ad> <koşu no> <beklenen metin>
bakim_kos() {
  local ad="$1" kosu="$2" beklenen="$3"
  local log="$GECICI/gocu-$ad-$kosu.log" kod=0
  (
    cd "$SUNUCU"
    export SERVERPOD_DATABASE_DATA_PATH=".serverpod/migcheck-$ad/pgdata"
    export SERVERPOD_DATABASE_PORT="${PORT[$ad]}"
    export SERVERPOD_DATABASE_NAME="ilim_migcheck_$ad"
    dart run bin/main.dart --mode test --role maintenance --apply-migrations
  ) >"$log" 2>&1 || kod=$?
  if [ "$kod" -ne 0 ]; then
    cat "$log" >&2
    hata "göç koşusu başarısız (küme $ad, koşu $kosu): çıkış kodu $kod."
  fi
  if ! grep -q "$beklenen" "$log"; then
    cat "$log" >&2
    hata "göç çıktısında '$beklenen' yok (küme $ad, koşu $kosu)."
  fi
  bilgi "küme $ad, koşu $kosu: çıkış 0, '$beklenen'"

  # Bakım koşusundan sonra gömülü PG kapanmış olmalı; kapanmadıysa pg_ctl ile durdur.
  local pgdata="$SUNUCU/.serverpod/migcheck-$ad/pgdata"
  if ! pg_kapali_mi "$pgdata"; then
    pg_durdur "$pgdata"
    pg_kapali_mi "$pgdata" || hata "gömülü PostgreSQL kapanmadı: $pgdata"
    bilgi "küme $ad: gömülü PG kendiliğinden kapanmamıştı, pg_ctl stop ile durduruldu"
  else
    bilgi "küme $ad: gömülü PG kapandı"
  fi
}

adim_d() {
  baslik "(d) Sıfırdan göç iki ayrı boş kümede, ikinci koşu"
  declare -gA PORT=()
  local ad
  for ad in a b; do
    bos_port || hata "boş port bulunamadı."
    PORT[$ad]="$BOS_PORT"
    kume_kaydet_gecici "$SUNUCU/.serverpod/migcheck-$ad/pgdata"
  done
  bakim_kos a 1 "Applied database migration"
  bakim_kos b 1 "Applied database migration"
  bakim_kos a 2 "Latest database migration already applied"
}

# --------------------------------------------------------- (e) duman testi

http_kod() { curl -s -o "$2" -w '%{http_code}' --max-time 5 "$1" 2>/dev/null || true; }

# B6 avatar ucu duman testi: politika → onay → öneri → geri çekme → aynı yetkiyle ret.
# Metin, yetki ve kurulum kimliği sunucunun stdout/stderr çıktısında aranır.
# avatar_duman <url> <gövde dosyası> <sunucu logu> <geliştirici belirteci>
avatar_duman() {
  local url="$1" govde="$2" log="$3" belirtec="$4"
  local kurulum="kurulum-avatar-duman-0001" isaret yetki istek kod
  # Yalnız küçük harf: büyük harfli bilinmeyen sözcük ad sayılır, rakam numara.
  isaret="zzavatarsizinti$(rastgele | cut -c1-12 | tr '0-9' 'g-p')"

  # Gövde standart girdiden gider: Windows'ta curl'e argümanla verilen Türkçe
  # harfler sistem kod sayfasına çevrilir ve gövde bozuk UTF-8 olur.
  avatar_gonder() {
    printf '%s' "$2" | curl -s -o "$govde" -w '%{http_code}' --max-time 15 -X POST \
      -H 'Content-Type: application/json' -H "x-ilim-dev-token: $belirtec" \
      --data-binary @- "$url/avatar/$1" 2>/dev/null || true
  }
  avatar_cagir() {
    kod="$(avatar_gonder "$1" "$2")"
    [ "$kod" = "200" ] || { cat "$govde" >&2; hata "POST /avatar/$1 HTTP $kod döndü, 200 bekleniyordu."; }
  }
  # Serverpod'un uca hiç ulaştırmadığı bozuk gövde de sunucu çıktısına yazılmamalıdır.
  avatar_bozuk() {
    kod="$(avatar_gonder suggest "$1")"
    case "$kod" in
      4?? | 5??) ;;
      *) hata "avatar duman testi: bozuk gövde HTTP $kod döndü, hata bekleniyordu." ;;
    esac
  }
  durum_bekle() {
    grep -qE "$1" "$govde" || { cat "$govde" >&2; hata "avatar duman testi: $2"; }
  }

  avatar_cagir policy '{}'
  durum_bekle '"enabled"[[:space:]]*:[[:space:]]*true' "politika kapalı."
  durum_bekle '"providerId"[[:space:]]*:[[:space:]]*"fake"' "sağlayıcı sahte değil."

  avatar_cagir grantConsent "{\"acceptance\":{\"__className__\":\"AvatarConsentAcceptance\",\"disclosureVersion\":1,\"processingPolicyVersion\":1,\"providerId\":\"fake\",\"installId\":\"$kurulum\"}}"
  durum_bekle '"status"[[:space:]]*:[[:space:]]*"ok"' "onay yetkisi verilmedi."
  yetki="$(sed -n 's/.*"grant"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$govde" | head -n 1)"
  [ -n "$yetki" ] || hata "avatar duman testi: yanıtta yetki yok."
  maskele "$yetki"

  istek="{\"request\":{\"__className__\":\"AvatarSuggestRequest\",\"text\":\"kitap okurum, $isaret bahçeyle uğraşırım\",\"kind\":\"character\",\"catalogVersion\":1,\"disclosureVersion\":1,\"processingPolicyVersion\":1,\"consentGrant\":\"$yetki\",\"installId\":\"$kurulum\"}}"
  avatar_cagir suggest "$istek"
  durum_bekle '"status"[[:space:]]*:[[:space:]]*"ok"' "öneri 'ok' dönmedi."
  durum_bekle 'outfitId' "yanıtta taslak yok."
  ! grep -q "$isaret" "$govde" || hata "avatar yanıtında kullanıcı metni var."
  avatar_cagir "suggest?text=$isaret" "$istek"
  durum_bekle '"status"[[:space:]]*:[[:space:]]*"badRequest"' "URL sorgu parametreli istek reddedilmedi."

  avatar_bozuk "${istek/\"catalogVersion\":1/\"catalogVersion\":\"$isaret\"}"
  avatar_bozuk "${istek%???}"

  avatar_cagir revokeConsent "{\"request\":{\"__className__\":\"AvatarRevokeRequest\",\"consentGrant\":\"$yetki\",\"installId\":\"$kurulum\"}}"
  durum_bekle '"ok"' "geri çekme başarısız."
  avatar_cagir suggest "$istek"
  durum_bekle '"status"[[:space:]]*:[[:space:]]*"consentInvalid"' "geri çekilen yetki reddedilmedi."

  sleep 1
  ! grep -q "$isaret" "$log" || hata "avatar metni sunucunun stdout/stderr çıktısında görüldü (sızıntı)."
  ! grep -qF -- "$yetki" "$log" || hata "avatar onay yetkisi sunucu çıktısında görüldü (sızıntı)."
  ! grep -q "$kurulum" "$log" || hata "kurulum kimliği sunucu çıktısında görüldü (sızıntı)."
  bilgi "avatar: politika, onay, öneri, geri çekme ve ret tamam; metin, yetki ve kimlik çıktıda yok"
}

adim_e() {
  baslik "(e) Duman testi: /livez /readyz /startupz ve /version"
  command -v curl >/dev/null 2>&1 || hata "curl bulunamadı."
  local port pg_port pgdata="$SUNUCU/.serverpod/smoke/pgdata" log="$GECICI/smoke.log" govde="$GECICI/govde.txt"
  local rehber_belirteci isaret katalog avatar_anahtari
  rehber_belirteci="$(rastgele)"
  maskele "$rehber_belirteci"
  avatar_anahtari="$(rastgele)"
  maskele "$avatar_anahtari"
  isaret="ZZSIZINTIISARETI$(rastgele | cut -c1-8)"
  bos_port || hata "boş port bulunamadı."
  port="$BOS_PORT"
  bos_port || hata "boş port bulunamadı."
  pg_port="$BOS_PORT"
  kume_kaydet_gecici "$pgdata"

  (
    cd "$SUNUCU"
    export SERVERPOD_DATABASE_DATA_PATH=".serverpod/smoke/pgdata"
    export SERVERPOD_DATABASE_PORT="$pg_port"
    export SERVERPOD_DATABASE_NAME="ilim_smoke"
    export SERVERPOD_API_SERVER_PORT="$port"
    export SERVERPOD_API_SERVER_PUBLIC_PORT="$port"
    unset SERVERPOD_HEALTH_CHECK_SECRETS
    # B5: Rehber ucu sahte sağlayıcıyla açılır (test kipi); belirteç geçicidir.
    export ASSISTANT_DEV_ACCESS_TOKEN="$rehber_belirteci"
    unset ASSISTANT_PROVIDER GEMINI_TIER ASSISTANT_ENABLED
    # B6: avatar onay imzası için geçici anahtar; sınırlar varsayılan.
    export SERVERPOD_PASSWORD_avatarConsentSigningKey="$avatar_anahtari"
    unset AVATAR_ENABLED AVATAR_DAILY_PROVIDER_CALL_LIMIT AVATAR_DAILY_TOKEN_LIMIT
    exec dart run bin/main.dart --mode test --apply-migrations
  ) >"$log" 2>&1 &
  SUNUCU_PID=$!
  bilgi "sunucu başlatıldı (kip test, API portu $port)"

  local url="http://127.0.0.1:$port" kod hazir=0 deneme
  for deneme in $(seq 1 45); do
    if ! kill -0 "$SUNUCU_PID" 2>/dev/null; then
      cat "$log" >&2
      hata "sunucu hazır olmadan sonlandı."
    fi
    kod="$(http_kod "$url/readyz" "$govde")"
    if [ "$kod" = "200" ]; then hazir=1; break; fi
    sleep 2
  done
  if [ "$hazir" != 1 ]; then
    tail -n 40 "$log" >&2
    hata "/readyz 90 sn içinde 200 vermedi (son kod: ${kod:-yok})."
  fi
  bilgi "/readyz hazır ($(( (deneme - 1) * 2 )) sn civarı)"

  local uc
  for uc in livez readyz startupz; do
    : >"$govde"
    kod="$(http_kod "$url/$uc" "$govde")"
    [ "$kod" = "200" ] || hata "/$uc HTTP $kod döndü, 200 bekleniyordu."
    [ ! -s "$govde" ] || hata "/$uc gövdesi boş olmalıydı (SERVERPOD_HEALTH_CHECK_SECRETS tanımlı değil)."
    bilgi "/$uc: 200, gövde boş"
  done

  kod="$(curl -s -o "$govde" -w '%{http_code}' --max-time 10 -X POST \
    -H 'Content-Type: application/json' -d '{"method":"get"}' "$url/version" 2>/dev/null || true)"
  [ "$kod" = "200" ] || { cat "$govde" >&2; hata "POST /version HTTP $kod döndü, 200 bekleniyordu."; }
  grep -qE '"apiVersion"[[:space:]]*:[[:space:]]*"1"' "$govde" \
    || { cat "$govde" >&2; hata "POST /version yanıtında apiVersion \"1\" yok."; }
  bilgi "POST /version: 200, apiVersion \"1\""

  # B5 sızıntı denetimi (ADR 0024 §11): işaret metni Rehber ucuna gerçek HTTP ile
  # gider; yanıtta ve sunucunun stdout/stderr çıktısında bulunmamalıdır.
  katalog="$(grep -oE '"current"[[:space:]]*:[[:space:]]*"[0-9a-f]{64}"' "$SUNUCU/assets/katalog/index.json" | grep -oE '[0-9a-f]{64}')"
  [ -n "$katalog" ] || hata "assets/katalog/index.json içinde güncel katalog yok."
  # Güncel bilgilendirme sürümü sunucu yapılandırmasından okunur (ADR 0023 §2;
  # sürüm artınca bu denetim kendiliğinden uyar).
  local surum
  surum="$(sed -n 's/^const int kAssistantDisclosureVersion = \([0-9][0-9]*\);.*/\1/p' "$SUNUCU/lib/src/assistant/assistant_config.dart" | head -n 1)"
  [ -n "$surum" ] || hata "assistant_config.dart içinde kAssistantDisclosureVersion bulunamadı."
  local istek
  istek="{\"request\":{\"__className__\":\"AssistantParseRequest\",\"text\":\"$isaret 20 soru\",\"catalogVersion\":\"$katalog\",\"installId\":\"kurulum-duman-000000001\",\"disclosureVersion\":$surum,\"appVersion\":\"1.0.0\",\"intentSchemaVersion\":3}}"
  kod="$(curl -s -o "$govde" -w '%{http_code}' --max-time 10 -X POST \
    -H 'Content-Type: application/json' -H "x-ilim-dev-token: $rehber_belirteci" \
    -d "$istek" "$url/assistant/parseQuizIntent" 2>/dev/null || true)"
  [ "$kod" = "200" ] || { cat "$govde" >&2; hata "POST /assistant/parseQuizIntent HTTP $kod döndü, 200 bekleniyordu."; }
  grep -qE '"status"[[:space:]]*:[[:space:]]*"ok"' "$govde" \
    || { cat "$govde" >&2; hata "Rehber ucu sahte sağlayıcıyla 'ok' döndürmedi."; }
  ! grep -q "$isaret" "$govde" || hata "Rehber yanıtında kullanıcı metni var."
  kod="$(curl -s -o "$govde" -w '%{http_code}' --max-time 10 -X POST \
    -H 'Content-Type: application/json' -H "x-ilim-dev-token: $rehber_belirteci" \
    -d "$istek" "$url/assistant/parseQuizIntent?text=$isaret" 2>/dev/null || true)"
  grep -qE '"status"[[:space:]]*:[[:space:]]*"badRequest"' "$govde" \
    || { cat "$govde" >&2; hata "URL sorgu parametreli Rehber isteği reddedilmedi (HTTP $kod)."; }
  curl -s -o /dev/null --max-time 10 -X POST -H 'Content-Type: application/json' \
    -d '{}' "$url/assistant/parseQuizIntent?request=$isaret" >/dev/null 2>&1 || true
  sleep 1
  if grep -q "$isaret" "$log"; then
    hata "Rehber işaret metni sunucunun stdout/stderr çıktısında görüldü (sızıntı)."
  fi
  bilgi "POST /assistant/parseQuizIntent: ok; URL parametresi reddedildi; işaret metni çıktıda yok"

  avatar_duman "$url" "$govde" "$log" "$rehber_belirteci"

  # Önce gömülü PG'yi düzgün kapat, sonra sunucu sürecini (ağacıyla) sonlandır.
  pg_durdur "$pgdata"
  sunucuyu_durdur
  pg_kapali_mi "$pgdata" || hata "gömülü PostgreSQL kapanmadı: $pgdata"
  bilgi "sunucu ve gömülü PG kapatıldı"
}

# ----------------------------------------------------------------- akış

# Her adımın süresi yazılır.
sureli() {
  local t=$SECONDS
  "$@"
  bilgi "süre: $((SECONDS - t)) sn"
}

ortam_hazirla
sureli adim_a
sureli adim_b
sureli adim_c
sureli adim_d
sureli adim_e

echo
echo "Sunucu kontrolü: temiz ($((SECONDS - BASLANGIC)) sn)"
