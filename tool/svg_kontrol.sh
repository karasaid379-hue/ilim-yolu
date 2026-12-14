#!/usr/bin/env bash
# SVG'den üretilen Dart çizici kodu güncel mi? Depodaki dosyaları değiştirmez.
# Düzeltme (depo kökünde):
#   dart run tools/svg_kod/bin/svg_kod.dart --in design/assets/avatars \
#     --out packages/ilim_ui/lib/src/avatars/generated \
#     --map generatedAvatarArt --source-prefix design/assets/avatars/
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
dart run tools/svg_kod/bin/svg_kod.dart --check \
  --in design/assets/avatars \
  --out packages/ilim_ui/lib/src/avatars/generated \
  --map generatedAvatarArt --source-prefix design/assets/avatars/
