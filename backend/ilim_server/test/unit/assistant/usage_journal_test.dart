import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/persistence/usage_journal.dart';
import 'package:ilim_server/src/assistant/pipeline/parse_pipeline.dart';
import 'package:test/test.dart';

/// Durum sayaçları bellekte toplanır, toplu yazılır (ADR 0024 §6).
void main() {
  final day = DateTime.utc(2026, 12, 19, 13, 45);

  UsageEvent event(AssistantParseStatus status, {int calls = 0}) =>
      UsageEvent(
          day: day,
          providerId: 'fake',
          modelId: 'fake-model',
          tier: 'none',
          status: status,
        )
        ..providerCalls = calls
        ..promptTokens = calls * 10
        ..chargedNanoUsd = calls * 7;

  test('yazma aralığı en çok 60 sn', () {
    expect(kUsageFlushInterval, const Duration(seconds: 60));
  });

  test('aynı anahtar toplanır; disabled ve badRequest de sayılır', () {
    final journal = UsageJournal();
    for (var i = 0; i < 1000; i++) {
      journal
        ..record(event(AssistantParseStatus.disabled))
        ..record(event(AssistantParseStatus.badRequest));
    }
    journal
      ..record(event(AssistantParseStatus.ok, calls: 1))
      ..record(event(AssistantParseStatus.ok, calls: 2));
    expect(journal.pendingKeys, 3, reason: 'bellek istek sayısıyla büyümez');
    final batch = journal.drain();
    expect(journal.isEmpty, isTrue);
    UsageTotals of(AssistantParseStatus s) =>
        batch[UsageKey(
          day: day,
          providerId: 'fake',
          modelId: 'fake-model',
          tier: 'none',
          status: s.name,
        )]!;
    expect(of(AssistantParseStatus.disabled).requestCount, 1000);
    expect(of(AssistantParseStatus.badRequest).requestCount, 1000);
    final ok = of(AssistantParseStatus.ok);
    expect(ok.requestCount, 2);
    expect(ok.providerCalls, 3);
    expect(ok.promptTokens, 30);
    expect(ok.chargedNanoUsd, 21);
  });

  test('gün UTC gününe indirgenir', () {
    final key = UsageKey(
      day: day,
      providerId: 'a',
      modelId: 'b',
      tier: 'none',
      status: 'ok',
    );
    expect(key.day, DateTime.utc(2026, 12, 19));
  });

  test('yazılamayan toplamlar geri konur ve yenileriyle birleşir', () {
    final journal = UsageJournal()
      ..record(event(AssistantParseStatus.ok, calls: 1));
    final failed = journal.drain();
    journal
      ..record(event(AssistantParseStatus.ok, calls: 1))
      ..restore(failed);
    final batch = journal.drain();
    expect(batch.values.single.requestCount, 2);
    expect(batch.values.single.providerCalls, 2);
  });
}
