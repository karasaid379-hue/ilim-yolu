// Uygulamanın içerik paketinden kurduğu konu kataloğu, sunucunun güncel
// katalog anlık görüntüsüyle aynı kimlikleri mi taşıyor (B5; ADR 0024 §3).
//
// Akıllı Rehber çevrimiçi anlamada `catalogVersion` olarak
// `catalogVersionOf(topicCatalogProvider)` gönderir; katalog paketten
// (content.db, `DriftContentRepository`) okunur. Sunucu kataloğunu konu
// ağacından üretir (`backend/ilim_server/tool/katalog_uret.dart`). Paket
// sorusuz bir konuyu atlarsa ya da ağaçta olmayan bir konu taşırsa iki
// parmak izi ayrışır ve sunucu her isteği `catalogUnsupported` ile reddeder.
//
// Parmak izi yalnız grup ve alt konu kimliklerinden hesaplanır. Uygulamanın
// testleri Dal 2 paketlerini import edemediği için (`tool/sinir_kontrol.sh`)
// zincir iki testle kurulur:
// 1. Bu test: paketten kurulan kataloğun kimlik kümesi = sunucunun güncel
//    anlık görüntüsünün kimlik kümesi (fark konu kimliğiyle yazılır).
// 2. `packages/ilim_online_data/test/catalog_fingerprint_test.dart`
//    ("anlık görüntüden kurulan TopicCatalog"): aynı kimliklerle kurulan
//    `TopicCatalog` için `catalogVersionOf` = sunucunun `current` değeri.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';

void main() {
  // `flutter test` uygulama klasöründen koşar.
  final repo = Directory.current.parent.parent;
  final pack = File('${Directory.current.path}/assets/content/content.db');
  final katalog = '${repo.path}/backend/ilim_server/assets/katalog';

  late ContentDatabase database;
  late TopicCatalog catalog;

  setUpAll(() async {
    expect(pack.existsSync(), isTrue, reason: 'geliştirme paketi yok');
    database = ContentDatabase.openReadOnly(pack);
    catalog = await DriftContentRepository(database).topicCatalog();
  });

  tearDownAll(() async => database.close());

  Set<String> serverIds() {
    final index = jsonDecode(
      File('$katalog/index.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final current = index['current']! as String;
    final snapshot = jsonDecode(
      File('$katalog/$current.json').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(snapshot['fingerprint'], current);
    return {
      for (final g in snapshot['groups']! as List<Object?>)
        (g! as Map<String, Object?>)['id']! as String,
      for (final t in snapshot['topics']! as List<Object?>)
        (t! as Map<String, Object?>)['id']! as String,
    };
  }

  Set<String> catalogIds() => {
    for (final g in catalog.groups) g.id,
    for (final t in catalog.topics) t.id,
  };

  test('paketteki sorusuz konular katalogdan atlanmaz', () async {
    final rows = await database
        .customSelect(
          'SELECT t.id AS id FROM topics t WHERE t.parent_id IS NOT NULL '
          'AND NOT EXISTS (SELECT 1 FROM questions q WHERE q.topic_id = t.id)',
        )
        .get();
    final empty = {for (final row in rows) row.read<String>('id')};
    final missing = empty.difference(catalogIds());
    expect(
      missing,
      isEmpty,
      reason: 'sorusuz konu katalogdan atlandı: ${missing.join(', ')}',
    );
  });

  test('paketten kurulan kataloğun kimlikleri sunucunun güncel anlık '
      'görüntüsüyle birebir aynı', () {
    final server = serverIds();
    final local = catalogIds();
    final onlyServer = server.difference(local);
    final onlyPack = local.difference(server);
    expect(
      onlyServer,
      isEmpty,
      reason:
          'sunucuda var, pakette yok (paket sorusuz konuyu atlıyor olabilir): '
          '${onlyServer.join(', ')}',
    );
    expect(
      onlyPack,
      isEmpty,
      reason:
          'pakette var, sunucuda yok (katalog_uret yeniden koşulmalı): '
          '${onlyPack.join(', ')}',
    );
  });
}
