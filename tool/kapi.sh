#!/usr/bin/env bash
# İlim Yolu kalite kapıları. Bütün adımları çalıştırır, sonunda özet verir.
# Herhangi bir adım başarısızsa 1 ile çıkar. Entegrasyon testi için: KAPI_ENTEGRASYON=1 bash tool/kapi.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

sonuc=0
OZET=""
ekle() { OZET="$OZET
$1"; }
adim() {
  ad="$1"; shift
  echo "== $ad"
  if "$@"; then ekle "✅ $ad"; else ekle "❌ $ad"; sonuc=1; fi
}
atla() { ekle "⏭  $1 (atlandı: $2)"; }

if [ -f pubspec.yaml ]; then
  adim "Biçim" dart format --output=none --set-exit-if-changed .
  adim "Analiz" dart analyze --fatal-infos
else
  atla "Biçim ve analiz" "workspace henüz kurulmadı (A0)"
fi

for d in packages/* tools/* apps/* backend/*; do
  [ -d "$d/test" ] || continue
  if grep -qE "sdk:[[:space:]]*flutter" "$d/pubspec.yaml" 2>/dev/null; then
    adim "Test: $d" sh -c "cd '$d' && flutter test"
  else
    adim "Test: $d" sh -c "cd '$d' && dart test"
  fi
done

adim "Sınır" bash tool/sinir_kontrol.sh

if [ -f tools/icerik_cli/bin/icerik_cli.dart ]; then
  adim "İçerik" dart run tools/icerik_cli/bin/icerik_cli.dart validate
else
  atla "İçerik" "A1'de gelecek"
fi

if [ -f apps/ilim_yolu/integration_test/offline_smoke_test.dart ] && [ "${KAPI_ENTEGRASYON:-0}" = "1" ]; then
  adim "Çevrimdışı gerileme" sh -c "cd apps/ilim_yolu && flutter test integration_test/offline_smoke_test.dart"
else
  atla "Çevrimdışı gerileme" "KAPI_ENTEGRASYON=1 ve bağlı cihaz/emülatör gerekir"
fi

echo
echo "== Özet$OZET"
exit "$sonuc"
