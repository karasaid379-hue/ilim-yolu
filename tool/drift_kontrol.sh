#!/usr/bin/env bash
# drift'in ürettiği dosyalar kaynaklarıyla eşleşiyor mu? Depodaki dosyaları
# değiştirmez.
#  - user.db şema kaydı (drift_schemas/) güncel koddan,
#  - göç testi yardımcıları (test/drift/.../generated) şema kaydından,
#  - *.g.dart dosyaları build_runner ile.
# Düzeltme (packages/ilim_offline_data içinde):
#   dart run build_runner build
#   dart run drift_dev make-migrations
#   dart run drift_dev schema generate drift_schemas/user_db test/drift/user_db/generated
#   dart format .
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PAKET="$ROOT/packages/ilim_offline_data"
SEMA="drift_schemas/user_db"
YARDIMCI="test/drift/user_db/generated"

taban="${TMPDIR:-/tmp}"
taban="${taban%/}"
gecici="$(mktemp -d "$taban/drift_kontrol.XXXXXX")" || exit 1
temizle() {
  case "$gecici" in
    "$taban"/drift_kontrol.*) rm -r -- "$gecici" ;;
  esac
}
trap temizle EXIT
mkdir "$gecici/sema" "$gecici/yardimci" || exit 1
cd "$PAKET" || exit 1

hata=0

# Bu adım sqlite3 build hook'unu da çalıştırır: ortam bozuksa burada açıkça düşer.
dart run drift_dev schema dump lib/src/user/user_database.dart "$gecici/sema/" || exit 1
for dosya in "$gecici"/sema/*.json; do
  if ! diff --strip-trailing-cr "$dosya" "$SEMA/${dosya##*/}" >/dev/null; then
    echo "HATA: $SEMA/${dosya##*/} güncel user.db şemasıyla eşleşmiyor"
    hata=1
  fi
done

dart run drift_dev schema generate "$SEMA" "$gecici/yardimci/" || exit 1
dart format "$gecici/yardimci" >/dev/null || exit 1
if ! diff -r --strip-trailing-cr "$gecici/yardimci" "$YARDIMCI" >/dev/null; then
  echo "HATA: $YARDIMCI şema kaydıyla eşleşmiyor"
  hata=1
fi

# Temiz önbellekle bütün çıktılar yeniden hesaplanır (yalnızca .dart_tool silinir).
dart run build_runner clean || exit 1
cikti="$(dart run build_runner build --only-check 2>&1)"
kod=$?
printf '%s\n' "$cikti"
if [ "$kod" -ne 0 ]; then
  echo "HATA: üretilen *.g.dart dosyaları güncel değil"
  hata=1
elif ! printf '%s\n' "$cikti" | grep -qE "wrote [1-9][0-9]* outputs?"; then
  # Paket yolları çözülemezse build_runner hata vermeden hiçbir şey üretmez.
  echo "HATA: build_runner hiçbir çıktı üretmedi; denetim yapılamadı (PUB_CACHE yolunu kontrol edin)"
  hata=1
fi

[ "$hata" -eq 0 ] && echo "drift üretimi: güncel"
exit "$hata"
