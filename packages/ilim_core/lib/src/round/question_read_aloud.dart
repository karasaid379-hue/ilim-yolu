/// Soruyu sesli okuma kancası (A4 P5, G17).
///
/// Dal 1'de metin okuma (TTS) paketi yoktur; üretimde [NoQuestionReadAloud]
/// kullanılır ve "sesli oku" düğmesi görünmez. Gerçek okuyucu sonradan bu
/// arayüze bağlanır. Okuma yalnızca cihaz üstünde yapılır; soru metni
/// cihazdan çıkmaz. Konuşma tanımayla ortak tip paylaşmaz.
library;

import 'package:meta/meta.dart';

import 'reading_time_policy.dart';

/// Sesli okumanın dili.
const String readAloudLocaleTr = 'tr-TR';

/// Okuyucunun bildirdiği yetenekler.
@immutable
final class ReadAloudCapabilities {
  /// Yetenekler.
  ReadAloudCapabilities({
    required this.available,
    required this.onDevice,
    Iterable<String> locales = const [],
  }) : locales = Set.unmodifiable(locales);

  /// Okuyucu yok.
  static final ReadAloudCapabilities none = ReadAloudCapabilities(
    available: false,
    onDevice: false,
  );

  /// Okuyucu bu cihazda çalışabiliyor mu.
  final bool available;

  /// Okuma yalnızca cihaz üstünde mi yapılıyor (metin cihazdan çıkmaz).
  /// Okuyucu bunu doğrulayamıyorsa `false` bildirmelidir.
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
      other is ReadAloudCapabilities &&
      other.available == available &&
      other.onDevice == onDevice &&
      other.locales.length == locales.length &&
      other.locales.containsAll(locales);

  @override
  int get hashCode =>
      Object.hash(available, onDevice, Object.hashAllUnordered(locales));

  @override
  String toString() =>
      'ReadAloudCapabilities(available: $available, onDevice: $onDevice, '
      '${locales.join(', ')})';
}

/// Bir okumanın nasıl bittiği. Yalnız [completed] okuma evresini
/// kendiliğinden bitirir; iptal, hata ve kesintide evre "Hazırım" ya da süre
/// ile sürer (cevap süresi kullanıcı fark etmeden başlamaz).
enum ReadAloudResult {
  /// Metin sonuna kadar doğal olarak okundu.
  completed,

  /// Okuma durduruldu: [QuestionReadAloud.stop], yeni okuma, en uzun süre,
  /// ses kesintisi ya da kulaklığın çıkarılması.
  cancelled,

  /// Okuma başlatılamadı ya da yarıda hata verdi (dil yok, motor hatası);
  /// ya da okuyucu bu cihazda okuyamıyor.
  failed,
}

/// Motordan bağımsız soru okuyucu.
abstract interface class QuestionReadAloud {
  /// En uzun okuma süresi: okuma evresinin üst sınırı. Okuma bunu aşarsa
  /// ses durdurulur.
  static const Duration maxSpeakDuration = Duration(
    milliseconds: ReadingTimePolicy.defaultMaxMs,
  );

  /// Okuyucunun kimliği (ör. `none`, `fake`).
  String get id;

  /// Yetenekler.
  Future<ReadAloudCapabilities> capabilities();

  /// [text]'i [locale] dilinde okur; okuma bitince ya da [stop] ile
  /// durdurulunca tamamlanır. Okuma en çok [maxDuration] sürer. Sonuç okumanın
  /// nasıl bittiğini söyler; hata dışarı sızmaz, [ReadAloudResult.failed]
  /// döner.
  Future<ReadAloudResult> speak(
    String text, {
    required String locale,
    Duration maxDuration = maxSpeakDuration,
  });

  /// Süren okumayı durdurur.
  Future<void> stop();
}

/// Okuyucu yok (Dal 1 üretimi): düğme hiç görünmez.
final class NoQuestionReadAloud implements QuestionReadAloud {
  /// Okuyucu.
  const NoQuestionReadAloud();

  @override
  String get id => 'none';

  @override
  Future<ReadAloudCapabilities> capabilities() async =>
      ReadAloudCapabilities.none;

  @override
  Future<ReadAloudResult> speak(
    String text, {
    required String locale,
    Duration maxDuration = QuestionReadAloud.maxSpeakDuration,
  }) async => ReadAloudResult.failed;

  @override
  Future<void> stop() async {}
}

/// Sesli okumanın açılma kuralı: okuyucu çalışabiliyor, okumayı cihaz
/// üstünde yaptığını doğruluyor ve `tr-TR` destekliyorsa açıktır.
@immutable
final class ReadAloudPolicy {
  /// Kural.
  const ReadAloudPolicy();

  /// Sesli okuma kullanılabilir mi.
  bool enabled(ReadAloudCapabilities capabilities) =>
      capabilities.available &&
      capabilities.onDevice &&
      capabilities.supports(readAloudLocaleTr);
}
