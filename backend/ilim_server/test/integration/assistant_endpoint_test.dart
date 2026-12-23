import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ilim_online_client/ilim_online_client.dart' as client;
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/assistant_config.dart'
    show kAssistantDisclosureVersion;
import 'package:ilim_server/src/assistant/assistant_runtime.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/persistence/assistant_store.dart';
import 'package:ilim_server/src/assistant/pipeline/parse_pipeline.dart';
import 'package:ilim_server/src/assistant/pipeline/request_context.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:serverpod/protocol.dart' show RuntimeSettings;
import 'package:serverpod/serverpod.dart' show QueryParameters, Session;
import 'package:test/test.dart';

import '../support/assistant_fixture.dart';
import 'test_tools/serverpod_test_tools.dart';

/// B5 görev 19-23: AssistantEndpoint bütünleşik testleri (gerçek gömülü
/// PostgreSQL, gerçek HTTP, üretilen istemci, sahte sağlayıcı). Ağa (Gemini)
/// çıkılmaz; gerçek anahtar kullanılmaz.
void main() {
  late String catalog;

  setUpAll(() async => catalog = await currentCatalogVersion());

  Map<String, Object?> intent({Object? topics, int? count}) => {
    'intent': 'create_round',
    'topics': topics,
    'question_count': count,
    'difficulty': null,
    'time_mode': null,
    'refusal_reason': null,
  };

  int portOf(Session session) => session.server.port;

  withServerpod(
    'Given AssistantEndpoint over real HTTP',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      late FakeLlmProvider fake;
      late _CapturingClient http0;
      late client.Client api;
      late String baseUrl;

      setUp(() async {
        fake = FakeLlmProvider();
        AssistantRuntime.install(await buildTestRuntime(provider: fake));
        final session = sessionBuilder.build();
        baseUrl = 'http://localhost:${portOf(session)}/';
        http0 = _CapturingClient(token: kTestDevToken);
        api = client.Client(baseUrl, httpClientOverride: http0);
      });

      tearDown(() {
        api.close();
        AssistantRuntime.install(null);
      });

      test('uçtan uca: üretilen istemci, parametreler gövdede, ok', () async {
        fake.enqueue([
          FakeStep.intent(intent(topics: ['ilmihal'], count: 20)),
        ]);
        final response = await api.assistant.parseQuizIntent(
          testRequest(catalogVersion: catalog, text: 'ilmihalden 20 soru'),
        );
        expect(response.status, AssistantParseStatus.ok);
        expect(
          jsonDecode(response.intentJson!),
          intent(
            topics: ['ilmihal'],
            count: 20,
          ),
        );
        expect(response.parseRequestId, isNotNull);
        expect(response.providerId, 'fake');
        expect(response.requestSettings, 'fake');

        final sent = http0.requests.single;
        expect(sent.url.query, isEmpty, reason: 'metin URL de taşınmaz');
        expect(sent.url.path, '/assistant/parseQuizIntent');
        expect(sent.body, contains('ilmihalden 20 soru'));
        expect(fake.calls.single.userText, contains('ilmihalden 20 soru'));
      });

      test('policy: açık, adults18, sağlayıcı adı, katalog', () async {
        final policy = await api.assistant.policy();
        expect(policy.enabled, isTrue);
        expect(policy.audience, 'adults18');
        expect(policy.disclosureVersion, kAssistantDisclosureVersion);
        expect(policy.disclosureVersion, 3);
        expect(policy.providerDisplayName, isNotEmpty);
        expect(policy.catalogVersion, catalog);

        final anonymous = client.Client(baseUrl);
        addTearDown(anonymous.close);
        expect((await anonymous.assistant.policy()).enabled, isFalse);
      });

      test('belirteçsiz istek disabled; sağlayıcı çağrılmaz', () async {
        final anonymous = client.Client(baseUrl);
        addTearDown(anonymous.close);
        final response = await anonymous.assistant.parseQuizIntent(
          testRequest(catalogVersion: catalog),
        );
        expect(response.status, AssistantParseStatus.disabled);
        expect(fake.calls, isEmpty);
      });

      Future<Map<String, Object?>> rawCall({
        required Map<String, Object?> body,
        String query = '',
      }) async {
        final response = await http.post(
          Uri.parse('${baseUrl}assistant/parseQuizIntent$query'),
          headers: {
            'content-type': 'application/json',
            kAssistantDevTokenHeader: kTestDevToken,
          },
          body: jsonEncode(body),
        );
        expect(response.statusCode, 200);
        return jsonDecode(response.body) as Map<String, Object?>;
      }

      Map<String, Object?> requestJson({
        Map<String, Object?> extra = const {},
      }) => {
        ...testRequest(
          catalogVersion: catalog,
          text: 'siyerden 10 soru',
        ).toJson(),
        ...extra,
      };

      test('URL sorgu parametreli istek reddedilir', () async {
        final result = await rawCall(
          body: {'request': requestJson()},
          query: '?text=siyerden',
        );
        expect(result['status'], 'badRequest');
        expect(fake.calls, isEmpty);
      });

      test('izin listesi dışı alan ve fazla parametre reddedilir', () async {
        expect(
          (await rawCall(
            body: {
              'request': requestJson(extra: {'age': 9}),
            },
          ))['status'],
          'badRequest',
        );
        expect(
          (await rawCall(
            body: {'request': requestJson(), 'profileId': 'p1'},
          ))['status'],
          'badRequest',
        );
        expect(
          (await rawCall(body: {'request': requestJson()}))['status'],
          'ok',
        );
        expect(fake.calls, hasLength(1));
      });

      test('istek başına yazma yok; toplu yazmada günlük toplam, metin ve '
          'kimlik yok', () async {
        final session = sessionBuilder.build();
        await session.db.unsafeExecute('DELETE FROM "assistant_daily_usage"');
        await api.assistant.parseQuizIntent(
          testRequest(catalogVersion: catalog, text: 'iman 10 soru'),
        );
        await api.assistant.parseQuizIntent(
          testRequest(catalogVersion: catalog, text: 'a' * 201),
        );
        // Belirteçsiz (disabled) istekler de bellekte sayılır.
        final anonymous = client.Client(baseUrl);
        addTearDown(anonymous.close);
        for (var i = 0; i < 3; i++) {
          await anonymous.assistant.parseQuizIntent(
            testRequest(catalogVersion: catalog),
          );
        }
        final before = await session.db.unsafeQuery(
          'SELECT count(*) FROM "assistant_daily_usage"',
        );
        expect(before.first.first, 0, reason: 'istek başına yazma yok');
        expect(AssistantRuntime.current!.journal.pendingKeys, 3);

        await AssistantRuntime.flushCurrent(session.serverpod);
        expect(AssistantRuntime.current!.journal.isEmpty, isTrue);
        final rows = await session.db.unsafeQuery(
          'SELECT "status", "requestCount", "providerCalls", "promptTokens", '
          '"tier", "providerId" FROM "assistant_daily_usage" ORDER BY "status"',
        );
        final byStatus = {for (final r in rows) r[0]! as String: r};
        expect(
          byStatus.keys,
          containsAll(['ok', 'rejectedTooLong', 'disabled']),
        );
        expect(byStatus['disabled']![1], 3);
        expect(byStatus['ok']![1], 1);
        expect(byStatus['ok']![2], 1);
        expect(byStatus['ok']![3], FakeLlmProvider.defaultUsage.promptTokens);
        expect(byStatus['ok']![4], 'none');
        expect(byStatus['ok']![5], 'fake');
        expect(byStatus['rejectedTooLong']![2], 0);
      });

      test('Yanlış anladı: tek kullanımlık, günlük toplam', () async {
        final session = sessionBuilder.build();
        await session.db.unsafeExecute(
          'DELETE FROM "assistant_feedback_daily"',
        );
        fake.enqueue([FakeStep.intent(intent(count: 15))]);
        final response = await api.assistant.parseQuizIntent(
          testRequest(catalogVersion: catalog, text: 'on beş soru'),
        );
        expect(response.status, AssistantParseStatus.ok);
        final report = MisunderstandingReport(
          parseRequestId: response.parseRequestId!,
          intentJson: jsonEncode(intent(count: 20)),
          promptVersion: response.promptVersion!,
          intentSchemaVersion: 3,
          modelId: response.modelId!,
          appVersion: '1.0.0',
          reportedAt: utcDayOf(DateTime.now()),
        );
        await api.assistant.reportMisunderstanding(report);
        await api.assistant.reportMisunderstanding(report); // ikinci kez
        await api.assistant.reportMisunderstanding(
          report.copyWith(parseRequestId: '0' * 32),
        );
        final rows = await session.db.unsafeQuery(
          'SELECT "intentKind", "intentJson", "reportCount", "providerId" '
          'FROM "assistant_feedback_daily"',
        );
        expect(rows, hasLength(1));
        expect(rows.first[0], 'create_round');
        expect(jsonDecode(rows.first[1]! as String), intent(count: 20));
        expect(rows.first[2], 1, reason: 'kimlik tek kullanımlık');
        expect(rows.first[3], 'fake');
      });

      test('Yanlış anladı: geçersiz niyet ya da model kaydedilmez', () async {
        final session = sessionBuilder.build();
        await session.db.unsafeExecute(
          'DELETE FROM "assistant_feedback_daily"',
        );
        var n = 0;
        Future<MisunderstandingReport> fresh(String intentJson) async {
          final r = await api.assistant.parseQuizIntent(
            testRequest(
              catalogVersion: catalog,
              text: 'konu sorusu ${String.fromCharCode(97 + n++)}',
            ),
          );
          expect(r.status, AssistantParseStatus.ok);
          return MisunderstandingReport(
            parseRequestId: r.parseRequestId!,
            intentJson: intentJson,
            promptVersion: r.promptVersion!,
            intentSchemaVersion: 3,
            modelId: r.modelId!,
            appVersion: '1.0.0',
            reportedAt: utcDayOf(DateTime.now()),
          );
        }

        await api.assistant.reportMisunderstanding(
          await fresh('{"intent":"create_round","serbest":"metin"}'),
        );
        await api.assistant.reportMisunderstanding(
          (await fresh(jsonEncode(intent()))).copyWith(modelId: 'baska'),
        );
        await api.assistant.reportMisunderstanding(
          (await fresh(jsonEncode(intent()))).copyWith(
            reportedAt: DateTime.now().toUtc(),
          ),
        );
        final count = await session.db.unsafeQuery(
          'SELECT count(*) FROM "assistant_feedback_daily"',
        );
        expect(count.first.first, 0);
      });

      group('sızıntı', () {
        const marker = 'ZZISARETMETNIQ';

        test('işaret metni serverpod_* ve B5 tablolarında yok', () async {
          // En geniş log ayarı: bütün oturumlar, bütün sorgular, bozuk
          // çağrılar. Böylece test, log gerçekten yazılırken koşar.
          final pod = sessionBuilder.build().serverpod;
          final RuntimeSettings old = pod.runtimeSettings;
          await pod.updateRuntimeSettings(
            old.copyWith(
              logSettings: old.logSettings.copyWith(
                logAllSessions: true,
                logAllQueries: true,
              ),
              logMalformedCalls: true,
            ),
          );
          addTearDown(() => pod.updateRuntimeSettings(old));
          fake.enqueue([FakeStep.intent(intent())]);
          for (final text in [
            '$marker 20 soru',
            '$marker ${'x' * 200}',
            '$marker@example.com',
          ]) {
            await api.assistant.parseQuizIntent(
              testRequest(catalogVersion: catalog, text: text),
            );
          }
          // URL parametresiyle (Serverpod parametreyi gövdeyle birleştirir).
          await http.post(
            Uri.parse('${baseUrl}assistant/parseQuizIntent?text=$marker'),
            headers: {kAssistantDevTokenHeader: kTestDevToken},
            body: jsonEncode({'request': requestJson()}),
          );
          await http.post(
            Uri.parse('${baseUrl}assistant/parseQuizIntent?request=$marker'),
            headers: {kAssistantDevTokenHeader: kTestDevToken},
            body: '{}',
          );
          // Karşılaştırma: log açık bir uç (version) aynı ortamda loglanır;
          // böylece test, log kaydı gerçekten çalışırken koşar.
          await api.version.get();
          // Oturum logları kapanışta yazılır; Rehber sayaçları toplu.
          await Future<void>.delayed(const Duration(seconds: 2));
          await AssistantRuntime.flushCurrent(sessionBuilder.build().serverpod);

          final session = sessionBuilder.build();
          final tables = await session.db.unsafeQuery(
            'SELECT table_name FROM information_schema.tables '
            "WHERE table_schema = 'public' AND (table_name LIKE 'serverpod_%' "
            "OR table_name LIKE 'assistant_%')",
          );
          final names = [for (final r in tables) r.first! as String];
          expect(names, contains('serverpod_session_log'));
          expect(names, contains('assistant_daily_usage'));
          final logged = await session.db.unsafeQuery(
            'SELECT "endpoint", count(*) FROM "serverpod_session_log" '
            'GROUP BY "endpoint"',
          );
          final byEndpoint = {
            for (final r in logged) r[0]! as String: r[1]! as int,
          };
          expect(
            byEndpoint['version'],
            greaterThan(0),
            reason: 'oturum logu bu ortamda açık olmalı',
          );
          expect(
            byEndpoint.containsKey('assistant'),
            isFalse,
            reason: 'logSessions => false',
          );
          for (final table in names) {
            final hits = await session.db.unsafeQuery(
              'SELECT count(*) FROM "$table" t WHERE t::text ILIKE @m',
              parameters: QueryParameters.named({'m': '%$marker%'}),
            );
            expect(hits.first.first, 0, reason: table);
          }
          final kurulum = await session.db.unsafeQuery(
            'SELECT count(*) FROM "assistant_daily_usage" t '
            'WHERE t::text ILIKE @m',
            parameters: QueryParameters.named({'m': '%$kTestInstallId%'}),
          );
          expect(kurulum.first.first, 0);
        });
      });
    },
  );

  withServerpod(
    'Given assistant tables',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test('yeniden başlatmada bugünün harcaması geri yüklenir', () async {
        final session = sessionBuilder.build();
        final now = DateTime.now().toUtc();
        final event =
            UsageEvent(
                day: now,
                providerId: 'fake',
                modelId: 'fake-model',
                tier: 'free',
                status: AssistantParseStatus.ok,
              )
              ..providerCalls = 7
              ..promptTokens = 1000
              ..candidatesTokens = 100
              ..thoughtsTokens = 200
              ..reservedNanoUsd = 9000000
              ..chargedNanoUsd = 4000001;
        await AssistantStore.recordUsage(session, event);
        await AssistantStore.recordUsage(session, event);
        // Başka gün ve başka katman sayılmaz.
        await AssistantStore.recordUsage(
          session,
          UsageEvent(
            day: now.subtract(const Duration(days: 1)),
            providerId: 'fake',
            modelId: 'fake-model',
            tier: 'free',
            status: AssistantParseStatus.ok,
          )..providerCalls = 50,
        );

        final runtime = await buildTestRuntime(
          provider: FakeLlmProvider(),
          tier: LedgerTier.free,
          restore: session,
        );
        final today = runtime.pipeline.ledger.today;
        expect(today.providerCalls, 14);
        expect(today.usedTokens, 2600);
        expect(today.chargedNanoUsd, 2 * 4001 * 1000, reason: 'mikro yukarı');
      });

      test('filigran yalnız yükselir ve geri yüklemede büyük olan alınır '
          '(çökme: son toplu yazmadan sonraki harcama kaybolmaz)', () async {
        final session = sessionBuilder.build();
        await session.db.unsafeExecute('DELETE FROM "assistant_daily_usage"');
        await session.db.unsafeExecute(
          'DELETE FROM "assistant_spend_watermark"',
        );
        final now = DateTime.now().toUtc();
        Future<void> raise(SpendWatermark w) => AssistantStore.raiseWatermark(
          session,
          day: now,
          providerId: 'fake',
          modelId: 'fake-model',
          tier: 'paid',
          watermark: w,
        );
        await raise(
          const SpendWatermark(nanoUsd: 5000001, calls: 4, tokens: 9000),
        );
        // Düşük değer filigranı düşürmez.
        await raise(const SpendWatermark(nanoUsd: 1, calls: 1, tokens: 1));
        // Toplu yazılan toplam filigrandan küçük (çökmeden önce son 60 sn
        // yazılamadı).
        await AssistantStore.recordUsage(
          session,
          UsageEvent(
              day: now,
              providerId: 'fake',
              modelId: 'fake-model',
              tier: 'paid',
              status: AssistantParseStatus.ok,
            )
            ..providerCalls = 2
            ..promptTokens = 100
            ..chargedNanoUsd = 1000000,
        );
        final runtime = await buildTestRuntime(
          provider: FakeLlmProvider(),
          tier: LedgerTier.paid,
          restore: session,
        );
        final today = runtime.pipeline.ledger.today;
        expect(today.chargedNanoUsd, 5001000, reason: 'mikro yukarı, filigran');
        expect(today.providerCalls, 4);
        expect(today.usedTokens, 9000);
        expect(
          today.lease,
          const SpendWatermark(nanoUsd: 5001000, calls: 4, tokens: 9000),
        );
      });

      test('arka plan: kapanış görevi kayıtlı, toplu yazma çalışır', () async {
        final session = sessionBuilder.build();
        final pod = session.serverpod;
        await session.db.unsafeExecute('DELETE FROM "assistant_daily_usage"');
        final runtime = await buildTestRuntime(provider: FakeLlmProvider());
        AssistantRuntime.install(runtime);
        addTearDown(() {
          AssistantRuntime.stopBackground();
          pod.experimental.shutdownTasks.removeTask(
            AssistantRuntime.shutdownTaskId,
          );
          AssistantRuntime.install(null);
        });
        AssistantRuntime.startBackground(pod);
        // İkinci çağrı aynı kimlikle hata vermez (görev değiştirilir).
        AssistantRuntime.startBackground(pod);
        runtime.recordUsage(
          UsageEvent(
            day: DateTime.now().toUtc(),
            providerId: 'fake',
            modelId: 'fake-model',
            tier: 'none',
            status: AssistantParseStatus.badRequest,
          ),
        );
        await AssistantRuntime.flushCurrent(pod);
        final rows = await session.db.unsafeQuery(
          'SELECT "status", "requestCount" FROM "assistant_daily_usage"',
        );
        expect(rows.map((r) => r[0]), contains('badRequest'));
        expect(
          pod.experimental.shutdownTasks.removeTask(
            AssistantRuntime.shutdownTaskId,
          ),
          isTrue,
          reason: 'kapanışta son toplu yazma görevi kayıtlı',
        );
      });

      test('12 aydan eski günlük toplamlar silinir', () async {
        final session = sessionBuilder.build();
        await session.db.unsafeExecute('DELETE FROM "assistant_daily_usage"');
        await session.db.unsafeExecute(
          'DELETE FROM "assistant_spend_watermark"',
        );
        await session.db.unsafeExecute(
          'DELETE FROM "assistant_feedback_daily"',
        );
        final now = DateTime.utc(2026, 12, 19, 10);
        for (final day in [
          DateTime.utc(2025, 12, 18), // 12 ay + 1 gün: silinir
          DateTime.utc(2025, 12, 19), // tam sınır: kalır
          DateTime.utc(2026, 12, 19),
        ]) {
          await AssistantStore.recordUsage(
            session,
            UsageEvent(
              day: day,
              providerId: 'fake',
              modelId: 'm',
              tier: 'none',
              status: AssistantParseStatus.ok,
            ),
          );
          await AssistantStore.raiseWatermark(
            session,
            day: day,
            providerId: 'fake',
            modelId: 'm',
            tier: 'paid',
            watermark: SpendWatermark.zero,
          );
          await AssistantStore.recordFeedback(
            session,
            day: day,
            providerId: 'fake',
            modelId: 'm',
            promptVersion: 'quiz_intent_v1',
            intentSchemaVersion: 3,
            intentKind: 'unclear',
            intentJson: '{}',
          );
        }
        expect(await AssistantStore.cleanup(session, now), 3);
        final usage = await session.db.unsafeQuery(
          'SELECT count(*) FROM "assistant_daily_usage"',
        );
        final feedback = await session.db.unsafeQuery(
          'SELECT count(*) FROM "assistant_feedback_daily"',
        );
        final watermark = await session.db.unsafeQuery(
          'SELECT count(*) FROM "assistant_spend_watermark"',
        );
        expect(usage.first.first, 2);
        expect(feedback.first.first, 2);
        expect(watermark.first.first, 2);
      });
    },
  );
}

/// Geliştirici belirteci başlığını ekleyen ve istekleri yakalayan istemci.
final class _CapturingClient extends http.BaseClient {
  _CapturingClient({required this.token});

  final String token;
  final http.Client _inner = http.Client();
  final List<http.Request> requests = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers[kAssistantDevTokenHeader] = token;
    if (request is http.Request) requests.add(request);
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
