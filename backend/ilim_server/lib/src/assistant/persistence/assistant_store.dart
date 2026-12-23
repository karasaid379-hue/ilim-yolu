/// B5 tablolarına yazma, geri yükleme ve saklama temizliği (görev 19, 22;
/// ADR 0024 §6, §7).
///
/// Yalnız kişisel veri içermeyen günlük toplamlar yazılır. Durum sayaçları
/// istek başına değil, bellekte toplanıp toplu yazılır ([recordUsageBatch]);
/// harcama filigranı ([raiseWatermark]) yalnız blok dolunca yazılır. Kullanıcı metni,
/// kurulum kimliği ve IP hiçbir sorguya parametre olarak bile girmez.
/// Tarihler `YYYY-MM-DD` metniyle verilir ve SQL'de `timestamp`a çevrilir
/// (oturum saat diliminden bağımsız, UTC günü).
library;

import 'package:serverpod/serverpod.dart';

import '../pipeline/parse_pipeline.dart';
import '../spend/pricing.dart';
import '../spend/spend_watermark.dart';
import '../util/clock.dart';
import 'usage_journal.dart';

/// Saklama süresi: 12 ay (ADR 0024 §6, §7).
const int kAssistantRetentionMonths = 12;

/// Bugünün geri yüklenen toplamları.
final class RestoredUsage {
  /// Bir toplam oluşturur.
  const RestoredUsage({
    required this.chargedNanoUsd,
    required this.providerCalls,
    required this.tokens,
    this.lease = SpendWatermark.zero,
  });

  /// Bütçeden düşülen (mikro-USD kaydından, nano-USD'ye çevrilmiş).
  final int chargedNanoUsd;

  /// Sağlayıcı çağrısı.
  final int providerCalls;

  /// Giriş + çıkış token.
  final int tokens;

  /// Bugünün kalıcı harcama filigranı.
  final SpendWatermark lease;

  /// Boş toplam.
  static const RestoredUsage zero = RestoredUsage(
    chargedNanoUsd: 0,
    providerCalls: 0,
    tokens: 0,
  );
}

String _dayText(DateTime day) {
  final d = utcDay(day);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
}

/// [now] anına göre saklama sınırı: bu günden eski satırlar silinir.
DateTime retentionCutoff(DateTime now) {
  final today = utcDay(now);
  return DateTime.utc(
    today.year,
    today.month - kAssistantRetentionMonths,
    today.day,
  );
}

/// B5 tablo işlemleri.
abstract final class AssistantStore {
  /// Tek isteğin özetini günlük toplama ekler (testler ve araçlar; uç
  /// istek başına yazmaz, [recordUsageBatch] kullanır).
  static Future<void> recordUsage(Session session, UsageEvent e) {
    final journal = UsageJournal()..record(e);
    return recordUsageBatch(session, journal.drain());
  }

  /// Bellekte toplanan sayaçları tek işlemde (transaction) yazar (upsert).
  static Future<void> recordUsageBatch(
    Session session,
    Map<UsageKey, UsageTotals> batch,
  ) async {
    if (batch.isEmpty) return;
    await session.db.transaction((transaction) async {
      for (final entry in batch.entries) {
        await _upsertUsage(session, transaction, entry.key, entry.value);
      }
    });
  }

  static Future<void> _upsertUsage(
    Session session,
    Transaction transaction,
    UsageKey k,
    UsageTotals t,
  ) async {
    await session.db.unsafeExecute(
      'INSERT INTO "assistant_daily_usage" '
      '("day", "providerId", "modelId", "tier", "status", "requestCount", '
      '"providerCalls", "promptTokens", "candidatesTokens", "thoughtsTokens", '
      '"reservedMicroUsd", "chargedMicroUsd", "updatedAt") '
      'VALUES (@day::timestamp, @provider, @model, @tier, @status, @requests, '
      '@calls, @prompt, @candidates, @thoughts, @reserved, @charged, '
      "(now() AT TIME ZONE 'UTC')) "
      'ON CONFLICT ("day", "providerId", "modelId", "tier", "status") '
      'DO UPDATE SET '
      '"requestCount" = "assistant_daily_usage"."requestCount" + '
      'EXCLUDED."requestCount", '
      '"providerCalls" = "assistant_daily_usage"."providerCalls" + '
      'EXCLUDED."providerCalls", '
      '"promptTokens" = "assistant_daily_usage"."promptTokens" + '
      'EXCLUDED."promptTokens", '
      '"candidatesTokens" = "assistant_daily_usage"."candidatesTokens" + '
      'EXCLUDED."candidatesTokens", '
      '"thoughtsTokens" = "assistant_daily_usage"."thoughtsTokens" + '
      'EXCLUDED."thoughtsTokens", '
      '"reservedMicroUsd" = "assistant_daily_usage"."reservedMicroUsd" + '
      'EXCLUDED."reservedMicroUsd", '
      '"chargedMicroUsd" = "assistant_daily_usage"."chargedMicroUsd" + '
      'EXCLUDED."chargedMicroUsd", '
      '"updatedAt" = EXCLUDED."updatedAt"',
      parameters: QueryParameters.named({
        'day': _dayText(k.day),
        'provider': k.providerId,
        'model': k.modelId,
        'tier': k.tier,
        'status': k.status,
        'requests': t.requestCount,
        'calls': t.providerCalls,
        'prompt': t.promptTokens,
        'candidates': t.candidatesTokens,
        'thoughts': t.thoughtsTokens,
        'reserved': nanoToMicroCeil(t.reservedNanoUsd),
        'charged': nanoToMicroCeil(t.chargedNanoUsd),
      }),
      transaction: transaction,
    );
  }

