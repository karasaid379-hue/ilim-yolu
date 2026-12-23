/// Veri envanteri (`docs/magaza/veri-envanteri.yaml`) gerçek şemayla,
/// `app_meta` anahtarlarıyla ve diske yazan kodla karşılaştırılır.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart' show contentDbFileName;
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

const List<String> _fields = [
  'tablo',
  'sutun',
  'amac',
  'saklama_yeri',
  'nitelik',
  'disari_aktarim',
  'saklama_suresi',
  'yedekleme',
];

const Set<String> _natures = {'kişisel', 'teknik'};

/// Cihazda çalışan Dal 1 kaynak klasörleri.
const List<String> _sourceRoots = [
  'packages/ilim_core/lib',
  'packages/ilim_ui/lib',
  'packages/ilim_offline_data/lib',
  'packages/ilim_features/lib',
  'packages/ilim_audio/lib',
  'packages/ilim_l10n/lib',
  'apps/ilim_yolu/lib',
];

/// Dal 2 giriş noktası ve modülü: çevrimdışı yapıya girmez.
const List<String> _onlineSources = [
  'apps/ilim_yolu/lib/main_online.dart',
  'apps/ilim_yolu/lib/online/',
];

/// Diske yazan ya da dosya taşıyan kodun izleri.
final RegExp _writesFiles = RegExp(
  r'writeAsString|writeAsBytes|openWrite|\.rename\(|'
  r'sqlite3\.open\((?![^)]*OpenMode\.readOnly)|'
  r'NativeDatabase\.createInBackground|SharedPreferences',
);

