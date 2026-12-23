/// Merkezi ses oturumu: platform politikası ve yönetici portu.
///
/// iOS ses oturumunun TEK sahibi [AudioSessionManager]'dır. Metin okuma
/// (flutter_tts) aynı oturumu paylaşır ve bağımsız ya da çelişen bir kategori
/// ayarlayamaz: eklentinin iOS çağrıları ([TtsPort.setSharedInstance],
/// [TtsPort.setIosAudioCategory]) yalnız [AudioSessionPolicy.applyToTts]
/// içinden, politikadan türeyen değerlerle yapılır (test denetler).
library;

import 'tts_port.dart';

/// Çalışılan platform. Platform tespiti `platform.dart` tarafındadır; saf
/// kısım yalnız bu değere bakar.
enum AudioPlatform {
  /// Android.
  android,

  /// iOS.
  ios,

  /// Diğerleri (masaüstü, test): ses oturumu yönetimi yoktur.
  other,
}

/// iOS ses oturumu kategorisi. Yalnız kullandığımız değer vardır.
enum IosSessionCategory {
  /// Diğer uygulamaların sesiyle karışır, sessiz anahtara ve ekran kilidine
  /// uyar. Ambient kategorisi karışmayı kendiliğinden sağlar; ayrı bir seçenek
  /// gerekmez.
  ambient,
}

/// Oturum kesintisi (telefon görüşmesi, alarm, başka uygulama).
enum SessionInterruption {
  /// Kesinti başladı: arka plan sesi ve metin okuma durur.
  began,

  /// Kesinti bitti: kendiliğinden devam edilmez.
  ended,
}

/// Platform başına ses oturumu politikası (saf değer nesnesi).
///
/// - iOS: kategori `ambient` ve oturum etkinleştirilir (flutter_soloud iOS'ta
///   kategori ayarlamaz ve oturumu etkinleştirmez).
/// - Android: ses odağı İSTENMEZ (`setActive` çağrılmaz); kalıcı odak başka
///   uygulamanın müziğini keserdi. Kesinti ve kulaklık yönetimi uygulama
///   yaşam döngüsü ve `becomingNoisy` ile yapılır.
final class AudioSessionPolicy {
  const AudioSessionPolicy._({
    required this.platform,
    required this.iosCategory,
    required this.activateSession,
  });

  /// [platform] için politika.
  factory AudioSessionPolicy.forPlatform(AudioPlatform platform) =>
      switch (platform) {
        AudioPlatform.ios => const AudioSessionPolicy._(
          platform: AudioPlatform.ios,
          iosCategory: IosSessionCategory.ambient,
          activateSession: true,
        ),
        AudioPlatform.android => const AudioSessionPolicy._(
          platform: AudioPlatform.android,
          iosCategory: null,
          activateSession: false,
        ),
        AudioPlatform.other => const AudioSessionPolicy._(
          platform: AudioPlatform.other,
          iosCategory: null,
          activateSession: false,
        ),
      };

  /// Platform.
  final AudioPlatform platform;

  /// iOS kategorisi; iOS dışında `null` (kategori ayarlanmaz).
  final IosSessionCategory? iosCategory;

  /// Oturum etkinleştirilsin mi (`setActive(true)`). Android'de HAYIR.
  final bool activateSession;

  /// Metin okuma eklentisinin iOS oturumunu paylaşması gerekir mi.
  /// `setSharedInstance(true)` iOS'ta oturumu etkinleştirir; bu yüzden yalnız
  /// [applyToTts] çağırır.
  bool get ttsSharedInstance => platform == AudioPlatform.ios;

  /// Politikayı metin okuma eklentisine uygular: yalnız iOS'ta ve yalnız
  /// politikadan türeyen değerlerle. Her okumadan önce yeniden çağrılır.
  Future<void> applyToTts(TtsPort tts) async {
    if (ttsSharedInstance) await tts.setSharedInstance(true);
    final category = iosCategory;
    if (category != null) await tts.setIosAudioCategory(category);
  }
}

