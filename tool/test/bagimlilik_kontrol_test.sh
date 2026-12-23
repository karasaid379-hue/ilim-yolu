#!/usr/bin/env bash
# tool/bagimlilik_kontrol.sh öz testi (geçici sahte ağaç). Herhangi bir senaryo
# FAIL ise 1 ile çıkar.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/bagimlilik_kontrol.sh"
GECICI_TABAN="${TMPDIR:-/tmp}"
GECICI_TABAN="${GECICI_TABAN%/}"
kok="$(mktemp -d "$GECICI_TABAN/bag_oz.XXXXXX")" || exit 1
tmp="$kok/kök dizin"

temizle() {
  case "$kok" in
    "$GECICI_TABAN"/bag_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0
RAPOR="docs/arastirma/a7-bagimlilik.md"

paket() { printf '  %s:\n    dependency: transitive\n    source: hosted\n    version: "%s"\n' "$1" "$2"; }
deps_paketi() {
  printf '    {\n      "name": "%s",\n      "directDependencies": [\n' "$1"
  shift
  local d ilk=1
  for d in "$@"; do
    [ "$ilk" -eq 1 ] || printf ',\n'
    printf '        "%s"' "$d"
    ilk=0
  done
  printf '\n      ]\n    }\n'
}

kur() {
  if [ -d "$tmp" ]; then rm -r -- "$tmp"; fi
  mkdir -p "$tmp/docs/arastirma"
  { echo 'packages:'; paket alfa 1.0.0; paket beta 2.0.0; paket gelistirme 3.0.0; paket sunucu 4.0.0; } \
    > "$tmp/pubspec.lock"
  {
    deps_paketi ilim_yolu alfa ilim_online_data
    deps_paketi alfa beta
    deps_paketi beta
    deps_paketi ilim_online_data sunucu
    deps_paketi sunucu
    deps_paketi gelistirme
  } > "$tmp/deps.json"
  cat > "$tmp/$RAPOR" <<'RAPORSONU'
<!-- paketler:dal1 -->
| Paket | Sürüm |
|---|---|
| alfa | 1.0.0 |
| beta | 2.0.0 |
<!-- paketler:bitir -->
<!-- paketler:diger -->
| gelistirme | 3.0.0 |
| sunucu | 4.0.0 |
<!-- paketler:bitir -->

| Android bileşeni | Sürüm |
|---|---|
| androidx.kukla:kukla | 1.0.0 |

Yerel kitaplık: `libalfa.so`
RAPORSONU
}

# bekle <beklenen çıkış> <ad> <çıktıda aranan> [apk]
bekle() {
  local beklenen="$1" senaryo="$2" aranan="$3" apk="${4:-}" cikti durum
  cikti="$(BAGIMLILIK_KOK="$tmp" BAGIMLILIK_DEPS="$tmp/deps.json" BAGIMLILIK_APK="$apk" \
    bash "$BETIK" 2>&1)"
  durum=$?
  if [ "$durum" -eq "$beklenen" ] && printf '%s\n' "$cikti" | grep -qF -- "$aranan"; then
    echo "PASS: $senaryo"
  else
    echo "FAIL: $senaryo (çıkış $durum, beklenen $beklenen)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

# Tek .so içeren sahte APK (zip aracı gerekmeden, saklamalı zip).
apk_yaz() {
  node -e '
    const fs = require("fs"); const name = Buffer.from("lib/arm64-v8a/" + process.argv[2]);
    const local = Buffer.alloc(30); local.writeUInt32LE(0x04034b50, 0); local.writeUInt16LE(name.length, 26);
    const central = Buffer.alloc(46); central.writeUInt32LE(0x02014b50, 0); central.writeUInt16LE(name.length, 28);
    const end = Buffer.alloc(22); end.writeUInt32LE(0x06054b50, 0); end.writeUInt16LE(1, 8); end.writeUInt16LE(1, 10);
    end.writeUInt32LE(46 + name.length, 12); end.writeUInt32LE(30 + name.length, 16);
    fs.writeFileSync(process.argv[1], Buffer.concat([local, name, central, name, end]));
  ' "$1" "$2"
}

kur
bekle 0 "rapor güncel" "güncel (4 paket)"

kur
paket yeni 1.2.3 >> "$tmp/pubspec.lock"
bekle 1 "kilide eklenen paket raporda yok" "raporda yok: yeni 1.2.3"

kur
sed -i 's/version: "2.0.0"/version: "2.1.0"/' "$tmp/pubspec.lock"
bekle 1 "sürüm yükselmiş" "raporda yok: beta 2.1.0"

kur
sed -i '/^| sunucu /d' "$tmp/$RAPOR"
bekle 1 "Dal 2 paketi de raporda olmalı" "raporda yok: sunucu"

kur
sed -i 's/^| beta | 2.0.0 |$/&\n| eski | 9.9.9 |/' "$tmp/$RAPOR"
bekle 1 "raporda kilitte olmayan satır" "kilitte yok (eski): eski 9.9.9"

kur
sed -i '/^| beta /d; s/^| sunucu | 4.0.0 |$/&\n| beta | 2.0.0 |/' "$tmp/$RAPOR"
bekle 1 "Dal 1 paketi yanlış tabloda" "Dal 1 tablosunda değil: beta"

if command -v node >/dev/null 2>&1; then
  kur
  apk_yaz "$tmp/a.apk" libalfa.so
  bekle 0 "APK'daki .so açıklanmış" "güncel" "$tmp/a.apk"
  apk_yaz "$tmp/b.apk" libgizli.so
  bekle 1 "açıklanamayan .so" "açıklanamayan yerel kitaplık: libgizli.so" "$tmp/b.apk"
else
  echo "ATLANDI: .so senaryoları (node yok)"
fi

exit "$basarisiz"
