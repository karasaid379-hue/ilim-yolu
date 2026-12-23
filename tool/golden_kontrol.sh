#!/usr/bin/env bash
# Golden görselleri kendiliğinden güncellenemez (A7). Üç denetim:
#  1) test koşusu bir golden dosyasını değiştirdi, ekledi ya da sildi mi
#     (koşu öncesi ve sonrası özet karşılaştırılır; koşudan önce var olan
#     çalışma ağacı değişikliği sayılmaz),
#  2) hiçbir testin karşılaştırmadığı golden var mı,
#  3) kapı/CI betiklerinde golden güncelleme bayrağı ya da testlerde
#     kendiliğinden güncelleme ayarı geçiyor mu.
# Hiç golden bulunamazsa denetim düşer (boş küme "temiz" sayılmaz).
#
#   bash tool/golden_kontrol.sh baslat <durum klasörü>
#   ILIM_GOLDEN_KAYIT=<durum klasörü>/kullanim <golden testleri>
#   bash tool/golden_kontrol.sh denetle <durum klasörü> [--kullanim-atla]
#
# --kullanim-atla: golden testleri koşmadıysa (Windows dışı) 2. denetim yapılmaz.
# GOLDEN_KOK ortam değişkeni depo kökünü değiştirir (öz test).
set -uo pipefail
ROOT="${GOLDEN_KOK:-$(cd "$(dirname "$0")/.." && pwd)}"
cd "$ROOT" || exit 1

# Kullanım kaydı tutan paketler (test/flutter_test_config.dart). Dal 2
# golden'ları yalnız 1. denetime girer.
KAYITLI="packages/ilim_ui packages/ilim_features apps/ilim_yolu"

kullanim_hatasi() {
  echo "kullanım: golden_kontrol.sh baslat|denetle <durum klasörü> [--kullanim-atla]" >&2
  exit 64
}

# Bütün golden dosyaları: "özet  yol" satırları, yola göre sıralı.
ozetle() {
  for d in packages/*/test apps/*/test; do
    if [ -d "$d" ]; then find "$d" -type f -path '*/goldens/*' -print0; fi
  done | xargs -0 -r sha1sum | sed 's/ \*/  /' | LC_ALL=C sort -k 2
}

komut="${1:-}"
durum="${2:-}"
[ -n "$durum" ] || kullanim_hatasi

case "$komut" in
  baslat)
    mkdir -p "$durum/kullanim" || exit 1
    find "$durum/kullanim" -type f -name '*.txt' -delete
    ozetle > "$durum/once.sha1" || exit 1
    [ -s "$durum/once.sha1" ] || {
      echo "HATA: hiç golden dosyası bulunamadı"
      exit 1
    }
    echo "golden: $(wc -l < "$durum/once.sha1" | tr -d ' ') dosya kayda alındı"
    ;;
  denetle)
    [ -f "$durum/once.sha1" ] || {
      echo "HATA: önce 'baslat' çalışmalı ($durum/once.sha1 yok)"
      exit 1
    }
    hata=0

    ozetle > "$durum/sonra.sha1" || exit 1
    [ -s "$durum/sonra.sha1" ] || {
      echo "HATA: hiç golden dosyası bulunamadı"
      exit 1
    }
    if ! diff "$durum/once.sha1" "$durum/sonra.sha1" > "$durum/fark"; then
      echo "HATA: test koşusu golden dosyalarını değiştirdi:"
      sed -n 's/^[<>] [0-9a-f]*  //p' "$durum/fark" | LC_ALL=C sort -u
      hata=1
    fi

    if [ "${3:-}" != "--kullanim-atla" ]; then
      # Kayıtlar mutlak yoldur; depo göreli yola indirgenir. Windows'ta sürücü
      # harfi ve ayraç farkı olabildiği için paket klasöründen itibaren kesilir.
      cat "$durum"/kullanim/*.txt 2>/dev/null |
        tr '\\' '/' |
        sed -nE 's#^.*/((packages|apps)/[^/]+/test/.*)$#\1#p' |
        LC_ALL=C sort -u > "$durum/kullanilan"
      for p in $KAYITLI; do
        [ -d "$p/test" ] || continue
        sed -n "s#^[0-9a-f]*  \\($p/test/.*\\)#\\1#p" "$durum/sonra.sha1"
      done | LC_ALL=C sort -u > "$durum/diskte"
      LC_ALL=C comm -23 "$durum/diskte" "$durum/kullanilan" > "$durum/sahipsiz"
      if [ -s "$durum/sahipsiz" ]; then
        echo "HATA: hiçbir testin kullanmadığı golden ($(wc -l < "$durum/sahipsiz" | tr -d ' ')):"
        head -40 "$durum/sahipsiz"
        hata=1
      fi
    fi

    # Yorum satırları sayılmaz. Bu betik ve öz testi taramaya girmez.
    bayrak="--update-goldens"
    for f in tool/*.sh tool/*.ps1 tool/*.dart tool/test/*.sh .github/workflows/*.yml .github/workflows/*.yaml; do
      [ -f "$f" ] || continue
      case "$f" in
        tool/golden_kontrol.sh | tool/test/golden_kontrol_test.sh) continue ;;
      esac
      if grep -vE '^[[:space:]]*(#|//)' "$f" | grep -F -- "$bayrak" >/dev/null; then
        echo "HATA: kapı/CI betiği golden güncelliyor ($bayrak): $f"
        hata=1
      fi
    done
    for d in packages/*/test apps/*/test; do
      [ -d "$d" ] || continue
      if grep -rnE --include='*.dart' '^[^/]*autoUpdateGoldenFiles[[:space:]]*=[[:space:]]*true' "$d"; then
        echo "HATA: test kendi golden'ını güncelliyor (autoUpdateGoldenFiles)"
        hata=1
      fi
    done

    [ "$hata" -eq 0 ] && echo "golden kontrolü: temiz"
    exit "$hata"
    ;;
  *) kullanim_hatasi ;;
esac
