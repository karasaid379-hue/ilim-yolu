/// Akıllı Rehber çevrimiçi ucunun istemci tarafı (B5; ADR 0024 §2, §4).
///
/// - Her çağrının süre sınırı **4 sn**'dir ve `Stopwatch` (monotonik) ile
///   ölçülür; cihaz saati kullanılmaz.
/// - **İstemcide yeniden deneme yoktur.** Her hata tipli bir sonuca
///   ([AssistantCallFailed]) çevrilir; çağıran kural sonucuna düşer.
/// - Geliştirici erişim belirteci yalnız verilirse `x-ilim-dev-token`
///   başlığında gönderilir. Belirteci yalnız debug yapısı `--dart-define`
///   ile alır (ilim_online_features); bu paket kaynağını bilmez.
/// - Metin URL'de taşınmaz: üretilen istemci parametreleri gövdede yollar.
///   Hata nesneleri gövde ya da metin taşımaz.
library;

import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:ilim_online_client/ilim_online_client.dart';

/// Geliştirici erişim belirteci başlığı (sunucudaki
/// `kAssistantDevTokenHeader` ile aynı; ADR 0024 §10).
const String kAssistantDevTokenHeader = 'x-ilim-dev-token';

/// Uç çağrılarının soyutlaması (test ve üretilen istemci).
abstract interface class AssistantTransport {
  /// Komutu niyete çevirir.
  Future<AssistantParseResponse> parseQuizIntent(AssistantParseRequest request);

  /// Sunucu politikası.
  Future<AssistantPolicy> policy();

  /// "Yanlış anladı" bildirimi.
  Future<void> reportMisunderstanding(MisunderstandingReport report);
}

/// Üretilen Serverpod istemcisiyle taşıma.
final class ServerpodAssistantTransport implements AssistantTransport {
  /// [client] üretilen istemcidir.
  ServerpodAssistantTransport(this.client);

  /// [serverUrl] için istemci kurar. [devToken] verilirse her isteğe
  /// başlık olarak eklenir. [httpClient] testte sahte istemcidir.
  factory ServerpodAssistantTransport.connect(
    String serverUrl, {
    String? devToken,
    http.Client? httpClient,
  }) {
    final inner = httpClient ?? http.Client();
    final token = devToken == null || devToken.isEmpty ? null : devToken;
    return ServerpodAssistantTransport(
      Client(
        serverUrl,
        connectionTimeout: AssistantApi.timeout,
        httpClientOverride: token == null
            ? inner
            : DevTokenHttpClient(token, inner),
      ),
    );
  }

  /// Üretilen istemci.
  final Client client;

  @override
  Future<AssistantParseResponse> parseQuizIntent(
    AssistantParseRequest request,
  ) => client.assistant.parseQuizIntent(request);

  @override
  Future<AssistantPolicy> policy() => client.assistant.policy();

  @override
  Future<void> reportMisunderstanding(MisunderstandingReport report) =>
      client.assistant.reportMisunderstanding(report);
}

/// Her isteğe geliştirici erişim belirteci başlığını ekler.
final class DevTokenHttpClient extends http.BaseClient {
  /// Bir istemci oluşturur.
  DevTokenHttpClient(this._token, this._inner);

  final String _token;
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers[kAssistantDevTokenHeader] = _token;
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();

  @override
  String toString() => 'DevTokenHttpClient';
}

/// Çağrı hatasının türü (metin ya da gövde taşımaz).
enum AssistantFailure {
  /// 4 sn sınırı aşıldı.
  timeout,

  /// Bağlantı kurulamadı ya da koptu.
  network,

  /// Sunucu HTTP hatası döndü.
  server,

  /// Yanıt çözülemedi (ör. bilinmeyen durum adı).
  invalidResponse,
}

/// Çağrı sonucu.
sealed class AssistantCallResult<T> {
  const AssistantCallResult();
}

/// Başarılı çağrı.
final class AssistantCallOk<T> extends AssistantCallResult<T> {
  /// Bir sonuç oluşturur.
  const AssistantCallOk(this.value);

  /// Değer.
  final T value;
}

/// Başarısız çağrı; çağıran kural sonucuna düşer.
final class AssistantCallFailed<T> extends AssistantCallResult<T> {
  /// Bir sonuç oluşturur.
  const AssistantCallFailed(this.failure);

  /// Tür.
  final AssistantFailure failure;

  @override
  String toString() => 'AssistantCallFailed(${failure.name})';
}

/// Süre sınırlı, yeniden denemesiz uç çağrıları.
final class AssistantApi {
  /// Bir API oluşturur. [limit] testte kısaltılabilir.
  AssistantApi(this.transport, {this.limit = timeout});

  /// İstemci zaman aşımı (ADR 0024 §4).
  static const Duration timeout = Duration(seconds: 4);

  /// Taşıma.
  final AssistantTransport transport;

  /// Süre sınırı.
  final Duration limit;

  /// Komutu niyete çevirir. [limit] verilirse süre sınırı ondan ve
  /// [AssistantApi.limit]'ten küçük olanıdır (toplam bütçeden kalan süre).
  Future<AssistantCallResult<AssistantParseResponse>> parse(
    AssistantParseRequest request, {
    Duration? limit,
  }) => _call(() => transport.parseQuizIntent(request), limit);

  /// Sunucu politikası. [limit] için bkz. [parse].
  Future<AssistantCallResult<AssistantPolicy>> policy({Duration? limit}) =>
      _call(transport.policy, limit);

  /// "Yanlış anladı" bildirimi (yükte metin yoktur).
  Future<AssistantCallResult<void>> report(MisunderstandingReport report) =>
      _call(() => transport.reportMisunderstanding(report));

  Future<AssistantCallResult<T>> _call<T>(
    Future<T> Function() call, [
    Duration? requested,
  ]) async {
    final limit = requested != null && requested < this.limit
        ? requested
        : this.limit;
    if (limit <= Duration.zero) {
      return AssistantCallFailed<T>(AssistantFailure.timeout);
    }
    final stopwatch = Stopwatch()..start();
    try {
      final value = await Future.sync(call).timeout(limit);
      if (stopwatch.elapsed > limit) {
        return AssistantCallFailed<T>(AssistantFailure.timeout);
      }
      return AssistantCallOk<T>(value);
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
    } on http.ClientException {
      return AssistantCallFailed<T>(AssistantFailure.network);
    } on Exception {
      return AssistantCallFailed<T>(AssistantFailure.network);
    } on Error {
      // Seriden çözme hataları (ör. bilinmeyen durum adı) Error olabilir.
      return AssistantCallFailed<T>(AssistantFailure.invalidResponse);
    } finally {
      stopwatch.stop();
    }
  }
}
