import 'dart:io';

import 'package:test/test.dart';

/// `ilim_online_contracts` bağımlılık korumaları (B0).
///
/// Sözleşme paketi hem sunucu hem istemci tarafından kullanılır. Çalışma
/// zamanında yalnız `serverpod_serialization`'a bağlıdır; sunucu, veritabanı,
/// ağ ve Flutter paketleri ile `ilim_core` çalışma zamanında yasaktır.
/// `ilim_core` yalnız `dev_dependencies` içinde, `outbox_payload_compat_test`
/// için bulunabilir (puan hesabı sözleşmeye girmez).
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();

  /// Bir üst düzey bölümün (ör. `dependencies:`) doğrudan paket adları.
  Set<String> section(String name) {
    final lines = pubspec.split('\n');
    final start = lines.indexWhere((l) => l.trimRight() == '$name:');
    if (start < 0) return <String>{};
    final names = <String>{};
    for (final line in lines.skip(start + 1)) {
      if (line.isNotEmpty && !line.startsWith(' ') && !line.startsWith('#')) {
        break; // sonraki bölüm
      }
      final match = RegExp(r'^  ([a-z0-9_]+):').firstMatch(line);
      if (match != null) names.add(match.group(1)!);
    }
    return names;
  }

  List<File> dartFiles(String dir) =>
      Directory(dir)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

  test(
    'çalışma zamanı bağımlılıkları tam olarak yalnız serverpod_serialization',
    () {
      expect(section('dependencies'), {'serverpod_serialization'});
    },
  );

  test(
    'yasak paketler hiçbir bölümde bulunmaz (ilim_core yalnız dev olabilir)',
    () {
      final all = {...section('dependencies'), ...section('dev_dependencies')};
      for (final name in [
        'serverpod',
        'serverpod_client',
        'serverpod_database',
        'serverpod_shared',
        'postgres',
        'relic',
        'http',
        'dio',
        'flutter',
        'ilim_ui',
        'ilim_features',
        'ilim_offline_data',
        'ilim_audio',
        'ilim_l10n',
      ]) {
        expect(all.contains(name), isFalse, reason: '$name eklenmemeli');
      }
      expect(section('dependencies').contains('ilim_core'), isFalse);
      expect(section('dev_dependencies').contains('ilim_core'), isTrue);
    },
  );

  test(
    'lib/ kodu yasak paketleri ve dart:io, dart:ui, dart:html içe aktarmaz',
    () {
      final forbidden = RegExp(
        r'''import\s+['"](package:(serverpod|serverpod_client|serverpod_database|'''
        r'''postgres|relic|http|dio|flutter|ilim_core|ilim_[a-z_]+)(/|['"])'''
        r'''|dart:(io|ui|html|js_interop))''',
      );
      final offenders = <String>[];
      for (final file in dartFiles('lib')) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (!forbidden.hasMatch(line)) continue;
          // Kendi paketimiz ve serverpod_serialization serbesttir.
          if (line.contains('package:ilim_online_contracts/')) continue;
          offenders.add('${file.path}:${i + 1}: $line');
        }
      }
      expect(offenders, isEmpty);
    },
  );

  test('lib/ kodu yalnız serverpod_serialization paketini içe aktarır', () {
    final packageImport = RegExp(
      r'''(?:import|export)\s+['"]package:([a-z0-9_]+)/''',
    );
    final used = <String>{};
    for (final file in dartFiles('lib')) {
      for (final match in packageImport.allMatches(file.readAsStringSync())) {
        used.add(match.group(1)!);
      }
    }
    expect(
      used.difference({'serverpod_serialization', 'ilim_online_contracts'}),
      isEmpty,
    );
  });
}