  /// Harcama filigranını yükseltir (yalnız büyür; `GREATEST`).
  static Future<void> raiseWatermark(
    Session session, {
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    required SpendWatermark watermark,
  }) async {
    await session.db.unsafeExecute(
      'INSERT INTO "assistant_spend_watermark" '
      '("day", "providerId", "modelId", "tier", "leasedMicroUsd", '
      '"leasedCalls", "leasedTokens", "updatedAt") '
      'VALUES (@day::timestamp, @provider, @model, @tier, @micro, @calls, '
      "@tokens, (now() AT TIME ZONE 'UTC')) "
      'ON CONFLICT ("day", "providerId", "modelId", "tier") DO UPDATE SET '
      '"leasedMicroUsd" = GREATEST("assistant_spend_watermark"."leasedMicroUsd", '
      'EXCLUDED."leasedMicroUsd"), '
      '"leasedCalls" = GREATEST("assistant_spend_watermark"."leasedCalls", '
      'EXCLUDED."leasedCalls"), '
      '"leasedTokens" = GREATEST("assistant_spend_watermark"."leasedTokens", '
      'EXCLUDED."leasedTokens"), '
      '"updatedAt" = EXCLUDED."updatedAt"',
      parameters: QueryParameters.named({
        'day': _dayText(day),
        'provider': providerId,
        'model': modelId,
        'tier': tier,
        'micro': nanoToMicroCeil(watermark.nanoUsd),
        'calls': watermark.calls,
        'tokens': watermark.tokens,
      }),
    );
  }

  /// Bugünün toplamlarını okur (süreç yeniden başladığında).
  static Future<RestoredUsage> restoreDay(
    Session session, {
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
  }) async {
    final result = await session.db.unsafeQuery(
      'SELECT COALESCE(SUM("chargedMicroUsd"), 0)::bigint, '
      'COALESCE(SUM("providerCalls"), 0)::bigint, '
      'COALESCE(SUM("promptTokens" + "candidatesTokens" + "thoughtsTokens"), '
      '0)::bigint '
      'FROM "assistant_daily_usage" WHERE "day" = @day::timestamp '
      'AND "providerId" = @provider AND "modelId" = @model AND "tier" = @tier',
      parameters: QueryParameters.named({
        'day': _dayText(day),
        'provider': providerId,
        'model': modelId,
        'tier': tier,
      }),
    );
    final row = result.first;
    final lease = await session.db.unsafeQuery(
      'SELECT "leasedMicroUsd", "leasedCalls", "leasedTokens" '
      'FROM "assistant_spend_watermark" WHERE "day" = @day::timestamp '
      'AND "providerId" = @provider AND "modelId" = @model AND "tier" = @tier',
      parameters: QueryParameters.named({
        'day': _dayText(day),
        'provider': providerId,
        'model': modelId,
        'tier': tier,
      }),
    );
    return RestoredUsage(
      chargedNanoUsd: (row[0]! as int) * 1000,
      providerCalls: row[1]! as int,
      tokens: row[2]! as int,
      lease: lease.isEmpty
          ? SpendWatermark.zero
          : SpendWatermark(
              nanoUsd: (lease.first[0]! as int) * 1000,
              calls: lease.first[1]! as int,
              tokens: lease.first[2]! as int,
            ),
    );
  }

  /// "Yanlış anladı" günlük toplamını bir artırır.
  static Future<void> recordFeedback(
    Session session, {
    required DateTime day,
    required String providerId,
    required String modelId,
    required String promptVersion,
    required int intentSchemaVersion,
    required String intentKind,
    required String intentJson,
  }) async {
    await session.db.unsafeExecute(
      'INSERT INTO "assistant_feedback_daily" '
      '("day", "providerId", "modelId", "promptVersion", '
      '"intentSchemaVersion", "intentKind", "intentJson", "reportCount") '
      'VALUES (@day::timestamp, @provider, @model, @prompt, @schema, @kind, '
      '@json, 1) '
      'ON CONFLICT ("day", "providerId", "modelId", "promptVersion", '
      '"intentSchemaVersion", "intentJson") '
      'DO UPDATE SET "reportCount" = '
      '"assistant_feedback_daily"."reportCount" + 1',
      parameters: QueryParameters.named({
        'day': _dayText(day),
        'provider': providerId,
        'model': modelId,
        'prompt': promptVersion,
        'schema': intentSchemaVersion,
        'kind': intentKind,
        'json': intentJson,
      }),
    );
  }

  /// 12 aydan eski günlük toplamları ve filigranları siler. Silinen satır sayısını döndürür.
  static Future<int> cleanup(Session session, DateTime now) async {
    final cutoff = _dayText(retentionCutoff(now));
    final params = QueryParameters.named({'cutoff': cutoff});
    final usage = await session.db.unsafeExecute(
      'DELETE FROM "assistant_daily_usage" WHERE "day" < @cutoff::timestamp',
      parameters: params,
    );
    final feedback = await session.db.unsafeExecute(
      'DELETE FROM "assistant_feedback_daily" '
      'WHERE "day" < @cutoff::timestamp',
      parameters: params,
    );
    final watermark = await session.db.unsafeExecute(
      'DELETE FROM "assistant_spend_watermark" '
      'WHERE "day" < @cutoff::timestamp',
      parameters: params,
    );
    return usage + feedback + watermark;
  }
}
