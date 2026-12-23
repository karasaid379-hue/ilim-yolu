/// Yapay zekâ avatarı uçlarının istemci tarafı (B6-E1; plan §8.5).
///
/// - Her çağrının süre sınırını **çağıran** verir (paylaşılan 10 sn
///   bütçesinden kalan süre).
/// - Yeniden deneme yoktur; her hata tipli bir sonuca
///   ([AssistantCallFailed]) çevrilir. Hata nesneleri gövde, metin ya da
///   yetki taşımaz.
/// - İstek nesnelerinin üretilen `toString`'i metin ve yetki içerir: hiçbir
///   yerde metne çevrilmez ve loglanmaz.
library;

import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:ilim_online_client/ilim_online_client.dart';

import '../assistant/assistant_api.dart';

/// Uç çağrılarının soyutlaması (test ve üretilen istemci).
abstract interface class AvatarTransport {
  /// Sunucu politikası.
  Future<AvatarPolicy> policy();

  /// Açık kabul işleminden kısa ömürlü onay yetkisi.
  Future<AvatarConsentGrant> grantConsent(AvatarConsentAcceptance acceptance);

  /// Yetkiyi iptal eder.
  Future<AvatarApiStatus> revokeConsent(AvatarRevokeRequest request);

  /// Kendini tanıtma metninden taslaklar.
  Future<AvatarSuggestResponse> suggest(AvatarSuggestRequest request);
}

/// Üretilen Serverpod istemcisiyle taşıma.
final class ServerpodAvatarTransport implements AvatarTransport {
  /// [client] üretilen istemcidir.
  ServerpodAvatarTransport(this.client);

  /// [serverUrl] için istemci kurar. [devToken] verilirse her isteğe
  /// geliştirici başlığı eklenir. [httpClient] testte sahte istemcidir.
  factory ServerpodAvatarTransport.connect(
    String serverUrl, {
    String? devToken,
    http.Client? httpClient,
  }) {
    final inner = httpClient ?? http.Client();
    final token = devToken == null || devToken.isEmpty ? null : devToken;
    return ServerpodAvatarTransport(
      Client(
        serverUrl,
        connectionTimeout: AvatarApi.maxWait,
        httpClientOverride: token == null
            ? inner
            : DevTokenHttpClient(token, inner),
      ),
    );
  }

  /// Üretilen istemci.
  final Client client;

  @override
  Future<AvatarPolicy> policy() => client.avatar.policy();

  @override
  Future<AvatarConsentGrant> grantConsent(AvatarConsentAcceptance acceptance) =>
      client.avatar.grantConsent(acceptance);

  @override
  Future<AvatarApiStatus> revokeConsent(AvatarRevokeRequest request) =>
      client.avatar.revokeConsent(request);

  @override
  Future<AvatarSuggestResponse> suggest(AvatarSuggestRequest request) =>
      client.avatar.suggest(request);
}

/// Süre sınırlı, yeniden denemesiz avatar çağrıları.
final class AvatarApi {
  /// API.
  AvatarApi(this.transport);

  /// İstemcinin toplam üst sınırı (plan §8.5): politika, yetki ve öneri
  /// birlikte.
  static const Duration maxWait = Duration(seconds: 10);

  /// Taşıma.
  final AvatarTransport transport;

  /// Sunucu politikası.
  Future<AssistantCallResult<AvatarPolicy>> policy({
    Duration limit = maxWait,
  }) => _call(transport.policy, limit);

  /// Onay yetkisi.
  Future<AssistantCallResult<AvatarConsentGrant>> grantConsent(
    AvatarConsentAcceptance acceptance, {
    Duration limit = maxWait,
  }) => _call(() => transport.grantConsent(acceptance), limit);

  /// Yetki iptali.
  Future<AssistantCallResult<AvatarApiStatus>> revokeConsent(
    AvatarRevokeRequest request, {
    Duration limit = maxWait,
  }) => _call(() => transport.revokeConsent(request), limit);

  /// Öneri.
  Future<AssistantCallResult<AvatarSuggestResponse>> suggest(
    AvatarSuggestRequest request, {
    Duration limit = maxWait,
  }) => _call(() => transport.suggest(request), limit);

  Future<AssistantCallResult<T>> _call<T>(
    Future<T> Function() call,
    Duration requested,
  ) async {
    final limit = requested < maxWait ? requested : maxWait;
    if (limit <= Duration.zero) {
      return AssistantCallFailed<T>(AssistantFailure.timeout);
    }
    try {
      return AssistantCallOk<T>(await Future.sync(call).timeout(limit));
    } on TimeoutException {
      return AssistantCallFailed<T>(AssistantFailure.timeout);
    } on ServerpodClientException catch (e) {
      return AssistantCallFailed<T>(
        e is ServerpodClientHttpException
            ? AssistantFailure.server
            : AssistantFailure.network,
      );
    } on FormatException {
      return AssistantCallFailed<T>(AssistantFailure.invalidResponse);
    } on Exception {
      return AssistantCallFailed<T>(AssistantFailure.network);
    } on Error {
      // Seriden çözme hataları (ör. bilinmeyen durum adı) Error olabilir.
      return AssistantCallFailed<T>(AssistantFailure.invalidResponse);
    }
  }
}
