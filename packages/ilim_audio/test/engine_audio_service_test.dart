import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';

const _assets = SoundAssets();

String _effectKey(SoundEvent e) => _assets.effectKey(e);
String _loopKey(BackgroundMode m, {String ext = 'mp3'}) =>
    _assets.loopKeys(m).firstWhere((k) => k.endsWith('.$ext'));

/// Elle ilerletilen saatin zamanlayıcısı.
final class _FakeTimer implements Timer {
  _FakeTimer(this.due, this._run);

  final Duration due;
  final void Function() _run;

  @override
  bool isActive = true;

  @override
  int get tick => isActive ? 0 : 1;

  @override
  void cancel() => isActive = false;

  void fire() {
    isActive = false;
    _run();
  }
}

/// Servis + sahte motor + sahte oturum + elle ilerletilen saat.
class _Rig {
  _Rig({
    SoundPrefs prefs = const SoundPrefs(),
    SoundAssets assets = _assets,
    Set<String>? missing,
    bool opens = true,
  }) : engine = FakeSoundEngine(opens: opens, missingKeys: missing),
       session = FakeAudioSessionManager() {
    service = EngineAudioService(
      engine: engine,
      session: session,
      assets: assets,
      prefs: prefs,
      clock: () => now,
      warn: warnings.add,
      schedule: (delay, run) {
        final timer = _FakeTimer(now + delay, run);
        _timers.add(timer);
        return timer;
      },
    );
  }

  final FakeSoundEngine engine;
  final FakeAudioSessionManager session;
  final List<String> warnings = [];
  Duration now = const Duration(seconds: 10);
  late final EngineAudioService service;

  final List<_FakeTimer> _timers = [];

  /// Saati ilerletir; süresi dolan zamanlayıcılar sırayla çalışır.
  void advance(int ms) {
    now += Duration(milliseconds: ms);
    for (final timer in [..._timers]) {
      if (timer.isActive && timer.due <= now) timer.fire();
    }
  }

  /// Servisin arka plan döngüsünün sesi (en son başlatılan).
  FakeVoice? get loop => engine.voices.where((v) => v.looping).lastOrNull;
}

Future<void> _settle() => pumpEventQueue();

