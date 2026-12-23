/// Sağlayıcıdan bağımsız dil modeli arayüzü (B5 görev 17; docs/08).
///
/// docs/08'deki imzadan tek fark: dönüş değeri çözülmüş bir `Map` değil,
/// modelin **ham metni** ve bitiş nedenidir. Sıkı JSON ayrıştırma (tek
/// nesne, sonda artık yok, yinelenen anahtar yok) çıktı kapısının işidir
/// (`IntentOutputGate`); sağlayıcı katmanında gevşek bir `jsonDecode`
/// yapılırsa bu denetimler atlanırdı.
///
/// Sağlayıcıya yalnız sistem istemi, ayraçlı kullanıcı metni ve şema gider.
/// Arayüzde kurulum kimliği, IP, yaş, ad ya da profil parametresi yoktur.
library;

import '../limits/retry_policy.dart';
import '../spend/pricing.dart';

/// Sağlayıcı yanıtı.
final class LlmCompletion {
  /// Bir yanıt oluşturur.
  const LlmCompletion({
    required this.text,
    required this.finishReason,
    this.usage,
  });

  /// Modelin ürettiği metin (düşünce parçaları hariç).
  final String text;

  /// Bitiş nedeni (`STOP`, `MAX_TOKENS`, `SAFETY` …); bildirilmediyse null.
  final String? finishReason;

  /// Token kullanımı; sağlayıcı bildirmediyse null.
  final TokenUsage? usage;

  @override
  String toString() => 'LlmCompletion(${finishReason ?? '-'})';
}

/// Sağlayıcı hatası. İleti yalnız tür ve HTTP durum kodu taşır; istek ya da
/// yanıt gövdesi, kullanıcı metni ve anahtar asla taşınmaz.
final class LlmProviderException implements Exception {
  /// Bir hata oluşturur.
  const LlmProviderException(this.kind, {this.statusCode, this.usage});

  /// Tür.
  final ProviderFailureKind kind;

  /// HTTP durum kodu (varsa).
  final int? statusCode;

  /// Yanıt geldiyse ve sayılabildiyse token kullanımı (ör. güvenlik bloğu).
  final TokenUsage? usage;

  @override
  String toString() =>
      'LlmProviderException(${kind.name}'
      '${statusCode == null ? '' : ', $statusCode'})';
}

/// Sağlayıcı istek biçimi ayarlarının kısa özeti (`requestSettings`).
///
/// Yanıtta (`AssistantParseResponse.requestSettings`) ve niyet önbelleği
/// kapsamında taşınır: ölçüm aracı ölçüm boyunca değişmediğini denetler,
/// önbellek biçim değişince eski sonucu döndürmez. Biçim:
/// `anahtar=değer` çiftleri `;` ile, anahtarlar [keys] sırasında ve en çok
/// bir kez; değerler `[a-z0-9_]+`. Sahte sağlayıcılar [fake] döndürür.
///
/// Gizlilik: değer yalnız sabit, sınıflandırılmış ayarlardan kurulur. API
/// anahtarı, URL, model adı, istem ya da kullanıcı metni **asla** girmez;
/// [format] izin listesi dışındaki anahtarı ve serbest değeri reddeder.
abstract final class RequestSettings {
  /// İzinli anahtarlar; özette bu sırayla yazılır.
  static const List<String> keys = [
    'thinking',
    'disableThinking',
    'strict',
    'format',
  ];

  /// Sahte (geliştirme ve test) sağlayıcıların değeri.
  static const String fake = 'fake';

  /// Özet metninin en çok uzunluğu.
  static const int maxLength = 120;

  static final RegExp _value = RegExp(r'^[a-z0-9_]+$');

  /// [values]'ten özet kurar. Anahtarlar [keys] sırasına dizilir; izin
  /// listesi dışı anahtar ya da `[a-z0-9_]+` dışı değer [ArgumentError].
  static String format(Map<String, String> values) {
    for (final MapEntry(:key, :value) in values.entries) {
      if (!keys.contains(key)) throw ArgumentError('izinsiz anahtar');
      if (!_value.hasMatch(value)) throw ArgumentError('izinsiz değer');
    }
    if (values.isEmpty) throw ArgumentError('boş');
    final text = [
      for (final key in keys)
        if (values[key] case final value?) '$key=$value',
    ].join(';');
    if (text.length > maxLength) throw ArgumentError('uzun');
    return text;
  }

  /// [text] geçerli bir özet mi: [fake] ya da [format]'ın üretebileceği
  /// biçim (izinli anahtarlar, sabit sıra, yinelenmeyen, kısa değerler).
  static bool isWellFormed(String text) {
    if (text == fake) return true;
    if (text.isEmpty || text.length > maxLength) return false;
    var last = -1;
    for (final pair in text.split(';')) {
      final eq = pair.indexOf('=');
      if (eq <= 0) return false;
      final index = keys.indexOf(pair.substring(0, eq));
      if (index <= last) return false;
      if (!_value.hasMatch(pair.substring(eq + 1))) return false;
      last = index;
    }
    return true;
  }

  /// Yanıta yazılacak değer: [provider]'ın özeti [isWellFormed] ise o,
  /// değilse (ya da sağlayıcı yoksa) null. Biçim dışı bir değer (ör. yanlış
  /// yazılmış yeni bir sağlayıcı) böylece istemciye hiç gitmez.
  static String? publishable(LlmProvider? provider) {
    final value = provider?.requestSettings;
    return value != null && isWellFormed(value) ? value : null;
  }
}

/// Dil modeli sağlayıcısı.
abstract interface class LlmProvider {
  /// Sağlayıcı kimliği (`gemini`, `fake`).
  String get id;

  /// Model kimliği.
  String get modelId;

  /// Kullanıcıya gösterilen sağlayıcı adı.
  String get displayName;

  /// İstek biçimi ayarlarının özeti ([RequestSettings]). Sağlayıcı ömrü
  /// boyunca sabittir; gizli bilgi taşımaz.
  String get requestSettings;

  /// Yapılandırılmış çıktı ister. [timeout] dolarsa
  /// `LlmProviderException(ProviderFailureKind.timeout)` fırlatır.
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  });
}
