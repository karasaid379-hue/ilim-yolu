// Deneme derlemesinin yapay sesleri (A7; yayına girmez).
//
//   dart tool/deneme_sesleri.dart <klasör>
//
// SoundAssets'teki adlardan klasörde dosyası (.wav ya da .mp3) OLMAYANLARA
// kısa bir sinüs tonu (16 bit mono WAV) yazar; var olan dosyaya dokunmaz.
// Son satır "ses: gerçek N, yapay M" biçimindedir. tool/yayin_derle.sh yalnız
// ayrı derleme kopyasında çağırır.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _rate = 22050;

Uint8List _tone(double frequency, double seconds) {
  final samples = (_rate * seconds).round();
  final bytes = ByteData(44 + samples * 2);
  void tag(int at, String text) {
    for (var i = 0; i < 4; i++) {
      bytes.setUint8(at + i, text.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  bytes.setUint32(4, 36 + samples * 2, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  bytes
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  tag(36, 'data');
  bytes.setUint32(40, samples * 2, Endian.little);
  // Tık sesi olmasın diye başta ve sonda 10 ms yumuşatma.
  const fade = _rate ~/ 100;
  for (var i = 0; i < samples; i++) {
    final envelope = min(1, min(i, samples - 1 - i) / fade);
    final value = sin(2 * pi * frequency * i / _rate) * envelope * 6000;
    bytes.setInt16(44 + i * 2, value.round(), Endian.little);
  }
  return bytes.buffer.asUint8List();
}

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('kullanım: deneme_sesleri.dart <klasör>');
    exitCode = 64;
    return;
  }
  final source = File.fromUri(
    Platform.script.resolve('../packages/ilim_audio/lib/src/sound_assets.dart'),
  ).readAsStringSync();
  final names = RegExp(r"(SoundEvent|BackgroundMode)\.\w+: '([a-z0-9_]+)'")
      .allMatches(source);
  Directory(args.single).createSync(recursive: true);
  var count = 0;
  var real = 0;
  var generated = 0;
  for (final match in names) {
    final name = match[2]!;
    final loop = match[1] == 'BackgroundMode';
    count++;
    if (File('${args.single}/$name.wav').existsSync() ||
        File('${args.single}/$name.mp3').existsSync()) {
      real++;
      continue;
    }
    // exclusive: araya giren bir dosyanın üzerine yazılmaz.
    File('${args.single}/$name.wav')
      ..createSync(exclusive: true)
      ..writeAsBytesSync(_tone(220.0 + 30 * count, loop ? 2 : 0.2));
    generated++;
  }
  stdout.writeln('ses: gerçek $real, yapay $generated');
}