void main() {
  final root = _repositoryRoot();
  late Map<String, Set<String>> schema;
  late Set<String> metaKeys;
  late Map<String, Object?> inventory;

  setUpAll(() async {
    inventory =
        _plain(
              loadYaml(
                File('$root/docs/magaza/veri-envanteri.yaml')
                    .readAsStringSync(),
              ),
            )!
            as Map<String, Object?>;
    schema = await _schema();
    metaKeys = _metaKeys(root);
  });

  test('envanter şema ve app_meta anahtarlarıyla birebir aynı', () {
    expect(checkInventory(inventory, schema, metaKeys), isEmpty);
  });

  test('şema ve anahtar listesi boş okunmadı', () {
    expect(
      schema.keys,
      containsAll(<String>[
        'profiles',
        'profile_settings',
        'rounds',
        'round_answers',
        'outbox',
        'badges',
        'app_meta',
      ]),
    );
    expect(metaKeys, containsAll(<String>['badges_pending', 'a5_backfill_v1']));
  });

  test('sema_surumu güncel şema sürümü', () {
    expect(inventory['sema_surumu'], UserDatabase.currentSchemaVersion);
  });

  test('app_meta yalnız tanınan anahtar sabitleriyle yazılır', () {
    const known = {'key', 'a5BackfillKey', 'badgesPendingKey'};
    final uses = RegExp(r'AppMetaCompanion\.insert\(\s*key:\s*([^,]+),');
    for (final file in _dartFiles(root, 'packages/ilim_offline_data/lib')) {
      if (file.path.endsWith('.g.dart')) continue;
      for (final match in uses.allMatches(file.readAsStringSync())) {
        expect(known, contains(match[1]!.trim()), reason: file.path);
      }
    }
  });

  test('dosya adı sabitleri envanterde', () {
    final paths = {for (final e in _entries(inventory, 'dosyalar')) e['sutun']};
    final gate = RegExp("recoveryGateFileName = '([^']+)'").firstMatch(
      File('$root/apps/ilim_yolu/lib/data_error_app.dart').readAsStringSync(),
    )![1]!;
    expect(
      paths,
      containsAll(<String>[
        'user/$userDbFileName',
        'content/$contentDbFileName',
        gate,
      ]),
    );
  });

  test('diske yazan her Dal 1 kaynağı envanterde anılıyor', () {
    final listed = _listedWriters(inventory);
    final writers = <String>{
      for (final source in _sourceRoots)
        for (final file in _dartFiles(root, source))
          if (_writesFiles.hasMatch(file.readAsStringSync()))
            file.path.replaceAll(r'\', '/').substring(root.length + 1),
    }..removeWhere((path) => _onlineSources.any(path.startsWith));
    expect(writers.difference(listed), isEmpty);
    for (final path in listed) {
      expect(File('$root/$path').existsSync(), isTrue, reason: path);
    }
  });

  test('user.db rollback günlüğüyle açılır (WAL değil)', () async {
    final directory = await Directory.systemTemp.createTemp('envanter');
    final db = UserDatabase(
      NativeDatabase(File.fromUri(directory.uri.resolve(userDbFileName))),
    );
    addTearDown(() async {
      await db.close();
      await directory.delete(recursive: true);
    });
    final row = await db.customSelect('PRAGMA journal_mode').getSingle();
    expect(row.data.values.single, 'delete');
  });

  group('öz test: eksik ya da fazla kayıt yakalanır', () {
    Map<String, Object?> copy() => _plain(inventory)! as Map<String, Object?>;
    List<Object?> list(Map<String, Object?> map, String name) =>
        map[name]! as List<Object?>;

    test('envanterde olmayan şema sütunu', () {
      final withColumn = {
        ...schema,
        'profiles': {...schema['profiles']!, 'e_posta'},
      };
      expect(checkInventory(inventory, withColumn, metaKeys), [
        'envanterde yok: profiles.e_posta',
      ]);
    });

    test('şemada olmayan envanter sütunu', () {
      final broken = copy();
      list(broken, 'sutunlar').add({
        for (final field in _fields) field: 'x',
        'tablo': 'profiles',
        'sutun': 'telefon',
        'nitelik': 'kişisel',
      });
      expect(checkInventory(broken, schema, metaKeys), [
        'şemada yok: profiles.telefon',
      ]);
    });

    test('silinen satır', () {
      final broken = copy();
      list(broken, 'sutunlar').removeAt(1);
      expect(checkInventory(broken, schema, metaKeys), hasLength(1));
    });

    for (final field in _fields) {
      test('boş alan: $field', () {
        final broken = copy();
        (list(broken, 'sutunlar').first! as Map<String, Object?>)[field] = ' ';
        expect(
          checkInventory(broken, schema, metaKeys),
          contains(startsWith('boş alan: sutunlar')),
        );
      });
    }

    test('geçersiz nitelik', () {
      final broken = copy();
      (list(broken, 'dosyalar').first! as Map<String, Object?>)['nitelik'] =
          'belki';
      expect(checkInventory(broken, schema, metaKeys), [
        startsWith('geçersiz nitelik'),
      ]);
    });

    test('yeni app_meta anahtarı', () {
      expect(checkInventory(inventory, schema, {...metaKeys, 'device.yeni'}), [
        'envanterde yok: app_meta anahtarı device.yeni',
      ]);
    });

    test('yinelenen satır', () {
      final broken = copy();
      final rows = list(broken, 'sutunlar');
      rows.add(rows.first);
      expect(checkInventory(broken, schema, metaKeys), [
        startsWith('yinelenen'),
      ]);
    });
  });
}

/// Envanterdeki sorunlar; boşsa uyumlu.
List<String> checkInventory(
  Map<String, Object?> inventory,
  Map<String, Set<String>> schema,
  Set<String> metaKeys,
) {
  final problems = <String>[];
  for (final section in ['sutunlar', 'app_meta', 'dosyalar']) {
    final seen = <String>{};
    for (final entry in _entries(inventory, section)) {
      final name = '${entry['tablo']}.${entry['sutun']}';
      for (final field in _fields) {
        final value = entry[field];
        if (value is! String || value.trim().isEmpty) {
          problems.add('boş alan: $section $name $field');
        }
      }
      final nature = entry['nitelik'];
      if (nature is String &&
          nature.trim().isNotEmpty &&
          !_natures.contains(nature)) {
        problems.add('geçersiz nitelik: $section $name');
      }
      if (!seen.add(name)) problems.add('yinelenen: $section $name');
    }
  }

  final columns = {
    for (final entry in _entries(inventory, 'sutunlar'))
      '${entry['tablo']}.${entry['sutun']}',
  };
  final actual = {
    for (final MapEntry(key: table, value: names) in schema.entries)
      for (final name in names) '$table.$name',
  };
  for (final name in actual.difference(columns)) {
    problems.add('envanterde yok: $name');
  }
  for (final name in columns.difference(actual)) {
    // Boş adlı satır yukarıda bildirildi.
    if (!name.split('.').any((part) => part.trim().isEmpty)) {
      problems.add('şemada yok: $name');
    }
  }

  final keys = {
    for (final entry in _entries(inventory, 'app_meta')) '${entry['sutun']}',
  };
  for (final key in metaKeys.difference(keys)) {
    problems.add('envanterde yok: app_meta anahtarı $key');
  }
  for (final key in keys.difference(metaKeys)) {
    problems.add('kodda yok: app_meta anahtarı $key');
  }
  return problems;
}

List<Map<String, Object?>> _entries(
  Map<String, Object?> inventory,
  String key,
) => (inventory[key]! as List<Object?>).cast<Map<String, Object?>>();

Set<String> _listedWriters(Map<String, Object?> inventory) => {
  for (final entry in _entries(inventory, 'dosyalar'))
    ...?(entry['yazan_kod'] as List<Object?>?)?.cast<String>(),
  for (final entry in _entries(inventory, 'cihazda_calismayan_yazicilar'))
    entry['yol']! as String,
};

/// YAML ağacının değiştirilebilir, düz Dart kopyası.
Object? _plain(Object? node) => switch (node) {
  final Map<Object?, Object?> map => <String, Object?>{
    for (final MapEntry(:key, :value) in map.entries)
      key! as String: _plain(value),
  },
  final List<Object?> list => <Object?>[for (final item in list) _plain(item)],
  _ => node,
};

/// Güncel şemanın tabloları ve sütunları (gerçek bir veritabanından).
Future<Map<String, Set<String>>> _schema() async {
  final db = UserDatabase(NativeDatabase.memory());
  try {
    final rows = await db
        .customSelect(
          'SELECT m.name AS t, c.name AS c FROM sqlite_master m '
          'JOIN pragma_table_info(m.name) c '
          "WHERE m.type = 'table' AND m.name NOT LIKE 'sqlite_%'",
        )
        .get();
    final schema = <String, Set<String>>{};
    for (final row in rows) {
      schema
          .putIfAbsent(row.read<String>('t'), () => {})
          .add(row.read<String>('c'));
    }
    return schema;
  } finally {
    await db.close();
  }
}

/// Kaynaktaki `app_meta` anahtar sabitleri: `AppMetaKeys` üyeleri ve
/// `const String ...Key` sabitleri.
Set<String> _metaKeys(String root) {
  final keys = <String>{};
  final member = RegExp(r"static const String \w+\s*=\s*'([^']+)'");
  final topLevel = RegExp(r"^const String \w+Key = '([^']+)'", multiLine: true);
  for (final file in _dartFiles(root, 'packages/ilim_offline_data/lib/src')) {
    final text = file.readAsStringSync();
    keys.addAll(topLevel.allMatches(text).map((m) => m[1]!));
    final start = text.indexOf('abstract final class AppMetaKeys');
    if (start >= 0) {
      final body = text.substring(start, text.indexOf('\n}', start));
      keys.addAll(member.allMatches(body).map((m) => m[1]!));
    }
  }
  return keys;
}

Iterable<File> _dartFiles(String root, String relative) =>
    Directory('$root/$relative')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

/// Envanterin bulunduğu depo kökü (`/` ayraçlı).
String _repositoryRoot() {
  var directory = Directory.current;
  while (!File('${directory.path}/docs/magaza/veri-envanteri.yaml')
      .existsSync()) {
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('depo kökü bulunamadı');
    }
    directory = parent;
  }
  return directory.path.replaceAll(r'\', '/');
}
