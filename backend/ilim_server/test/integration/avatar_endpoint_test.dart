import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ilim_online_client/ilim_online_client.dart' as client;
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/assistant_runtime.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/pipeline/request_context.dart';
import 'package:ilim_server/src/avatar/avatar_components.dart';
import 'package:ilim_server/src/avatar/avatar_events.dart';
import 'package:ilim_server/src/avatar/avatar_runtime.dart';
import 'package:serverpod/protocol.dart' show RuntimeSettings;
import 'package:serverpod/serverpod.dart' show QueryParameters, Session;
import 'package:test/test.dart';

import '../support/assistant_fixture.dart';
import '../support/avatar_fixture.dart';
import '../support/paths.dart';
import 'test_tools/serverpod_test_tools.dart';

/// B6-D6: AvatarEndpoint bütünleşik testleri (gerçek gömülü PostgreSQL, gerçek
/// HTTP, üretilen istemci, sahte sağlayıcı). Ağa çıkılmaz.
void main() {
  int portOf(Session session) => session.server.port;

  withServerpod(
    'Given AvatarEndpoint over real HTTP',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      late FakeLlmProvider fake;
      late List<String> lines;
      late client.Client api;
      late _CapturingClient transport;
      late String baseUrl;

      setUp(() async {
        fake = FakeLlmProvider();
        lines = <String>[];
        final assistant = await buildTestRuntime(provider: fake);
        AssistantRuntime.install(assistant);
        AvatarRuntime.install(
          AvatarRuntime.create(
            components: AvatarComponents.create(
              testAvatarConfig(),
              events: AvatarEventLog(sink: lines.add),
            ),
            assistant: assistant,
            serverDirectory: await serverRoot(),
          ),
        );
        baseUrl = 'http://localhost:${portOf(sessionBuilder.build())}/';
        transport = _CapturingClient(token: kTestDevToken);
        api = client.Client(baseUrl, httpClientOverride: transport);
      });

      tearDown(() {
        api.close();
        AvatarRuntime.install(null);
        AssistantRuntime.install(null);
      });

      Future<String> grant() async {
        final policy = await api.avatar.policy();
        final result = await api.avatar.grantConsent(
          AvatarConsentAcceptance(
            disclosureVersion: policy.disclosureVersion,
            processingPolicyVersion: policy.processingPolicyVersion,
            providerId: policy.providerId,
            installId: kTestInstallId,
          ),
        );
        expect(result.status, AvatarApiStatus.ok);
        return result.grant!;
      }

      AvatarSuggestRequest request(
        String token, {
        String text = 'Öğretmenim, kitap okumayı ve bahçeyi severim.',
      }) => AvatarSuggestRequest(
        text: text,
        kind: AvatarKindDto.character,
        catalogVersion: 1,
        disclosureVersion: 1,
        processingPolicyVersion: 1,
        consentGrant: token,
        installId: kTestInstallId,
      );

      test('politika → onay → öneri → geri çekme → aynı yetki ret', () async {
        final policy = await api.avatar.policy();
        expect(policy.enabled, isTrue);
        expect(policy.audience, kAvatarAudienceAdults18);
        expect(policy.providerId, 'fake');
        expect(policy.catalogVersion, 1);

        final token = await grant();
        final response = await api.avatar.suggest(request(token));
        expect(response.status, AvatarApiStatus.ok);
        expect(response.drafts, hasLength(3));
        expect(fake.calls, hasLength(1));

        final sent = transport.requests.last;
        expect(sent.url.path, '/avatar/suggest');
        expect(sent.url.query, isEmpty, reason: 'metin URL de taşınmaz');

        expect(
          await api.avatar.revokeConsent(
            AvatarRevokeRequest(consentGrant: token, installId: kTestInstallId),
          ),
          AvatarApiStatus.ok,
        );
        final after = await api.avatar.suggest(request(token));
        expect(after.status, AvatarApiStatus.consentInvalid);
        expect(fake.calls, hasLength(1));
      });

      test('belirteçsiz istemci: kapalı; sağlayıcı çağrılmaz', () async {
        final anonymous = client.Client(baseUrl);
        addTearDown(anonymous.close);
        expect((await anonymous.avatar.policy()).enabled, isFalse);
        final consent = await anonymous.avatar.grantConsent(
          AvatarConsentAcceptance(
            disclosureVersion: 1,
            processingPolicyVersion: 1,
            providerId: 'fake',
            installId: kTestInstallId,
          ),
        );
        expect(consent.status, AvatarApiStatus.disabled);
        expect(consent.grant, isNull);
        final response = await anonymous.avatar.suggest(request('x'));
        expect(response.status, AvatarApiStatus.disabled);
        expect(fake.calls, isEmpty);
      });

      Future<Map<String, Object?>> rawCall(
        String method,
        Map<String, Object?> body, {
        String query = '',
      }) async {
        final response = await http.post(
          Uri.parse('${baseUrl}avatar/$method$query'),
          headers: {
            'content-type': 'application/json',
            kAssistantDevTokenHeader: kTestDevToken,
          },
          body: jsonEncode(body),
        );
        expect(response.statusCode, 200);
        return jsonDecode(response.body) as Map<String, Object?>;
      }

      test('sorgu dizgisi, fazla alan ve fazla parametre reddedilir', () async {
        final token = await grant();
        final json = request(token).toJson();
        expect(
          (await rawCall('suggest', {
            'request': json,
          }, query: '?x=1'))['status'],
          'badRequest',
        );
        for (final body in <Map<String, Object?>>[
          {
            'request': {...json, 'figureId': 'figure.kadin'},
          },
          {'request': json, 'profileId': 'p1'},
        ]) {
          expect((await rawCall('suggest', body))['status'], 'badRequest');
        }
        expect(fake.calls, isEmpty);
        final acceptance = AvatarConsentAcceptance(
          disclosureVersion: 1,
          processingPolicyVersion: 1,
          providerId: 'fake',
          installId: kTestInstallId,
        ).toJson();
        final consent = await rawCall('grantConsent', {
          'acceptance': {...acceptance, 'age': 30},
        });
        expect(consent['status'], 'badRequest');
        expect(consent['grant'], isNull);
        expect(
          (await rawCall('suggest', {'request': json}))['status'],
          'ok',
        );
      });

      test('çalışma zamanı yoksa bütün uçlar kapalı', () async {
        AvatarRuntime.install(null);
        expect((await api.avatar.policy()).enabled, isFalse);
        expect(
          (await api.avatar.suggest(request('x'))).status,
          AvatarApiStatus.disabled,
        );
        expect(
          await api.avatar.revokeConsent(
            AvatarRevokeRequest(consentGrant: 'x', installId: kTestInstallId),
          ),
          AvatarApiStatus.disabled,
        );
        final consent = await api.avatar.grantConsent(
          AvatarConsentAcceptance(
            disclosureVersion: 1,
            processingPolicyVersion: 1,
            providerId: 'fake',
            installId: kTestInstallId,
          ),
        );
        expect(consent.status, AvatarApiStatus.disabled);
      });

      test('kanarya: metin, yetki ve kurulum kimliği veritabanında ve olay '
          'satırlarında yok', () async {
        const marker = 'zzavatarisareti';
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
        final token = await grant();
        final text = 'Kitap okurum, $marker bahçeyle uğraşırım.';
        expect(
          (await api.avatar.suggest(request(token, text: text))).status,
          AvatarApiStatus.ok,
        );
        await api.avatar.suggest(request(token, text: '$marker@example.com'));
        final json = request(token, text: text).toJson();
        // URL parametresi ve bozuk biçimli çağrılar.
        for (final (query, body) in [
          ('?text=$marker', jsonEncode({'request': json})),
          ('?request=$marker', '{}'),
          (
            '',
            jsonEncode({
              'request': {...json, 'catalogVersion': marker},
            }),
          ),
          ('', '{"request": "$marker'),
        ]) {
          await http.post(
            Uri.parse('${baseUrl}avatar/suggest$query'),
            headers: {kAssistantDevTokenHeader: kTestDevToken},
            body: body,
          );
        }
        await api.avatar.revokeConsent(
          AvatarRevokeRequest(consentGrant: token, installId: kTestInstallId),
        );
        // Karşılaştırma: log açık bir uç aynı ortamda loglanır.
        await api.version.get();
        await Future<void>.delayed(const Duration(seconds: 2));

        final session = sessionBuilder.build();
        final tables = await session.db.unsafeQuery(
          'SELECT table_name FROM information_schema.tables '
          "WHERE table_schema = 'public' AND (table_name LIKE 'serverpod_%' "
          "OR table_name LIKE 'assistant_%')",
        );
        final names = [for (final r in tables) r.first! as String];
        final logged = await session.db.unsafeQuery(
          'SELECT "endpoint", count(*) FROM "serverpod_session_log" '
          'GROUP BY "endpoint"',
        );
        final byEndpoint = {
          for (final r in logged) r[0]! as String: r[1]! as int,
        };
        expect(byEndpoint['version'], greaterThan(0));
        expect(byEndpoint.containsKey('avatar'), isFalse);
        for (final secret in [marker, token, kTestInstallId]) {
          for (final table in names) {
            final hits = await session.db.unsafeQuery(
              'SELECT count(*) FROM "$table" t WHERE t::text ILIKE @m',
              parameters: QueryParameters.named({'m': '%$secret%'}),
            );
            expect(hits.first.first, 0, reason: table);
          }
          expect(lines.join('\n'), isNot(contains(secret)));
        }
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
