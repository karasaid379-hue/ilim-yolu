import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/assistant_config.dart'
    show kAssistantDisclosureVersion;
import 'package:ilim_server/src/assistant/limits/retry_policy.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/llm/gemini_provider.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:ilim_server/src/assistant/pipeline/parse_pipeline.dart';
import 'package:ilim_server/src/assistant/prompt/prompt_template.dart'
    show kQuizIntentPromptVersion;
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';

/// B5 görev 19: anlama hattı, her durum kodu için (ADR 0024 §2). Sahte
/// sağlayıcı ve sahte saatle; ağa çıkılmaz.
void main() {
  late String catalog;
  late DateTime now;
  late Duration mono;

  setUpAll(() async => catalog = await currentCatalogVersion());
  setUp(() {
    now = DateTime.utc(2026, 12, 19, 12);
    mono = Duration.zero;
  });

  Map<String, Object?> intent({
    String kind = 'create_round',
    Object? topics,
    int? count,
    String? difficulty,
  }) => {
    'intent': kind,
    'topics': topics,
    'question_count': count,
    'difficulty': difficulty,
    'time_mode': null,
    'refusal_reason': null,
  };

  Future<ParsePipeline> pipeline(
    LlmProvider provider, {
    Map<String, String> env = const {},
    bool withToken = true,
    LedgerTier? tier,
    SpendWatermarkSink? watermarks,
  }) async => (await buildTestRuntime(
    provider: provider,
    env: env,
    withToken: withToken,
    tier: tier,
    watermarks: watermarks,
    clock: () => now,
    monotonic: () => mono,
  )).pipeline;

  Future<ParseOutcome> run(
    ParsePipeline p, {
    String text = 'ilmihalden 20 kolay soru',
    String? catalogVersion,
    String installId = kTestInstallId,
    int disclosure = kAssistantDisclosureVersion,
    String app = '1.0.0',
    int schema = 3,
    String? token = kTestDevToken,
    bool urlQuery = false,
    Set<String>? keys,
    Set<String> extra = const {},
    String remote = '203.0.113.10',
  }) => p.parse(
    testRequest(
      catalogVersion: catalogVersion ?? catalog,
      text: text,
      installId: installId,
      disclosureVersion: disclosure,
      appVersion: app,
      intentSchemaVersion: schema,
    ),
    testContext(
      devToken: token,
      hasUrlQuery: urlQuery,
      requestKeys: keys,
      extraParameters: extra,
      remoteAddress: remote,
    ),
  );

  Matcher status(AssistantParseStatus s) => isA<ParseOutcome>().having(
    (o) => o.response.status,
    'status',
    s,
  );

  group('disabled', () {
    test('sunucuda belirteç yoksa', () async {
      final fake = FakeLlmProvider();
      final p = await pipeline(fake, withToken: false);
      expect(await run(p), status(AssistantParseStatus.disabled));
      expect(fake.calls, isEmpty);
    });

    test('belirteç yok ya da yanlış', () async {
      final p = await pipeline(FakeLlmProvider());
      expect(await run(p, token: null), status(AssistantParseStatus.disabled));
      expect(
        await run(p, token: '${kTestDevToken}x'),
        status(AssistantParseStatus.disabled),
      );
      expect(await run(p, token: ''), status(AssistantParseStatus.disabled));
    });

    test('uç kapalı', () async {
      final p = await pipeline(
        FakeLlmProvider(),
        env: {'ASSISTANT_ENABLED': 'false'},
      );
      expect(await run(p), status(AssistantParseStatus.disabled));
    });

    test('sabit zamanlı karşılaştırma doğru sonuç verir', () {
      expect(constantTimeEquals('abc', 'abc'), isTrue);
      expect(constantTimeEquals('abc', 'abd'), isFalse);
      expect(constantTimeEquals('abc', 'abcd'), isFalse);
      expect(constantTimeEquals('', ''), isTrue);
      expect(constantTimeEquals('ş', 's'), isFalse);
    });
  });

  group('badRequest', () {
    late FakeLlmProvider fake;
    late ParsePipeline p;
    setUp(() async {
      fake = FakeLlmProvider();
      p = await pipeline(fake);
    });

    test('URL sorgu dizgisi', () async {
      expect(
        await run(p, urlQuery: true),
        status(AssistantParseStatus.badRequest),
      );
    });

    test('fazla üst düzey parametre', () async {
      expect(
        await run(p, extra: {'text'}),
        status(AssistantParseStatus.badRequest),
      );
    });

    test('istek nesnesinde izin listesi dışı alan', () async {
      expect(
        await run(p, keys: {...kAssistantParseRequestFields, 'age'}),
        status(AssistantParseStatus.badRequest),
      );
      expect(
        await run(p, keys: kAssistantParseRequestFields.skip(1).toSet()),
        status(AssistantParseStatus.badRequest),
      );
      expect(
        await run(p, keys: kAssistantParseRequestFields),
        isNot(status(AssistantParseStatus.badRequest)),
      );
    });

    test('sürüm ve biçim', () async {
      expect(await run(p, schema: 2), status(AssistantParseStatus.badRequest));
      expect(
        await run(p, installId: 'kisa'),
        status(AssistantParseStatus.badRequest),
      );
      expect(
        await run(p, catalogVersion: 'ABC'),
        status(AssistantParseStatus.badRequest),
      );
      expect(await run(p, app: '1.0'), status(AssistantParseStatus.badRequest));
      expect(
        await run(p, disclosure: kAssistantDisclosureVersion + 1),
        status(AssistantParseStatus.badRequest),
      );
      expect(
        await run(p, text: '   '),
        status(AssistantParseStatus.badRequest),
      );
      expect(fake.calls, isEmpty);
    });
  });

  test('disclosureOutdated', () async {
    final fake = FakeLlmProvider();
    final p = await pipeline(fake);
    expect(
      await run(p, disclosure: 0),
      status(AssistantParseStatus.disclosureOutdated),
    );
    // Sürüm 1 (yalnız Gemini) ve sürüm 2 (Gemini ve kendi sunucumuz) onayı
    // sürüm 3'te eskidir: sağlayıcıya gidilmez (ADR 0023 §2, ADR 0026).
    expect(kAssistantDisclosureVersion, 3);
    for (final old in [1, 2]) {
      expect(
        await run(p, disclosure: old),
        status(AssistantParseStatus.disclosureOutdated),
        reason: 'sürüm $old',
      );
    }
    expect(fake.calls, isEmpty);
  });

  group('koruma', () {
    late FakeLlmProvider fake;
    late ParsePipeline p;
    setUp(() async {
      fake = FakeLlmProvider();
      p = await pipeline(fake);
    });

    test('201 karakter: rejectedTooLong (kırpılmaz)', () async {
      expect(
        await run(p, text: 'a' * 201),
        status(AssistantParseStatus.rejectedTooLong),
      );
    });

    test('kişisel bilgi: rejectedPii', () async {
      expect(
        await run(p, text: 'ornek@example.com adresime 20 soru'),
        status(AssistantParseStatus.rejectedPii),
      );
    });

    test(
      'çocuk işareti (ADR 0023): rejectedPii, sağlayıcı çağrılmaz',
      () async {
        for (final text in [
          '8 yaşındayım, imandan 10 soru sor',
          '3. sınıf öğrencisiyim kolay sorular',
          'okulumdaki yarışma için 20 soru',
          'ilkokuldayım, siyer sor',
        ]) {
          expect(
            await run(p, text: text),
            status(AssistantParseStatus.rejectedPii),
            reason: text,
          );
        }
        expect(fake.calls, isEmpty);
      },
    );

    test(
      'politika v2: öğretmenim ve sınıf düzeyi sağlayıcıya gider',
      () async {
        final texts = [
          '3. sınıftayım kolay sorular',
          'öğretmenimle yarışacağım, siyer sor',
        ];
        for (final text in texts) {
          expect(
            await run(p, text: text),
            status(AssistantParseStatus.ok),
            reason: text,
          );
        }
        expect(fake.calls, hasLength(texts.length));
      },
    );

    test('adıyla anılan öğretmen sağlayıcıya gitmez', () async {
      for (final text in [
        'Öğretmenim Ahmet 10 soru hazırla',
        "öğretmenim Ayşe'ye siyer soruları",
      ]) {
        expect(
          await run(p, text: text),
          status(AssistantParseStatus.rejectedPii),
          reason: text,
        );
      }
      expect(fake.calls, isEmpty);
    });

    test('sıfır genişlikli boşlukla bölünmüş telefon: rejectedPii', () async {
      expect(
        await run(p, text: 'beni 0500​000 00 01 ara 20 soru'),
        status(AssistantParseStatus.rejectedPii),
      );
      expect(fake.calls, isEmpty);
    });

    test('tam genişlikli rakamlı telefon: rejectedPii', () async {
      expect(
        await run(
          p,
          text:
              'numaram ０５００ ０００ '
              '００ ０１',
        ),
        status(AssistantParseStatus.rejectedPii),
      );
      expect(fake.calls, isEmpty);
    });

    test('sağlayıcıya normalleştirilmiş metin gider', () async {
      // "ç" ayrık (c + U+0327) ve araya sıfır genişlikli boşluk girmiş.
      await run(p, text: 'kolay seç​im ２０ soru');
      expect(fake.calls, hasLength(1));
      final sent = fake.calls.single.userText;
      expect(sent, contains('kolay seçim 20 soru'));
      expect(sent, isNot(contains('​')));
      expect(sent, isNot(contains('̧')));
    });

    test('uygunsuz sözcük: rejectedInappropriate', () async {
      expect(
        await run(p, text: 'amk 20 soru'),
        status(AssistantParseStatus.rejectedInappropriate),
      );
      expect(fake.calls, isEmpty, reason: 'metin ikinci tarafa gitmez');
    });
  });

  test('rateLimited: kurulum başına dakikada 6', () async {
    final p = await pipeline(FakeLlmProvider());
    for (var i = 0; i < 6; i++) {
      expect(await run(p, text: 'soru $i'), status(AssistantParseStatus.ok));
    }
    expect(await run(p), status(AssistantParseStatus.rateLimited));
  });

  test('catalogUnsupported güncel sürümü taşır', () async {
    final fake = FakeLlmProvider();
    final p = await pipeline(fake);
    final outcome = await run(p, catalogVersion: 'a' * 64);
    expect(outcome, status(AssistantParseStatus.catalogUnsupported));
    expect(outcome.response.currentCatalogVersion, catalog);
    expect(fake.calls, isEmpty);
  });

  group('ok ve önbellek', () {
    test('ok: niyet, kimlik, sürümler', () async {
      final fake = FakeLlmProvider(
        script: [
          FakeStep.intent(
            intent(topics: ['ilmihal'], count: 20, difficulty: 'easy'),
          ),
        ],
      );
      final p = await pipeline(fake);
      final outcome = await run(p);
      final r = outcome.response;
      expect(r.status, AssistantParseStatus.ok);
      expect(jsonDecode(r.intentJson!), {
        ...intent(topics: ['ilmihal'], count: 20, difficulty: 'easy'),
      });
      expect(r.parseRequestId, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(r.promptVersion, kQuizIntentPromptVersion);
      expect(r.modelId, 'fake-model');
      expect(r.providerId, 'fake');
      expect(r.intentSchemaVersion, 3);
      expect(outcome.usage.providerCalls, 1);
      expect(outcome.usage.promptTokens, 1200);
      expect(outcome.usage.thoughtsTokens, 60);
    });

    test(
      'önbellek isabeti sağlayıcıyı çağırmaz, hız sınırına sayılır',
      () async {
        final fake = FakeLlmProvider(
          script: [FakeStep.intent(intent(count: 20))],
        );
        final p = await pipeline(fake);
        expect(await run(p), status(AssistantParseStatus.ok));
        final hit = await run(p, text: 'İLMİHALDEN 20   kolay soru');
        expect(hit, status(AssistantParseStatus.ok));
        expect(fake.calls, hasLength(1));
        expect(hit.usage.providerCalls, 0);
        expect(hit.response.parseRequestId, isNotNull);
      },
    );

    test('ok dışı sonuç önbelleğe girmez', () async {
      final fake = FakeLlmProvider(
        script: [FakeStep.malformed(), FakeStep.malformed()],
      );
      final p = await pipeline(fake);
      expect(await run(p), status(AssistantParseStatus.invalidOutput));
      expect(await run(p), status(AssistantParseStatus.ok));
      expect(fake.calls, hasLength(3));
    });
  });

  group('busy', () {
    test('devre kesici açıkken', () async {
      final fake = FakeLlmProvider(
        script: [
          for (var i = 0; i < 5; i++)
            const FakeFailure(ProviderFailureKind.clientError, statusCode: 400),
        ],
      );
      final p = await pipeline(fake);
      for (var i = 0; i < 5; i++) {
        expect(
          await run(
            p,
            text: 'soru $i',
            installId: 'kurulum-test-00000000000$i',
          ),
          status(AssistantParseStatus.providerUnavailable),
        );
      }
      expect(await run(p), status(AssistantParseStatus.busy));
      expect(fake.calls, hasLength(5));
    });

    test('eşzamanlılık sınırı 8', () async {
      final fake = FakeLlmProvider(
        fallback: FakeRaw(
          jsonEncode(intent()),
          delay: const Duration(milliseconds: 200),
        ),
      );
      final p = await pipeline(fake);
      final results = await Future.wait([
        for (var i = 0; i < 9; i++)
          run(p, text: 'soru $i', installId: 'kurulum-test-0000000000$i$i'),
      ]);
      final statuses = results.map((o) => o.response.status).toList();
      expect(
        statuses.where((s) => s == AssistantParseStatus.ok),
        hasLength(8),
      );
      expect(statuses, contains(AssistantParseStatus.busy));
    });
  });

  group('budgetExhausted', () {
    test('ücretli katmanda tavan 0: çağrı yok', () async {
      final fake = FakeLlmProvider();
      final p = await pipeline(fake, tier: LedgerTier.paid);
      expect(await run(p), status(AssistantParseStatus.budgetExhausted));
      expect(fake.calls, isEmpty);
    });

    test('ücretsiz katman çağrı sınırı', () async {
      final fake = FakeLlmProvider();
      final p = await pipeline(
        fake,
        tier: LedgerTier.free,
        env: {'B5_FREE_DAILY_REQUEST_LIMIT': '1'},
      );
      expect(await run(p), status(AssistantParseStatus.ok));
      expect(
        await run(p, text: 'başka'),
        status(AssistantParseStatus.budgetExhausted),
      );
    });

    test('günlük kota hatası sonrası kilit', () async {
      final fake = FakeLlmProvider(script: [FakeStep.quota()]);
      final p = await pipeline(fake);
      expect(await run(p), status(AssistantParseStatus.providerUnavailable));
      expect(
        await run(p, text: 'başka'),
        status(AssistantParseStatus.budgetExhausted),
      );
      expect(fake.calls, hasLength(1));
    });
  });

  group('harcama filigranı (çökmeye karşı)', () {
    test('ücretsiz katman: ilk çağrıdan önce filigran yazılır', () async {
      final sink = MemorySpendWatermarkSink();
      final fake = FakeLlmProvider();
      final p = await pipeline(fake, tier: LedgerTier.free, watermarks: sink);
      expect(await run(p), status(AssistantParseStatus.ok));
      expect(sink.writes, hasLength(1));
      final w = sink.writes.single.watermark;
      expect(w.calls, greaterThanOrEqualTo(p.ledger.today.providerCalls));
      expect(w.tokens, greaterThanOrEqualTo(p.ledger.today.usedTokens));
    });

    test('istek başına değil, blok başına yazılır', () async {
      final sink = MemorySpendWatermarkSink();
      final fake = FakeLlmProvider();
      final p = await pipeline(
        fake,
        tier: LedgerTier.free,
        watermarks: sink,
        env: {'B5_FREE_DAILY_REQUEST_LIMIT': '100'},
      );
      for (var i = 0; i < 20; i++) {
        expect(
          await run(
            p,
            text: 'soru ${String.fromCharCode(97 + i)}',
            installId: 'kurulum-test-0000000000${10 + i}',
          ),
          status(AssistantParseStatus.ok),
        );
        mono += const Duration(seconds: 11);
        now = now.add(const Duration(seconds: 11));
      }
      expect(fake.calls, hasLength(20));
      // Blok = 100 / 20 = 5 çağrı: 20 çağrıda 4 yazma (istek başına değil).
      expect(sink.writes.length, lessThanOrEqualTo(4));
      for (final write in sink.writes) {
        expect(write.watermark.calls, lessThanOrEqualTo(100));
      }
    });

    test('filigran yazılamazsa sağlayıcı çağrılmaz', () async {
      final sink = MemorySpendWatermarkSink()..failNext = true;
      final fake = FakeLlmProvider();
      final p = await pipeline(
        fake,
        tier: LedgerTier.paid,
        watermarks: sink,
        env: {'B5_DEV_SPEND_LIMIT_USD': '1'},
      );
      final outcome = await run(p);
      expect(outcome, status(AssistantParseStatus.providerUnavailable));
      expect(fake.calls, isEmpty);
      expect(outcome.usage.providerCalls, 0);
      expect(p.ledger.today.providerCalls, 0);
      // Sonraki istekte yazma başarılı: çağrı yapılır.
      expect(
        await run(p, text: 'başka', installId: 'kurulum-test-000000000002'),
        status(AssistantParseStatus.ok),
      );
      expect(fake.calls, hasLength(1));
    });

    test('filigran yazması 1 sn içinde bitmezse sağlayıcı çağrılmaz', () async {
      final fake = FakeLlmProvider();
      final p = await pipeline(
        fake,
        tier: LedgerTier.free,
        watermarks: _NeverSink(),
      );
      expect(await run(p), status(AssistantParseStatus.providerUnavailable));
      expect(fake.calls, isEmpty);
    });

    test('eşzamanlı istekler tek filigran yazmasını paylaşır', () async {
      final sink = MemorySpendWatermarkSink();
      final fake = FakeLlmProvider(
        fallback: FakeRaw(
          jsonEncode(intent()),
          delay: const Duration(milliseconds: 20),
        ),
      );
      final p = await pipeline(fake, tier: LedgerTier.free, watermarks: sink);
      final results = await Future.wait([
        for (var i = 0; i < 4; i++)
          run(p, text: 'soru $i', installId: 'kurulum-test-0000000000$i$i'),
      ]);
      expect(
        results.map((o) => o.response.status),
        everyElement(AssistantParseStatus.ok),
      );
      expect(sink.writes, hasLength(1));
    });

    test('sahte sağlayıcı katmanı (none) filigran yazmaz', () async {
      final sink = MemorySpendWatermarkSink();
      final p = await pipeline(FakeLlmProvider(), watermarks: sink);
      expect(await run(p), status(AssistantParseStatus.ok));
      expect(sink.writes, isEmpty);
    });
  });

  group('providerUnavailable ve yeniden deneme', () {
    test('kalıcı hata yeniden denenmez', () async {
      final fake = FakeLlmProvider(
        script: [
          const FakeFailure(ProviderFailureKind.clientError, statusCode: 400),
        ],
      );
      final p = await pipeline(fake);
      final outcome = await run(p);
      expect(outcome, status(AssistantParseStatus.providerUnavailable));
      expect(fake.calls, hasLength(1));
      expect(outcome.usage.providerCalls, 1);
    });

    for (final kind in [
      ProviderFailureKind.unavailable,
      ProviderFailureKind.internalError,
      ProviderFailureKind.connectionReset,
    ]) {
      test('${kind.name} bir kez yeniden denenir', () async {
        final fake = FakeLlmProvider(
          script: [FakeFailure(kind), FakeStep.intent(intent())],
        );
        final p = await pipeline(fake);
        final outcome = await run(p);
        expect(outcome, status(AssistantParseStatus.ok));
        expect(outcome.usage.providerCalls, 2);
        expect(fake.calls[0].timeout, RetryPolicy.attemptTimeout);
        expect(fake.calls[1].timeout, RetryPolicy.attemptTimeout);
      });
    }

    test('429 dakikalık/ayırt edilemeyen: 60 sn kısa soğuma', () async {
      final fake = FakeLlmProvider(
        script: [
          const FakeFailure(ProviderFailureKind.rateLimited, statusCode: 429),
        ],
      );
      final p = await pipeline(fake);
      final first = await run(p);
      expect(first, status(AssistantParseStatus.providerUnavailable));
      expect(fake.calls, hasLength(1), reason: '429 yeniden denenmez');
      // Soğuma süresince sağlayıcı çağrılmaz.
      mono += const Duration(seconds: 59);
      expect(
        await run(p, text: 'başka', installId: 'kurulum-test-000000000002'),
        status(AssistantParseStatus.busy),
      );
      expect(fake.calls, hasLength(1));
      // Günlük kilit kurulmadı: soğuma bitince yeniden çağrılır.
      expect(p.ledger.quotaLockedUntil, isNull);
      mono += const Duration(seconds: 1);
      expect(
        await run(p, text: 'üçüncü', installId: 'kurulum-test-000000000003'),
        status(AssistantParseStatus.ok),
      );
      expect(fake.calls, hasLength(2));
    });

    test('günlük kota (PerDay): Pasifik gece yarısına dek kilit', () async {
      final fake = FakeLlmProvider(
        script: [
          const FakeFailure(ProviderFailureKind.dailyQuota, statusCode: 429),
        ],
      );
      final p = await pipeline(fake);
      expect(await run(p), status(AssistantParseStatus.providerUnavailable));
      expect(fake.calls, hasLength(1));
      expect(p.ledger.quotaLockedUntil, isNotNull);
      mono += const Duration(minutes: 5);
      expect(
        await run(p, text: 'başka', installId: 'kurulum-test-000000000002'),
        status(AssistantParseStatus.budgetExhausted),
      );
      expect(fake.calls, hasLength(1));
    });

    test('Gemini 429 gövdesine göre: dakikalık soğuma, PerDay kilit', () async {
      http.Response quota(String id) => http.Response(
        jsonEncode({
          'error': {
            'code': 429,
            'details': [
              {
                '@type': 'type.googleapis.com/google.rpc.QuotaFailure',
                'violations': [
                  {'quotaId': id},
                ],
              },
            ],
          },
        }),
        429,
      );
      for (final (id, locked) in [
        ('GenerateRequestsPerMinutePerProjectPerModel', false),
        ('', false),
        ('GenerateRequestsPerDayPerProjectPerModel', true),
      ]) {
        var calls = 0;
        final gemini = GeminiProvider(
          apiKey: 'test-anahtari-gercek-degil',
          modelId: 'gemini-4-hydrogen',
          client: MockClient((request) async {
            calls++;
            return quota(id);
          }),
        );
        final p = await pipeline(
          gemini,
          tier: LedgerTier.paid,
          env: {'B5_DEV_SPEND_LIMIT_USD': '1'},
        );
        expect(
          await run(p),
          status(AssistantParseStatus.providerUnavailable),
          reason: id,
        );
        expect(calls, 1, reason: '$id: 429 yeniden denenmez');
        expect(p.ledger.quotaLockedUntil != null, locked, reason: id);
        expect(
          await run(p, text: 'başka', installId: 'kurulum-test-000000000002'),
          status(
            locked
                ? AssistantParseStatus.budgetExhausted
                : AssistantParseStatus.busy,
          ),
          reason: id,
        );
        expect(calls, 1, reason: id);
      }
    });

    test('sağlayıcı hatası yalnız tür ve HTTP kodu olarak loglanır', () async {
      final fake = FakeLlmProvider(
        script: [
          const FakeFailure(ProviderFailureKind.unavailable, statusCode: 503),
          const FakeFailure(ProviderFailureKind.timeout),
        ],
      );
      final p = await pipeline(fake);
      final codes = <String>[];
      p.diagnostic = codes.add;
      expect(await run(p), status(AssistantParseStatus.providerUnavailable));
      expect(codes, [
        'assistant_provider_failure unavailable 503',
        'assistant_provider_failure timeout',
      ]);
      for (final code in codes) {
        expect(code, isNot(contains('ilmihal')));
      }
    });

    test('en çok bir yeniden deneme', () async {
      final fake = FakeLlmProvider(
        script: [
          const FakeFailure(ProviderFailureKind.unavailable),
          const FakeFailure(ProviderFailureKind.unavailable),
        ],
      );
      final p = await pipeline(fake);
      expect(await run(p), status(AssistantParseStatus.providerUnavailable));
      expect(fake.calls, hasLength(2));
    });

    test('kalan süre 2,0 sn altındaysa yeniden deneme yok', () async {
      final fake = _Advancing(
        FakeLlmProvider(
          script: [
            const FakeFailure(ProviderFailureKind.unavailable),
            FakeStep.intent(intent()),
          ],
        ),
        () => mono += const Duration(milliseconds: 1510),
      );
      final p = await pipeline(fake);
      expect(await run(p), status(AssistantParseStatus.providerUnavailable));
      expect(fake.inner.calls, hasLength(1));
    });

    test('kalan tam 2,0 sn: ikinci deneme 1,8 sn', () async {
      final fake = _Advancing(
        FakeLlmProvider(
          script: [
            const FakeFailure(ProviderFailureKind.unavailable),
            FakeStep.intent(intent()),
          ],
        ),
        () => mono += const Duration(milliseconds: 1500),
      );
      final p = await pipeline(fake);
      expect(await run(p), status(AssistantParseStatus.ok));
      expect(
        fake.inner.calls[1].timeout,
        const Duration(milliseconds: 1800),
      );
    });

    group('sınıflandırılmamış sağlayıcı hatası (HandshakeException)', () {
      test('kapalı devre: temizlik yapılır, providerUnavailable', () async {
        final fake = _Throwing(
          FakeLlmProvider(fallback: FakeRaw(jsonEncode(intent()))),
          throwTimes: 2,
        );
        final p = await pipeline(fake);
        final outcome = await run(p);
        // Bir kez yeniden denendi (connectionReset), ikisi de düştü.
        expect(outcome, status(AssistantParseStatus.providerUnavailable));
        expect(outcome.usage.providerCalls, 2);
        // Rezervasyon açık kalmadı: tam tutarla kapandı.
        expect(p.ledger.today.openReservedTokens, 0);
        expect(p.ledger.today.openReservedNanoUsd, 0);
        expect(
          outcome.usage.chargedNanoUsd,
          outcome.usage.reservedNanoUsd,
        );
        // Sonraki istek normal çalışır (sağlayıcı artık yanıt veriyor).
        expect(
          await run(p, text: 'başka', installId: 'kurulum-test-000000000002'),
          status(AssistantParseStatus.ok),
        );
      });

      test('yarı açık devre: deneme jetonu serbest kalır, kalıcı busy '
          'olmaz', () async {
        final fake = _Throwing(
          FakeLlmProvider(
            script: [
              for (var i = 0; i < 5; i++)
                const FakeFailure(
                  ProviderFailureKind.clientError,
                  statusCode: 400,
                ),
            ],
            fallback: FakeRaw(jsonEncode(intent())),
          ),
          throwTimes: 1,
          skipFirst: 5,
        );
        final p = await pipeline(fake);
        for (var i = 0; i < 5; i++) {
          await run(
            p,
            text: 'soru $i',
            installId: 'kurulum-test-00000000000$i',
          );
        }
        expect(await run(p), status(AssistantParseStatus.busy));
        // 60 sn sonra yarı açık deneme TLS hatasıyla düşer.
        mono += const Duration(seconds: 60);
        expect(
          await run(p, text: 'deneme', installId: 'kurulum-test-000000000011'),
          status(AssistantParseStatus.providerUnavailable),
        );
        // Deneme hata sayıldı: devre yeniden açık (busy), ama kalıcı değil.
        expect(
          await run(p, text: 'hemen', installId: 'kurulum-test-000000000012'),
          status(AssistantParseStatus.busy),
        );
        mono += const Duration(seconds: 60);
        expect(
          await run(p, text: 'sonra', installId: 'kurulum-test-000000000013'),
          status(AssistantParseStatus.ok),
        );
        expect(p.ledger.today.openReservedTokens, 0);
      });
    });

    test('ikinci denemede filigran yazımından sonra da 0,2 sn pay', () async {
      // Tek çağrının rezervasyonu ölçülür; tavan 4 rezervasyon yapılır:
      // blok (tavan / 20) bir rezervasyondan küçük olduğu için her deneme
      // önce filigran yazar (100 ms sürer).
      final probe = await pipeline(
        FakeLlmProvider(),
        tier: LedgerTier.paid,
        watermarks: MemorySpendWatermarkSink(),
        env: {'B5_DEV_SPEND_LIMIT_USD': '1'},
      );
      final perCall = (await run(probe)).usage.reservedNanoUsd;
      expect(perCall, greaterThan(0));
      final limit = perCall * 4;
      final usd =
          '${limit ~/ 1000000000}.'
          '${(limit % 1000000000).toString().padLeft(9, '0')}';
      var raises = 0;
      final fake = _Advancing(
        FakeLlmProvider(
          script: [
            const FakeFailure(ProviderFailureKind.unavailable),
            FakeStep.intent(intent()),
          ],
        ),
        () => mono += const Duration(milliseconds: 1300),
      );
      final p = await pipeline(
        fake,
        tier: LedgerTier.paid,
        watermarks: _AdvancingSink(() {
          raises++;
          mono += const Duration(milliseconds: 100);
        }),
        env: {'B5_DEV_SPEND_LIMIT_USD': usd},
      );
      expect(await run(p), status(AssistantParseStatus.ok));
      expect(raises, 2, reason: 'her deneme filigran yazdı');
      // Kalan 3500 − 100 − 1300 = 2100 → yeniden deneme 1900; ikinci
      // filigran 100 ms → kalan 2000, pay 200 → 1800.
      expect(
        fake.inner.calls[1].timeout,
        const Duration(milliseconds: 1800),
      );
    });

    test('zaman aşımı yeniden denenmez', () async {
      final fake = FakeLlmProvider(
        script: [
          const FakeFailure(ProviderFailureKind.timeout),
          FakeStep.intent(intent()),
        ],
      );
      final p = await pipeline(fake);
      final outcome = await run(p);
      expect(outcome, status(AssistantParseStatus.providerUnavailable));
      expect(fake.calls, hasLength(1));
      expect(
        outcome.usage.chargedNanoUsd,
        outcome.usage.reservedNanoUsd,
        reason: 'yanıtsız çağrıda rezervasyon tam kalır',
      );
    });
  });

  group('invalidOutput', () {
    test('bozuk JSON bir kez yeniden denenir, sonra invalidOutput', () async {
      final fake = FakeLlmProvider(
        script: [FakeStep.malformed(), FakeStep.malformed('x')],
      );
      final p = await pipeline(fake);
      final outcome = await run(p);
      expect(outcome, status(AssistantParseStatus.invalidOutput));
      expect(fake.calls, hasLength(2));
      expect(outcome.response.intentJson, isNull);
    });

    test('MAX_TOKENS yeniden denenmez', () async {
      final fake = FakeLlmProvider(
        script: [FakeRaw(jsonEncode(intent()), finishReason: 'MAX_TOKENS')],
      );
      final p = await pipeline(fake);
      expect(await run(p), status(AssistantParseStatus.invalidOutput));
      expect(fake.calls, hasLength(1));
    });

    test('güvenlik reddi yeniden denenmez', () async {
      final fake = FakeLlmProvider(
        script: [const FakeFailure(ProviderFailureKind.safetyBlocked)],
      );
      final p = await pipeline(fake);
      expect(await run(p), status(AssistantParseStatus.invalidOutput));
      expect(fake.calls, hasLength(1));
    });

    test('bilinmeyen konu ve fazla alan karta ulaşmaz', () async {
      final fake = FakeLlmProvider(
        script: [
          FakeStep.intent(intent(topics: ['ilmihal.uydurma'])),
          FakeStep.intent({...intent(), 'answer': 'iki rekat'}),
          FakeStep.intent(intent(count: 55)),
        ],
      );
      final p = await pipeline(fake);
      for (var i = 0; i < 3; i++) {
        final outcome = await run(p, text: 'soru $i');
        expect(outcome, status(AssistantParseStatus.invalidOutput));
        expect(outcome.response.intentJson, isNull);
      }
    });

    test('ret niyeti ok olarak döner (istemci birleştirir)', () async {
      final fake = FakeLlmProvider(script: [FakeStep.refuse('fetva')]);
      final p = await pipeline(fake);
      final outcome = await run(p);
      expect(outcome, status(AssistantParseStatus.ok));
      final json = jsonDecode(outcome.response.intentJson!) as Map;
      expect(json['intent'], 'refuse');
    });
  });

  group('sağlayıcıya giden', () {
    test('istemde metin ayraçlı, profil bilgisi yok', () async {
      final fake = FakeLlmProvider();
      final p = await pipeline(fake);
      await run(p, text: 'siyer 15 soru', installId: 'kurulum-ISARET-0000001');
      final call = fake.calls.single;
      expect(call.userText, matches(RegExp(r'^<<<VERI-[0-9a-f]{16}>>>\n')));
      expect(call.userText, contains('siyer 15 soru'));
      final all =
          '${call.systemPrompt}${call.userText}${jsonEncode(call.jsonSchema)}';
      expect(all, isNot(contains('ISARET')));
      expect(all, isNot(contains('203.0.113.10')));
      expect(all, isNot(contains(kTestDevToken)));
    });

    test('yakalanan Gemini gövdesi: store false, kimlik ve IP yok', () async {
      final bodies = <String>[];
      final responses = [
        http.Response('{}', 503),
        http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {'text': jsonEncode(intent(count: 15))},
                    ],
                  },
                  'finishReason': 'STOP',
                },
              ],
              'usageMetadata': {
                'promptTokenCount': 900,
                'candidatesTokenCount': 30,
                'thoughtsTokenCount': 50,
              },
            }),
          ),
          200,
        ),
      ];
      final gemini = GeminiProvider(
        apiKey: 'test-anahtari-gercek-degil',
        modelId: 'gemini-4-hydrogen',
        client: MockClient((request) async {
          bodies.add(request.body);
          return responses.removeAt(0);
        }),
      );
      final p = await pipeline(
        gemini,
        tier: LedgerTier.paid,
        env: {
          'B5_DEV_SPEND_LIMIT_USD': '1',
        },
      );
      final outcome = await p.parse(
        testRequest(
          catalogVersion: catalog,
          text: 'siyerden 15 soru',
          installId: 'kurulum-ISARET-KIMLIK-01',
        ),
        testContext(
          remoteAddress: '198.51.100.77',
          forwardedFor: ['192.0.2.99'],
        ),
      );
      expect(outcome, status(AssistantParseStatus.ok));
      expect(bodies, hasLength(2), reason: '503 sonrası bir yeniden deneme');
      for (final body in bodies) {
        final json = jsonDecode(body) as Map<String, Object?>;
        expect(json['store'], isFalse, reason: 'her denemede store:false');
        for (final banned in [
          'ISARET',
          'KIMLIK',
          '198.51.100.77',
          '192.0.2.99',
          kTestDevToken,
          'installId',
          'appVersion',
          'disclosureVersion',
        ]) {
          expect(body, isNot(contains(banned)), reason: banned);
        }
        expect(body, contains('siyerden 15 soru'));
      }
      expect(outcome.usage.promptTokens, 900);
      expect(outcome.usage.chargedNanoUsd, greaterThan(0));
    });
  });

  test('yanıtta ve özetinde kullanıcı metni yok', () async {
    final fake = FakeLlmProvider(script: [FakeStep.intent(intent())]);
    final p = await pipeline(fake);
    for (final text in ['GIZLIMETIN 20 soru', 'a' * 201]) {
      final outcome = await run(p, text: text);
      final r = outcome.response;
      expect(jsonEncode(r.toJson()), isNot(contains('GIZLIMETIN')));
      expect(jsonEncode(r.toJson()), isNot(contains('a' * 50)));
      expect(outcome.usage.toString(), isNot(contains('GIZLIMETIN')));
    }
  });
}

