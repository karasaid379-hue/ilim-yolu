import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// Katalog parmak izi (ADR 0024 §3).
///
/// ORTAK ALTIN DEĞER: sunucudaki
/// `backend/ilim_server/test/unit/assistant/catalog_test.dart`
/// (`kCatalogFingerprintGolden`) aynı değeri test eder. Konu ağacının
/// kimlikleri değişirse iki test birlikte güncellenir ve sunucuda
/// `dart run tool/katalog_uret.dart` yeniden koşulur.
const String kCatalogFingerprintGolden =
    '395f379d4378b28807de7feedaa5d4d8dcdab2dac61348824fb520d005785122';

void main() {
  // `dart test` paket klasöründen koşar.
  final repo = Directory.current.parent.parent;

  List<String> treeIds() {
    final tree = loadYaml(
      File('${repo.path}/content/schema/konu-agaci.yaml').readAsStringSync(),
    ) as YamlMap;
    return [
      for (final group in tree['gruplar'] as YamlList) ...[
        (group as YamlMap)['id'] as String,
        for (final topic in group['konular'] as YamlList)
          (topic as YamlMap)['id'] as String,
      ],
    ];
  }

  test('konu ağacının parmak izi ortak altın değere eşit', () {
    expect(catalogFingerprint(treeIds()), kCatalogFingerprintGolden);
  });

  test('sunucunun güncel katalog anlık görüntüsüyle aynı', () {
    final dir = '${repo.path}/backend/ilim_server/assets/katalog';
    final index = jsonDecode(
      File('$dir/index.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final current = index['current']! as String;
    expect(current, kCatalogFingerprintGolden);
    final snapshot = jsonDecode(
      File('$dir/$current.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final ids = [
      for (final g in snapshot['groups']! as List<Object?>)
        (g! as Map<String, Object?>)['id']! as String,
      for (final t in snapshot['topics']! as List<Object?>)
        (t! as Map<String, Object?>)['id']! as String,
    ];
    expect(catalogFingerprint(ids), current);
  });

  test(
    'sıra ve yineleme sonucu değiştirmez; kimlik değişikliği değiştirir',
    () {
      final ids = treeIds();
      expect(
        catalogFingerprint(ids.reversed.followedBy(ids.take(3))),
        kCatalogFingerprintGolden,
      );
      expect(
        catalogFingerprint([...ids, 'ilmihal.yeni']),
        isNot(kCatalogFingerprintGolden),
      );
    },
  );

  test('biçim: 64 küçük harfli onaltılık', () {
    expect(catalogFingerprint(const ['a']), matches(RegExp(r'^[0-9a-f]{64}$')));
  });

  test('catalogVersionOf: grup ve alt konu kimlikleri', () {
    final catalog = TopicCatalog(
      groups: const [TopicGroup(id: 'ilmihal', name: 'İlmihal', order: 1)],
      topics: const [
        Topic(
          id: 'ilmihal.namaz',
          groupId: 'ilmihal',
          name: 'Namaz',
          order: 1,
          minLevel: AgeLevel.fidan,
        ),
      ],
      aliases: const {
        'ilmihal.namaz': ['namaz'],
      },
    );
    expect(
      catalogVersionOf(catalog),
      catalogFingerprint(const ['ilmihal', 'ilmihal.namaz']),
    );
  });

  // Uygulama tarafı: apps/ilim_yolu/test/catalog_fingerprint_app_test.dart
  // paketten (content.db) kurulan kataloğun kimliklerinin bu anlık
  // görüntüyle aynı olduğunu sınar. Bu test, aynı kimliklerle kurulan bir
  // TopicCatalog için istemcinin gönderdiği değerin (catalogVersionOf)
  // sunucunun güncel değerine eşit olduğunu sınar.
  test('anlık görüntüden kurulan TopicCatalog: catalogVersionOf = sunucunun '
      'güncel değeri', () {
    final dir = '${repo.path}/backend/ilim_server/assets/katalog';
    final current =
        (jsonDecode(File('$dir/index.json').readAsStringSync())
                as Map<String, Object?>)['current']!
            as String;
    final snapshot = jsonDecode(
      File('$dir/$current.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final groups = [
      for (final g in snapshot['groups']! as List<Object?>)
        g! as Map<String, Object?>,
    ];
    final topics = [
      for (final t in snapshot['topics']! as List<Object?>)
        t! as Map<String, Object?>,
    ];
    final catalog = TopicCatalog(
      groups: [
        for (final g in groups)
          TopicGroup(
            id: g['id']! as String,
            name: g['name']! as String,
            order: g['order']! as int,
          ),
      ],
      topics: [
        for (final t in topics)
          Topic(
            id: t['id']! as String,
            groupId: t['groupId']! as String,
            name: t['name']! as String,
            order: t['order']! as int,
            minLevel: AgeLevel.values.byName(t['minLevel']! as String),
          ),
      ],
    );
    expect(catalog.topics, isNotEmpty);
    expect(catalogVersionOf(catalog), current);
    expect(current, kCatalogFingerprintGolden);
  });
}
