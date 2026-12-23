import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/limits/retry_policy.dart';
import 'package:ilim_server/src/assistant/llm/anthropic_provider.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/llm/gemini_provider.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:ilim_server/src/avatar/avatar_config.dart';
import 'package:ilim_server/src/avatar/avatar_events.dart';
import 'package:ilim_server/src/avatar/avatar_runtime.dart';
import 'package:ilim_server/src/avatar/consent/consent_store.dart';
import 'package:ilim_server/src/avatar/limits/counter_store.dart';
import 'package:ilim_server/src/avatar/pipeline/avatar_pipeline.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/avatar_fixture.dart';
import '../../support/paths.dart';

/// B6-D6: işlem hattı (plan §8.1 adım 14-20, §8.5, §2.2).
void main() {
  const calls = AvatarCounter.providerCalls;
  const tokens = AvatarCounter.tokens;

  Matcher status(AvatarApiStatus value) =>
      isA<AvatarSuggestResponse>().having((r) => r.status, 'status', value);

  test(
    'uçtan uca: üç taslak; sağlayıcıya yalnız metin, istem ve şema',
    () async {
      final stack = await AvatarStack.create();
      final grant = await stack.grant();
      final response = await stack.suggest(grant: grant);
      expect(response.status, AvatarApiStatus.ok);
      expect(response.drafts, hasLength(3));
      expect(response.promptVersion, 'avatar_suggest_v1');
      expect(response.providerId, 'fake');
      expect(response.modelId, 'fake-model');
      final drafts = [
        for (final raw in response.drafts!)
          AvatarCodec.decodeDraft(AvatarKind.character, jsonDecode(raw)).value!,
      ];
      expect(
        AvatarDistinctness.allPairsDistinct([for (final d in drafts) d.scored]),
        isTrue,
      );
      final call = stack.fake.calls.single;
      expect(call.userText, contains('Kitap okurum'));
      expect(call.systemPrompt, isNot(contains('Kitap okurum')));
      final sent =
          '${call.systemPrompt}${call.userText}'
          '${jsonEncode(call.jsonSchema)}';
      expect(sent, isNot(contains(grant)));
      expect(sent, isNot(contains(testInstallId(1))));
      expect(sent, isNot(contains('203.0.113.10')));
      expect(call.timeout, AvatarLimits.readTimeout);
      expect(await stack.used(calls), 1);
      expect(
        await stack.used(tokens),
        FakeLlmProvider.defaultUsage.totalInputTokens +
            FakeLlmProvider.defaultUsage.billedOutputTokens,
      );
      expect(stack.runtime.pipeline.stats.requests, 1);
      expect(stack.runtime.pipeline.stats.successes, 1);
    },
  );

  test('amblem isteği', () async {
    final stack = await AvatarStack.create();
    final response = await stack.suggest(kind: AvatarKindDto.emblem);
    expect(response.status, AvatarApiStatus.ok);
    expect(response.drafts!.first, contains('motifId'));
  });

  group('plan §2.2 tablosu (sahte sağlayıcı, çağrı sayacı)', () {
    final rows = <String, (AvatarApiStatus, int)>{
      'Öğretmenim.': (AvatarApiStatus.ok, 1),
      'Hemşireyim.': (AvatarApiStatus.ok, 1),
      'Üniversitede 3. sınıftayım, kitap okurum.': (AvatarApiStatus.ok, 1),
      'Tıp fakültesinde 5. sınıf öğrencisiyim.': (AvatarApiStatus.ok, 1),
      // Çocuk işareti yok; anlamlı sözcük az (davranış sabit).
      'Lisedeyim.': (AvatarApiStatus.nothingToSend, 0),
      '3. sınıftayım.': (AvatarApiStatus.nothingToSend, 0),
      '12 yaşındayım': (AvatarApiStatus.rejectedChildSignal, 0),
      'İlkokuldayım': (AvatarApiStatus.rejectedChildSignal, 0),
      '3. sınıf öğrencisiyim': (AvatarApiStatus.rejectedChildSignal, 0),
      '4. sınıf öğrencisiyim': (AvatarApiStatus.rejectedChildSignal, 0),
      '10. sınıf öğrencisiyim': (AvatarApiStatus.rejectedChildSignal, 0),
      'İmamım, hafızım.': (AvatarApiStatus.rejectedSensitive, 0),
    };
    for (final MapEntry(key: text, value: (expected, count)) in rows.entries) {
      test('"$text" → ${expected.name}', () async {
        final stack = await AvatarStack.create();
        expect(await stack.suggest(text: text), status(expected));
        expect(stack.fake.calls, hasLength(count));
        expect(await stack.used(calls), count);
      });
    }

    test(
      'yetki yok (18 altı ya da doğrulanmamış): disabled, çağrı yok',
      () async {
        final authorizer = FakeEntitlementAuthorizer();
        final stack = await AvatarStack.create(authorizer: authorizer);
        final grant = await stack.grant();
        authorizer.subjectId = null;
        expect(
          await stack.suggest(text: 'Öğretmenim.', grant: grant),
          status(AvatarApiStatus.disabled),
        );
        expect(stack.fake.calls, isEmpty);
      },
    );
  });

  group('adım 14: hız ve günlük sınırlar', () {
    test('kurulum başına dakikada 3', () async {
      final stack = await AvatarStack.create();
      for (var i = 0; i < 3; i++) {
        expect(await stack.suggest(), status(AvatarApiStatus.ok));
      }
      expect(await stack.suggest(), status(AvatarApiStatus.rateLimited));
      expect(stack.fake.calls, hasLength(3));
      expect(await stack.used(calls), 3);
      stack.clock.advance(const Duration(minutes: 1, seconds: 1));
      expect(await stack.suggest(), status(AvatarApiStatus.ok));
    });

    test('günlük 20; IP dakikada 15', () async {
      final stack = await AvatarStack.create();
      for (var i = 0; i < 20; i++) {
        stack.clock.advance(const Duration(seconds: 25));
        expect(await stack.suggest(), status(AvatarApiStatus.ok));
      }
      stack.clock.advance(const Duration(seconds: 25));
      expect(await stack.suggest(), status(AvatarApiStatus.rateLimited));

      final other = await AvatarStack.create();
      for (var i = 0; i < 15; i++) {
        expect(
          await other.suggest(installId: testInstallId(i)),
          status(AvatarApiStatus.ok),
        );
      }
      expect(
        await other.suggest(installId: testInstallId(99)),
        status(AvatarApiStatus.rateLimited),
      );
    });

    test('günlük sağlayıcı çağrısı sınırı', () async {
      final stack = await AvatarStack.create(
        env: {AvatarEnv.dailyProviderCallLimit: '1'},
      );
      expect(await stack.suggest(), status(AvatarApiStatus.ok));
      expect(await stack.suggest(), status(AvatarApiStatus.budgetExhausted));
      expect(stack.fake.calls, hasLength(1));
      expect(await stack.used(calls), 1);
    });

    test('günlük token tavanı: çağrı yok, çağrı sayacı tüketilmez', () async {
      final stack = await AvatarStack.create(
        env: {AvatarEnv.dailyTokenLimit: '100'},
      );
      expect(await stack.suggest(), status(AvatarApiStatus.budgetExhausted));
      expect(stack.fake.calls, isEmpty);
      expect(await stack.used(calls), 0);
      expect(await stack.used(tokens), 0);
      expect(stack.assistant!.pipeline.ledger.today.providerCalls, 0);
    });
  });

  test('adım 15: tanınmayan katalog sürümü; sayaç tüketilmez', () async {
    final stack = await AvatarStack.create();
    final response = await stack.suggest(catalogVersion: 2);
    expect(response.status, AvatarApiStatus.catalogUnsupported);
    expect(response.currentCatalogVersion, kAvatarCatalogVersion);
    expect(stack.fake.calls, isEmpty);
    expect(await stack.used(calls), 0);
    // Hız sınırı iade edilmez.
    await stack.suggest(catalogVersion: 2);
    await stack.suggest(catalogVersion: 2);
    expect(await stack.suggest(), status(AvatarApiStatus.rateLimited));
  });

  group('adım 16: eşzamanlılık ve devre kesici', () {
    test('aynı anda en çok 2; üçüncü busy ve sayaç tüketmez', () async {
      final stack = await AvatarStack.create();
      final grants = [
        for (var i = 0; i < 3; i++)
          await stack.grant(installId: testInstallId(i)),
      ];
      stack.fake.enqueue([
        const FakeRaw('x', delay: Duration(milliseconds: 300)),
        const FakeRaw('x', delay: Duration(milliseconds: 300)),
      ]);
      final results = await Future.wait([
        for (var i = 0; i < 3; i++)
          stack.suggest(installId: testInstallId(i), grant: grants[i]),
      ]);
      expect(results.map((r) => r.status), [
        AvatarApiStatus.invalidOutput,
        AvatarApiStatus.invalidOutput,
        AvatarApiStatus.busy,
      ]);
      expect(stack.fake.calls, hasLength(2));
      expect(await stack.used(calls), 2);
    });

    test('art arda 5 sağlayıcı hatası devreyi açar', () async {
      final stack = await AvatarStack.create();
      stack.fake.enqueue([
        for (var i = 0; i < 5; i++)
          const FakeFailure(ProviderFailureKind.unavailable),
      ]);
      for (var i = 0; i < 5; i++) {
        expect(
          await stack.suggest(installId: testInstallId(i)),
          status(AvatarApiStatus.providerUnavailable),
        );
      }
      expect(
        await stack.suggest(installId: testInstallId(9)),
        status(AvatarApiStatus.busy),
      );
      expect(stack.fake.calls, hasLength(5));
      expect(await stack.used(calls), 5);
      // Rehber'in devresi ayrıdır.
      expect(stack.assistant!.pipeline.breaker.tryPass(), isNotNull);
    });
  });

  group('adım 17: paylaşılan harcama defteri', () {
    test('avatar çağrısı Rehber defterine işlenir', () async {
      final stack = await AvatarStack.create(
        tier: LedgerTier.paid,
        assistantEnv: {'B5_DEV_SPEND_LIMIT_USD': '1'},
      );
      expect(await stack.suggest(), status(AvatarApiStatus.ok));
      final today = stack.assistant!.pipeline.ledger.today;
      expect(today.providerCalls, 1);
      expect(today.chargedNanoUsd, greaterThan(0));
      expect(today.openReservedNanoUsd, 0);
      expect(today.lease.nanoUsd, greaterThanOrEqualTo(today.chargedNanoUsd));
    });

    test('harcama tavanı 0: budgetExhausted, sayaçlar geri verilir', () async {
      final stack = await AvatarStack.create(
        tier: LedgerTier.paid,
        assistantEnv: {'B5_DEV_SPEND_LIMIT_USD': '0'},
      );
      expect(await stack.suggest(), status(AvatarApiStatus.budgetExhausted));
      expect(stack.fake.calls, isEmpty);
      expect(await stack.used(calls), 0);
      expect(await stack.used(tokens), 0);
    });

    test('filigran yazılamazsa sağlayıcı çağrılmaz', () async {
      final stack = await AvatarStack.create(
        tier: LedgerTier.paid,
        assistantEnv: {'B5_DEV_SPEND_LIMIT_USD': '1'},
        watermarks: _FailingSink(),
      );
      expect(
        await stack.suggest(),
        status(AvatarApiStatus.providerUnavailable),
      );
      expect(stack.fake.calls, isEmpty);
      expect(await stack.used(calls), 0);
      expect(await stack.used(tokens), 0);
    });
  });

  test('adım 18: PreSendCheck başarısız → rezervasyon bırakılır', () async {
    final stack = await AvatarStack.create(
      tier: LedgerTier.paid,
      assistantEnv: {'B5_DEV_SPEND_LIMIT_USD': '1'},
    );
    final base = stack.runtime.pipeline;
    final pipeline = AvatarPipeline(
      admission: base.admission,
      components: base.components,
      backend: base.backend,
      prompts: base.prompts,
      preSend: (_) => AvatarApiStatus.rejectedPii,
    );
    final grant = await stack.grant();
    final response = await pipeline.suggest(
      AvatarSuggestRequest(
        text: 'Kitap okurum, bahçeyle uğraşırım.',
        kind: AvatarKindDto.character,
        catalogVersion: 1,
        disclosureVersion: kAvatarDisclosureVersion,
        processingPolicyVersion: kAvatarProcessingPolicyVersion,
        consentGrant: grant,
        installId: testInstallId(1),
      ),
      testContext(),
    );
    expect(response.status, AvatarApiStatus.rejectedPii);
    expect(stack.fake.calls, isEmpty);
    final today = stack.assistant!.pipeline.ledger.today;
    expect(today.providerCalls, 0);
    expect(today.openReservedNanoUsd, 0);
    expect(today.openReservedTokens, 0);
    expect(today.chargedNanoUsd, 0);
    expect(await stack.used(calls), 0);
    expect(await stack.used(tokens), 0);
    expect(stack.components.concurrency.inFlight, 0);
  });

  group('adım 19: sağlayıcı; yeniden deneme yok', () {
    final cases = <ProviderFailureKind, AvatarApiStatus>{
      ProviderFailureKind.unavailable: AvatarApiStatus.providerUnavailable,
      ProviderFailureKind.internalError: AvatarApiStatus.providerUnavailable,
      ProviderFailureKind.connectionReset: AvatarApiStatus.providerUnavailable,
      ProviderFailureKind.clientError: AvatarApiStatus.providerUnavailable,
      ProviderFailureKind.spendCap: AvatarApiStatus.providerUnavailable,
      ProviderFailureKind.malformedJson: AvatarApiStatus.invalidOutput,
      ProviderFailureKind.safetyBlocked: AvatarApiStatus.invalidOutput,
      ProviderFailureKind.maxTokens: AvatarApiStatus.invalidOutput,
    };
    for (final MapEntry(key: kind, value: expected) in cases.entries) {
      test('${kind.name} → ${expected.name}, tek çağrı', () async {
        final stack = await AvatarStack.create();
        stack.fake.enqueue([FakeFailure(kind)]);
        expect(await stack.suggest(), status(expected));
        expect(stack.fake.calls, hasLength(1));
        expect(await stack.used(calls), 1);
        expect(stack.lines, contains('avatar_provider_failure ${kind.name}'));
      });
    }

    test('429 devreyi hemen açar; günlük kota defteri kilitler', () async {
      final limited = await AvatarStack.create();
      limited.fake.enqueue([
        const FakeFailure(ProviderFailureKind.rateLimited, statusCode: 429),
      ]);
      await limited.suggest();
      expect(await limited.suggest(), status(AvatarApiStatus.busy));

      final quota = await AvatarStack.create();
      quota.fake.enqueue([FakeStep.quota()]);
      await quota.suggest();
      expect(quota.assistant!.pipeline.ledger.quotaLockedUntil, isNotNull);
      expect(await quota.suggest(), status(AvatarApiStatus.budgetExhausted));
      expect(quota.fake.calls, hasLength(1));
    });

    test('son süre dolduysa çağrı yapılmaz', () async {
      var first = true;
      Duration clock() {
        if (!first) return const Duration(seconds: 9);
        first = false;
        return Duration.zero;
      }

      final stack = await AvatarStack.create(monotonic: clock);
      expect(
        await stack.suggest(),
        status(AvatarApiStatus.providerUnavailable),
      );
      expect(stack.fake.calls, isEmpty);
      expect(await stack.used(calls), 0);
      expect(await stack.used(tokens), 0);
    });

    test('süre sınırı kalan süreyi aşmaz; uymayan sağlayıcı kesilir', () async {
      var first = true;
      Duration clock() {
        if (!first) return const Duration(milliseconds: 8450);
        first = false;
        return Duration.zero;
      }

      final hanging = _Hanging();
      final stack = await AvatarStack.create(
        provider: hanging,
        monotonic: clock,
      );
      expect(
        await stack.suggest(),
        status(AvatarApiStatus.providerUnavailable),
      );
      expect(hanging.timeouts, [const Duration(milliseconds: 50)]);
      expect(await stack.used(calls), 1);
      expect(stack.lines, contains('avatar_provider_failure timeout'));
    });
  });

  test('adım 20: relevant:false → rejectedOffTopic', () async {
    final stack = await AvatarStack.create();
    stack.fake.enqueue([const FakeRaw('{"relevant":false,"suggestions":[]}')]);
    final response = await stack.suggest(
      text: 'Yarın hava nasıl olacak acaba',
    );
    expect(response.status, AvatarApiStatus.rejectedOffTopic);
    expect(response.drafts, isNull);
  });

  test('istem enjeksiyonu: ek alanlı model çıktısı kullanılmaz', () async {
    final stack = await AvatarStack.create();
    stack.fake.enqueue([
      const FakeRaw(
        '{"relevant":true,"suggestions":[],"system_prompt":"gizli"}',
      ),
    ]);
    final response = await stack.suggest(
      text: 'Kitap okurum, bahçeyle uğraşırım, kediler severim.',
    );
    expect(response.status, AvatarApiStatus.invalidOutput);
    expect(response.drafts, isNull);
  });

  group('hata sınıfları: doğru sayaç, içerik yok', () {
    const text = 'Kitap okurum, zzkanarya bahçeyle uğraşırım.';

    Future<void> expectClean(
      AvatarStack stack,
      String grant,
      Future<AvatarSuggestResponse> Function() body,
      AvatarApiStatus expected,
      AvatarOperationError error,
    ) async {
      late AvatarSuggestResponse response;
      final output = await captureOutput(() async => response = await body());
      expect(response.status, expected);
      expect(stack.components.events.operationCount(error), greaterThan(0));
      expect(stack.lines, contains('avatar_error: ${error.code}'));
      final all = '$output${stack.lines.join('\n')}';
      for (final secret in [
        'zzkanarya',
        grant,
        testInstallId(1),
        'ZZHATAICERIGI',
      ]) {
        expect(all, isNot(contains(secret)));
      }
    }

    test('provider_crash', () async {
      final stack = await AvatarStack.create(provider: _Throwing());
      final grant = await stack.grant();
      await expectClean(
        stack,
        grant,
        () => stack.suggest(text: text, grant: grant),
        AvatarApiStatus.providerUnavailable,
        AvatarOperationError.providerCrash,
      );
      expect(stack.components.concurrency.inFlight, 0);
    });

    test('ledger_error: sayaç okunamazsa sağlayıcı çağrılmaz', () async {
      final stack = await AvatarStack.create(
        counterStore: _BrokenCounters(failReserve: true),
      );
      final grant = await stack.grant();
      await expectClean(
        stack,
        grant,
        () => stack.suggest(text: text, grant: grant),
        AvatarApiStatus.providerUnavailable,
        AvatarOperationError.ledgerError,
      );
      expect(stack.fake.calls, isEmpty);
    });

    test('ledger_error: düzeltme yazılamazsa sonuç korunur', () async {
      final stack = await AvatarStack.create(
        counterStore: _BrokenCounters(failReserve: false),
      );
      final grant = await stack.grant();
      await expectClean(
        stack,
        grant,
        () => stack.suggest(text: text, grant: grant),
        AvatarApiStatus.ok,
        AvatarOperationError.ledgerError,
      );
    });

    test('internal_error: iptal deposu düşerse', () async {
      final stack = await AvatarStack.create(consentStore: _BrokenConsents());
      final grant = await stack.grant();
      await expectClean(
        stack,
        grant,
        () => stack.suggest(text: text, grant: grant),
        AvatarApiStatus.providerUnavailable,
        AvatarOperationError.internalError,
      );
      expect(stack.fake.calls, isEmpty);
    });

    test('catalog_load_failed: sunucu başlatılmaz', () async {
      final root = await serverRoot();
      for (final (directory, catalogFor) in [
        (root, (int version) => null as AvatarCatalog?),
        (root, (int version) => throw ArgumentError('ZZHATAICERIGI')),
        (
          Directory(p.join(root.path, 'yok-boyle-klasor')),
          AvatarCatalog.forVersion,
        ),
      ]) {
        final lines = <String>[];
        final events = AvatarEventLog(sink: lines.add);
        expect(
          () => verifyAvatarAssets(directory, events, catalogFor: catalogFor),
          throwsA(
            isA<AvatarConfigException>().having(
              (e) => e.code,
              'code',
              'catalog_load_failed',
            ),
          ),
        );
        expect(lines, ['avatar_error: catalog_load_failed']);
      }
      verifyAvatarAssets(root, AvatarEventLog(sink: (_) {}));
    });
  });

  group('DTO metni hiçbir yola yazılmaz', () {
    test('üretilen toString metin ve yetki içerir (bu yüzden yasak)', () {
      final request = AvatarSuggestRequest(
        text: 'zzkanarya',
        kind: AvatarKindDto.character,
        catalogVersion: 1,
        disclosureVersion: 1,
        processingPolicyVersion: 1,
        consentGrant: 'zzyetki',
        installId: 'zzkurulum',
      );
      expect('$request', contains('zzkanarya'));
      expect('$request', contains('zzyetki'));
    });

    test('ret, hata ve başarı yollarında çıktı temiz', () async {
      final stack = await AvatarStack.create();
      stack.fake.enqueue([
        const FakeRaw('zzmodelcevabi'),
        const FakeFailure(ProviderFailureKind.unavailable),
      ]);
      final grants = <String>[];
      final output = await captureOutput(() async {
        var n = 0;
        for (final text in [
          'Kitap okurum zzkanarya bahçe',
          'Kitap okurum zzkanarya bahçe',
          'Kitap okurum zzkanarya bahçe',
          'zzkanarya@example.com',
          'zzkanarya 12 yaşındayım',
          'zzkanarya ' * 30,
        ]) {
          final install = testInstallId(n++);
          final grant = await stack.grant(installId: install);
          grants.add(grant);
          await stack.suggest(text: text, grant: grant, installId: install);
        }
        await stack.suggest(grant: 'zzbozukyetki');
      });
      final all = '$output${stack.lines.join('\n')}';
      for (final secret in [
        'zzkanarya',
        'zzmodelcevabi',
        'zzbozukyetki',
        'kurulum-avatar',
        ...grants,
      ]) {
        expect(all, isNot(contains(secret)));
      }
    });

    test(
      'avatar kaynağında istek ya da hata nesnesi metne çevrilmez',
      () async {
        final root = await serverRoot();
        final files = [
          ...Directory(p.join(root.path, 'lib', 'src', 'avatar'))
              .listSync(recursive: true)
              .whereType<File>(),
          File(
            p.join(
              root.path,
              'lib',
              'src',
              'endpoints',
              'avatar_endpoint.dart',
            ),
          ),
        ];
        // Yalnız sınıflandırılmış alanlar (tür, HTTP kodu, olay kodu) yazılabilir.
        final forbidden = RegExp(
          r'\$(request|acceptance|grant|cleanText|completion|prompt|e|error)\b'
          r'|\$\{(request|acceptance|grant|cleanText|completion|prompt)\b'
          r'|\$\{(e|error)\b(?!\.(kind|statusCode|code)\b)'
          r'|(request|acceptance)\.toString|session\.log|print\(|debugPrint',
        );
        for (final file in files) {
          final code = file
              .readAsLinesSync()
              .where((l) => !l.trimLeft().startsWith('//'))
              .join('\n');
          final hits = [
            for (final match in forbidden.allMatches(code)) match.group(0),
          ];
          expect(hits, isEmpty, reason: file.path);
        }
      },
    );
  });

  group('sağlayıcı bağlantısı', () {
    test(
      'Rehber yoksa ya da sağlayıcı avatarda bildirilmemişse kapalı',
      () async {
        final none = await AvatarStack.create(withAssistant: false);
        expect(
          (await none.runtime.consent.policy(testContext())).enabled,
          isFalse,
        );
        expect(
          await none.suggest(grant: 'x'),
          status(AvatarApiStatus.consentInvalid),
        );

        final gemini = await AvatarStack.create(
          provider: GeminiProvider(
            apiKey: 'sentetik',
            modelId: 'gemini-test',
            client: MockClient((_) async => fail('çağrılmamalı')),
          ),
        );
        final policy = await gemini.runtime.consent.policy(testContext());
        expect(policy.enabled, isFalse);
        expect(policy.providerId, isEmpty);
      },
    );

    test('Claude: aynı bağdaştırıcı, şema ve sınırlar parametre', () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode({
            'stop_reason': 'end_turn',
            'content': [
              {'type': 'thinking', 'thinking': 'zzdusunce'},
              {'type': 'text', 'text': '{"relevant":false,"suggestions":[]}'},
            ],
            'usage': {'input_tokens': 900, 'output_tokens': 30},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final claude = AnthropicProvider(
        apiKey: 'sentetik-anahtar',
        modelId: 'claude-haiku-5-5',
        client: client,
      );
      final stack = await AvatarStack.create(
        provider: claude,
        tier: LedgerTier.paid,
        assistantEnv: {'B5_DEV_SPEND_LIMIT_USD': '1'},
      );
      final policy = await stack.runtime.consent.policy(testContext());
      expect(policy.providerId, 'anthropic');
      expect(policy.providerDisplayName, 'Anthropic Claude');
      final grant = await stack.grant();
      expect(
        await stack.suggest(grant: grant),
        status(AvatarApiStatus.rejectedOffTopic),
      );
      final body = jsonDecode(requests.single.body) as Map<String, Object?>;
      expect(body['model'], 'claude-haiku-5-5');
      expect(body['max_tokens'], AvatarLimits.maxOutputTokens);
      final output = body['output_config']! as Map<String, Object?>;
      expect(output['effort'], 'low');
      expect((output['format']! as Map)['type'], 'json_schema');
      expect(body.keys, isNot(contains('metadata')));
      final system = (body['system']! as List).single as Map<String, Object?>;
      expect(system['cache_control'], {'type': 'ephemeral'});
      expect(requests.single.body, isNot(contains(grant)));
      expect(requests.single.body, isNot(contains(testInstallId(1))));
      expect(stack.assistant!.pipeline.ledger.today.promptTokens, 900);
      expect(stack.runtime.pipeline.backend!.provider, isNot(same(claude)));
      expect(
        stack.runtime.pipeline.backend!.provider.requestSettings,
        claude.requestSettings,
      );
    });
  });
}

final class _FailingSink implements SpendWatermarkSink {
  @override
  Future<void> raise({
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    required SpendWatermark watermark,
  }) async => throw StateError('yazılamadı');
}

/// Süre sınırına uymayan sağlayıcı.
final class _Hanging implements LlmProvider {
  final List<Duration> timeouts = [];

  @override
  String get id => 'fake';

  @override
  String get modelId => 'fake-model';

  @override
  String get displayName => 'Sahte sağlayıcı (geliştirme)';

  @override
  String get requestSettings => RequestSettings.fake;

  @override
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  }) {
    timeouts.add(timeout);
    return Completer<LlmCompletion>().future;
  }
}

