/// Sesli komutun motordan bağımsız soyutlaması ve görünürlük kuralı
/// (ADR 0016).
///
/// Dal 1'de konuşma tanıma paketi yoktur; üretimde [NoSpeechRecognizer]
/// kullanılır ve mikrofon gizli kalır. Dal 2, sistem tanıyıcısına bağlı
/// olmayan gömülü bir motoru (Sherpa-ONNX veya Vosk) [SpeechRecognizer]
/// olarak ekler. Uygulama sesi kaydetmez, saklamaz, göndermez; tanınan metin
/// Rehber'in alanına yazılır, kendiliğinden gönderilmez.
library;

import 'package:meta/meta.dart';

/// Rehber'in tanıma dili.
const String speechLocaleTr = 'tr-TR';

/// Tanıyıcının bildirdiği yetenekler.
@immutable
final class SpeechCapabilities {
  /// Yetenekler.
  SpeechCapabilities({
    required this.available,
    required this.onDevice,
    Iterable<String> locales = const [],
  }) : locales = Set.unmodifiable(locales);

  /// Tanıyıcı yok.
  static final SpeechCapabilities none = SpeechCapabilities(
    available: false,
    onDevice: false,
  );

  /// Tanıyıcı bu cihazda çalışabiliyor mu.
  final bool available;

  /// Tanıma yalnızca cihaz üstünde mi yapılıyor (ses cihazdan çıkmaz).
  /// Tanıyıcı bunu doğrulayamıyorsa `false` bildirmelidir.
  final bool onDevice;

  /// Desteklenen diller (BCP 47, ör. `tr-TR`).
  final Set<String> locales;

  /// [locale] destekleniyor mu (büyük/küçük harf ve `_`/`-` farkı yok).
  bool supports(String locale) {
    String norm(String value) => value.replaceAll('_', '-').toLowerCase();
    final wanted = norm(locale);
    return locales.any((l) => norm(l) == wanted);
  }

  @override
  bool operator ==(Object other) =>
      other is SpeechCapabilities &&
      other.available == available &&
      other.onDevice == onDevice &&
      other.locales.length == locales.length &&
      other.locales.containsAll(locales);

  @override
  int get hashCode =>
      Object.hash(available, onDevice, Object.hashAllUnordered(locales));

  @override
  String toString() =>
      'SpeechCapabilities(available: $available, onDevice: $onDevice, '
      '${locales.join(', ')})';
}

/// Mikrofon izninin durumu.
enum SpeechPermission {
  /// Henüz sorulmadı; mikrofona ilk dokunuşta sorulur.
  notDetermined,

  /// Verildi.
  granted,

  /// Reddedildi; mikrofon gizlenir.
  denied,
}

/// Motordan bağımsız konuşma tanıyıcı.
abstract interface class SpeechRecognizer {
  /// En uzun dinleme süresi.
  static const Duration maxListenDuration = Duration(seconds: 10);

  /// Tanıyıcının kimliği (ör. `none`, `fake`, `sherpa`).
  String get id;

  /// Yetenekler.
  Future<SpeechCapabilities> capabilities();

  /// İznin şu anki durumu.
  Future<SpeechPermission> permission();

  /// İzni ister.
  Future<SpeechPermission> requestPermission();

  /// [locale] dilinde dinler ve tanınan metni döndürür; hiçbir şey
  /// tanınmadıysa ya da [stop] ile durdurulduysa elde olan (boş olabilir)
  /// metin. Dinleme en çok [maxDuration] sürer. Ses kaydedilmez ve
  /// saklanmaz.
  Future<String> listen({
    required String locale,
    Duration maxDuration = maxListenDuration,
  });

  /// Dinlemeyi durdurur.
  Future<void> stop();
}

/// Tanıyıcı yok (Dal 1 üretimi): mikrofon hiç görünmez.
final class NoSpeechRecognizer implements SpeechRecognizer {
  /// Tanıyıcı.
  const NoSpeechRecognizer();

  @override
  String get id => 'none';

  @override
  Future<SpeechCapabilities> capabilities() async => SpeechCapabilities.none;

  @override
  Future<SpeechPermission> permission() async => SpeechPermission.denied;

  @override
  Future<SpeechPermission> requestPermission() async => SpeechPermission.denied;

  @override
  Future<String> listen({
    required String locale,
    Duration maxDuration = SpeechRecognizer.maxListenDuration,
  }) async => '';

  @override
  Future<void> stop() async {}
}

/// Mikrofonun görünürlük kuralı (ADR 0016).
///
/// Mikrofon her yaşta yalnızca tanıyıcı çalışabiliyorsa, tanımanın cihaz
/// üstünde yapıldığını doğruluyorsa, `tr-TR` destekliyorsa ve izin
/// reddedilmemişse görünür. Sunucu tabanlı (cihaz dışı) tanıma yolu yoktur;
/// kural ayarla gevşetilemez. Gerçek tanıma Dal 2'de sistem tanıyıcısına
/// bağlı olmayan gömülü motorla gelir.
@immutable
final class VoicePolicy {
  /// Kural.
  const VoicePolicy();

  /// Mikrofon görünür mü.
  bool micVisible({
    required SpeechCapabilities capabilities,
    required SpeechPermission permission,
  }) =>
      capabilities.available &&
      capabilities.onDevice &&
      capabilities.supports(speechLocaleTr) &&
      permission != SpeechPermission.denied;
}
