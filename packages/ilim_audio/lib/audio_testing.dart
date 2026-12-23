/// Testler için kayıt eden ses, titreşim, ses motoru, oturum ve metin okuma
/// sahteleri. Üretim kodu bu kütüphaneyi içe aktarmaz.
library;

import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:ilim_core/ilim_core.dart';

import 'src/audio_service.dart';
import 'src/audio_session.dart';
import 'src/sound_engine.dart';
import 'src/sound_event.dart';
import 'src/tts_port.dart';

/// Çalınan olayları sırayla kaydeden ses servisi.
final class RecordingAudioService implements AudioService {
  final List<SoundEvent> _events = [];
  final List<AppLifecycleState> _lifecycle = [];

  /// Çalınan olaylar (salt okunur).
  List<SoundEvent> get events => List.unmodifiable(_events);

  /// `preload` çağrı sayısı.
  int preloadCount = 0;

  /// Son arka plan kipi.
  BackgroundMode background = BackgroundMode.off;

  /// Son uygulanan tercihler (`apply` çağrılmadıysa `null`).
  SoundPrefs? prefs;

  /// `apply` çağrı sayısı.
  int applyCount = 0;

  /// Arka plan sesi şu an başlatılmış durumda mı.
  bool backgroundRunning = false;

  /// `startBackground` çağrı sayısı.
  int backgroundStartCount = 0;

  /// `startBackground`'a verilen son ekran okuyucu değeri.
  bool lastScreenReader = false;

  /// Arka plan sesi kısılmış mı (`duck`).
  bool ducked = false;

  /// `dispose` çağrıldı mı.
  bool isDisposed = false;

  /// Alınan yaşam döngüsü durumları (salt okunur).
  List<AppLifecycleState> get lifecycleStates => List.unmodifiable(_lifecycle);

  /// Kaydı sıfırlar.
  void clear() => _events.clear();

  @override
  Future<void> preload() async => preloadCount++;

  @override
  void play(SoundEvent event) => _events.add(event);

  @override
  void apply(SoundPrefs prefs) {
    this.prefs = prefs;
    applyCount++;
  }

  @override
  Future<void> setBackground(BackgroundMode mode) async => background = mode;

  @override
  void startBackground({bool screenReader = false}) {
    backgroundRunning = true;
    backgroundStartCount++;
    lastScreenReader = screenReader;
  }

  @override
  void stopBackground({Duration fade = const Duration(milliseconds: 800)}) =>
      backgroundRunning = false;

  @override
  void duck(bool on) => ducked = on;

  @override
  void onLifecycle(AppLifecycleState state) => _lifecycle.add(state);

  @override
  Future<void> dispose() async => isDisposed = true;
}

/// Verilen titreşimleri sırayla kaydeden servis; [HapticKind.none]
/// kaydedilmez.
final class RecordingHapticService implements HapticService {
  final List<HapticKind> _played = [];

  /// Verilen titreşimler (salt okunur).
  List<HapticKind> get played => List.unmodifiable(_played);

  /// Kaydı sıfırlar.
  void clear() => _played.clear();

  @override
  void trigger(HapticKind kind) {
    if (kind != HapticKind.none) _played.add(kind);
  }
}

/// Sahte yüklü ses.
final class FakeSound implements SoundHandle {
  /// Ses.
  FakeSound(this.key);

  @override
  final String key;
}

/// Sahte ses örneği: nasıl çalındığını ve neler yapıldığını tutar.
final class FakeVoice implements VoiceHandle {
  /// Örnek.
  FakeVoice({
    required this.sound,
    required this.volume,
    required this.looping,
    this.fadeIn = Duration.zero,
  });

  /// Çalan ses.
  final FakeSound sound;

  /// Son düzey (çizgisel).
  double volume;

  /// Döngüde mi.
  final bool looping;

  /// Başlangıç yumuşak girişi.
  final Duration fadeIn;

  /// Sönerek durdurma süresi (sönme istendiyse).
  Duration? fadeOutDuration;

  /// Hemen durduruldu mu.
  bool stopped = false;

  /// Düzey değişiklikleri (düzey, geçiş süresi).
  final List<(double, Duration)> volumeChanges = [];

