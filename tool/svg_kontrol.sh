#!/usr/bin/env bash
# SVG'den üretilen Dart kodu güncel mi? Depodaki dosyaları değiştirmez.
# İki hat denetlenir:
#   1) tam figürler: design/assets/avatars -> ilim_ui .../avatars/generated
#   2) avatar parçaları ve katalog (B6): design/assets/avatar-parts ->
#      ilim_ui .../avatars/parts/generated ve ilim_core catalog_v1.g.dart
# Her iki hatta SVG güvenlik denetimi (öğe/öznitelik izin listesi, DOCTYPE ve
# entity yasağı, boyut sınırları) üretimle birlikte çalışır.
# Düzeltme (depo kökünde):
#   dart run tools/svg_kod/bin/svg_kod.dart --in design/assets/avatars \
#     --out packages/ilim_ui/lib/src/avatars/generated \
#     --map generatedAvatarArt --source-prefix design/assets/avatars/
#   dart run tools/svg_kod/bin/svg_kod.dart --mode parts \
#     --in design/assets/avatar-parts \
#     --out packages/ilim_ui/lib/src/avatars/parts/generated \
#     --catalog-out packages/ilim_core/lib/src/avatar/catalog_v1.g.dart \
#     --source-prefix design/assets/avatar-parts/
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

# Katalog v1 donduruldu: eksik çizim hatadır (arts: [] olan parçalar hariç).

sonuc=0

dart run tools/svg_kod/bin/svg_kod.dart --check \
  --in design/assets/avatars \
  --out packages/ilim_ui/lib/src/avatars/generated \
  --map generatedAvatarArt --source-prefix design/assets/avatars/ || sonuc=1

dart run tools/svg_kod/bin/svg_kod.dart --mode parts --check \
  --in design/assets/avatar-parts \
  --out packages/ilim_ui/lib/src/avatars/parts/generated \
  --catalog-out packages/ilim_core/lib/src/avatar/catalog_v1.g.dart \
  --source-prefix design/assets/avatar-parts/ || sonuc=1

exit $sonuc
