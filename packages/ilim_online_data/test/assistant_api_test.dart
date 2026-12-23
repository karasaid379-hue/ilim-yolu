import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilim_online_client/ilim_online_client.dart'
    show ServerpodClientBadRequest, ServerpodClientInternalServerError;
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:test/test.dart';

/// Uç çağrıları: 4 sn sınırı, tipli hatalar, yeniden deneme yok, belirteç
/// başlığı yalnız verilirse (ADR 0024 §4, §10).
void main() {
  AssistantParseRequest request() => AssistantParseRequest(
    text: 'ilmihalden 20 kolay soru',
    catalogVersion: 'a' * 64,
    installId: 'kurulum-test-000000000001',
    disclosureVersion: 1,
    appVersion: '1.0.0',
    intentSchemaVersion: kIntentSchemaVersion,
  );

  AssistantParseResponse response(AssistantParseStatus status) =>
      AssistantParseResponse(status: status, intentSchemaVersion: 3);

  test('zaman aşımı 4 sn', () {
    expect(AssistantApi.timeout, const Duration(seconds: 4));
  });

  test('başarılı çağrı', () async {
    final fake = _FakeTransport()
      ..parse = (_) async => response(AssistantParseStatus.ok);
    final result = await AssistantApi(fake).parse(request());
    expect(result, isA<AssistantCallOk<AssistantParseResponse>>());
    expect(fake.calls, 1);
  });

  test('süre aşılırsa timeout; yeniden deneme yok', () async {
    final fake = _FakeTransport()
      ..parse = (_) => Completer<AssistantParseResponse>().future;
    final api = AssistantApi(fake, limit: const Duration(milliseconds: 50));
    final stopwatch = Stopwatch()..start();
    final result = await api.parse(request());
    expect((result as AssistantCallFailed).failure, AssistantFailure.timeout);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
    expect(fake.calls, 1);
  });

  test('çağrı başına sınır: kalan bütçe daha kısaysa o geçerli; sıfırsa '
      'çağrı yapılmaz', () async {
    final fake = _FakeTransport()
      ..parse = (_) => Completer<AssistantParseResponse>().future;
    final api = AssistantApi(fake);
    final stopwatch = Stopwatch()..start();
    final result = await api.parse(
      request(),
      limit: const Duration(milliseconds: 50),
    );
    expect((result as AssistantCallFailed).failure, AssistantFailure.timeout);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
    expect(fake.calls, 1);

    final none = await api.parse(request(), limit: Duration.zero);
    expect((none as AssistantCallFailed).failure, AssistantFailure.timeout);
    expect(fake.calls, 1, reason: 'bütçe bitmişse sunucuya gidilmez');
    // API sınırından uzun istenen süre API sınırına iner.
    final short = AssistantApi(fake, limit: const Duration(milliseconds: 30));
    final capped = await short.parse(
      request(),
      limit: const Duration(seconds: 10),
    );
    expect((capped as AssistantCallFailed).failure, AssistantFailure.timeout);
  });

  test('hatalar türlerine çevrilir ve bir kez denenir', () async {
    for (final (error, kind) in [
      (const SocketException('x'), AssistantFailure.network),
      (http.ClientException('x'), AssistantFailure.network),
      (ServerpodClientInternalServerError(), AssistantFailure.server),
      (ServerpodClientBadRequest(), AssistantFailure.server),
      (const FormatException('x'), AssistantFailure.invalidResponse),
      (ArgumentError('bilinmeyen durum'), AssistantFailure.invalidResponse),
    ]) {
      final fake = _FakeTransport()..parse = (_) async => throw error;
      final result = await AssistantApi(fake).parse(request());
      expect((result as AssistantCallFailed).failure, kind, reason: '$error');
      expect(fake.calls, 1, reason: 'yeniden deneme yok');
    }
  });

  group('üretilen istemciyle (sahte HTTP)', () {
    late List<http.Request> sent;

    http.Client mock(Object? Function(http.Request) reply, {int code = 200}) =>
        MockClient((req) async {
          sent.add(req);
          return http.Response.bytes(
            utf8.encode(jsonEncode(reply(req))),
            code,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

    setUp(() => sent = []);

    Map<String, Object?> okJson() =>
        response(AssistantParseStatus.ok).toJson()
          ..['__className__'] = 'AssistantParseResponse';

    test('yanıttaki istek ayarları üretilen istemciden geçer; eski sunucu '
        'yanıtında null', () async {
      const settings = 'thinking=low;format=json_schema';
      Future<AssistantParseResponse> parseWith(
        Map<String, Object?> json,
      ) async {
        final transport = ServerpodAssistantTransport.connect(
          'http://localhost:8080/',
          httpClient: mock((_) => json),
        );
        final result = await AssistantApi(transport).parse(request());
        return (result as AssistantCallOk<AssistantParseResponse>).value;
      }

      final fresh = await parseWith(okJson()..['requestSettings'] = settings);
      expect(fresh.requestSettings, settings);
      final old = okJson()..remove('requestSettings');
      expect((await parseWith(old)).requestSettings, isNull);
    });

    test('belirteç verilince başlıkta; metin URL de değil gövdede', () async {
      final transport = ServerpodAssistantTransport.connect(
        'http://localhost:8080/',
        devToken: 'gelistirici-belirteci',
        httpClient: mock((_) => okJson()),
      );
      final result = await AssistantApi(transport).parse(request());
      expect(result, isA<AssistantCallOk<AssistantParseResponse>>());
      final req = sent.single;
      expect(req.headers[kAssistantDevTokenHeader], 'gelistirici-belirteci');
      expect(req.url.path, '/assistant/parseQuizIntent');
      expect(req.url.query, isEmpty);
      expect(req.url.toString(), isNot(contains('ilmihal')));
      final body = jsonDecode(req.body) as Map<String, Object?>;
      final fields = (body['request']! as Map<String, Object?>).keys.toSet()
        ..remove('__className__');
      expect(fields, kAssistantParseRequestFields);
    });

    test('belirteç yoksa başlık yok', () async {
      for (final token in [null, '']) {
        sent.clear();
        final transport = ServerpodAssistantTransport.connect(
          'http://localhost:8080/',
          devToken: token,
          httpClient: mock((_) => okJson()),
        );
        await AssistantApi(transport).parse(request());
        expect(
          sent.single.headers.containsKey(kAssistantDevTokenHeader),
          isFalse,
        );
      }
    });

    test('bilinmeyen durum adı: invalidResponse', () async {
      final transport = ServerpodAssistantTransport.connect(
        'http://localhost:8080/',
        httpClient: mock((_) => okJson()..['status'] = 'yeniDurum'),
      );
      final result = await AssistantApi(transport).parse(request());
      expect(
        (result as AssistantCallFailed).failure,
        AssistantFailure.invalidResponse,
      );
    });

    test('HTTP 500: server; bir kez', () async {
      final transport = ServerpodAssistantTransport.connect(
        'http://localhost:8080/',
        httpClient: mock((_) => {}, code: 500),
      );
      final result = await AssistantApi(transport).parse(request());
      expect((result as AssistantCallFailed).failure, AssistantFailure.server);
      expect(sent, hasLength(1));
    });

    test('rapor yükünde metin yok', () async {
      final transport = ServerpodAssistantTransport.connect(
        'http://localhost:8080/',
        httpClient: mock((_) => null),
      );
      await AssistantApi(transport).report(
        MisunderstandingReport(
          parseRequestId: '0' * 32,
          intentJson: '{"intent":"unclear"}',
          promptVersion: 'quiz_intent_v1',
          intentSchemaVersion: 3,
          modelId: 'fake-model',
          appVersion: '1.0.0',
          reportedAt: DateTime.utc(2026, 12, 19),
        ),
      );
      final body = jsonDecode(sent.single.body) as Map<String, Object?>;
      final fields = (body['report']! as Map<String, Object?>).keys.toSet()
        ..remove('__className__');
      expect(fields, {
        'parseRequestId',
        'intentJson',
        'promptVersion',
        'intentSchemaVersion',
        'modelId',
        'appVersion',
        'reportedAt',
      });
    });
  });
}

final class _FakeTransport implements AssistantTransport {
  Future<AssistantParseResponse> Function(AssistantParseRequest) parse = (
    _,
  ) async => throw UnimplementedError();
  int calls = 0;

  @override
  Future<AssistantParseResponse> parseQuizIntent(
    AssistantParseRequest request,
  ) {
    calls++;
    return parse(request);
  }

  @override
  Future<AssistantPolicy> policy() => throw UnimplementedError();

  @override
  Future<void> reportMisunderstanding(MisunderstandingReport report) =>
      throw UnimplementedError();
}
