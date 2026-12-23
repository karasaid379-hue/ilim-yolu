/// Ses olayı → dosya eşlemesi.
///
/// Dosyalar `packages/ilim_audio/assets/sounds/` altındadır; adları ve
/// hazırlama kuralları `packages/ilim_audio/docs/OKU-BENI.md`'de yazılıdır (bu sınıftaki her ad
/// orada geçer; test denetler). Ses dosyaları ekip tarafından konur: dosya
/// yokken servis sessiz çalışır.
library;

import 'sound_event.dart';

/// Olay ve arka plan kipi için asset anahtarları.
///
/// Enstrümansız mod ertelenmiş bir özelliktir ("karar bekliyor"): yalnız
/// olay başına alternatif dosya eşleme mekanizması vardır, [instrumentFreeStems]
/// tablosu BOŞ kalır ve arayüzde gösterilmez. Alternatif yoksa normal dosya
/// çalar.
final class SoundAssets {
  /// Eşleme. [instrumentFreeAlternatives] testlerde mekanizmayı denemek içindir;
  /// üretimde boş tablo ([instrumentFreeStems]) kullanılır.
  const SoundAssets({
    this.basePath = defaultBasePath,
    Map<SoundEvent, String> instrumentFreeAlternatives = instrumentFreeStems,
  }) : _alternatives = instrumentFreeAlternatives;

  /// Paket asset yolu. Uygulama bu paketin varlıklarını `packages/ilim_audio/`
  /// önekiyle okur.
  static const String defaultBasePath = 'packages/ilim_audio/assets/sounds';

  /// Efekt dosyası uzantısı (kısa efektler WAV).
  static const String effectExtension = 'wav';

  /// Arka plan döngüsü için denenen uzantılar, sırayla (ilk bulunan alınır).
  /// Döngüler MP3 ya da WAV olabilir; hangisinin seçileceği `OKU-BENI.md`'de.
  static const List<String> loopExtensions = ['mp3', 'wav'];

  /// Olay → dosya adı (uzantısız; küçük harf ASCII ve `_`).
  static const Map<SoundEvent, String> stems = {
    SoundEvent.start: 'start',
    SoundEvent.countdownTick: 'countdown_tick',
    SoundEvent.countdownLast: 'countdown_last',
    SoundEvent.correct: 'correct',
    SoundEvent.wrong: 'wrong',
    SoundEvent.timeUp: 'time_up',
    SoundEvent.streakX2: 'streak_x2',
    SoundEvent.streakX3: 'streak_x3',
    SoundEvent.streakX4: 'streak_x4',
    SoundEvent.streakX5: 'streak_x5',
    SoundEvent.streakX6: 'streak_x6',
    SoundEvent.bonusDropLanded: 'bonus_drop_landed',
    SoundEvent.barFilled: 'bar_filled',
    SoundEvent.barOverflowed: 'bar_overflowed',
    SoundEvent.starLit: 'star_lit',
    SoundEvent.roundEnd: 'round_end',
    SoundEvent.buttonTap: 'button_tap',
    SoundEvent.answerSelect: 'answer_select',
    SoundEvent.badgeEarned: 'badge_earned',
  };

  /// Arka plan kipi → dosya adı (uzantısız). `off` için yok.
  static const Map<BackgroundMode, String> loopStems = {
    BackgroundMode.nature: 'background_nature',
    BackgroundMode.softTone: 'background_soft_tone',
  };

  /// Enstrümansız modun alternatif dosyaları (olay → dosya adı, uzantısız).
  /// Karar bekliyor: BOŞ.
  static const Map<SoundEvent, String> instrumentFreeStems = {};

  /// Varlık klasörü.
  final String basePath;

  final Map<SoundEvent, String> _alternatives;

  /// [event] için normal efekt dosyasının asset anahtarı.
  String effectKey(SoundEvent event) =>
      '$basePath/${stems[event]!}.$effectExtension';

  /// [event] için enstrümansız alternatif dosyanın anahtarı; yoksa `null`.
  String? alternativeKey(SoundEvent event) {
    final stem = _alternatives[event];
    return stem == null ? null : '$basePath/$stem.$effectExtension';
  }

  /// Enstrümansız alternatifi olan olaylar.
  Iterable<SoundEvent> get alternativeEvents => _alternatives.keys;

  /// [mode] döngüsü için denenecek asset anahtarları (boş: döngü yok).
  List<String> loopKeys(BackgroundMode mode) {
    final stem = loopStems[mode];
    if (stem == null) return const [];
    return [for (final ext in loopExtensions) '$basePath/$stem.$ext'];
  }

  /// Uyarılarda kullanılan kısa ad (yol ve uzantı olmadan).
  static String stemOfKey(String key) {
    final file = key.split('/').last;
    final dot = file.lastIndexOf('.');
    return dot < 0 ? file : file.substring(0, dot);
  }
}