/// Her çağrıda monotonik saati ilerleten sarmalayıcı (süre bütçesi testi).
final class _Advancing implements LlmProvider {
  _Advancing(this.inner, this.onCall);

  final FakeLlmProvider inner;
  final void Function() onCall;

  @override
  String get id => inner.id;

  @override
  String get modelId => inner.modelId;

  @override
  String get displayName => inner.displayName;

  @override
  String get requestSettings => inner.requestSettings;

  @override
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  }) {
    onCall();
    return inner.structuredCompletion(
      systemPrompt: systemPrompt,
      userText: userText,
      jsonSchema: jsonSchema,
      timeout: timeout,
    );
  }
}

/// Hiç bitmeyen filigran yazıcısı (zaman aşımı denemesi).
final class _NeverSink implements SpendWatermarkSink {
  @override
  Future<void> raise({
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    required SpendWatermark watermark,
  }) => Completer<void>().future;
}

/// İlk [skipFirst] çağrıyı içteki sağlayıcıya verir, sonraki [throwTimes]
/// çağrıda `HandshakeException` fırlatır (sınıflandırılmamış hata).
final class _Throwing implements LlmProvider {
  _Throwing(this.inner, {required this.throwTimes, this.skipFirst = 0});

  final FakeLlmProvider inner;
  final int throwTimes;
  final int skipFirst;
  int _calls = 0;

  @override
  String get id => inner.id;

  @override
  String get modelId => inner.modelId;

  @override
  String get displayName => inner.displayName;

  @override
  String get requestSettings => inner.requestSettings;

  @override
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  }) {
    final n = _calls++;
    if (n >= skipFirst && n < skipFirst + throwTimes) {
      throw const HandshakeException('el sıkışma');
    }
    return inner.structuredCompletion(
      systemPrompt: systemPrompt,
      userText: userText,
      jsonSchema: jsonSchema,
      timeout: timeout,
    );
  }
}

/// Her yazmada [onRaise] çağıran, başarılı filigran kaydı.
final class _AdvancingSink implements SpendWatermarkSink {
  _AdvancingSink(this.onRaise);

  final void Function() onRaise;

  @override
  Future<void> raise({
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    required SpendWatermark watermark,
  }) async => onRaise();
}
