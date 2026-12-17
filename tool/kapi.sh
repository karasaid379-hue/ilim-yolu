#!/usr/bin/env bash
# İlim Yolu kalite kapıları. Bütün adımları çalıştırır, sonunda özet verir.
# Herhangi bir adım başarısızsa 1 ile çıkar. Entegrasyon testi için: KAPI_ENTEGRASYON=1 bash tool/kapi.sh
# Birleşik release manifesti (INTERNET yok) denetimi Android SDK varsa çalışır (yavaş:
# release derlemesi); KAPI_MANIFEST=1 zorunlu çalıştırır, KAPI_MANIFEST=0 atlar.
# Windows: Git Bash ile bash tool/kapi.sh
# sqlite3 build hook'u, yolda ASCII dışı büyük harf (ör. İ) varsa derlenemez.
# Hem deponun kendisi hem pub önbelleği ASCII bir yolda olmalıdır. Windows
# kullanıcı adında böyle bir harf varsa depoyu kullanıcı klasörünün dışına
# klonlayın (ör. C:\ilim_yolu) ve PUB_CACHE'i ayarlayın (ör. C:\pub-cache).
# Yanlış yolla bir kez çalıştırıldıysa sonrasında "Could not find a command
# named ...hook.dill" hatası kalır: .dart_tool/hooks_runner silinir.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

# Golden görselleri Windows'ta üretildi (yazı tipi ve rasterleştirme platforma
# bağlıdır). Windows dışında golden testleri atlanır; CI'daki ayrı bir Windows
# işi onları koşturur. Windows'ta golden'lar kapıda koşar.
case "$(uname -s 2>/dev/null)" in
  MINGW* | MSYS* | CYGWIN*)
    GOLDEN_ARGS=""
    GOLDEN_NOT="golden testleri koştu (Windows)"
    ;;
  *)
    GOLDEN_ARGS="--exclude-tags golden"
    GOLDEN_NOT="golden testleri ATLANDI (Windows dışı; CI'daki Windows işi koşturur)"
    ;;
esac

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

# Üretilen metin sınıfları ARB ile eşleşmeli; biçim ve analizden önce denetlenir.
if [ -f packages/ilim_l10n/l10n.yaml ]; then
  adim "Yerelleştirme" bash tool/l10n_kontrol.sh
else
  atla "Yerelleştirme" "packages/ilim_l10n/l10n.yaml yok"
fi

if [ -f packages/ilim_offline_data/build.yaml ]; then
  adim "Drift üretimi" bash tool/drift_kontrol.sh
else
  atla "Drift üretimi" "packages/ilim_offline_data/build.yaml yok"
fi

if [ -f pubspec.yaml ]; then
  adim "Biçim" dart format --output=none --set-exit-if-changed .
  adim "Analiz" dart analyze --fatal-infos
else
  atla "Biçim ve analiz" "workspace henüz kurulmadı (A0)"
fi

for d in packages/* tools/* apps/* backend/*; do
  [ -f "$d/pubspec.yaml" ] || continue
  if [ ! -d "$d/test" ]; then
    atla "Test: $d" "test/ klasörü yok"
    continue
  fi
  if grep -qE "sdk:[[:space:]]*flutter" "$d/pubspec.yaml" 2>/dev/null; then
    adim "Test: $d" sh -c "cd '$d' && flutter test $GOLDEN_ARGS"
  else
    adim "Test: $d" sh -c "cd '$d' && dart test"
  fi
done

adim "Sınır" bash tool/sinir_kontrol.sh
adim "Sınır (geçişli)" bash -c "set -o pipefail; dart pub deps --json | dart tool/sinir_gecisli.dart"
adim "Sınır öz testi" bash tool/test/sinir_kontrol_test.sh

# Birleşik release manifesti: eklenti manifestleri birleştikten sonra INTERNET
# (ve RECORD_AUDIO) izni olmamalı. Çıkış 3: atlandı (SDK yok ya da KAPI_MANIFEST=0).
echo "== Birleşik manifest (INTERNET yok)"
bash tool/manifest_kontrol.sh
durum=$?
case "$durum" in
  0) ekle "✅ Birleşik manifest (INTERNET yok)" ;;
  3) atla "Birleşik manifest (INTERNET yok)" "Android SDK yok ya da KAPI_MANIFEST=0; KAPI_MANIFEST=1 zorlar" ;;
  *) ekle "❌ Birleşik manifest (INTERNET yok)"; sonuc=1 ;;
esac

adim "İçerik" bash tool/icerik_kontrol.sh
adim "SVG üretimi" bash tool/svg_kontrol.sh

if [ -f apps/ilim_yolu/integration_test/offline_smoke_test.dart ] && [ "${KAPI_ENTEGRASYON:-0}" = "1" ]; then
  adim "Çevrimdışı gerileme" sh -c "cd apps/ilim_yolu && flutter test integration_test/offline_smoke_test.dart"
else
  atla "Çevrimdışı gerileme" "KAPI_ENTEGRASYON=1 ve bağlı cihaz/emülatör gerekir"
fi

ekle "ℹ  Flutter testleri: $GOLDEN_NOT"

echo
echo "== Özet$OZET"
exit "$sonuc"
