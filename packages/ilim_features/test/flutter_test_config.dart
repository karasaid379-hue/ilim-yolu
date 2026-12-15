import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test yürütücüsü: pakete gömülü yazı tiplerini dosyadan yükler, böylece
/// golden görüntüleri gerçek yazı tipleriyle üretilir (yazı tipi
/// bildirilmemişse liste boştur ve test varsayılan yazı tipiyle çalışır).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadBundledFonts();
  await testMain();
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
