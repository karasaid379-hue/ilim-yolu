#!/usr/bin/env bash
# Yerelleştirme dosyalarını yeniden üretir ve depodaki hâliyle karşılaştırır.
# Fark varsa 1 ile çıkar. Karşılaştırma git durumundan bağımsızdır.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PAKET="$ROOT/packages/ilim_l10n"
GEN="$PAKET/lib/l10n/gen"

taban="${TMPDIR:-/tmp}"
taban="${taban%/}"
kopya="$(mktemp -d "$taban/l10n_oz.XXXXXX")" || exit 1
temizle() {
  case "$kopya" in
    "$taban"/l10n_oz.*) rm -r -- "$kopya" ;;
  esac
}
trap temizle EXIT

[ -d "$GEN" ] && cp -R "$GEN/." "$kopya/"
(cd "$PAKET" && flutter gen-l10n) || exit 1
if ! diff -r --strip-trailing-cr "$kopya" "$GEN"; then
  echo "HATA: üretilen yerelleştirme dosyaları ARB ile eşleşmiyordu; yeniden üretildi, inceleyip depoya ekleyin."
  exit 1
fi
echo "Yerelleştirme dosyaları güncel"
