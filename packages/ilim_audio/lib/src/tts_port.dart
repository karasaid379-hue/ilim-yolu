/// Metin okuma (flutter_tts) eklentisinin soyut yüzü.
///
/// Gerçek uygulama `package:ilim_audio/platform.dart` altındaki
/// `FlutterTtsPort`'tur. `awaitSpeakCompletion` GÜVENİLİR DEĞİLDİR (iOS yalnız
/// didFinish'te tamamlar, Android onStop'ta tamamlamaz); bu yüzden başlama,
/// tamamlanma ve iptal yalnız işleyicilerle ([setHandlers]) izlenir.
///
/// İptal olayı EŞZAMANSIZDIR: Android onStop'u `handler.post` ile, iOS
/// `didCancel`'i kendi kuyruğundan gönderir; olay `stop()` döndükten SONRA
/// gelebilir. Bu yüzden başlama işleyicisi vardır: çağıran, henüz başlamamış
/// bir okuma için gelen tamamlandı/iptal olayını önceki okumaya ait sayıp yok
/// sayar.
library;

import 'audio_session.dart';

/// Cihazın bildirdiği bir ses.
final class TtsVoice {
  /// Ses.
  const TtsVoice({
    required this.name,
    required this.locale,
    this.networkRequired,
  });

  /// Eklentinin `getVoices` çıktısındaki bir kayıttan ses üretir. Android'de
  /// kayıt `Map<String, String>`'tir; `network_required` `"0"` ya da `"1"`
  /// STRING'idir. Alan yok ya da bilinmiyorsa [networkRequired] `null` olur.
  /// Adı ya da dili olmayan kayıt için `null` döner.
  static TtsVoice? fromPlatform(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    final name = raw['name'];
    final locale = raw['locale'];
    if (name is! String || locale is! String || name.isEmpty) return null;
    final network = raw['network_required'];
    final bool? networkRequired = switch (network) {
      '0' || 0 || false => false,
      '1' || 1 || true => true,
      _ => null,
    };
    return TtsVoice(
      name: name,
      locale: locale,
      networkRequired: networkRequired,
    );
  }

  /// Ses adı (eklentiye `setVoice` ile aynen verilir).
  final String name;

  /// Dil etiketi (Android: `tr-TR`).
  final String locale;

  /// Ses ağ gerektiriyor mu; `null`: bilinmiyor.
  final bool? networkRequired;

  /// Dil etiketi [locale] ile eşleşiyor mu (büyük/küçük harf ve `_`/`-` farkı
  /// yok).
  bool matches(String locale) =>
      normalizeLocale(this.locale) == normalizeLocale(locale);

  /// Dil etiketini karşılaştırma için normalleştirir.
  static String normalizeLocale(String locale) =>
      locale.replaceAll('_', '-').toLowerCase();

  @override
  String toString() => 'TtsVoice($name, $locale, network: $networkRequired)';
}

/// Metin okuma eklentisi.
abstract interface class TtsPort {
  /// Çalışılan platform: `isLanguageInstalled` yalnız Android'de vardır
  /// (iOS'ta MissingPluginException), iOS'ta `isLanguageAvailable` kullanılır.
  AudioPlatform get platform;

  /// Başlama, tamamlanma, iptal ve hata işleyicilerini bağlar. Bir işleyici
  /// hangi konuşmaya ait olduğunu bildirmez; çağıran nesil sayacıyla ve
  /// "başladı mı" bilgisiyle ayırır. [onStart] iki platformda da vardır
  /// (flutter_tts `setStartHandler`: Android `onStart`, iOS `didStart`).
  void setHandlers({
    required void Function() onStart,
    required void Function() onComplete,
    required void Function() onCancel,
    required void Function(String message) onError,
  });

  /// `tr-TR` gibi bir dil cihazda YÜKLÜ mü. Yalnız Android.
  Future<bool> isLanguageInstalled(String locale);

  /// Dil kullanılabilir mi. iOS'ta kullanılır.
  Future<bool> isLanguageAvailable(String locale);

  /// Cihazdaki sesler; alınamazsa boş liste.
  Future<List<TtsVoice>> voices();

  /// Konuşma dilini ayarlar.
  Future<void> setLanguage(String locale);

  /// Belirli bir sesi seçer (`{'name', 'locale'}`).
  Future<void> setVoice(TtsVoice voice);

  /// iOS oturum paylaşımı. `true` iOS'ta oturumu ETKİNLEŞTİRİR; yalnız
  /// `AudioSessionPolicy.applyToTts` çağırır.
  Future<void> setSharedInstance(bool shared);

  /// iOS ses kategorisi. Yalnız `AudioSessionPolicy.applyToTts` çağırır.
  Future<void> setIosAudioCategory(IosSessionCategory category);

  /// [text]'i okur. [focus] Android ses odağı ister; bu uygulamada hep
  /// `false`'tur. Yöntemin döndüğü Future'a güvenilmez: bitişi işleyiciler
  /// bildirir.
  Future<void> speak(String text, {bool focus = false});

  /// Süren okumayı durdurur.
  Future<void> stop();
}
