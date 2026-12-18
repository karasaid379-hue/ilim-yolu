import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../support/paths.dart';

/// Depodaki yapılandırma dosyalarının kurallarını denetler (B0 Görev 8).
///
/// Dosyalar `ServerpodConfig.loadFromMap` ile de ayrıştırılır; böylece anahtar
/// adları Serverpod 4.2.0'ın kendi doğrulamasından geçer.
void main() {
  late Directory configDir;
  final modes = ['development', 'test', 'staging', 'production'];
  final remoteModes = ['staging', 'production'];
  final yamlByMode = <String, YamlMap>{};
  final rawByMode = <String, String>{};

  setUpAll(() async {
    configDir = Directory(p.join((await serverRoot()).path, 'config'));
    for (final mode in modes) {
      final raw = File(p.join(configDir.path, '$mode.yaml')).readAsStringSync();
      rawByMode[mode] = raw;
      yamlByMode[mode] = loadYaml(raw) as YamlMap;
    }
  });

  YamlMap? section(String mode, String name) {
    final value = yamlByMode[mode]![name];
    return value is YamlMap ? value : null;
  }

  ServerpodConfig parse(String mode) => ServerpodConfig.loadFromMap(
    mode,
    'default',
    {'database': 'test-yer-tutucu', 'serviceSecret': 'test-yer-tutucu'},
    yamlByMode[mode]!,
  );

  group('Serverpod ayrıştırması', () {
    for (final mode in modes) {
      test('$mode.yaml Serverpod 4.2.0 tarafından kabul edilir', () {
        final config = parse(mode);
        expect(config.runMode, mode);
        expect(config.database, isNotNull);
      });
    }

    for (final mode in modes) {
      test('$mode: web sunucusu ve Redis yok', () {
        final config = parse(mode);
        expect(config.webServer, isNull);
        expect(config.redis, isNull);
      });
    }
  });

  group('gömülü PostgreSQL (dataPath)', () {
    for (final mode in remoteModes) {
      test('$mode: dataPath yok', () {
        expect(
          section(mode, 'database')!.containsKey('dataPath'),
          isFalse,
          reason: 'Gömülü PG yalnız geliştirme ve test içindir.',
        );
        expect(rawByMode[mode], isNot(contains('dataPath:\n')));
        final db = parse(mode).database! as PostgresDatabaseConfig;
        expect(db.dataPath, isNull);
      });

      test('$mode: requireSsl true', () {
        expect(section(mode, 'database')!['requireSsl'], isTrue);
        expect(parse(mode).database!.requireSsl, isTrue);
      });

      test('$mode: adresler yer tutucudur (.invalid)', () {
        final dbHost = section(mode, 'database')!['host'] as String;
        final apiHost = section(mode, 'apiServer')!['publicHost'] as String;
        expect(dbHost, endsWith('.invalid'));
        expect(apiHost, endsWith('.invalid'));
      });

      test('$mode: Insights dışarı açık değil', () {
        expect(yamlByMode[mode]!.containsKey('insightsServer'), isFalse);
        expect(parse(mode).insightsServer, isNull);
        expect(parse(mode).insightsDatabaseAccessEnabled, isFalse);
      });
    }

    test('development ve test dataPath değerleri farklı ve moda özel', () {
      final dev = section('development', 'database')!['dataPath'] as String;
      final test = section('test', 'database')!['dataPath'] as String;
      expect(dev, isNot(test));
      expect(dev, '.serverpod/development/pgdata');
      expect(test, '.serverpod/test/pgdata');
    });

    test('development ve test aynı veritabanı adını paylaşmaz', () {
      expect(
        section('development', 'database')!['name'],
        isNot(section('test', 'database')!['name']),
      );
    });
  });

  group('oturum logu saklama', () {
    for (final mode in modes) {
      test('$mode: üç saklama değeri birlikte ayarlı', () {
        final logs = section(mode, 'sessionLogs')!;
        expect(logs.containsKey('cleanupInterval'), isTrue);
        expect(logs.containsKey('retentionPeriod'), isTrue);
        expect(logs.containsKey('retentionCount'), isTrue);
        final parsed = parse(mode).sessionLogs;
        expect(parsed.cleanupInterval, isNotNull);
        expect(parsed.retentionPeriod, isNotNull);
        expect(parsed.retentionCount, isNotNull);
        expect(parsed.cleanupInterval!, greaterThan(Duration.zero));
        expect(parsed.retentionPeriod!, greaterThan(Duration.zero));
        expect(parsed.retentionCount!, greaterThan(0));
      });
    }

    for (final mode in remoteModes) {
      test('$mode: saklama en çok 30 gün', () {
        expect(
          parse(mode).sessionLogs.retentionPeriod!,
          lessThanOrEqualTo(const Duration(days: 30)),
        );
      });

      test('$mode: konsol logu kapalı', () {
        expect(parse(mode).sessionLogs.consoleEnabled, isFalse);
      });
    }
  });

  group('gizli bilgi taraması', () {
    final secretKey = RegExp(
      r'password|passwd|secret|token|api[_-]?key|private[_-]?key',
      caseSensitive: false,
    );

    void walk(Object? node, String path, List<String> hits) {
      if (node is Map) {
        for (final entry in node.entries) {
          final key = '${entry.key}';
          if (secretKey.hasMatch(key)) hits.add('$path/$key');
          walk(entry.value, '$path/$key', hits);
        }
      } else if (node is List) {
        for (var i = 0; i < node.length; i++) {
          walk(node[i], '$path[$i]', hits);
        }
      }
    }

    for (final mode in modes) {
      test('$mode.yaml: parola ya da gizli anahtar alanı yok', () {
        final hits = <String>[];
        walk(yamlByMode[mode], mode, hits);
        expect(hits, isEmpty);
      });

      test('$mode.yaml: gizli değer kalıbı yok', () {
        final raw = rawByMode[mode]!;
        // Yorum satırları ve ortam değişkeni adları serbesttir; değerler değil.
        final code = raw
            .split('\n')
            .where((l) => !l.trimLeft().startsWith('#'))
            .join('\n');
        expect(code, isNot(matches(RegExp(r'[0-9a-fA-F]{32,}'))));
        expect(code, isNot(matches(RegExp(r'[A-Za-z0-9+/_-]{40,}={0,2}'))));
        expect(code, isNot(contains('://')));
        expect(code, isNot(contains('BEGIN ')));
      });
    }
  });

  group('passwords.example.yaml', () {
    late String raw;
    late YamlMap doc;

    setUpAll(() {
      raw = File(
        p.join(configDir.path, 'passwords.example.yaml'),
      ).readAsStringSync();
      doc = loadYaml(raw) as YamlMap;
    });

    test('bütün değerler yer tutucudur', () {
      final values = <String>[];
      void collect(Object? node) {
        if (node is Map) {
          node.values.forEach(collect);
        } else {
          values.add('$node');
        }
      }

      collect(doc);
      expect(values, isNotEmpty);
      for (final value in values) {
        expect(value, '<DEGER-GIRIN>');
      }
    });

    test('gerçek değer kalıbı içermiyor', () {
      expect(raw, isNot(matches(RegExp(r'[0-9a-fA-F]{32,}'))));
      expect(raw, isNot(matches(RegExp(r'[A-Za-z0-9+/_-]{40,}={0,2}'))));
      expect(raw, isNot(contains('BEGIN ')));
    });

    test('staging ve production için parola satırı yok', () {
      expect(doc.containsKey('staging'), isFalse);
      expect(doc.containsKey('production'), isFalse);
    });
  });
}
