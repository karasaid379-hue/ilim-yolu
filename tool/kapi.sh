#!/usr/bin/env bash
# İlim Yolu kalite kapıları. Bütün adımları çalıştırır, sonunda özet verir.
# Herhangi bir adım başarısızsa 1 ile çıkar. Entegrasyon testi için: KAPI_ENTEGRASYON=1 bash tool/kapi.sh
# Birleşik release manifesti (INTERNET yok) denetimi Android SDK varsa çalışır (yavaş:
# release derlemesi); KAPI_MANIFEST=1 zorunlu çalıştırır, KAPI_MANIFEST=0 atlar.
# KAPI_YAYIN=1: deneme yayın derlemesi de koşar (tool/yayin_derle.sh --deneme,
# APK ve AAB; uzun sürer). Varsayılan kapıda yalnız yayın betiklerinin öz
# testleri vardır.
# Dal 2 sunucu kapısı (tool/sunucu_kontrol.sh, gömülü PostgreSQL) varsayılan koşar;
# KAPI_SUNUCU=0 atlar (CI'daki Linux "kapi" işi; ayrı "sunucu" işi koşar).
# Dal 1 testleri kapsamla bir kez koşar (tool/kapsam.dart); golden dosyaları
# koşuda değişemez ve sahipsiz kalamaz (tool/golden_kontrol.sh).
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
    KAPSAM_ARGS=""
    GOLDEN_DENETIM_ARGS=""
    GOLDEN_NOT="golden testleri koştu (Windows)"
    ;;
  *)
    GOLDEN_ARGS="--exclude-tags golden"
    KAPSAM_ARGS="--golden-atla"
    GOLDEN_DENETIM_ARGS="--kullanim-atla"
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

# Betik öz testleri: her biri yalnız kendi geçici klasöründe çalışır, bu yüzden
# dörderli yan yana koşar. Çıktılar ve özet satırları verilen sırayla yazılır.
# Bağımsız değişkenler: "Ad|betik" çiftleri.
oz_testler() {
  local klasor cift i=0 n=0 kod
  klasor="$(mktemp -d "$taban/kapi_oz.XXXXXX")" || { ekle "❌ Öz testler"; sonuc=1; return; }
  for cift in "$@"; do
    i=$((i + 1))
    (
      bash "${cift#*|}" >"$klasor/$i.log" 2>&1
      echo "$?" >"$klasor/$i.kod"
    ) &
    [ $((i % 4)) -ne 0 ] || wait
  done
  wait
  for cift in "$@"; do
    n=$((n + 1))
    echo "== ${cift%%|*}"
    cat "$klasor/$n.log"
    kod="$(cat "$klasor/$n.kod" 2>/dev/null)"
    if [ "$kod" = "0" ]; then ekle "✅ ${cift%%|*}"; else ekle "❌ ${cift%%|*}"; sonuc=1; fi
  done
  case "$klasor" in
    "$taban"/kapi_oz.*) rm -r -- "$klasor" ;;
  esac
}

# Üretilen metin sınıfları ARB ile eşleşmeli; biçim ve analizden önce denetlenir.
if [ -f packages/ilim_l10n/l10n.yaml ]; then
  adim "Yerelleştirme" bash tool/l10n_kontrol.sh
else
  atla "Yerelleştirme" "packages/ilim_l10n/l10n.yaml yok"
fi
# Dal 2 metinleri kendi ARB dosyasındadır (ilim_online_features); üretilen sınıf güncel mi.
if [ -f packages/ilim_online_features/l10n.yaml ]; then
  adim "Yerelleştirme (Dal 2)" bash tool/l10n_kontrol.sh packages/ilim_online_features
else
  atla "Yerelleştirme (Dal 2)" "packages/ilim_online_features/l10n.yaml yok"
fi

if [ -f packages/ilim_offline_data/build.yaml ]; then
  adim "Drift üretimi" bash tool/drift_kontrol.sh
else
  atla "Drift üretimi" "packages/ilim_offline_data/build.yaml yok"
fi

# Dal 2 sunucusu ayrı bir workspace kökündür (backend/pubspec.yaml, kendi kilidi). Ana
# kökün analizi backend'i de dolaştığı için çözümlenmiş olması gerekir (temiz klonda).
if [ -f backend/pubspec.yaml ]; then
  adim "Sunucu bağımlılıkları" sh -c "cd backend && dart pub get"
else
  atla "Sunucu bağımlılıkları" "backend/pubspec.yaml yok"
fi

if [ -f pubspec.yaml ]; then
  adim "Biçim" dart format --output=none --set-exit-if-changed .
  adim "Analiz" dart analyze --fatal-infos
else
  atla "Biçim ve analiz" "workspace henüz kurulmadı (A0)"
fi

# Golden özetleri testlerden önce alınır; testler karşılaştırdıkları golden
# yollarını ILIM_GOLDEN_KAYIT klasörüne yazar.
taban="${TMPDIR:-/tmp}"
taban="${taban%/}"
golden_durum="$(mktemp -d "$taban/kapi_golden.XXXXXX")" || exit 1
temizle() {
  case "$golden_durum" in
    "$taban"/kapi_golden.*) rm -r -- "$golden_durum" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM
adim "Golden özeti" bash tool/golden_kontrol.sh baslat "$golden_durum"
if command -v cygpath >/dev/null 2>&1; then
  ILIM_GOLDEN_KAYIT="$(cygpath -m "$golden_durum/kullanim")"