void main() {
  group('preload', () {
    test(
      'her olayı bir kez yükler; ikinci preload hiçbir şey yapmaz',
      () async {
        final rig = _Rig();
        await rig.service.preload();
        await rig.service.preload();
        expect(rig.engine.initCount, 1);
        expect(rig.session.configureCount, 1);
        for (final event in SoundEvent.values) {
          expect(
            rig.engine.loadCounts[_effectKey(event)],
            1,
            reason: event.name,
          );
        }
        expect(rig.warnings, isEmpty);
      },
    );

    test('çok kez play dosyayı yeniden yüklemez', () async {
      final rig = _Rig();
      await rig.service.preload();
      final loadsAfterPreload = rig.engine.totalLoads;
      for (var i = 0; i < 20; i++) {
        rig.service.play(SoundEvent.correct);
        rig.advance(100);
      }
      expect(rig.engine.totalLoads, loadsAfterPreload);
      expect(
        rig.engine.voicesOf(_effectKey(SoundEvent.correct)),
        hasLength(20),
      );
    });

    test('eşzamanlı preload çağrıları tek yükleme yapar', () async {
      final rig = _Rig();
      await Future.wait([rig.service.preload(), rig.service.preload()]);
      expect(rig.engine.initCount, 1);
      expect(rig.engine.loadCounts[_effectKey(SoundEvent.start)], 1);
    });

    test('preload bitmeden play sessizce geçilir', () {
      final rig = _Rig();
      rig.service.play(SoundEvent.correct);
      expect(rig.engine.voices, isEmpty);
    });
  });

  group('eksik dosya ve motor hatası', () {
    test('eksik dosyada çökme yok; uyarı dosya başına bir kez', () async {
      final missing = {
        _effectKey(SoundEvent.correct),
        _effectKey(SoundEvent.wrong),
      };
      final rig = _Rig(missing: missing);
      await rig.service.preload();
      await rig.service.preload();
      for (var i = 0; i < 5; i++) {
        rig.service.play(SoundEvent.correct);
        rig.service.play(SoundEvent.wrong);
        rig.advance(200);
      }
      expect(rig.warnings, hasLength(2));
      expect(
        rig.warnings.where((w) => w.contains('correct.wav')),
        hasLength(1),
      );
      expect(rig.warnings.where((w) => w.contains('wrong.wav')), hasLength(1));
      // Uyarı yalnız anahtar adını taşır (yol ya da içerik değil).
      expect(rig.warnings.join(), isNot(contains('packages/')));
      // Ötekiler çalışır.
      rig.service.play(SoundEvent.start);
      expect(rig.engine.voicesOf(_effectKey(SoundEvent.start)), hasLength(1));
      expect(rig.engine.voicesOf(_effectKey(SoundEvent.correct)), isEmpty);
    });

    test('hiç ses dosyası yokken tüm çağrılar sessiz ve hatasız', () async {
      final rig = _Rig(
        missing: {
          for (final e in SoundEvent.values) _effectKey(e),
          ..._assets.loopKeys(BackgroundMode.nature),
        },
        prefs: const SoundPrefs(background: BackgroundSound.nature),
      );
      await rig.service.preload();
      for (final event in SoundEvent.values) {
        expect(() => rig.service.play(event), returnsNormally);
        rig.advance(100);
      }
      rig.service.startBackground();
      await _settle();
      rig.service.duck(true);
      rig.service.onLifecycle(AppLifecycleState.paused);
      expect(rig.engine.voices, isEmpty);
      // 19 efekt + 1 arka plan, her biri bir kez.
      expect(rig.warnings, hasLength(SoundEvent.values.length + 1));
    });

    test('motor açılamazsa sessiz çalışır', () async {
      final rig = _Rig(opens: false);
      await rig.service.preload();
      rig.service.play(SoundEvent.correct);
      rig.service.startBackground();
      expect(rig.engine.voices, isEmpty);
      expect(rig.engine.totalLoads, 0);
      expect(rig.warnings, hasLength(1));
      // Oturum yine yapılandırılır (metin okuma ondan yararlanır).
      expect(rig.session.configureCount, 1);
    });

    test('motor init hata fırlatırsa da çökmez', () async {
      final rig = _Rig();
      rig.engine.initError = StateError('cihaz yok');
      await rig.service.preload();
      rig.service.play(SoundEvent.correct);
      expect(rig.engine.voices, isEmpty);
      expect(rig.warnings, hasLength(1));
    });
  });

  group('düzeyler', () {
    test(
      'efekt düzeyi = 10^(dB/20) × efekt yüzdesi; arka plandan bağımsız',
      () async {
        final rig = _Rig(
          prefs: const SoundPrefs(
            sfxVolume: 50,
            backgroundVolume: 20,
            background: BackgroundSound.nature,
          ),
        );
        await rig.service.preload();
        rig.service.startBackground();
        rig.service.play(SoundEvent.correct);
        final effect = rig.engine
            .voicesOf(_effectKey(SoundEvent.correct))
            .single;
        expect(effect.volume, closeTo(0.5 * 0.7943282347242815, 1e-9)); // -2 dB
        expect(
          rig.loop!.volume,
          closeTo(0.2 * 0.12589254117941673, 1e-9), // -18 dB
        );
      },
    );

    test(
      'efekt düzeyini değiştirmek arka planı değiştirmez, tersi de',
      () async {
        final rig = _Rig(
          prefs: const SoundPrefs(background: BackgroundSound.softTone),
        );
        await rig.service.preload();
        rig.service.startBackground();
        final bgBefore = rig.loop!.volume;
        expect(bgBefore, closeTo(0.35 * 0.1, 1e-9)); // -20 dB
        rig.service.apply(
          const SoundPrefs(sfxVolume: 10, background: BackgroundSound.softTone),
        );
        expect(rig.loop!.volume, closeTo(bgBefore, 1e-12));
        rig.service.play(SoundEvent.start);
        expect(
          rig.engine.voicesOf(_effectKey(SoundEvent.start)).single.volume,
          closeTo(0.1, 1e-9), // 0 dB × %10
        );
        rig.service.apply(
          const SoundPrefs(
            sfxVolume: 10,
            backgroundVolume: 90,
            background: BackgroundSound.softTone,
          ),
        );
        expect(rig.loop!.volume, closeTo(0.9 * 0.1, 1e-9));
        expect(
          rig.engine.voicesOf(_effectKey(SoundEvent.start)).single.volume,
          closeTo(0.1, 1e-9),
        );
      },
    );

    test(
      'rastgele düzey ya da perde oynaması yok: aynı olay hep aynı düzey',
      () async {
        final rig = _Rig();
        await rig.service.preload();
        for (var i = 0; i < 30; i++) {
          rig.service.play(SoundEvent.streakX4);
          rig.advance(120);
        }
        final volumes = rig.engine
            .voicesOf(_effectKey(SoundEvent.streakX4))
            .map((v) => v.volume)
            .toSet();
        expect(volumes, hasLength(1));
      },
    );

    test(
      'seri merdiveni sabit dosyalarla çalar (her seviye kendi dosyası)',
      () async {
        final rig = _Rig();
        await rig.service.preload();
        for (var level = 2; level <= 6; level++) {
          rig.service.play(SoundEvent.streak(level));
        }
        final keys = rig.engine.voices.map((v) => v.sound.key).toList();
        expect(keys.toSet(), hasLength(5));
        expect(keys.first, endsWith('streak_x2.wav'));
        expect(keys.last, endsWith('streak_x6.wav'));
      },
    );
  });

  group('kategori ve susturma', () {
    test('varsayılan olarak bütün sesler açık, düğme ve şık sesi de', () async {
      final rig = _Rig();
      await rig.service.preload();
      for (final event in SoundEvent.values) {
        rig.service.play(event);
        rig.advance(1000);
      }
      final played = rig.engine.voices.map((v) => v.sound.key).toSet();
      expect(played, contains(_effectKey(SoundEvent.buttonTap)));
      expect(played, contains(_effectKey(SoundEvent.answerSelect)));
      expect(played, hasLength(SoundEvent.values.length));
    });

    test('her alt anahtar yalnız kendi kategorisini susturur', () async {
      final toggles = <SoundCategory, SoundPrefs>{
        SoundCategory.correct: const SoundPrefs(sfxCorrect: false),
        SoundCategory.wrong: const SoundPrefs(sfxWrong: false),
        SoundCategory.tap: const SoundPrefs(sfxTap: false),
        SoundCategory.streak: const SoundPrefs(sfxStreak: false),
        SoundCategory.badge: const SoundPrefs(sfxBadge: false),
        SoundCategory.roundEnd: const SoundPrefs(sfxRoundEnd: false),
      };
      for (final entry in toggles.entries) {
        final rig = _Rig(prefs: entry.value);
        await rig.service.preload();
        for (final event in SoundEvent.values) {
          rig.service.play(event);
          rig.advance(1000);
        }
        final played = rig.engine.voices.map((v) => v.sound.key).toSet();
        for (final event in SoundEvent.values) {
          final defaultAudible = SoundRules.effectAudible(
            const SoundPrefs(),
            event.category,
          );
          final expected = event.category == entry.key
              ? !defaultAudible // alt anahtar tersine çevrildi
              : defaultAudible;
          expect(
            played.contains(_effectKey(event)),
            expected,
            reason: '${entry.key.name} değişince ${event.name}',
          );
        }
      }
    });

    test('efekt ana anahtarı kapalıyken hiçbir efekt çalmaz', () async {
      final rig = _Rig(prefs: const SoundPrefs(sfxEnabled: false));
      await rig.service.preload();
      for (final event in SoundEvent.values) {
        rig.service.play(event);
        rig.advance(1000);
      }
      expect(rig.engine.voices, isEmpty);
    });

    test(
      'susturma tercihleri korur: açılınca aynı alt anahtarlar geçerli',
      () async {
        const prefs = SoundPrefs(
          sfxTap: true,
          sfxCorrect: false,
          sfxVolume: 65,
          background: BackgroundSound.nature,
          backgroundVolume: 50,
        );
        final rig = _Rig(prefs: prefs);
        await rig.service.preload();
        rig.service.startBackground();
        expect(rig.loop!.isActive, isTrue);

        rig.service.apply(prefs.copyWith(muted: true));
        rig.service.play(SoundEvent.buttonTap);
        rig.service.play(SoundEvent.start);
        expect(rig.engine.voicesOf(_effectKey(SoundEvent.buttonTap)), isEmpty);
        expect(rig.engine.voicesOf(_effectKey(SoundEvent.start)), isEmpty);
        expect(rig.loop!.isActive, isFalse, reason: 'arka plan da susar');

        rig.advance(500);
        // Turdaki "Sesleri kapat" düğmesi geri açılınca arka plan da döner.
        rig.service.apply(prefs.copyWith(muted: false));
        rig.service.play(SoundEvent.buttonTap); // alt anahtar korundu: açık
        rig.service.play(SoundEvent.correct); // alt anahtar korundu: kapalı
        rig.service.play(SoundEvent.start);
        expect(
          rig.engine.voicesOf(_effectKey(SoundEvent.buttonTap)),
          hasLength(1),
        );
        expect(rig.engine.voicesOf(_effectKey(SoundEvent.correct)), isEmpty);
        expect(rig.engine.voicesOf(_effectKey(SoundEvent.start)), hasLength(1));
        expect(
          rig.engine.voicesOf(_effectKey(SoundEvent.start)).single.volume,
          closeTo(0.65, 1e-9),
        );
        expect(rig.loop!.isActive, isTrue);
        expect(rig.loop!.volume, closeTo(0.5 * 0.12589254117941673, 1e-9));
      },
    );

    test('susturma süren geri bildirim sesini keser', () async {
      final rig = _Rig();
      await rig.service.preload();
      rig.service.play(SoundEvent.correct);
      final voice = rig.engine.voices.single;
      rig.service.apply(const SoundPrefs(muted: true));
      expect(voice.stopped, isTrue);
    });
  });

  group('sıklık sınırı ve tek geri bildirim kanalı', () {
    test('aynı efekt 80 ms\'den kısa aralıkla tekrar çalmaz', () async {
      final rig = _Rig();
      await rig.service.preload();
      rig.service.play(SoundEvent.streakX2);
      rig.advance(79);
      rig.service.play(SoundEvent.streakX2);
      expect(rig.engine.voices, hasLength(1));
      rig.advance(1); // toplam 80 ms
      rig.service.play(SoundEvent.streakX2);
      expect(rig.engine.voices, hasLength(2));
    });

    test('sınır olay başınadır: farklı efektler birlikte çalar', () async {
      final rig = _Rig();
      await rig.service.preload();
      rig.service.play(SoundEvent.streakX2);
      rig.service.play(SoundEvent.start);
      rig.service.play(SoundEvent.barFilled);
      expect(rig.engine.voices, hasLength(3));
    });

    test('engellenen çağrı sayacı sıfırlamaz', () async {
      final rig = _Rig();
      await rig.service.preload();
      rig.service.play(SoundEvent.countdownTick);
      rig.advance(50);
      rig.service.play(SoundEvent.countdownTick); // engellenir
      rig.advance(40); // ilk çalıştan 90 ms
      rig.service.play(SoundEvent.countdownTick);
      expect(rig.engine.voices, hasLength(2));
    });

    test(
      'doğru, yanlış ve süre doldu tek kanaldan çalar: yenisi öncekini keser',
      () async {
        final rig = _Rig();
        await rig.service.preload();
        rig.service.play(SoundEvent.correct);
        rig.advance(30);
        rig.service.play(SoundEvent.wrong);
        final correct = rig.engine
            .voicesOf(_effectKey(SoundEvent.correct))
            .single;
        final wrong = rig.engine.voicesOf(_effectKey(SoundEvent.wrong)).single;
        expect(correct.stopped, isTrue);
        expect(wrong.isActive, isTrue);
        rig.advance(30);
        rig.service.play(SoundEvent.timeUp);
        expect(wrong.stopped, isTrue);
        expect(
          rig.engine.voicesOf(_effectKey(SoundEvent.timeUp)).single.isActive,
          isTrue,
        );
        expect(rig.engine.activeVoices, hasLength(1));
      },
    );

    test('doğru, seri ve damla sırayla çalar', () async {
      final rig = _Rig();
      await rig.service.preload();
      List<String> played() => [
        for (final v in rig.engine.voices) v.sound.key.split('/').last,
      ];
      rig.service.play(SoundEvent.correct);
      rig.service.play(SoundEvent.streakX3);
      rig.service.play(SoundEvent.bonusDropLanded);
      expect(played(), ['correct.wav']);
      rig.advance(339);
      expect(played(), ['correct.wav']);
      rig.advance(1);
      expect(played(), ['correct.wav', 'streak_x3.wav']);
      rig.advance(340);
      expect(played().last, 'bonus_drop_landed.wav');
      // Anı geçmiş olay beklemez.
      rig.advance(500);
      rig.service.play(SoundEvent.starLit);
      expect(played().last, 'star_lit.wav');
    });

    test('doğru sesi kapalıysa seri beklemeden çalar', () async {
      final rig = _Rig(prefs: const SoundPrefs(sfxCorrect: false));
      await rig.service.preload();
      rig.service.play(SoundEvent.correct);
      rig.service.play(SoundEvent.streakX2);
      expect(rig.engine.voices, hasLength(1));
    });

    test('bekleyen sesler yeni sonuçta, susturmada, arka plana gidince ve '
        'kapanışta düşer', () async {
      final cancels = <void Function(EngineAudioService)>[
        (s) => s.play(SoundEvent.wrong),
        (s) => s.apply(const SoundPrefs(muted: true)),
        (s) => s.apply(const SoundPrefs(sfxStreak: false)),
        (s) => s.onLifecycle(AppLifecycleState.paused),
        (s) => s.dispose(),
      ];
      for (final cancel in cancels) {
        final rig = _Rig();
        await rig.service.preload();
        rig.service.play(SoundEvent.correct);
        rig.service.play(SoundEvent.streakX4);
        cancel(rig.service);
        await _settle();
        rig.advance(1000);
        expect(rig.engine.voicesOf(_effectKey(SoundEvent.streakX4)), isEmpty);
      }
    });

    test('şık tıkı sonuç sesiyle birlikte duyulmaz; sonuç sesi kapalıysa '
        'kalır', () async {
      final rig = _Rig(prefs: const SoundPrefs(sfxWrong: false));
      await rig.service.preload();
      rig.service.play(SoundEvent.answerSelect);
      rig.service.play(SoundEvent.wrong);
      expect(rig.engine.voices.single.isActive, isTrue);
      rig.advance(1000);
      rig.service.play(SoundEvent.answerSelect);
      rig.service.play(SoundEvent.correct);
      expect(rig.engine.voices[1].stopped, isTrue);
      expect(rig.engine.voices[2].isActive, isTrue);
    });

    test('aynı ana düşen kutlamalardan en önemlisi duyulur', () async {
      final rig = _Rig();
      await rig.service.preload();
      rig.service.play(SoundEvent.starLit);
      final star = rig.engine.voices.single;
      rig.service.play(SoundEvent.barFilled);
      expect(star.isActive, isFalse);
      rig.service.play(SoundEvent.bonusDropLanded);
      expect(rig.engine.voices, hasLength(2));
      rig.advance(300);
      rig.service.play(SoundEvent.bonusDropLanded);
      expect(rig.engine.voices, hasLength(3));
    });
  });

  group('arka plan sesi', () {
    test('tur başlayınca yumuşak girişle, kayıtlı düzeyde çalar', () async {
      final rig = _Rig(
        prefs: const SoundPrefs(background: BackgroundSound.nature),
      );
      await rig.service.preload();
      expect(rig.loop, isNull, reason: 'tur başlamadan çalmaz');
      rig.service.startBackground();
      final loop = rig.loop!;
      expect(loop.sound.key, _loopKey(BackgroundMode.nature));
      expect(loop.fadeIn, EngineAudioService.backgroundFadeIn);
      expect(loop.volume, closeTo(0.35 * 0.12589254117941673, 1e-9));
      expect(rig.engine.streamedKeys, contains(loop.sound.key));
      expect(
        rig.engine.streamedKeys.where(
          (k) => k.endsWith('.wav') && !k.contains('background'),
        ),
        isEmpty,
        reason: 'efektler akıtılmaz',
      );
    });

    test('mp3 yoksa wav denenir; ikisi de yoksa tek uyarı', () async {
      final nature = _assets.loopKeys(BackgroundMode.nature);
      final rig = _Rig(
        prefs: const SoundPrefs(background: BackgroundSound.nature),
        missing: {nature.first},
      );
      await rig.service.preload();
      rig.service.startBackground();
      expect(rig.loop!.sound.key, nature.last);
      expect(rig.warnings, isEmpty);

      final none = _Rig(
        prefs: const SoundPrefs(background: BackgroundSound.nature),
        missing: nature.toSet(),
      );
      await none.service.preload();
      none.service.startBackground();
      none.service.startBackground();
      await _settle();
      expect(none.loop, isNull);
      expect(none.warnings, hasLength(1));
    });

    test('kapalı, susturulmuş ya da ekran okuyucu açıkken çalmaz', () async {
      final off = _Rig();
      await off.service.preload();
      off.service.startBackground();
      expect(off.loop, isNull);

      final muted = _Rig(
        prefs: const SoundPrefs(
          muted: true,
          background: BackgroundSound.nature,
        ),
      );
      await muted.service.preload();
      muted.service.startBackground();
      expect(muted.loop, isNull);

      final reader = _Rig(
        prefs: const SoundPrefs(background: BackgroundSound.nature),
      );
      await reader.service.preload();
      reader.service.startBackground(screenReader: true);
      expect(reader.loop, isNull);
    });

    test('stopBackground yavaşça kısarak durdurur', () async {
      final rig = _Rig(
        prefs: const SoundPrefs(background: BackgroundSound.nature),
      );
      await rig.service.preload();
      rig.service.startBackground();
      rig.service.stopBackground(fade: const Duration(seconds: 2));
      expect(rig.loop!.fadeOutDuration, const Duration(seconds: 2));
      // Yeniden başlatılırsa yeni örnek açılır.
      rig.service.startBackground();
      expect(rig.engine.voices.where((v) => v.looping), hasLength(2));
    });

    test('metin okuma sırasında belirgin kısılır, bitince döner', () async {
      final rig = _Rig(
        prefs: const SoundPrefs(background: BackgroundSound.nature),
      );
      await rig.service.preload();
      rig.service.startBackground();
      final normal = rig.loop!.volume;
      rig.service.duck(true);
      expect(
        rig.loop!.volume,
        closeTo(normal * EngineAudioService.duckFactor, 1e-12),
      );
      expect(EngineAudioService.duckFactor, lessThanOrEqualTo(0.3));
      rig.service.duck(false);
      expect(rig.loop!.volume, closeTo(normal, 1e-12));
      expect(rig.engine.voices.where((v) => v.looping), hasLength(1));
    });

    test('kip değişince eski döngü söner, yenisi başlar', () async {
      final rig = _Rig(
        prefs: const SoundPrefs(background: BackgroundSound.nature),
      );
      await rig.service.preload();
      rig.service.startBackground();
      final first = rig.loop!;
      await rig.service.setBackground(BackgroundMode.softTone);
      await _settle();
      expect(first.fadeOutDuration, isNotNull);
      expect(rig.loop!.sound.key, _loopKey(BackgroundMode.softTone));
      await rig.service.setBackground(BackgroundMode.off);
      expect(rig.loop!.fadeOutDuration, isNotNull);
    });

    test('tur sürerken kip kapalıdan açılırsa başlar', () async {
      final rig = _Rig();
      await rig.service.preload();
      rig.service.startBackground();
      expect(rig.loop, isNull);
      rig.service.apply(const SoundPrefs(background: BackgroundSound.softTone));
      await _settle();
      expect(rig.loop!.sound.key, _loopKey(BackgroundMode.softTone));
    });
  });

  group('yaşam döngüsü', () {
    Future<_Rig> running() async {
      final rig = _Rig(
        prefs: const SoundPrefs(background: BackgroundSound.nature),
      );
      await rig.service.preload();
      rig.service.startBackground();
      return rig;
    }

    test(
      'inactive kısar, resumed eski düzeye döndürür (ses durmamıştı)',
      () async {
        final rig = await running();
        final normal = rig.loop!.volume;
        rig.service.onLifecycle(AppLifecycleState.inactive);
        expect(
          rig.loop!.volume,
          closeTo(normal * EngineAudioService.dimFactor, 1e-12),
        );
        expect(rig.loop!.isActive, isTrue);
        rig.service.onLifecycle(AppLifecycleState.resumed);
        expect(rig.loop!.volume, closeTo(normal, 1e-12));
        expect(rig.engine.voices.where((v) => v.looping), hasLength(1));
      },
    );

    test(
      'hidden ve paused durdurur; resumed kendiliğinden başlatmaz',
      () async {
        for (final state in [
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ]) {
          final rig = await running();
          rig.service.onLifecycle(AppLifecycleState.inactive);
          rig.service.onLifecycle(state);
          expect(rig.loop!.fadeOutDuration, isNotNull, reason: state.name);
          rig.service.onLifecycle(AppLifecycleState.resumed);
          expect(
            rig.engine.voices.where((v) => v.looping),
            hasLength(1),
            reason: '${state.name} sonrası resumed yeni döngü açmamalı',
          );
          expect(rig.engine.activeVoices, isEmpty);
          // Tur sürerken denetleyici yeniden başlatır.
          rig.service.startBackground();
          expect(rig.engine.activeVoices, hasLength(1));
          expect(rig.engine.voices.where((v) => v.looping), hasLength(2));
        }
      },
    );

    test('arka plana giderken süren geri bildirim sesi de kesilir', () async {
      final rig = await running();
      rig.service.play(SoundEvent.correct);
      final voice = rig.engine.voicesOf(_effectKey(SoundEvent.correct)).single;
      rig.service.onLifecycle(AppLifecycleState.paused);
      expect(voice.stopped, isTrue);
    });
  });

  group('kesinti ve kulaklık', () {
    test(
      'kesinti arka planı durdurur; bitince kendiliğinden devam etmez',
      () async {
        final rig = _Rig(
          prefs: const SoundPrefs(background: BackgroundSound.nature),
        );
        await rig.service.preload();
        rig.service.startBackground();
        rig.service.play(SoundEvent.wrong);
        rig.session.beginInterruption();
        expect(rig.loop!.fadeOutDuration, isNotNull);
        expect(
          rig.engine.voicesOf(_effectKey(SoundEvent.wrong)).single.stopped,
          isTrue,
        );
        rig.session.endInterruption();
        await _settle();
        expect(rig.engine.voices.where((v) => v.looping), hasLength(1));
        expect(rig.engine.activeVoices, isEmpty);
        // Tur "Devam Et" ile sürünce denetleyici yeniden başlatır.
        rig.service.startBackground();
        expect(rig.engine.activeVoices, hasLength(1));
      },
    );

    test(
      'kulaklık çıkarılınca arka plan durur ve kendiliğinden başlamaz',
      () async {
        final rig = _Rig(
          prefs: const SoundPrefs(background: BackgroundSound.softTone),
        );
        await rig.service.preload();
        rig.service.startBackground();
        rig.session.unplugHeadphones();
        expect(rig.loop!.fadeOutDuration, isNotNull);
        // Çıkarılmadan sonra gelen ayar güncellemeleri de başlatmaz.
        rig.service.apply(
          const SoundPrefs(
            background: BackgroundSound.softTone,
            backgroundVolume: 60,
          ),
        );
        rig.service.duck(true);
        rig.service.duck(false);
        await _settle();
        expect(rig.engine.activeVoices, isEmpty);
        expect(rig.engine.voices.where((v) => v.looping), hasLength(1));
      },
    );

    test('dispose sonrası oturum olayları işlenmez', () async {
      final rig = _Rig(
        prefs: const SoundPrefs(background: BackgroundSound.nature),
      );
      await rig.service.preload();
      await rig.service.dispose();
      expect(() => rig.session.beginInterruption(), returnsNormally);
      expect(() => rig.session.unplugHeadphones(), returnsNormally);
    });
  });

  group('enstrümansız alternatif mekanizması', () {
    test('varsayılan tablo boş ve normal dosya çalar', () async {
      expect(SoundAssets.instrumentFreeStems, isEmpty);
      final rig = _Rig(prefs: const SoundPrefs(instrumentFree: true));
      await rig.service.preload();
      rig.service.play(SoundEvent.roundEnd);
      expect(
        rig.engine.voices.single.sound.key,
        _effectKey(SoundEvent.roundEnd),
      );
      expect(rig.warnings, isEmpty);
    });

    test('alternatif tanımlıysa yalnız mod açıkken seçilir', () async {
      const assets = SoundAssets(
        instrumentFreeAlternatives: {SoundEvent.roundEnd: 'round_end_voice'},
      );
      final off = _Rig(assets: assets);
      await off.service.preload();
      off.service.play(SoundEvent.roundEnd);
      expect(
        off.engine.voices.single.sound.key,
        assets.effectKey(SoundEvent.roundEnd),
      );

      final on = _Rig(
        assets: assets,
        prefs: const SoundPrefs(instrumentFree: true),
      );
      await on.service.preload();
      on.service.play(SoundEvent.roundEnd);
      expect(
        on.engine.voices.single.sound.key,
        endsWith('round_end_voice.wav'),
      );
      on.advance(200);
      on.service.play(SoundEvent.correct);
      expect(
        on.engine.voices.last.sound.key,
        assets.effectKey(SoundEvent.correct),
      );
    });

    test('alternatif dosya yoksa tek uyarı ve normal dosya', () async {
      const assets = SoundAssets(
        instrumentFreeAlternatives: {SoundEvent.roundEnd: 'round_end_voice'},
      );
      final rig = _Rig(
        assets: assets,
        prefs: const SoundPrefs(instrumentFree: true),
        missing: {'${assets.basePath}/round_end_voice.wav'},
      );
      await rig.service.preload();
      rig.service.play(SoundEvent.roundEnd);
      rig.advance(200);
      rig.service.play(SoundEvent.roundEnd);
      expect(rig.engine.voices.map((v) => v.sound.key).toSet(), {
        assets.effectKey(SoundEvent.roundEnd),
      });
      expect(rig.warnings, hasLength(1));
    });
  });

  group('dispose', () {
    test(
      'her şeyi durdurur, motoru kapatır ve ikinci dispose zararsızdır',
      () async {
        final rig = _Rig(
          prefs: const SoundPrefs(background: BackgroundSound.nature),
        );
        await rig.service.preload();
        rig.service.startBackground();
        rig.service.play(SoundEvent.correct);
        await rig.service.dispose();
        await rig.service.dispose();
        expect(rig.engine.activeVoices, isEmpty);
        expect(rig.engine.isDisposed, isTrue);
        rig.advance(500);
        rig.service.play(SoundEvent.start);
        rig.service.startBackground();
        rig.service.apply(const SoundPrefs());
        expect(rig.engine.voicesOf(_effectKey(SoundEvent.start)), isEmpty);
      },
    );

    test('preload sürerken dispose çökmez', () async {
      final rig = _Rig();
      final preload = rig.service.preload();
      await rig.service.dispose();
      await preload;
      expect(rig.engine.isDisposed, isTrue);
    });
  });
}
