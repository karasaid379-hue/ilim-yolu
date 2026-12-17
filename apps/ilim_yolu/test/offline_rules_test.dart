import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Dal 1 uygulama kodunun çevrimdışı koruması (A6): ses motoru ve sesli okuma
/// ağ gerektirmez, uygulama katmanında ağ, analitik ve Dal 2 yoktur.
///
/// Gerçek uçak modu denemesi cihazda yapılır
/// (`integration_test/offline_smoke_test.dart`, "açık (cihaz)"); bu test
/// kaynak düzeyindeki ihlalleri cihaz olmadan yakalar.
void main() {
  final lib = Directory('lib');

  List<File> dartFiles() => lib
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  test('lib/ ağ, analitik, reklam ve Dal 2 paketlerini içe aktarmaz', () {
    final forbidden = RegExp(
      r'''import\s+['"]package:(http|dio|web_socket_channel|firebase_\w+|google_mobile_ads|sentry\w*|ilim_online\w*|serverpod\w*)/''',
    );
    final offenders = <String>[
      for (final file in dartFiles())
        if (forbidden.hasMatch(file.readAsStringSync())) file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('lib/ ağ istemcisi sınıflarını kullanmaz', () {
    final network = RegExp(
      r'\b(HttpClient|WebSocket|RawSocket|Socket\.connect)\b',
    );
    final offenders = <String>[
      for (final file in dartFiles())
        if (network.hasMatch(file.readAsStringSync())) file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('ses kurulumu yalnız paketle gelen asset yükler: ağdan yükleme yok', () {
    final audio = File('lib/audio_services.dart').readAsStringSync();
    expect(audio, isNot(contains('loadUrl')));
    expect(audio, isNot(contains('http')), reason: 'ağ yok');
    // Gerçek bağdaştırıcılar yalnız uygulamada ve yalnız bu dosyada içe
    // aktarılır.
    final importers = [
      for (final file in dartFiles())
        if (file.readAsStringSync().contains('ilim_audio/platform.dart'))
          file.path.replaceAll(r'\', '/'),
    ];
    expect(importers, ['lib/audio_services.dart']);
  });

  test('uygulama pubspec.yaml ağ paketi içermez', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final name in ['http', 'dio', 'firebase_core', 'google_mobile_ads']) {
      expect(
        RegExp('^\\s*$name\\s*:', multiLine: true).hasMatch(pubspec),
        isFalse,
        reason: '$name eklenmemeli',
      );
    }
  });
}
