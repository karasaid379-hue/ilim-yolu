/// Android'de Türkçe çevrimdışı ses seçimi (saf mantık, tablo testli).
///
/// Sıra:
/// 1. Dil yüklü olmalı (`isLanguageInstalled('tr-TR')`); değilse okuma kapalı.
/// 2. Cihazdaki tr-TR sesler arasında `network_required == "0"` (çevrimdışı)
///    olan varsa o seçilir (`setVoice`).
/// 3. Hiçbir tr-TR ses listelenmemişse ya da ağ gereksinimi bilinmeyen ses
///    varsa, yüklü dil kabul edilir (varsayılan ses kalır).
/// 4. Tr-TR seslerin hepsi ağ gerektiriyorsa okuma kapalı kalır ve yardım
///    kartı gösterilir.
///
/// Dilin yüklü olması tek başına çevrimdışı garantisi sayılmaz: gerçek
/// çevrimdışı çalışma uçak modunda cihazda doğrulanır.
library;

import 'tts_port.dart';

/// Sesli okumanın bu cihazdaki durumu.
enum TtsAvailability {
  /// Türkçe ses cihaz üstünde okuyabilir.
  ready,

  /// Türkçe ses paketi yüklü değil (ya da dil desteklenmiyor).
  languageMissing,

  /// Türkçe ses yalnız ağ üzerinden çalışıyor: Dal 1 kullanmaz.
  onlineVoiceOnly,

  /// Bu platformda ya da eklenti hatası yüzünden okuma yok.
  unavailable,
}

/// Seçim sonucu.
final class TtsSelection {
  /// Sonuç.
  const TtsSelection(this.availability, {this.voice});

  /// Durum.
  final TtsAvailability availability;

  /// `setVoice` ile seçilecek çevrimdışı ses; yoksa varsayılan ses kalır.
  final TtsVoice? voice;

  /// Okuma cihaz üstünde yapılabilir mi.
  bool get onDevice => availability == TtsAvailability.ready;

  @override
  String toString() => 'TtsSelection($availability, $voice)';
}

/// Android çevrimdışı ses seçimi. [languageInstalled] `isLanguageInstalled`
/// sonucudur; [voices] `getVoices` çıktısıdır (boş olabilir).
TtsSelection selectAndroidVoice({
  required bool languageInstalled,
  required Iterable<TtsVoice> voices,
  String locale = 'tr-TR',
}) {
  if (!languageInstalled) {
    return const TtsSelection(TtsAvailability.languageMissing);
  }
  final turkish = voices.where((v) => v.matches(locale)).toList();
  // Sıralama kararlı olsun: aynı cihazda hep aynı ses seçilir.
  final offline = turkish.where((v) => v.networkRequired == false).toList()
    ..sort((a, b) => a.name.compareTo(b.name));
  if (offline.isNotEmpty) {
    return TtsSelection(TtsAvailability.ready, voice: offline.first);
  }
  final allNetwork =
      turkish.isNotEmpty && turkish.every((v) => v.networkRequired == true);
  if (allNetwork) {
    return const TtsSelection(TtsAvailability.onlineVoiceOnly);
  }
  // Ses listesi boş ya da ağ gereksinimi bilinmiyor: yüklü dil kabul edilir.
  return const TtsSelection(TtsAvailability.ready);
}
