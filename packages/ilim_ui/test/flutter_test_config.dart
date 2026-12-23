import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test yürütücüsü: pakete gömülü yazı tiplerini dosyadan yükler, böylece
/// golden görüntüleri gerçek yazı tipleriyle üretilir (yazı tipi
/// bildirilmemişse liste boştur ve test varsayılan yazı tipiyle çalışır).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadBundledFonts();
  _recordGoldenUsage();
  await testMain();
}

/// `ILIM_GOLDEN_KAYIT` verilmişse karşılaştırılan her golden dosyasının yolu
/// o klasöre yazılır; `tool/golden_kontrol.sh` sahipsiz golden'ları bununla
/// bulur. Karşılaştırmanın kendisi değişmez.
class _RecordingComparator extends GoldenFileComparator {
  _RecordingComparator(this._inner, this._log);

  final LocalFileComparator _inner;
  final File _log;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) {
    _log.writeAsStringSync(
      '${_inner.basedir.resolveUri(golden).toFilePath()}\n',
      mode: FileMode.append,
      flush: true,
    );
    return _inner.compare(imageBytes, golden);
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) =>
      _inner.update(golden, imageBytes);

  @override
  Uri getTestUri(Uri key, int? version) => _inner.getTestUri(key, version);
}

void _recordGoldenUsage() {
  final directory = Platform.environment['ILIM_GOLDEN_KAYIT'];
  final comparator = goldenFileComparator;
  if (directory == null ||
      directory.isEmpty ||
      comparator is! LocalFileComparator) {
    return;
  }
  Directory(directory).createSync(recursive: true);
  goldenFileComparator = _RecordingComparator(
    comparator,
    File('$directory/$pid-${comparator.basedir.hashCode}.txt'),
  );
}

Future<void> _loadBundledFonts() async {
  final String raw;
  try {
    raw = await rootBundle.loadString('FontManifest.json');
  } on Object {
    return; // Yazı tipi bildirilmemiş.
  }
  final manifest = jsonDecode(raw) as List<Object?>;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final declared = entry['family']! as String;
    // TextStyle(package: 'ilim_ui') ailesi "packages/ilim_ui/<aile>" ister.
    final family =
        declared.startsWith('packages/') || declared == 'MaterialIcons'
        ? declared
        : 'packages/ilim_ui/$declared';
    final loader = FontLoader(family);
    for (final font
        in (entry['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}
