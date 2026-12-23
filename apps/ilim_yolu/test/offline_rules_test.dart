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

  // Dal 2 giriş noktası ve klasörü (tool/sinir_kontrol.sh ile aynı istisna):
  // Dal 2 paketlerini yalnız bunlar içe aktarabilir. Adlar parçalı yazılır;
  // sınır betiği tırnak içindeki .dart yollarını import gibi tarar.
  const onlineEntry = 'lib/main_online';
  const onlineDir = 'lib/online/';
  bool isOnlinePath(String path) =>
      path == '$onlineEntry.dart' || path.startsWith(onlineDir);
  bool isOnlineEntry(File file) =>
      isOnlinePath(file.path.replaceAll(r'\', '/'));

  test('lib/ ağ, analitik, reklam ve Dal 2 paketlerini içe aktarmaz', () {
    final forbidden = RegExp(
      r'''import\s+['"]package:(http|dio|web_socket_channel|firebase_\w+|google_mobile_ads|sentry\w*|ilim_online\w*|serverpod\w*)/''',
    );
    final offenders = <String>[
      for (final file in dartFiles())
        if (!isOnlineEntry(file) && forbidden.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('çevrimdışı giriş noktasından Dal 2 dosyalarına ve paketlerine '
      'ulaşılmaz', () {
    // main_offline.dart'tan uygulama içi importlarla (göreli ya da
    // package:ilim_yolu/) ulaşılan hiçbir dosya Dal 2 istisnasında değildir
    // ve Dal 2 ya da ağ paketi içe aktarmaz.
    final forbidden = RegExp(
      r'''import\s+['"]package:(ilim_online\w*|serverpod\w*|http|dio)/''',
    );
    final relative = RegExp(r'''import\s+['"]([^'":]+\.dart)['"]''');
    final own = RegExp(r'''import\s+['"]package:ilim_yolu/([^'"]+)['"]''');
    final seen = <String>{};
    final queue = ['lib/main_offline.dart'];
    while (queue.isNotEmpty) {
      final path = queue.removeLast();
      if (!seen.add(path)) continue;
      expect(isOnlinePath(path), isFalse, reason: path);
      final source = File(path).readAsStringSync();
      expect(forbidden.hasMatch(source), isFalse, reason: path);
      final dir = File(path).parent.path.replaceAll(r'\', '/');
      for (final m in relative.allMatches(source)) {
        queue.add(
          File('$dir/${m[1]}').uri.normalizePath().toFilePath(windows: false),
        );
      }
      for (final m in own.allMatches(source)) {
        queue.add('lib/${m[1]}');
      }
    }
    expect(seen, containsAll(['lib/bootstrap.dart', 'lib/app_router.dart']));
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