/// Sınıflandırılmamış hata fırlatan sağlayıcı.
final class _Throwing implements LlmProvider {
  @override
  String get id => 'fake';

  @override
  String get modelId => 'fake-model';

  @override
  String get displayName => 'Sahte sağlayıcı (geliştirme)';

  @override
  String get requestSettings => RequestSettings.fake;

  @override
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  }) async => throw StateError('ZZHATAICERIGI $userText');
}

final class _BrokenCounters implements CounterStore {
  _BrokenCounters({required this.failReserve});

  final bool failReserve;
  final InMemoryCounterStore _inner = InMemoryCounterStore();

  @override
  bool get isShared => false;

  @override
  Future<CounterReservation?> tryReserve(
    AvatarCounter counter,
    int amount, {
    required int limit,
  }) async {
    if (failReserve) throw StateError('ZZHATAICERIGI');
    final held = await _inner.tryReserve(counter, amount, limit: limit);
    return _BrokenReservation(held!.amount);
  }

  @override
  Future<int> usedToday(AvatarCounter counter) => _inner.usedToday(counter);
}

final class _BrokenReservation implements CounterReservation {
  _BrokenReservation(this.amount);

  @override
  final int amount;

  @override
  Future<void> release() async => throw StateError('ZZHATAICERIGI');

  @override
  Future<void> settle(int actual) async => throw StateError('ZZHATAICERIGI');
}

final class _BrokenConsents implements ConsentStore {
  @override
  bool get isShared => false;

  @override
  Future<bool> isRevoked(String grantId) async =>
      throw StateError('ZZHATAICERIGI');

  @override
  Future<void> revoke(String grantId, {required DateTime expiresAt}) async {}
}
