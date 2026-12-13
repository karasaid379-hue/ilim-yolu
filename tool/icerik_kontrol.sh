#!/usr/bin/env bash
# İçerik kapısı:
#  - soru dosyaları, konu ağacı ve niyet seti doğrulanır;
#  - geliştirme paketi iki ayrı geçici klasörde üretilir, baytlar aynı olmalıdır;
#  - yayın paketi (yalnızca onaylı sorular) geçici klasöre üretilir.
# apps/ilim_yolu/assets/content klasörüne yazmaz.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

taban="${TMPDIR:-/tmp}"
taban="${taban%/}"
gecici="$(mktemp -d "$taban/icerik_kontrol.XXXXXX")" || exit 1
temizle() {
  case "$gecici" in
    "$taban"/icerik_kontrol.*) rm -r -- "$gecici" ;;
  esac
}
trap temizle EXIT

cli() { dart run tools/icerik_cli/bin/icerik_cli.dart "$@"; }

cli validate || exit 1

# Üretim anı yalnızca manifeste yazılır; sabitlenince o da karşılaştırılabilir.
for d in a b; do
  cli build --include-drafts --created-at 2000-01-01T00:00:00Z \
    --out "$gecici/$d" || exit 1
done
for f in content.db manifest.json; do
  if ! cmp "$gecici/a/$f" "$gecici/b/$f"; then
    echo "HATA: iki derleme farklı $f üretti (paket deterministik değil)"
    exit 1
  fi
done

cli build --out "$gecici/yayin" || exit 1
echo "İçerik paketi: deterministik"
