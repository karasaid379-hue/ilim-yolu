import 'dart:io';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:serverpod/serverpod.dart';

import '../assistant/assistant_runtime.dart';
import '../assistant/pipeline/request_context.dart';

/// Akıllı Rehber çevrimiçi anlama ucu (B5; ADR 0023, ADR 0024).
///
/// - `logSessions => false`: oturum ve sorgu logu tutulmaz.
/// - Metin URL'de taşınmaz; sorgu dizgili istek `badRequest` olur.
/// - İstisna fırlatılmaz; her hata bir durum koduyla döner ve istemci kural
///   sonucunu kullanır. İletilerde metin yoktur.
/// - Geliştirici erişim belirteci yalnız geliştirme kipindedir ve gerçek
///   kullanıcı kimlik doğrulaması değildir (ADR 0023 §5).
class AssistantEndpoint extends Endpoint {
  @override
  bool get logSessions => false;

  /// Komut metnini yarışma niyetine çevirir.
  Future<AssistantParseResponse> parseQuizIntent(
    Session session,
    AssistantParseRequest request,
  ) async {
    final runtime = await _runtime(session);
    if (runtime == null) {
      return AssistantParseResponse(
        status: AssistantParseStatus.disabled,
        intentSchemaVersion: kIntentSchemaVersion,
      );
    }
    final outcome = await runtime.pipeline.parse(
      request,
      requestContextOf(session, parameterName: 'request'),
    );
    // İstek başına veritabanı yazması yok: bellekte toplanır, toplu yazılır.
    runtime.recordUsage(outcome.usage);
    return outcome.response;
  }

  /// Sunucunun çevrimiçi anlama politikası.
  Future<AssistantPolicy> policy(Session session) async {
    final runtime = await _runtime(session);
    if (runtime == null) {
      return AssistantPolicy(
        enabled: false,
        audience: kAssistantAudienceAdults18,
        disclosureVersion: 0,
        providerDisplayName: '',
        catalogVersion: '',
      );
    }
    return runtime.policy(requestContextOf(session).devToken);
  }

  /// "Yanlış anladı" bildirimi. Yanıt her durumda aynıdır.
  Future<void> reportMisunderstanding(
    Session session,
    MisunderstandingReport report,
  ) async {
    final runtime = await _runtime(session);
    if (runtime == null) return;
    final context = requestContextOf(session, parameterName: 'report');
    if (context.hasUrlQuery || context.extraParameters.isNotEmpty) return;
    await runtime.report(session, report, context.devToken);
  }

  Future<AssistantRuntime?> _runtime(Session session) async {
    try {
      return await AssistantRuntime.obtain(session);
    } on Object {
      // Yapılandırma ya da varlık hatası: uç kapalı sayılır; ayrıntı yok.
      stderr.writeln('assistant_runtime_unavailable');
      return null;
    }
  }
}

/// Oturumdan çağrı bağlamını çıkarır. [parameterName] verilirse ham
/// parametre nesnesinin anahtarları (izin listesi denetimi için) okunur.
RequestContext requestContextOf(Session session, {String? parameterName}) {
  final request = session.request;
  String? header(String name) => request?.headers[name]?.firstOrNull;

  var hasQuery = request != null && request.url.query.isNotEmpty;
  Set<String>? requestKeys;
  var extra = <String>{};
  if (session is MethodCallSession) {
    hasQuery = hasQuery || session.uri.query.isNotEmpty;
    final params = session.queryParameters;
    extra = params.keys
        .where((k) => k != 'method' && k != parameterName)
        .toSet();
    if (parameterName != null) {
      final raw = params[parameterName];
      if (raw is Map) {
        requestKeys = raw.keys
            .map((k) => '$k')
            .where((k) => k != '__className__')
            .toSet();
      } else {
        requestKeys = const {};
      }
    }
  }
  return RequestContext(
    devToken: header(kAssistantDevTokenHeader),
    hasUrlQuery: hasQuery,
    requestKeys: requestKeys,
    extraParameters: extra,
    remoteAddress:
        request?.connectionInfo.remote.address.toString() ?? 'unknown',
    forwardedFor: [...?request?.headers['x-forwarded-for']],
  );
}
