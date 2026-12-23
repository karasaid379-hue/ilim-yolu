import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:ilim_online_client/ilim_online_client.dart' as client;
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/assistant_config.dart';
import 'package:ilim_server/src/assistant/assistant_runtime.dart';
import 'package:ilim_server/src/assistant/llm/openai_compatible_provider.dart';
import 'package:ilim_server/src/assistant/pipeline/request_context.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:serverpod/protocol.dart' show RuntimeSettings;
import 'package:serverpod/serverpod.dart' show QueryParameters, Session;
import 'package:test/test.dart';

import '../support/assistant_fixture.dart';
import '../support/paths.dart';
import 'test_tools/serverpod_test_tools.dart';

/// ADR 0025: kendi sunucumuzdaki açık model ile uçtan uca akış. Gerçek
/// gömülü PostgreSQL, gerçek HTTP ve üretilen istemci; model sunucusu yerine
/// yerel geri döngü adresinde **sahte** bir OpenAI uyumlu HTTP sunucusu
/// koşar. Gerçek model sunucusuna bağlanılmaz; gerçek anahtar kullanılmaz.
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
    'Given AssistantEndpoint with a self-hosted OpenAI-compatible model',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      const apiKey = 'test-anahtari-gercek-degil-selfhosted';
      late _FakeModelServer model;
      late client.Client api;
      late String baseUrl;
      late List<String> diagnostics;

      setUp(() async {
        model = await _FakeModelServer.start();
        String? password(String key) =>
            const {AssistantPasswords.selfHostedApiKey: apiKey}[key];
        final runtime = await AssistantRuntime.create(
          config: AssistantConfig.parse(
            runMode: 'test',
            environment: {
              AssistantEnv.devAccessToken: kTestDevToken,
              AssistantEnv.provider: 'selfhosted',
              AssistantEnv.selfHostedBaseUrl: model.baseUrl,
            },
            password: password,
          ),
          serverDirectory: await serverRoot(),
          password: password,
          watermarks: MemorySpendWatermarkSink(),
        );
        diagnostics = [];
        runtime.pipeline.diagnostic = diagnostics.add;
        AssistantRuntime.install(runtime);
        final session = sessionBuilder.build();
        baseUrl = 'http://localhost:${portOf(session)}/';
        api = client.Client(
          baseUrl,
          httpClientOverride: _TokenClient(kTestDevToken),
        );
      });

      tearDown(() async {
        api.close();
        AssistantRuntime.install(null);
        await model.close();
      });

      test('policy: sağlayıcı adı ve bilgilendirme sürüm 3', () async {
        final policy = await api.assistant.policy();
        expect(policy.enabled, isTrue);
        expect(policy.audience, kAssistantAudienceAdults18);
        expect(policy.disclosureVersion, 3);
        expect(policy.providerDisplayName, 'İlim Yolu sunucusu (Qwen)');
        expect(model.requests, isEmpty, reason: 'politika modeli çağırmaz');
      });

      test(
        'uçtan uca: ok, model kimliği yanıtta; modele giden istek',
        () async {
          model.enqueue(
            _FakeModelServer.completion(
              jsonEncode(intent(topics: ['ilmihal'], count: 20)),
            ),
          );
          final response = await api.assistant.parseQuizIntent(
            testRequest(
              catalogVersion: catalog,
              text: 'ilmihalden 20 soru',
              installId: 'kurulum-ISARET-KIMLIK-01',
            ),
          );
          expect(response.status, AssistantParseStatus.ok);
          expect(
            jsonDecode(response.intentJson!),
            intent(topics: ['ilmihal'], count: 20),
          );
          expect(response.providerId, 'selfhosted');
          expect(response.modelId, kSelfHostedDefaultModelId);
          expect(response.parseRequestId, isNotNull);
          // İstek biçimi özeti üretilen istemciden geçer (varsayılan ayarlar).
          expect(
            response.requestSettings,
            'thinking=chat_template;disableThinking=true;strict=true;'
            'format=json_schema',
          );

          final sent = model.requests.single;
          expect(sent.method, 'POST');
          expect(sent.uri.path, '/v1/chat/completions');
          expect(sent.uri.query, isEmpty);
          expect(sent.authorization, 'Bearer $apiKey');
          final body = jsonDecode(sent.body) as Map<String, Object?>;
          expect(body['model'], 'Qwen/Qwen3.8-27B');
          expect(body['temperature'], 0);
          expect(body['max_tokens'], 1024);
          expect(body['chat_template_kwargs'], {'enable_thinking': false});
          final format = body['response_format']! as Map<String, Object?>;
          expect(format['type'], 'json_schema');
          final schema = format['json_schema']! as Map<String, Object?>;
          expect(schema['strict'], isTrue);
          expect(schema['name'], 'quiz_intent');
          expect((schema['schema']! as Map)['required'], hasLength(6));
          final messages = body['messages']! as List<Object?>;
          expect(messages, hasLength(2));
          expect(jsonEncode(messages.last), contains('ilmihalden 20 soru'));
          for (final banned in [
            'ISARET',
            'KIMLIK',
            kTestDevToken,
            'installId',
            'disclosureVersion',
            'appVersion',
          ]) {
            expect(sent.body, isNot(contains(banned)), reason: banned);
          }
        },
      );

      test(
        'sürüm 1 onayıyla istek: disclosureOutdated, modele gidilmez',
        () async {
          final response = await api.assistant.parseQuizIntent(
            testRequest(catalogVersion: catalog, disclosureVersion: 1),
          );
          expect(response.status, AssistantParseStatus.disclosureOutdated);
          expect(model.requests, isEmpty);
        },
      );

      test(
        'model hataları: 503 bir kez yeniden denenir, length ve 429 '
        'providerUnavailable/invalidOutput; tanı kodunda metin yok',
        () async {
          model
            ..enqueue(_FakeModelServer.error(503))
            ..enqueue(
              _FakeModelServer.completion(jsonEncode(intent(count: 15))),
            )
            ..enqueue(
              _FakeModelServer.completion('{"intent":', finish: 'length'),
            )
            ..enqueue(_FakeModelServer.error(429));
          final first = await api.assistant.parseQuizIntent(
            testRequest(catalogVersion: catalog, text: 'on beş soru'),
          );
          expect(first.status, AssistantParseStatus.ok);
          expect(model.requests, hasLength(2));
          final second = await api.assistant.parseQuizIntent(
            testRequest(catalogVersion: catalog, text: 'yirmi soru'),
          );
          expect(second.status, AssistantParseStatus.invalidOutput);
          final third = await api.assistant.parseQuizIntent(
            testRequest(catalogVersion: catalog, text: 'otuz soru'),
          );
          expect(third.status, AssistantParseStatus.providerUnavailable);
          expect(model.requests, hasLength(4));
          expect(diagnostics, [
            'assistant_provider_failure unavailable 503',
            'assistant_provider_failure rateLimited 429',
          ]);
        },
      );

      test(
        'Yanlış anladı: sağlayıcı ve model kimliğiyle günlük toplam',
        () async {
          final session = sessionBuilder.build();
          await session.db.unsafeExecute(
            'DELETE FROM "assistant_feedback_daily"',
          );
          model.enqueue(
            _FakeModelServer.completion(jsonEncode(intent(count: 15))),
          );
          final response = await api.assistant.parseQuizIntent(
            testRequest(catalogVersion: catalog, text: 'on beş soru'),
          );
          expect(response.status, AssistantParseStatus.ok);
          await api.assistant.reportMisunderstanding(
            MisunderstandingReport(
              parseRequestId: response.parseRequestId!,
              intentJson: jsonEncode(intent(count: 20)),
              promptVersion: response.promptVersion!,
              intentSchemaVersion: 3,
              modelId: response.modelId!,
              appVersion: '1.0.0',
              reportedAt: utcDayOf(DateTime.now()),
            ),
          );
          final rows = await session.db.unsafeQuery(
            'SELECT "providerId", "modelId", "reportCount" '
            'FROM "assistant_feedback_daily"',
          );
          expect(rows, hasLength(1));
          expect(rows.first[0], 'selfhosted');
          expect(rows.first[1], 'Qwen/Qwen3.8-27B');
          expect(rows.first[2], 1);
        },
      );

      group('sızıntı', () {
        const marker = 'ZZISARETMETNIQ';

        test('işaret metni serverpod_* ve B5 tablolarında, tanı kodlarında '
            'yok; sayaçta sağlayıcı ve model var, maliyet 0', () async {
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
          final session = sessionBuilder.build();
          await session.db.unsafeExecute('DELETE FROM "assistant_daily_usage"');
          // Model sunucusu hata gövdesinde metni yankılasa da (400, 500)
          // ve bozuk yanıt verse de metin hiçbir yere yazılmaz.
          model
            ..enqueue(_FakeModelServer.error(400, body: '$marker yanki'))
            ..enqueue(_FakeModelServer.error(500, body: marker))
            ..enqueue(_FakeModelServer.error(500, body: marker))
            ..enqueue(_FakeModelServer.raw(200, '<$marker>'))
            ..enqueue(_FakeModelServer.raw(200, '<$marker>'))
            ..enqueue(_FakeModelServer.completion(jsonEncode(intent())));
          for (final text in [
            '$marker 20 soru',
            '$marker 30 soru',
            '$marker 40 soru',
            '$marker 50 soru',
          ]) {
            final response = await api.assistant.parseQuizIntent(
              testRequest(catalogVersion: catalog, text: text),
            );
            expect(jsonEncode(response.toJson()), isNot(contains(marker)));
          }
          expect(model.pending, 0, reason: 'bütün senaryolar koştu');
          // URL parametresiyle (Serverpod parametreyi gövdeyle birleştirir).
          await http.post(
            Uri.parse('${baseUrl}assistant/parseQuizIntent?text=$marker'),
            headers: {kAssistantDevTokenHeader: kTestDevToken},
            body: jsonEncode({
              'request': testRequest(catalogVersion: catalog).toJson(),
            }),
          );
          await api.version.get();
          await Future<void>.delayed(const Duration(seconds: 2));
          await AssistantRuntime.flushCurrent(pod);

          expect(diagnostics, isNotEmpty);
          expect(diagnostics.join('\n'), isNot(contains(marker)));
          expect(diagnostics.join('\n'), isNot(contains(apiKey)));

          final tables = await session.db.unsafeQuery(
            'SELECT table_name FROM information_schema.tables '
            "WHERE table_schema = 'public' AND (table_name LIKE 'serverpod_%' "
            "OR table_name LIKE 'assistant_%')",
          );
          final names = [for (final r in tables) r.first! as String];
          expect(names, contains('serverpod_session_log'));
          expect(names, contains('assistant_daily_usage'));
          for (final table in names) {
            for (final secret in [marker, apiKey, model.baseUrl]) {
              final hits = await session.db.unsafeQuery(
                'SELECT count(*) FROM "$table" t WHERE t::text ILIKE @m',
                parameters: QueryParameters.named({'m': '%$secret%'}),
              );
              expect(hits.first.first, 0, reason: '$table: $secret');
            }
          }
          final usage = await session.db.unsafeQuery(
            'SELECT DISTINCT "providerId", "modelId", "tier" '
            'FROM "assistant_daily_usage" WHERE "providerCalls" > 0',
          );
          expect(usage, hasLength(1));
          expect(usage.first[0], 'selfhosted');
          expect(usage.first[1], 'Qwen/Qwen3.8-27B');
          expect(usage.first[2], 'none');
          final charged = await session.db.unsafeQuery(
            'SELECT coalesce(sum("chargedMicroUsd"), 0)::bigint '
            'FROM "assistant_daily_usage"',
          );
          expect(charged.first.first, 0, reason: 'token fiyatı 0');
        });
      });
    },
  );

  test('sahte model sunucusu yalnız geri döngü adresinde dinler', () async {
    final server = await _FakeModelServer.start();
    addTearDown(server.close);
    expect(Uri.parse(server.baseUrl).host, '127.0.0.1');
    expect(
      OpenAiCompatibleProvider.chatCompletionsUri(
        Uri.parse(server.baseUrl),
      ).path,
      '/v1/chat/completions',
    );
  });
}