  /// Hâlâ çalıyor sayılır mı (durdurulmadı ve sönmeye ayrılmadı).
  bool get isActive => !stopped && fadeOutDuration == null;
}

/// Sahte ses motoru. Hangi dosyanın kaç kez yüklendiğini ve neyin hangi
/// düzeyle çalındığını kaydeder.
final class FakeSoundEngine implements SoundEngine {
  /// Motor. [missingKeys]'deki asset'ler yüklenemez (dosya yok).
  FakeSoundEngine({this.opens = true, Set<String>? missingKeys})
    : missingKeys = missingKeys ?? {};

  /// `init` başarılı olsun mu.
  bool opens;

  /// `init` bu hatayı fırlatsın (`null`: fırlatma).
  Object? initError;

  /// Yüklenemeyen asset anahtarları.
  final Set<String> missingKeys;

  /// `init` çağrı sayısı.
  int initCount = 0;

  /// Asset anahtarı başına yükleme denemesi sayısı.
  final Map<String, int> loadCounts = {};

  /// Akıtma kipiyle (`streaming`) yüklenen anahtarlar.
  final Set<String> streamedKeys = {};

  /// Başlatılan bütün örnekler, sırayla.
  final List<FakeVoice> voices = [];

  /// `dispose` çağrıldı mı.
  bool isDisposed = false;

  /// Başarılı yüklemelerin toplamı.
  int get totalLoads => loadCounts.entries
      .where((e) => !missingKeys.contains(e.key))
      .fold(0, (sum, e) => sum + e.value);

  /// Hâlâ çalan örnekler.
  List<FakeVoice> get activeVoices =>
      voices.where((v) => v.isActive).toList(growable: false);

  /// [key] asset'inin örnekleri.
  List<FakeVoice> voicesOf(String key) =>
      voices.where((v) => v.sound.key == key).toList(growable: false);

  @override
  Future<bool> init() async {
    initCount++;
    final error = initError;
    if (error != null) throw error;
    return opens;
  }

  @override
  Future<SoundHandle?> loadAsset(String key, {bool streaming = false}) async {
    loadCounts[key] = (loadCounts[key] ?? 0) + 1;
    if (missingKeys.contains(key)) return null;
    if (streaming) streamedKeys.add(key);
    return FakeSound(key);
  }

  @override
  VoiceHandle? play(SoundHandle sound, {required double volume}) {
    final voice = FakeVoice(
      sound: sound as FakeSound,
      volume: volume,
      looping: false,
    );
    voices.add(voice);
    return voice;
  }

  @override
  VoiceHandle? playLoop(
    SoundHandle sound, {
    required double volume,
    Duration fadeIn = Duration.zero,
  }) {
    final voice = FakeVoice(
      sound: sound as FakeSound,
      volume: volume,
      looping: true,
      fadeIn: fadeIn,
    );
    voices.add(voice);
    return voice;
  }

  @override
  void setVolume(
    VoiceHandle voice,
    double volume, {
    Duration fade = Duration.zero,
  }) {
    final fake = voice as FakeVoice;
    fake.volume = volume;
    fake.volumeChanges.add((volume, fade));
  }

  @override
  void fadeOut(VoiceHandle voice, Duration duration) {
    (voice as FakeVoice).fadeOutDuration = duration;
  }

  @override
  void stop(VoiceHandle voice) {
    (voice as FakeVoice).stopped = true;
  }

  @override
  Future<void> dispose() async => isDisposed = true;
}

/// Elle denetlenen sahte ses oturumu yöneticisi (servis testleri için).
final class FakeAudioSessionManager implements AudioSessionManager {
  /// Yönetici. [platform] politikayı belirler.
  FakeAudioSessionManager({AudioPlatform platform = AudioPlatform.other})
    : policy = AudioSessionPolicy.forPlatform(platform);

  @override
  final AudioSessionPolicy policy;

  final StreamController<SessionInterruption> _interruptions =
      StreamController<SessionInterruption>.broadcast(sync: true);
  final StreamController<void> _noisy = StreamController<void>.broadcast(
    sync: true,
  );

  /// `configure` çağrı sayısı.
  int configureCount = 0;

  /// `prepareForSpeech` çağrı sayısı.
  int speechPrepareCount = 0;