else
  ILIM_GOLDEN_KAYIT="$golden_durum/kullanim"
fi
export ILIM_GOLDEN_KAYIT

# Kapsamı ölçülen Dal 1 paketleri; testleri kapsam aracı koşturur.
KAPSAM_PAKETLERI="$(dart tool/kapsam.dart --liste | tr -d '\r')"
[ -n "$KAPSAM_PAKETLERI" ] || { ekle "❌ Kapsam paket listesi alınamadı"; sonuc=1; }

for d in packages/* tools/* apps/* backend/*; do
  [ -f "$d/pubspec.yaml" ] || continue
  case "$d" in
    backend/*)
      # Sunucu testleri gömülü PostgreSQL ister; "Sunucu" adımı (tool/sunucu_kontrol.sh) koşturur.
      atla "Test: $d" "sunucu testleri 'Sunucu' adımında koşar"
      continue
      ;;
  esac
  if [ ! -d "$d/test" ]; then
    atla "Test: $d" "test/ klasörü yok"
    continue
  fi
  if printf '%s\n' "$KAPSAM_PAKETLERI" | grep -qxF -- "$d"; then
    adim "Test: $d" dart tool/kapsam.dart --kos "$d" $KAPSAM_ARGS
  elif grep -qE "sdk:[[:space:]]*flutter" "$d/pubspec.yaml" 2>/dev/null; then
    adim "Test: $d" sh -c "cd '$d' && flutter test $GOLDEN_ARGS"
  else
    adim "Test: $d" sh -c "cd '$d' && dart test"
  fi
done

adim "Kapsam eşikleri" dart tool/kapsam.dart --degerlendir
adim "Golden değişmedi/sahipsiz yok" bash tool/golden_kontrol.sh denetle "$golden_durum" $GOLDEN_DENETIM_ARGS
# Ses dosyaları: eksik dosya burada düşürmez (yayın kipi --zorunlu çağırır).
adim "Ses varlıkları" bash tool/ses_kontrol.sh
# Yayın hattı ve denetim betiklerinin öz testleri (A7; derleme yapmaz).
oz_testler \
  "Ses öz testi|tool/test/ses_kontrol_test.sh" \
  "Kapsam öz testi|tool/test/kapsam_test.sh" \
  "Golden öz testi|tool/test/golden_kontrol_test.sh" \
  "Sınır öz testi|tool/test/sinir_kontrol_test.sh" \
  "Manifest öz testi|tool/test/manifest_kontrol_test.sh" \
  "16 KB öz testi|tool/test/16kb_kontrol_test.sh" \
  "Yayın öz testi|tool/test/yayin_test.sh" \
  "iOS öz testi|tool/test/ios_kontrol_test.sh" \
  "Bağımlılık öz testi|tool/test/bagimlilik_kontrol_test.sh" \
  "Mağaza metni öz testi|tool/test/magaza_metin_kontrol_test.sh" \
  "Boyut raporu öz testi|tool/test/boyut_rapor_test.sh" \
  "Açılış ölçümü öz testi|tool/test/acilis_olc_test.sh"

# Bağımlılık raporu kilit dosyasıyla, mağaza metinleri karakter sınırlarıyla uyuşmalı.
adim "Bağımlılık raporu" bash tool/bagimlilik_kontrol.sh
adim "Mağaza metinleri" bash tool/magaza_metin_kontrol.sh
# iOS statik denetimi (A7 Parça 5b).
if [ -f tool/ios_kontrol.sh ]; then
  adim "iOS denetimi" bash tool/ios_kontrol.sh
else
  atla "iOS denetimi" "tool/ios_kontrol.sh yok"
fi

adim "Sınır" bash tool/sinir_kontrol.sh
adim "Sınır (geçişli)" bash -c "set -o pipefail; dart pub deps --json | dart tool/sinir_gecisli.dart"

# Dal 2 sunucusu (B0): sürüm tutarlılığı, üretilen kod, analiz ve testler, sıfırdan göç ve
# duman testi (gömülü PostgreSQL ister; SERVERPOD_PG_CACHE_DIR ASCII olmalı).
if [ "${KAPI_SUNUCU:-1}" = "0" ]; then
  atla "Sunucu" "KAPI_SUNUCU=0 (CI'da ayrı 'sunucu' işi koşar)"
elif [ -f tool/sunucu_kontrol.sh ] && [ -d backend/ilim_server ]; then
  adim "Sunucu" bash tool/sunucu_kontrol.sh
else
  atla "Sunucu" "backend/ilim_server yok"
fi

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

if [ "${KAPI_YAYIN:-0}" = "1" ]; then
  adim "Yayın derlemesi (deneme)" bash tool/yayin_derle.sh --deneme
else
  atla "Yayın derlemesi (deneme)" "KAPI_YAYIN=1 gerekir"
fi

if [ -f apps/ilim_yolu/integration_test/offline_smoke_test.dart ] && [ "${KAPI_ENTEGRASYON:-0}" = "1" ]; then
  adim "Çevrimdışı gerileme" sh -c "cd apps/ilim_yolu && flutter test integration_test/offline_smoke_test.dart"
else
  atla "Çevrimdışı gerileme" "KAPI_ENTEGRASYON=1 ve bağlı cihaz/emülatör gerekir"
fi

ekle "ℹ  Flutter testleri: $GOLDEN_NOT"

echo
echo "== Özet$OZET"
exit "$sonuc"