/// Merkezi ses oturumu yöneticisi.
abstract interface class AudioSessionManager {
  /// Uygulanan politika.
  AudioSessionPolicy get policy;

  /// Oturum kesintileri (iOS'ta güvenilir; Android'de ses odağı
  /// istenmediğinden güvenilmez).
  Stream<SessionInterruption> get interruptions;

  /// Kulaklık çıkarıldı ya da çıkış aygıtı kayboldu: ses kendiliğinden
  /// hoparlöre geçmesin diye arka plan sesi ve okuma durur.
  Stream<void> get becomingNoisy;

  /// Merkezi yapılandırmayı yapar. Bütün eklentiler başlatıldıktan SONRA
  /// çağrılır (iOS: kategori `ambient` + etkinleştirme). Hata dışarı sızmaz.
  Future<void> configure();

  /// Her metin okumadan önce çağrılır: oturumu yeniden uygular ve [tts]
  /// eklentisinin iOS ayarlarını yalnız politikadan türetir.
  Future<void> prepareForSpeech(TtsPort tts);

  /// Dinleyicileri bırakır.
  Future<void> dispose();
}

/// [AudioSessionManager]'ın eklenti tarafı: audio_session'ın ince bir sarmalı
/// (`platform.dart`'ta `PluginAudioSessionBackend`). Kararlar burada değil,
/// [PolicyAudioSessionManager]'dadır; böylece politika sahte arka uçla
/// denetlenir.
abstract interface class AudioSessionBackend {
  /// Eklentiyi başlatır ve olay dinleyicilerini bağlar (birden çok çağrı
  /// zararsızdır). Oturumu ETKİNLEŞTİRMEZ.
  Future<void> init();

  /// Oturum kesintileri.
  Stream<SessionInterruption> get interruptions;

  /// Çıkış aygıtı kayboldu (kulaklık çıkarıldı).
  Stream<void> get becomingNoisy;

  /// iOS kategorisini ayarlar. Yalnız iOS'ta çağrılır.
  Future<void> setIosCategory(IosSessionCategory category);

  /// Oturumu etkinleştirir ya da bırakır. Yalnız iOS'ta çağrılır; Android'de
  /// çağrılması ses odağı isterdi (başka uygulamanın müziğini keser).
  Future<void> setActive({required bool active});

  /// Dinleyicileri bırakır.
  Future<void> dispose();
}

/// Politikayı arka uca uygulayan merkezi ses oturumu yöneticisi.
final class PolicyAudioSessionManager implements AudioSessionManager {
  /// Yönetici.
  PolicyAudioSessionManager({required this.policy, required this._backend});

  @override
  final AudioSessionPolicy policy;

  final AudioSessionBackend _backend;

  @override
  Stream<SessionInterruption> get interruptions => _backend.interruptions;

  @override
  Stream<void> get becomingNoisy => _backend.becomingNoisy;

  @override
  Future<void> configure() async {
    try {
      await _backend.init();
      await _applyPolicy();
    } on Object {
      // Oturum yapılandırılamazsa uygulama çalışmaya devam eder.
    }
  }

  @override
  Future<void> prepareForSpeech(TtsPort tts) async {
    try {
      await _applyPolicy();
    } on Object {
      // Okuma yine denenir; hata dışarı sızmaz.
    }
    try {
      await policy.applyToTts(tts);
    } on Object {
      // Eklenti ayarı başarısızsa okuma varsayılanla sürer.
    }
  }

  /// iOS: kategori `ambient` ve etkinleştirme. Android ve diğerleri: hiçbir
  /// şey (ses odağı istenmez).
  Future<void> _applyPolicy() async {
    final category = policy.iosCategory;
    if (category != null) await _backend.setIosCategory(category);
    if (policy.activateSession) await _backend.setActive(active: true);
  }

  @override
  Future<void> dispose() => _backend.dispose();
}
