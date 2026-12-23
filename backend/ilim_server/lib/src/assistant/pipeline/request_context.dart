/// Uç çağrısının taşıma bilgisi (B5 görev 19).
///
/// Endpoint Serverpod oturumundan doldurur; pipeline Serverpod'a bağımlı
/// değildir. Kurulum kimliği ve IP yalnız hız sınırı için kullanılır,
/// HMAC'lenir ve hiçbir yere yazılmaz.
library;

/// İstemcinin geliştirici erişim belirtecini taşıdığı başlık
/// (ADR 0024 §10; yalnız debug yapısında gönderilir).
const String kAssistantDevTokenHeader = 'x-ilim-dev-token';

/// Çağrı bağlamı.
final class RequestContext {
  /// Bir bağlam oluşturur.
  const RequestContext({
    this.devToken,
    this.hasUrlQuery = false,
    this.requestKeys,
    this.extraParameters = const {},
    this.remoteAddress = 'unknown',
    this.forwardedFor = const [],
  });

  /// Başlıktaki geliştirici belirteci (yoksa null).
  final String? devToken;

  /// URL'de sorgu dizgisi var mı (metin URL'de taşınmaz; ret).
  final bool hasUrlQuery;

  /// Ham istek nesnesinin anahtarları (biliniyorsa). İzin listesi dışında
  /// anahtar varsa `badRequest`.
  final Set<String>? requestKeys;

  /// `method` ve beklenen parametre dışındaki üst düzey parametreler.
  final Set<String> extraParameters;

  /// Bağlantının uzak adresi.
  final String remoteAddress;

  /// `X-Forwarded-For` başlık değerleri.
  final List<String> forwardedFor;

  @override
  String toString() => 'RequestContext()';
}