  /// `prepareForSpeech` politikayı eklentiye uygulasın mı (gerçek yönetici
  /// uygular; `false` ise eklentiye hiç dokunulmaz).
  bool applyPolicyToTts = true;

  /// `dispose` çağrıldı mı.
  bool isDisposed = false;

  @override
  Stream<SessionInterruption> get interruptions => _interruptions.stream;

  @override
  Stream<void> get becomingNoisy => _noisy.stream;

  /// Kesinti başlar (telefon görüşmesi).
  void beginInterruption() => _interruptions.add(SessionInterruption.began);

  /// Kesinti biter.
  void endInterruption() => _interruptions.add(SessionInterruption.ended);

  /// Kulaklık çıkarılır.
  void unplugHeadphones() => _noisy.add(null);

  @override
  Future<void> configure() async => configureCount++;

  @override
  Future<void> prepareForSpeech(TtsPort tts) async {
    speechPrepareCount++;
    if (applyPolicyToTts) await policy.applyToTts(tts);
  }

  @override
  Future<void> dispose() async {
    isDisposed = true;
    await _interruptions.close();
    await _noisy.close();
  }
}

/// Sahte audio_session arka ucu: yapılan çağrıları kaydeder.
class FakeAudioSessionBackend implements AudioSessionBackend {
  final StreamController<SessionInterruption> _interruptions =
      StreamController<SessionInterruption>.broadcast(sync: true);
  final StreamController<void> _noisy = StreamController<void>.broadcast(
    sync: true,
  );

  /// Sırayla yapılan çağrılar (`init`, `setIosCategory:ambient`,
  /// `setActive:true`...).
  final List<String> calls = [];

  /// `setActive` çağrıları (`true`/`false`), sırayla.
  final List<bool> setActiveCalls = [];

  /// Ayarlanan iOS kategorileri, sırayla.
  final List<IosSessionCategory> categories = [];

  @override
  Stream<SessionInterruption> get interruptions => _interruptions.stream;

  @override
  Stream<void> get becomingNoisy => _noisy.stream;

  /// Kesinti başlar.
  void beginInterruption() => _interruptions.add(SessionInterruption.began);

  /// Kulaklık çıkarılır.
  void unplugHeadphones() => _noisy.add(null);

  @override
  Future<void> init() async => calls.add('init');

  @override
  Future<void> setIosCategory(IosSessionCategory category) async {
    categories.add(category);
    calls.add('setIosCategory:${category.name}');
  }

  @override
  Future<void> setActive({required bool active}) async {
    setActiveCalls.add(active);
    calls.add('setActive:$active');
  }

  @override
  Future<void> dispose() async {
    await _interruptions.close();
    await _noisy.close();
  }
}

/// Sahte metin okuma eklentisi. Çağrıları kaydeder. Olaylar gerçek eklenti
/// gibi EŞZAMANSIZ gelir ve sırayı korur: `speak` bir başlama ([autoStart]),
/// sonra bir tamamlanma ([autoComplete]) olayı kuyruğa koyar; süren bir okuma
/// varken `stop` bir iptal olayı kuyruğa koyar (olay `stop` döndükten sonra
/// teslim edilir). [deferEvents] ile kuyruk elle ([flushEvents]) boşaltılır:
/// "durdur, yeni okumayı başlat, sonra geç iptal gelsin" yarışı böyle kurulur.
final class FakeTtsPort implements TtsPort {
  /// Eklenti.
  FakeTtsPort({this.platform = AudioPlatform.android});

  @override
  AudioPlatform platform;

  void Function()? _onStart;
  void Function()? _onComplete;
  void Function()? _onCancel;
  void Function(String message)? _onError;

  /// Android `isLanguageInstalled` sonucu.
  bool languageInstalled = true;

  /// iOS `isLanguageAvailable` sonucu.
  bool languageAvailable = true;

  /// `getVoices` çıktısı.
  List<TtsVoice> availableVoices = const [];

  /// `getVoices` hatası (`null`: yok).
  Object? voicesError;

  /// Her `speak`'ten sonra başlama olayı gelsin mi.
  bool autoStart = true;

  /// Her başlamadan sonra tamamlanma olayı gelsin mi.
  bool autoComplete = true;

  /// `true` iken kuyruktaki olaylar kendiliğinden teslim edilmez;
  /// [flushEvents] teslim eder.
  bool deferEvents = false;

