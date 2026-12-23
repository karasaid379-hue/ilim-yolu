import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/paths.dart';

/// B5 görev 21: sunucuda hata izleme, analitik ve reklam SDK'sı yok
/// (ADR 0024 §11). `tool/yasak_paketler.txt` dosyasının "# [izleme]"
/// bölümü `backend/pubspec.lock` içindeki bütün paketlere uygulanır.
void main() {
  late Directory repo;
  late List<RegExp> patterns;
  late List<String> locked;

  setUpAll(() async {
    final root = await serverRoot();
    repo = Directory(p.normalize(p.join(root.path, '..', '..')));
    final lines = File(
      p.join(repo.path, 'tool', 'yasak_paketler.txt'),
    ).readAsLinesSync();
    patterns = [];
    var inSection = false;
    for (final raw in lines) {
      final line = raw.trim();
      final header = RegExp(r'^#\s*\[([a-z0-9_]+)\]').firstMatch(line);
      if (header != null) {
        inSection = header.group(1) == 'izleme';
        continue;
      }
      if (!inSection || line.isEmpty || line.startsWith('#')) continue;
      patterns.add(RegExp('^(?:$line)\$'));
    }
    final lock = File(
      p.join(repo.path, 'backend', 'pubspec.lock'),
    ).readAsLinesSync();
    locked = [
      for (final line in lock)
        if (RegExp(r'^  ([a-z0-9_]+):\s*$').firstMatch(line) case final m?)
          m.group(1)!,
    ];
  });

  test('izleme bölümü okunur ve hata izleme SDKları listededir', () {
    expect(patterns, isNotEmpty);
    bool listed(String name) => patterns.any((r) => r.hasMatch(name));
    for (final name in [
      'sentry',
      'sentry_dart_plugin',
      'firebase_crashlytics',
      'firebase_analytics',
      'bugsnag_flutter',
      'datadog_flutter_plugin',
      'newrelic_mobile',
      'rollbar_dart',
      'instabug_flutter',
      'posthog_flutter',
    ]) {
      expect(listed(name), isTrue, reason: name);
    }
    expect(listed('serverpod'), isFalse);
    expect(listed('http'), isFalse);
  });

  test('backend/pubspec.lock izleme paketi içermez', () {
    expect(locked, contains('serverpod'), reason: 'kilit dosyası okunamadı');
    final hits = [
      for (final name in locked)
        if (patterns.any((r) => r.hasMatch(name))) name,
    ];
    expect(hits, isEmpty);
  });
}
