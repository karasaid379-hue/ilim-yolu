#!/usr/bin/env bash
# Sunucu testlerini elle koşturur ve gömülü PostgreSQL'i arkada açık BIRAKMAZ.
#
# Neden: Windows'ta `dart test` (serverpod_test, gömülü PG) bittikten sonra postgres
# süreçleri kapanmaz; sonraki koşu ona yeniden bağlanır. Bu betik testleri koşturur ve
# çıkışta (trap EXIT) test kümesini `pg_ctl stop -m fast` ile durdurur.
#
# Yalnız KENDİ başlattığını durdurur: betik başlarken test kümesinde zaten çalışan bir
# PostgreSQL varsa (başka bir koşu, elle başlatılmış) ona dokunmaz.
#
# Kullanım (depo kökünden):
#   bash tool/sunucu_test.sh                                   # bütün sunucu testleri
#   bash tool/sunucu_test.sh test/unit                         # klasör
#   bash tool/sunucu_test.sh test/integration/migration_test.dart --name "iki"   # filtre
# Verilen bütün argümanlar `dart test`'e aynen geçer. Çıkış kodu `dart test`inkidir.
#
# Ortam: SERVERPOD_PG_CACHE_DIR ASCII bir klasör olmalı (Windows'ta kullanıcı yolunda İ gibi
# bir harf varsa zorunlu; öneri C:\serverpod-pg). config/passwords.yaml yoksa ve
# SERVERPOD_DATABASE_PASSWORD boşsa geçici rastgele değerler üretilir; yazdırılmaz,
# dosyaya yazılmaz (tool/sunucu_kontrol.sh ile aynı kural).
#
# tool/sunucu_kontrol.sh (tam sunucu kapısı) koşarken bu betik reddedilir: aynı test
# kümesini iki koşunun aynı anda kullanması yanlış kırmızı üretir.
set -euo pipefail

KOK="$(cd "$(dirname "$0")/.." && pwd)"
SUNUCU="$KOK/backend/ilim_server"
PGDATA="$SUNUCU/.serverpod/test/pgdata"
KILIT="$SUNUCU/.serverpod/.sunucu_kontrol.lock"
PG_ONBELLEK=""
BASLATTIM=0

case "$(uname -s 2>/dev/null)" in
  MINGW* | MSYS* | CYGWIN*) WINDOWS=1 ;;
  *) WINDOWS=0 ;;
esac

hata() { echo "HATA: $*" >&2; exit 1; }
bilgi() { echo "   $*"; }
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

# pgdata'nın PG sürümüne uyan pg_ctl yolu (platform adı sabit değildir).
pg_ctl_bul() {
  local major="" f surum ilk=""
  [ -f "$PGDATA/PG_VERSION" ] && major="$(tr -d '\r\n ' < "$PGDATA/PG_VERSION")"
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

# Test kümesinde gerçekten çalışan bir postmaster var mı (pid dosyası bayat olabilir).
pg_calisiyor_mu() {
  local ctl
  [ -f "$PGDATA/postmaster.pid" ] || return 1
  ctl="$(pg_ctl_bul)" || return 1
  "$ctl" status -D "$(yol_yerel "$PGDATA")" >/dev/null 2>&1
}

pg_durdur() {
  local ctl
  [ -f "$PGDATA/postmaster.pid" ] || return 0
  ctl="$(pg_ctl_bul)" || { echo "UYARI: pg_ctl bulunamadı; $PGDATA durdurulamadı" >&2; return 0; }
  "$ctl" stop -D "$(yol_yerel "$PGDATA")" -m fast -w -t 30 >/dev/null 2>&1 || true
}

temizle() {
  if [ "$BASLATTIM" = 1 ]; then
    pg_durdur
    bilgi "test PostgreSQL'i durduruldu (bu betik başlatmıştı)"
  fi
}
trap temizle EXIT

[ -d "$SUNUCU" ] || hata "backend/ilim_server yok."
[ ! -d "$KILIT" ] || hata "tool/sunucu_kontrol.sh koşuyor ($KILIT var). Bitmesini bekleyin; takılı kaldıysa o klasörü elle silin."

# Önbellek yolu: ASCII olmalı.
if [ -n "${SERVERPOD_PG_CACHE_DIR:-}" ]; then
  ascii_mi "$SERVERPOD_PG_CACHE_DIR" \
    || hata "SERVERPOD_PG_CACHE_DIR ASCII dışı karakter içeriyor. ASCII bir klasör verin (ör. C:\\serverpod-pg)."
  PG_ONBELLEK="$(yol_posix "$SERVERPOD_PG_CACHE_DIR")"
elif [ "$WINDOWS" = 1 ]; then
  if [ -z "${LOCALAPPDATA:-}" ] || ! ascii_mi "$LOCALAPPDATA"; then
    hata "SERVERPOD_PG_CACHE_DIR boş ve LOCALAPPDATA ASCII değil (kullanıcı yolunda İ gibi bir harf olabilir). SERVERPOD_PG_CACHE_DIR ortam değişkenini ASCII bir klasöre ayarlayın (öneri: C:\\serverpod-pg)."
  fi
  PG_ONBELLEK="$(yol_posix "$LOCALAPPDATA")/serverpod/Cache/pg-binaries"
elif [ "$(uname -s)" = Darwin ]; then
  PG_ONBELLEK="$HOME/Library/Caches/serverpod/pg-binaries"
else
  PG_ONBELLEK="${XDG_CACHE_HOME:-$HOME/.cache}/serverpod/pg-binaries"
fi

# Gizli değerler: yalnız bellekte; config/passwords.yaml varsa dokunulmaz (okunmaz).
if [ ! -f "$SUNUCU/config/passwords.yaml" ]; then
  if [ -z "${SERVERPOD_DATABASE_PASSWORD:-}" ]; then
    SERVERPOD_DATABASE_PASSWORD="$(rastgele)"; export SERVERPOD_DATABASE_PASSWORD
  fi
  if [ -z "${SERVERPOD_SERVICE_SECRET:-}" ]; then
    SERVERPOD_SERVICE_SECRET="$(rastgele)"; export SERVERPOD_SERVICE_SECRET
  fi
fi

if pg_calisiyor_mu; then
  bilgi "test kümesinde zaten çalışan bir PostgreSQL var; ona bağlanılacak ve işiniz bitince AÇIK bırakılacak"
else
  BASLATTIM=1
fi

cd "$SUNUCU"
set +e
dart test "$@"
KOD=$?
set -e
exit "$KOD"
