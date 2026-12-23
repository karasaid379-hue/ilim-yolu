/// Ses tercihleri ve erişilebilirlik durumu sağlayıcıları (A6).
///
/// Ses tercihleri profil başınadır ve yalnız cihazda kalır (user.db,
/// `profiles` tablosu). Okuma tek yerden ([soundPrefsProvider]), yazma tek
/// yerden ([SoundPrefsNotifier.update]) yapılır; Ses ekranı, tur ekranının
/// "Sesleri kapat" düğmesi ve ses kökü ([IlimAudioRoot]) hep bunu kullanır.
library;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';

import '../round/round_providers.dart';
import 'profile_providers.dart';

/// Etkin profilin ses, sesli okuma ve titreşim tercihleri; profil yoksa
/// varsayılanlar.
///
/// Yazmak için [SoundPrefsNotifier.update] kullanılır: değişiklik her zaman
/// o anki profilden `copyWith` ile yazılır (`ProfileRepository.update` bütün
/// sütunları yazar; eski bir kopyayla yazmak başka bir tercihi ezerdi).
final soundPrefsProvider = NotifierProvider<SoundPrefsNotifier, SoundPrefs>(
  SoundPrefsNotifier.new,
);

/// [soundPrefsProvider]'ın denetleyicisi.
///
/// Değer, yazma bitmeden de yeni tercihi gösterir (kaydırıcı ve anahtarlar
/// kasmasın, "Sesleri kapat" anında etki etsin); yazma sırayla yapılır ve
/// başarısız olursa kayıtlı değere dönülür.
class SoundPrefsNotifier extends Notifier<SoundPrefs> {
  /// Yazma sırası: değişiklikler art arda, geliş sırasıyla uygulanır.
  Future<void> _queue = Future<void>.value();

  /// Bekleyen yazma sayısı.
  int _pending = 0;

  /// Yazma bitene kadar gösterilen değer ve hangi profile ait olduğu.
  SoundPrefs? _optimistic;
  int? _optimisticProfileId;

  @override
  SoundPrefs build() {
    final persisted = ref.watch(
      activeProfileProvider.select((p) => p == null ? null : (p.id, p.sound)),
    );
    if (persisted == null) return const SoundPrefs();
    final (id, sound) = persisted;
    if (_optimistic != null && _optimisticProfileId == id) return _optimistic!;
    return sound;
  }

  /// Tercihi [change] ile günceller ve kaydeder. [change] önce gösterilen
  /// değere uygulanır, sonra yazma sırası geldiğinde kayıtlı profilin güncel
  /// tercihine yeniden uygulanır; bu yüzden yalnız değiştirdiği alanlara
  /// dokunmalıdır (`(p) => p.copyWith(muted: true)`).
  ///
  /// Profil yoksa bir şey yapmaz. Yazılamazsa hata fırlatır ve gösterilen
  /// değer kayıtlı değere döner.
  Future<void> update(SoundPrefs Function(SoundPrefs current) change) {
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return Future<void>.value();
    final next = change(state);
    _optimistic = next;
    _optimisticProfileId = profile.id;
    _pending++;
    if (next != state) state = next;
    final done = _queue.then((_) => _persist(profile.id, change));
    _queue = done.then<void>((_) {}, onError: (Object _) {});
    return done.whenComplete(_settle);
  }

  /// "Sesleri kapat" ya da "Sesleri aç".
  Future<void> setMuted({required bool muted}) =>
      update((p) => p.copyWith(muted: muted));

  Future<void> _persist(
    int profileId,
    SoundPrefs Function(SoundPrefs current) change,
  ) async {
    if (!ref.mounted) return;
    // Her zaman güncel profilden: eski kopya başka tercihi ezmesin.
    final current = ref.read(activeProfileProvider);
    if (current == null || current.id != profileId) return;
    final next = change(current.sound);
    if (next == current.sound) return;
    await ref
        .read(activeProfileProvider.notifier)
        .save(current.copyWith(sound: next));
  }

