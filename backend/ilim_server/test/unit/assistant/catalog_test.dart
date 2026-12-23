import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_registry.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_snapshot.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../../support/paths.dart';

/// B5 görev 6: katalog sürümü (ADR 0024 §3).
///
/// ORTAK ALTIN DEĞER: [kCatalogFingerprintGolden] istemcideki
/// `catalog_fingerprint` testinde de aynen bulunur (Grup E). Konu ağacının
/// kimlikleri değişirse iki test birlikte güncellenir ve
/// `dart run tool/katalog_uret.dart` yeniden koşulur.
const String kCatalogFingerprintGolden =
    '395f379d4378b28807de7feedaa5d4d8dcdab2dac61348824fb520d005785122';

void main() {
  late Directory root;
  late CatalogSnapshot fromTree;

  setUpAll(() async {
    root = await serverRoot();
    final yaml = File(
      p.join(root.path, '..', '..', 'content', 'schema', 'konu-agaci.yaml'),
    ).readAsStringSync();
    fromTree = CatalogSnapshot.fromTree(
      loadYaml(yaml) as Map<Object?, Object?>,
    );
  });

  Directory assets() => Directory(p.join(root.path, 'assets', 'katalog'));

  test('konu ağacının parmak izi ortak altın değere eşit', () {
    expect(fromTree.fingerprint, kCatalogFingerprintGolden);
  });

  test('parmak izi formülü: sıralı kimliklerin SHA-256 özeti', () {
    expect(
      catalogFingerprint(['b', 'a']),
      catalogFingerprint(['a', 'b']),
    );
    expect(catalogFingerprint(['a', 'a', 'b']), catalogFingerprint(['a', 'b']));
    expect(
      catalogFingerprint(['a']),
      'ca978112ca1bbdcafac231b39a23dc4da786eff8147c4e72b9807785afee48bb',
    );
    expect(catalogFingerprint(['a', 'c']), isNot(catalogFingerprint(['a'])));
  });

  test('ad ve sıra değişikliği parmak izini değiştirmez', () {
    final renamed = CatalogSnapshot(
      groups: [
        for (final g in fromTree.groups)
          TopicGroup(id: g.id, name: '${g.name} (yeni)', order: 99 - g.order),
      ],
      topics: fromTree.topics,
    );
    expect(renamed.fingerprint, fromTree.fingerprint);
  });

  test('bayatlık: assets/katalog güncel anlık görüntüyle birebir', () {
    final registry = CatalogRegistry.load(assets());
    expect(
      registry.currentVersion,
      fromTree.fingerprint,
      reason: 'konu-agaci.yaml değişti: dart run tool/katalog_uret.dart',
    );
    final file = File(p.join(assets().path, '${fromTree.fingerprint}.json'));
    expect(
      file.readAsStringSync(),
      fromTree.encode(),
      reason: 'anlık görüntü bayat: dart run tool/katalog_uret.dart',
    );
  });

  test('anlık görüntü bütün grup ve konuları taşır', () {
    final registry = CatalogRegistry.load(assets());
    final current = registry.current;
    expect(current.groups.map((g) => g.id), [
      'ilmihal',
      'iman',
      'risale',
      'kuran_hadis',
      'siyer_ahlak',
    ]);
    expect(current.topics.map((t) => t.id), contains('ilmihal.namaz'));
    expect(current.allIds.toSet().length, current.allIds.length);
    // IntentValidator'a uygun katalog üretir.
    final catalog = current.toTopicCatalog();
    expect(catalog.topicById('ilmihal.namaz')?.name, 'Namaz');
  });

  test('bilinmeyen sürüm null; bilinen sürüm bulunur', () {
    final registry = CatalogRegistry.load(assets());
    expect(registry.lookup('0' * 64), isNull);
    expect(registry.lookup(kCatalogFingerprintGolden), isNotNull);
  });

  test('eski katalog desteklenir: birden çok sürüm, güncel ayrı', () {
    final old = CatalogSnapshot(
      groups: fromTree.groups,
      topics: fromTree.topics.where((t) => t.id != 'ilmihal.kurban'),
    );
    final registry = CatalogRegistry(
      snapshots: [old, fromTree],
      current: fromTree.fingerprint,
    );
    expect(registry.lookup(old.fingerprint), same(old));
    expect(registry.current, same(fromTree));
    expect(registry.versions, hasLength(2));
    expect(
      () => CatalogRegistry(snapshots: [old], current: fromTree.fingerprint),
      throwsArgumentError,
    );
  });

  test('içeriği değiştirilmiş anlık görüntü reddedilir', () {
    final json = fromTree.toJson();
    (json['topics']! as List).removeLast();
    expect(
      () => CatalogSnapshot.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, Object?>,
      ),
      throwsFormatException,
    );
  });

  test('dosya adı parmak iziyle uyuşmazsa yükleme reddedilir', () {
    final temp = Directory.systemTemp.createTempSync('katalog');
    addTearDown(() => temp.deleteSync(recursive: true));
    File(p.join(temp.path, '${'f' * 64}.json'))
        .writeAsStringSync(fromTree.encode());
    File(p.join(temp.path, 'index.json')).writeAsStringSync(
      jsonEncode({
        'current': 'f' * 64,
        'versions': ['f' * 64],
      }),
    );
    expect(() => CatalogRegistry.load(temp), throwsFormatException);
  });
}