/// Yakalanan model isteği.
final class _CapturedRequest {
  _CapturedRequest(this.method, this.uri, this.authorization, this.body);

  final String method;
  final Uri uri;
  final String? authorization;
  final String body;
}

/// Sıradaki yanıt.
final class _Reply {
  const _Reply(this.status, this.body);

  final int status;
  final String body;
}

/// Yerel geri döngü adresinde koşan sahte OpenAI uyumlu sunucu. Kuyruk
/// boşsa 503 döner.
final class _FakeModelServer {
  _FakeModelServer._(this._server) {
    _server.listen(_handle);
  }

  static Future<_FakeModelServer> start() async => _FakeModelServer._(
    await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
  );

  final HttpServer _server;
  final List<_Reply> _queue = [];

  /// Yakalanan istekler.
  final List<_CapturedRequest> requests = [];

  /// Kök adres (`/v1` olmadan).
  String get baseUrl => 'http://127.0.0.1:${_server.port}';

  /// Kalan yanıt sayısı.
  int get pending => _queue.length;

  /// Yanıt ekler.
  void enqueue(_Reply reply) => _queue.add(reply);

  static _Reply completion(String content, {String finish = 'stop'}) => _Reply(
    200,
    jsonEncode({
      'id': 'chatcmpl-test',
      'object': 'chat.completion',
      'model': kSelfHostedDefaultModelId,
      'choices': [
        {
          'index': 0,
          'message': {'role': 'assistant', 'content': content},
          'finish_reason': finish,
        },
      ],
      'usage': {
        'prompt_tokens': 1800,
        'completion_tokens': 40,
        'total_tokens': 1840,
      },
    }),
  );

  static _Reply error(int status, {String body = '{"error":"x"}'}) =>
      _Reply(status, body);

  static _Reply raw(int status, String body) => _Reply(status, body);

  Future<void> _handle(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    requests.add(
      _CapturedRequest(
        request.method,
        request.uri,
        request.headers.value(HttpHeaders.authorizationHeader),
        body,
      ),
    );
    final reply = _queue.isEmpty ? const _Reply(503, '{}') : _queue.removeAt(0);
    request.response
      ..statusCode = reply.status
      ..headers.contentType = ContentType.json
      ..add(utf8.encode(reply.body));
    await request.response.close();
  }

  /// Sunucuyu kapatır.
  Future<void> close() => _server.close(force: true);
}

/// Geliştirici belirteci başlığını ekleyen istemci.
final class _TokenClient extends http.BaseClient {
  _TokenClient(this.token);

  final String token;
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers[kAssistantDevTokenHeader] = token;
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