  void _settle() {
    _pending--;
    if (_pending > 0 || !ref.mounted) return;
    _optimistic = null;
    _optimisticProfileId = null;
    // Kayıtlı değer gösterilen değerle aynıysa değişiklik olmaz; yazma
    // başarısızsa kayıtlı değere dönülür.
    ref.invalidateSelf();
  }
}

/// Ekran okuyucu (TalkBack, VoiceOver) açık mı. `MediaQuery.accessibleNavigation`
/// değerini ses kökü ([IlimAudioRoot]) yazar; tur denetleyicisi turun BAŞINDA
/// okur ve tur boyunca sabit tutar.
final screenReaderActiveProvider = NotifierProvider<ScreenReaderActive, bool>(
  ScreenReaderActive.new,
);

/// [screenReaderActiveProvider]'ın denetleyicisi.
class ScreenReaderActive extends Notifier<bool> {
  /// Denetleyici. [initial] testler içindir.
  ScreenReaderActive([this._initial = false]);

  final bool _initial;

  @override
  bool build() => _initial;

  /// Yeni değer.
  void update(bool value) {
    if (value != state) state = value;
  }
}

/// Ekran okuyucu açıkken de elle okuma düğmesi (uygulamanın metin okuması)
/// kullanılsın mı. TalkBack/VoiceOver ile ses çakışması gerçek cihazda
/// doğrulanır (A6 cihaz ölçümleri); çakışma önlenemezse bu bayrak `false`
/// yapılır ve ekran okuyucu açıkken uygulama TTS'i tamamen devre dışı kalır
/// (düğme de, otomatik okuma da). Tek bayrak.
final readAloudButtonWithScreenReader = Provider<bool>((ref) => true);

/// Otomatik sesli okuma etkin mi: kullanıcının seçimi, yoksa profilin yaş
/// varsayılanı (1–6 yaşta açık, diğerlerinde kapalı). Elle okuma düğmesi bu
/// tercihten bağımsızdır; profil yoksa `false`.
final effectiveReadAloudProvider = Provider<bool>((ref) {
  final age = ref.watch(activeProfileProvider.select((p) => p?.age));
  if (age == null) return false;
  try {
    return SoundRules.effectiveReadAloud(ref.watch(soundPrefsProvider), age);
  } on RangeError catch (error) {
    // Geçersiz yaş (bozuk kayıt): otomatik okuma kapalı sayılır.
    debugPrint('Otomatik okuma kararı verilemedi (${error.runtimeType})');
    return false;
  }
});

/// Cihazdaki sesli okuyucunun yetenekleri. Ses ekranı, yetenek yoksa
/// (Türkçe ses verisi yüklü değil ya da okuyucu hiç yok) Türkçe ses yardım
/// kartını gösterir. Yetenek sorgusu hata verirse yetenek yok sayılır.
///
/// `autoDispose`: Ses ekranı her açıldığında yeniden sorulur. Kullanıcı
/// Türkçe sesi cihaz ayarından yükleyip dönünce de (`resumed`)
/// [IlimAudioRoot] bunu geçersiz kılar. Okuyucu yalnız ÇALIŞAN durumu
/// önbelleğe aldığından (`FlutterTtsQuestionReadAloud.capabilities`) yeniden
/// sorgu gerçekten yeni bir cihaz denetimi yapar.
final readAloudCapabilitiesProvider =
    FutureProvider.autoDispose<ReadAloudCapabilities>((ref) async {
      try {
        return await ref.watch(questionReadAloudProvider).capabilities();
      } on Object catch (error) {
        // Okuyucu hatası ekranı bozmaz; yalnız türü loglanır.
        debugPrint('Sesli okuma yeteneği alınamadı (${error.runtimeType})');
        return ReadAloudCapabilities.none;
      }
    });
