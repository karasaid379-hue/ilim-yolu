/// İlim Yolu ses ve titreşim servisi (saf kısım).
///
/// Bu kütüphane ses ve metin okuma eklentilerine DOKUNMAZ: portlar, politika
/// ve servis mantığı burada, gerçek bağdaştırıcılar `platform.dart`'tadır
/// (yalnız uygulama import eder). Testler için sahteler `audio_testing.dart`'ta.
library;

export 'src/audio_service.dart';
export 'src/audio_session.dart';
export 'src/engine_audio_service.dart';
export 'src/flutter_tts_read_aloud.dart';
export 'src/sound_assets.dart';
export 'src/sound_category.dart';
export 'src/sound_engine.dart';
export 'src/sound_event.dart';
export 'src/tts_port.dart';
export 'src/tts_voice_selection.dart';

/// Paket adı.
const String ilimAudioPackageName = 'ilim_audio';
