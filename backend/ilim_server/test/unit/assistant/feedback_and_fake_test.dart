import 'dart:convert';

import 'package:ilim_server/src/assistant/feedback/parse_request_ids.dart';
import 'package:ilim_server/src/assistant/limits/retry_policy.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:ilim_server/src/assistant/persistence/assistant_store.dart';
import 'package:test/test.dart';

/// B5 görev 17 ve 22: sahte sağlayıcı, tek kullanımlık yanıt kimliği ve
/// saklama sınırı.
void main() {
  const record = ParseRequestRecord(
    providerId: 'fake',
    modelId: 'fake-model',
    promptVersion: 'quiz_intent_v1',
    catalogVersion: 'c',
    intentSchemaVersion: 3,
  );

  group('yanıt kimliği (15 dk, tek kullanımlık)', () {
    late DateTime now;
    late ParseRequestIdStore store;
    setUp(() {
      now = DateTime.utc(2026, 12, 19, 12);
      store = ParseRequestIdStore(clock: () => now);
    });

    test('rastgele 32 onaltılık, metinden türemez', () {
      final a = store.issue(record);
      final b = store.issue(record);
      expect(a, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(a, isNot(b));
    });

    test('ilk bildirimde tüketilir', () {
      final id = store.issue(record);
      expect(store.consume(id), same(record));
      expect(store.consume(id), isNull);
    });

    test('14:59 geçerli, 15:00 geçersiz', () {
      final a = store.issue(record);
      final b = store.issue(record);
      now = now.add(const Duration(minutes: 14, seconds: 59));
      expect(store.consume(a), isNotNull);
      now = now.add(const Duration(seconds: 1));
      expect(store.consume(b), isNull);
    });

    test('hiç verilmemiş kimlik', () {
      expect(store.consume('0' * 32), isNull);
    });

    test('dolunca en eski düşer, süresi dolanlar temizlenir', () {
      final small = ParseRequestIdStore(clock: () => now, maxEntries: 2);
      final first = small.issue(record);
      small
        ..issue(record)
        ..issue(record);
      expect(small.length, 2);
      expect(small.consume(first), isNull);
      now = now.add(const Duration(minutes: 16));
      small.issue(record);
      expect(small.length, 1);
    });

    test('baştan ayıklama: süresi dolanlar atılır, geçerliler kalır', () {
      final early = store.issue(record);
      now = now.add(const Duration(minutes: 10));
      final late = store.issue(record);
      now = now.add(const Duration(minutes: 6)); // early 16 dk, late 6 dk.
      store.issue(record);
      expect(store.length, 2, reason: 'yalnız süresi dolan baştaki atıldı');
      expect(store.consume(early), isNull);
      expect(store.consume(late), same(record));
    });
  });

  group('sahte sağlayıcı', () {
    Future<LlmCompletion> call(FakeLlmProvider p, {Duration? timeout}) =>
        p.structuredCompletion(
          systemPrompt: 's',
          userText: 'u',
          jsonSchema: const {},
          timeout: timeout ?? const Duration(seconds: 1),
        );

    test('betik sırası ve kayıt', () async {
      final fake = FakeLlmProvider(
        script: [
          FakeStep.refuse('fetva'),
          FakeStep.malformed(),
        ],
      );
      final first = await call(fake);
      expect(
        (jsonDecode(first.text) as Map)['refusal_reason'],
        'fetva',
      );
      expect((await call(fake)).text, isNot(startsWith('{"intent":"refuse"')));
      expect(fake.calls, hasLength(2));
      expect(fake.calls.first.userText, 'u');
    });

    test('boş betikte anlaşılamadı döner', () async {
      final result = await call(FakeLlmProvider());
      expect((jsonDecode(result.text) as Map)['intent'], 'unclear');
      expect(result.finishReason, 'STOP');
      expect(result.usage, isNotNull);
    });

    test('kota ve zaman aşımı hataları', () async {
      final fake = FakeLlmProvider(
        script: [FakeStep.quota(), FakeStep.timeout()],
      );
      await expectLater(
        call(fake),
        throwsA(
          isA<LlmProviderException>().having(
            (e) => e.kind,
            'kind',
            ProviderFailureKind.dailyQuota,
          ),
        ),
      );
      await expectLater(
        call(fake, timeout: const Duration(milliseconds: 10)),
        throwsA(
          isA<LlmProviderException>().having(
            (e) => e.kind,
            'kind',
            ProviderFailureKind.timeout,
          ),
        ),
      );
    });

    test('gecikme süre sınırını aşarsa zaman aşımı', () async {
      final fake = FakeLlmProvider(
        script: [
          const FakeRaw('{}', delay: Duration(milliseconds: 50)),
        ],
      );
      await expectLater(
        call(fake, timeout: const Duration(milliseconds: 10)),
        throwsA(isA<LlmProviderException>()),
      );
    });
  });

  group('saklama sınırı (12 ay)', () {
    test('kesim günü 12 ay önce', () {
      expect(
        retentionCutoff(DateTime.utc(2026, 12, 19, 15)),
        DateTime.utc(2025, 12, 19),
      );
      expect(
        retentionCutoff(DateTime.utc(2027, 1, 5)),
        DateTime.utc(2026, 1, 5),
      );
      expect(kAssistantRetentionMonths, 12);
    });
  });
}
