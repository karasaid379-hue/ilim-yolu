#!/usr/bin/env bash
# tool/boyut_rapor.sh öz testi: küçük sahte paketler (Dart ile yazılan zip).
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/boyut_rapor.sh"
TABAN="${TMPDIR:-/tmp}"
TABAN="${TABAN%/}"
kok="$(mktemp -d "$TABAN/boyut_oz.XXXXXX")" || exit 1
temizle() {
  case "$kok" in
    "$TABAN"/boyut_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

basarisiz=0
bekle() {
  local beklenen="$1" ad="$2" aranan="$3" cikti durum
  shift 3
  cikti="$(bash "$BETIK" "$@" 2>&1)"
  durum=$?
  if [ "$durum" -eq "$beklenen" ] && printf '%s' "$cikti" | grep -qF -- "$aranan"; then
    echo "ok   $ad"
  else
    echo "FAIL $ad (çıkış $durum, beklenen $beklenen, aranan: $aranan)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

# paket <dosya> <ad=bayt> ...: sıkıştırmasız girdilerden zip yazar.
paket() {
  local hedef="$1"
  shift
  (cd "$kok" && dart zip.dart "$hedef" "$@") || exit 1
}
cat > "$kok/zip.dart" <<'DART'
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Yalnız listelenmek için: girdiler sıkıştırmasız ve sıfır dolu, CRC 0.
void main(List<String> args) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  Uint8List le(List<(int, int)> fields) {
    final b = BytesBuilder();
    for (final (value, size) in fields) {
      for (var i = 0; i < size; i++) {
        b.addByte((value >> (8 * i)) & 255);
      }
    }
    return b.toBytes();
  }

  for (final arg in args.skip(1)) {
    final cut = arg.lastIndexOf('=');
    final name = utf8.encode(arg.substring(0, cut));
    final size = int.parse(arg.substring(cut + 1));
    final offset = out.length;
    final common = [
      (20, 2), (0, 2), (0, 2), (0, 2), (33, 2), (0, 4), //
      (size, 4), (size, 4), (name.length, 2), (0, 2),
    ];
    out
      ..add(le([(0x04034b50, 4), ...common]))
      ..add(name)
      ..add(Uint8List(size));
    central
      ..add(
        le([
          (0x02014b50, 4), (20, 2), ...common, //
          (0, 2), (0, 2), (0, 2), (0, 4), (offset, 4),
        ]),
      )
      ..add(name);
  }
  final start = out.length;
  final n = args.length - 1;
  out
    ..add(central.toBytes())
    ..add(
      le([
        (0x06054b50, 4), (0, 2), (0, 2), (n, 2), (n, 2), //
        (central.length, 4), (start, 4), (0, 2),
      ]),
    );
  File(args.first).writeAsBytesSync(out.toBytes());
}
DART

A=assets/flutter_assets
TEMIZ=(
  "$A/packages/ilim_audio/assets/sounds/ses.wav=3000000"
  "$A/packages/ilim_ui/assets/fonts/Yazi Tipi.ttf=1500000"
  "$A/packages/ilim_ui/assets/backgrounds/zemin.JPG=1500000"
  "$A/assets/content/content.db=1000000"
  "lib/arm64-v8a/libapp.so=4000"
  "lib/x86_64/libapp.so=6000"
  "classes.dex=10"
)
paket temiz.apk "${TEMIZ[@]}"
bekle 0 "tam sınırdaki paket geçer" "Boyut raporu: geçti" "$kok/temiz.apk"
bekle 0 "mimari başına yerel kod yazılır" "yerel kod arm64-v8a" "$kok/temiz.apk"

asim() {
  local ad="$1" yol="$2" bayt="$3"
  paket asim.apk "$yol=$bayt" "lib/arm64-v8a/libapp.so=10"
  bekle 1 "$ad aşımı düşer" "AŞILDI" "$kok/asim.apk"
}
asim ses "$A/ses/a.mp3" 3000001
asim "yazı tipi" "$A/fonts/a.otf" 1500001
asim görsel "$A/a.webp" 1500001
asim içerik "$A/assets/content/content.db" 1000001

# AAB: yollar base/ altındadır.
paket temiz.aab "base/$A/assets/content/content.db=1000001" "base/lib/arm64-v8a/libapp.so=10"
bekle 1 "AAB içeriği denetlenir" "AŞILDI" "$kok/temiz.aab"
bekle 1 "biri aşarsa hepsi düşer" "Boyut raporu: DÜŞTÜ" "$kok/temiz.apk" "$kok/temiz.aab"

paket sessiz.apk "$A/a.png=5"
bekle 0 "eksik tür uyarıdır" "UYARI: pakette ses yok" "$kok/sessiz.apk"
echo "zip değil" > "$kok/bozuk.apk"
bekle 1 "bozuk paket düşer" "okunamadı" "$kok/bozuk.apk"
bekle 1 "olmayan paket düşer" "paket yok" "$kok/yok.apk"
bekle 64 "bağımsız değişken yoksa kullanım" "kullanım"

[ "$basarisiz" -eq 0 ] && echo "Boyut öz testi: geçti"
exit "$basarisiz"