  /// `speak` bu hatayı fırlatsın (`null`: fırlatma).
  Object? speakError;

  /// `setLanguage` bu hatayı fırlatsın (`null`: fırlatma).
  Object? setLanguageError;

  /// `isLanguageInstalled` çağrıları (dil etiketi).
  final List<String> installedChecks = [];

  /// `isLanguageAvailable` çağrıları.
  final List<String> availableChecks = [];

  /// Okunan metinler, sırayla.
  final List<String> spoken = [];

  /// `speak`'e verilen `focus` değerleri.
  final List<bool> focusArguments = [];

  /// Ayarlanan diller.
  final List<String> languages = [];

  /// Seçilen sesler.
  final List<TtsVoice> selectedVoices = [];

  /// `setSharedInstance` çağrıları.
  final List<bool> sharedInstanceCalls = [];

  /// `setIosAudioCategory` çağrıları.
  final List<IosSessionCategory> categoryCalls = [];

  /// `stop` çağrı sayısı.
  int stopCount = 0;

  /// Sonlanmamış (başlamış ya da kuyruktaki) bir okuma var mı.
  bool _active = false;
  int _utterance = 0;

  final List<void Function()> _queue = [];

  /// iOS oturum çağrısı yapıldı mı (paylaşım ya da kategori).
  bool get touchedSession =>
      sharedInstanceCalls.isNotEmpty || categoryCalls.isNotEmpty;

  /// Başlama bildirir (hemen).
  void start() => _onStart?.call();

  /// Tamamlanma bildirir (hemen).
  void complete() {
    _active = false;
    _onComplete?.call();
  }

  /// İptal bildirir (hemen).
  void cancel() {
    _active = false;
    _onCancel?.call();
  }

  /// Hata bildirir (hemen).
  void fail([String message = 'hata']) {
    _active = false;
    _onError?.call(message);
  }

  /// Kuyruktaki olayları sırayla teslim eder ([deferEvents] için).
  void flushEvents() {
    final events = List.of(_queue);
    _queue.clear();
    for (final event in events) {
      event();
    }
  }

  void _emit(void Function() event) {
    if (deferEvents) {
      _queue.add(event);
    } else {
      scheduleMicrotask(event);
    }
  }

  @override
  void setHandlers({
    required void Function() onStart,
    required void Function() onComplete,
    required void Function() onCancel,
    required void Function(String message) onError,
  }) {
    _onStart = onStart;
    _onComplete = onComplete;
    _onCancel = onCancel;
    _onError = onError;
  }

  @override
  Future<bool> isLanguageInstalled(String locale) async {
    installedChecks.add(locale);
    return languageInstalled;
  }

  @override
  Future<bool> isLanguageAvailable(String locale) async {
    availableChecks.add(locale);
    return languageAvailable;
  }

  @override
  Future<List<TtsVoice>> voices() async {
    final error = voicesError;
    if (error != null) throw error;
    return availableVoices;
  }

  @override
  Future<void> setLanguage(String locale) async {
    final error = setLanguageError;
    if (error != null) throw error;
    languages.add(locale);
  }

  @override
  Future<void> setVoice(TtsVoice voice) async => selectedVoices.add(voice);

  @override
  Future<void> setSharedInstance(bool shared) async =>
      sharedInstanceCalls.add(shared);

  @override
  Future<void> setIosAudioCategory(IosSessionCategory category) async =>
      categoryCalls.add(category);

  @override
  Future<void> speak(String text, {bool focus = false}) async {
    final error = speakError;
    if (error != null) throw error;
    spoken.add(text);
    focusArguments.add(focus);
    _active = true;
    final utterance = ++_utterance;
    // Durdurulmuş okumanın başlama/tamamlanma olayı gelmez.
    void ifCurrent(void Function() event) {
      if (_active && _utterance == utterance) event();
    }

    if (autoStart) _emit(() => ifCurrent(start));
    if (autoComplete) _emit(() => ifCurrent(complete));
  }

  @override
  Future<void> stop() async {
    stopCount++;
    // Gerçek eklenti: süren okuma için iptal olayı, `stop` döndükten sonra.
    if (_active) {
      _active = false;
      _emit(() => _onCancel?.call());
    }
  }
}
