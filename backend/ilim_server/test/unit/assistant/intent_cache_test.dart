import 'dart:convert';
import 'dart:io';

import 'package:ilim_server/src/assistant/cache/intent_cache.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_registry.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_snapshot.dart';
import 'package:ilim_server/src/assistant/output/intent_output_gate.dart';
import 'package:ilim_server/src/assistant/util/hmac_keyer.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/paths.dart';

const String _schemaStrict =
    'thinking=chat_template;disableThinking=true;strict=true;'
    'format=json_schema';
const String _objectLoose =
    'thinking=chat_template;disableThinking=true;strict=false;'
    'format=json_object';

/// B5 görev 16: niyet önbelleği (ADR 0024 §12). Sahte saatle.
void main() {
  late CatalogSnapshot catalog;
  late DateTime now;
  late IntentCache cache;

  const scope = IntentCacheScope(
    providerId: 'gemini',
    modelId: 'm1',
    promptVersion: 'quiz_intent_v1',
    requestSettings: _schemaStrict,
    catalogVersion: 'c1',
    intentSchemaVersion: 3,
  );

  setUpAll(() async {
    final root = await serverRoot();
    catalog = CatalogRegistry.load(
      Directory(p.join(root.path, 'assets', 'katalog')),
    ).current;
  });

  setUp(() {
    now = DateTime.utc(2026, 12, 19, 12);
    cache = IntentCache(
      keyer: HmacKeyer.withSecret(List<int>.filled(32, 3)),
      clock: () => now,
    );
  });

  OutputAccepted accepted({int count = 20}) => const IntentOutputGate().check(
    text: jsonEncode({
      'intent': 'create_round',
      'topics': ['ilmihal.namaz'],
      'question_count': count,
      'difficulty': null,
      'time_mode': null,
      'refusal_reason': null,
    }),
    finishReason: 'STOP',
    catalog: catalog,
  ) as OutputAccepted;

  test('isabet kanonik niyet JSONunu döndürür', () {
    cache.put('namaz 20 soru', scope, accepted());
    final hit = cache.get('namaz 20 soru', scope);
    expect(jsonDecode(hit!), accepted().intentJson);
  });

  test('büyük/küçük harf ve boşluk anahtarı değiştirmez (Türkçe)', () {
    cache.put('İslam   şartları', scope, accepted());
    expect(cache.get('islam şartları', scope), isNotNull);
    expect(cache.get('ıslam şartları', scope), isNull);
  });

  test('anahtarda düz metin yok', () {
    final key = cache.keyFor('gizli metin', scope);
    expect(key, isNot(contains('gizli')));
    expect(key, matches(RegExp(r'^[0-9a-f]{64}\|')));
  });

  test('her sürüm bileşeni anahtarı ayırır', () {
    cache.put('namaz', scope, accepted());
    for (final other in const [
      IntentCacheScope(
        providerId: 'fake',
        modelId: 'm1',
        promptVersion: 'quiz_intent_v1',
        requestSettings: _schemaStrict,
        catalogVersion: 'c1',
        intentSchemaVersion: 3,
      ),
      IntentCacheScope(
        providerId: 'gemini',
        modelId: 'm2',
        promptVersion: 'quiz_intent_v1',
        requestSettings: _schemaStrict,
        catalogVersion: 'c1',
        intentSchemaVersion: 3,
      ),
      IntentCacheScope(
        providerId: 'gemini',
        modelId: 'm1',
        promptVersion: 'quiz_intent_v2',
        requestSettings: _schemaStrict,
        catalogVersion: 'c1',
        intentSchemaVersion: 3,
      ),
      IntentCacheScope(
        providerId: 'gemini',
        modelId: 'm1',
        promptVersion: 'quiz_intent_v1',
        requestSettings: _schemaStrict,
        catalogVersion: 'c2',
        intentSchemaVersion: 3,
      ),
      IntentCacheScope(
        providerId: 'gemini',
        modelId: 'm1',
        promptVersion: 'quiz_intent_v1',
        requestSettings: _schemaStrict,
        catalogVersion: 'c1',
        intentSchemaVersion: 4,
      ),
      // İstek biçimi değişince (ör. json_schema → json_object) eski sonuç
      // dönmez.
      IntentCacheScope(
        providerId: 'gemini',
        modelId: 'm1',
        promptVersion: 'quiz_intent_v1',
        requestSettings: _objectLoose,
        catalogVersion: 'c1',
        intentSchemaVersion: 3,
      ),
      IntentCacheScope(
        providerId: 'gemini',
        modelId: 'm1',
        promptVersion: 'quiz_intent_v1',
        requestSettings:
            'thinking=reasoning_effort;disableThinking=true;strict=true;'
            'format=json_schema',
        catalogVersion: 'c1',
        intentSchemaVersion: 3,
      ),
    ]) {
      expect(cache.get('namaz', other), isNull);
    }
  });

  test('istek ayarları anahtarda ayrı bileşendir', () {
    final key = cache.keyFor('namaz', scope);
    expect(key.split('|'), contains(_schemaStrict));
    final other = IntentCacheScope(
      providerId: scope.providerId,
      modelId: scope.modelId,
      promptVersion: scope.promptVersion,
      requestSettings: _objectLoose,
      catalogVersion: scope.catalogVersion,
      intentSchemaVersion: scope.intentSchemaVersion,
    );
    expect(cache.keyFor('namaz', other), isNot(key));
  });

  test('farklı süreç gizli anahtarı farklı anahtar üretir', () {
    final other = IntentCache(keyer: HmacKeyer.random());
    expect(other.keyFor('namaz', scope), isNot(cache.keyFor('namaz', scope)));
  });

  test('24 saat sonra süresi dolar', () {
    cache.put('namaz', scope, accepted());
    now = now.add(const Duration(hours: 23, minutes: 59));
    expect(cache.get('namaz', scope), isNotNull);
    now = now.add(const Duration(minutes: 1));
    expect(cache.get('namaz', scope), isNull);
    expect(cache.length, 0);
    expect(cache.bytes, 0);
  });

  test('en çok 5000 kayıt, en eski kullanılan düşer (LRU)', () {
    expect(cache.maxEntries, 5000);
    for (var i = 0; i < 5000; i++) {
      cache.put('metin $i', scope, accepted());
    }
    expect(cache.get('metin 0', scope), isNotNull); // 0 tazelendi.
    cache.put('yeni', scope, accepted());
    expect(cache.length, 5000);
    expect(cache.get('metin 1', scope), isNull, reason: 'en eski kullanılan');
    expect(cache.get('metin 0', scope), isNotNull);
    expect(cache.get('yeni', scope), isNotNull);
  });

  test('bayt sınırı aşılırsa en eski düşer', () {
    final small = IntentCache(
      keyer: HmacKeyer.withSecret(List<int>.filled(32, 3)),
      clock: () => now,
      maxBytes: 600,
    );
    for (var i = 0; i < 10; i++) {
      small.put('metin $i', scope, accepted());
    }
    expect(small.bytes, lessThanOrEqualTo(600));
    expect(small.length, lessThan(10));
    expect(small.get('metin 9', scope), isNotNull);
    expect(small.get('metin 0', scope), isNull);
  });

  test('aynı anahtar üzerine yazılır, bayt sayımı doğru kalır', () {
    cache.put('namaz', scope, accepted());
    final first = cache.bytes;
    cache.put('namaz', scope, accepted(count: 30));
    expect(cache.length, 1);
    expect(cache.bytes, first);
    final json = jsonDecode(cache.get('namaz', scope)!) as Map<String, Object?>;
    expect(json['question_count'], 30);
  });

  test('yalnız çıktı kapısından geçmiş sonuç saklanabilir (tür denetimi)', () {
    // `put` imzası `OutputAccepted` ister; `OutputRejected` derlenmez.
    final void Function(String, IntentCacheScope, OutputAccepted) put =
        cache.put;
    put('namaz', scope, accepted());
    expect(cache.length, 1);
  });
}
