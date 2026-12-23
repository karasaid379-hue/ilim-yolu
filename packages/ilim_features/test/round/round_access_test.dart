/// Yarışma denetleyicisi: ses, sesli okuma ve erişilebilirlik (A6 Parça 5a).
///
/// Sahte monotonik saat, kayıt eden ses/titreşim/duyurucu ve elle yönetilen
/// sesli okuyucu kullanılır; gerçek bekleme ve eklenti yoktur. İki koşul
/// ayrı sınanır: otomatik okuma tercihi (ekran okuyucu KAPALI) ve ekran
/// okuyucu yardımı (süresiz okuma evresi, "Hazırım", "Sonraki soru").
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleState, Locale;

import '../support/fakes.dart';
import '../support/round_support.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('tr'));

/// `speak` hata veren okuyucu.
final class _FailingReader implements QuestionReadAloud {
  _FailingReader({this.synchronous = false});

  /// Hata `speak` çağrısında hemen mi (içindeki `Future` değil) fırlatılır.
  final bool synchronous;

  int speakCalls = 0;

  @override
  String get id => 'failing';

  @override
  Future<ReadAloudCapabilities> capabilities() async => ReadAloudCapabilities(
    available: true,
    onDevice: true,
    locales: const [readAloudLocaleTr],
  );

  @override
  Future<ReadAloudResult> speak(
    String text, {
    required String locale,
    Duration maxDuration = QuestionReadAloud.maxSpeakDuration,
  }) {
    speakCalls++;
    if (synchronous) throw StateError('sahte TTS hatası');
    return Future<ReadAloudResult>.error(StateError('sahte TTS hatası'));
  }

  @override
  Future<void> stop() async {}
}

/// Geri sayımı bitirir (okuma evresi varsa orada durur).
void _toReading(RoundRig rig) => rig.enterReading();

/// Ekran okuyucu turunda bir adım: cevap evresine gir, cevapla, damla bara
/// insin ve "Sonraki soru"ya dokun (geri bildirim kendiliğinden geçmez).
void _playScreenReader(RoundRig rig, PlayStep step) {
  rig.enterAsking();
  switch (step.result) {
    case 'correct':
      rig.correctAt(step.ms!);
    case 'wrong':
      rig.wrongAt(step.ms!);
    default:
      rig.expire();
  }
  rig
    ..landDrop()
    ..controller.advance();
}

void main() {
  group('otomatik okuma tercihi (ekran okuyucu kapalı)', () {
    test('11+ yaşta tercih kapalıyken (varsayılan) okuma evresi ve otomatik '
        'okuma yok; elle okuma düğmesi var', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(readAloud: reader);
      await rig.open();
      _toReading(rig);
      await rig.settle();

      expect(rig.state.readAloudAvailable, isTrue);
      expect(rig.state.hasReadingPhase, isFalse);
      expect(rig.state.phase, RoundPhase.asking);
      expect(reader.speakCalls, isEmpty);

      // Otomatik okumayı kapatmış biri de soruyu dilediği an dinleyebilir.
      rig.controller.speakQuestion();
      expect(reader.speakCalls, hasLength(1));
      expect(rig.state.speaking, isTrue);
    });

    test('cevap evresinde tekrar dinlemek süreyi durdurmaz', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(readAloud: reader);
      await rig.open();
      rig.enterAsking();
      rig.controller.speakQuestion();
      expect(rig.state.speaking, isTrue);

      rig.expire();
      expect(rig.state.result, AnswerResult.timeout);
      expect(rig.state.phase, RoundPhase.feedback);
      // Cevap sonuçlanınca okuma da kesilir.
      expect(rig.state.speaking, isFalse);
    });

    test('okuma sürerken cevap evresi işlemeye devam eder; okuma bitişi '
        'evreyi değiştirmez', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(readAloud: reader);
      await rig.open();
      rig.enterAsking();
      rig.controller.speakQuestion();
      rig.pass(4000);
      expect(rig.controller.timer.value.secondsLeft, 6);
      reader.finish();
      await rig.settle();
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.controller.timer.value.secondsLeft, 6);
      expect(rig.state.spoken, isTrue);
      expect(rig.state.speaking, isFalse);
    });

    test('Fidan (5 yaş): tercih belirtilmediyse otomatik okuma açık; okuma '
        'metni soru ve "1. şık: …" kalıbıyla şıklardır', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(age: 5, readAloud: reader);
      await rig.open();
      _toReading(rig);
      await rig.settle();

      expect(rig.state.phase, RoundPhase.reading);
      expect(reader.speakCalls, hasLength(1));
      final lines = reader.speakCalls.single.text.split('\n');
      final question = rig.question;
      expect(lines.first, question.text);
      expect(lines, hasLength(1 + question.choices.length));
      for (var i = 0; i < question.choices.length; i++) {
        expect(lines[i + 1], '${i + 1}. şık: ${question.choices[i]}');
      }
      expect(rig.state.speaking, isTrue);
    });

    test('Fidan: otomatik okuma kapatılınca kalıcı; okuma evresi (yaş kuralı) '
        'kalır, otomatik okuma gitmez', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(
        age: 5,
        readAloud: reader,
        sound: const SoundPrefs(readAloud: false),
      );
      await rig.open();
      expect(rig.container.read(effectiveReadAloudProvider), isFalse);
      _toReading(rig);
      await rig.settle();
      expect(rig.state.phase, RoundPhase.reading);
      expect(reader.speakCalls, isEmpty);
    });

    test(
      'tercih yazılınca kalıcıdır ve yaş varsayılanını geçersiz kılar',
      () async {
        final rig = RoundRig(age: 5, readAloud: FakeQuestionReadAloud());
        expect(rig.container.read(effectiveReadAloudProvider), isTrue);
        await rig.container
            .read(soundPrefsProvider.notifier)
            .update((p) => p.copyWith(readAloud: false));
        expect(rig.container.read(effectiveReadAloudProvider), isFalse);
        final profiles =
            rig.container.read(profileRepositoryProvider) as FakeProfiles;
        expect(profiles.updates.last.sound.readAloud, isFalse);
        expect(
          (await profiles.byId(kuklaProfileId))!.sound.readAloud,
          isFalse,
          reason: 'depoya yazıldı',
        );
      },
    );

    test(
      '≤10 yaş + otomatik okuma kapalı: okuma evresi var, elle okuma bitince '
      'cevap evresi başlar',
      () async {
        final reader = FakeQuestionReadAloud(holdSpeaking: true);
        final rig = RoundRig(age: 9, readAloud: reader);
        await rig.open();
        _toReading(rig);
        await rig.settle();
        expect(rig.state.phase, RoundPhase.reading);
        expect(reader.speakCalls, isEmpty, reason: 'otomatik okuma kapalı');

        rig.controller.speakQuestion();
        expect(rig.state.speaking, isTrue);
        // Okuma sürerken formül süresi dolsa da evre sürer.
        rig.pass(10000);
        expect(rig.state.phase, RoundPhase.reading);

        reader.finish();
        await rig.settle();
        expect(rig.state.phase, RoundPhase.asking);
        expect(rig.state.speaking, isFalse);
      },
    );

    test('≤10 yaş: "Hazırım" süren elle okumayı keser ve cevap evresine '
        'geçirir', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(age: 9, readAloud: reader);
      await rig.open();
      _toReading(rig);
      rig.controller.speakQuestion();
      expect(reader.isSpeaking, isTrue);

      rig.controller.ready();
      await rig.settle();
      expect(rig.state.phase, RoundPhase.asking);
      expect(reader.isSpeaking, isFalse);
      expect(rig.state.speaking, isFalse);
    });

    test('"Okumayı durdur" okumayı keser, evreyi değiştirmez', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(age: 9, readAloud: reader);
      await rig.open();
      _toReading(rig);
      rig.controller.speakQuestion();
      rig.controller.stopReading();
      await rig.settle();
      expect(reader.isSpeaking, isFalse);
      expect(rig.state.speaking, isFalse);
      expect(rig.state.spoken, isTrue, reason: 'düğme "Tekrar dinle" olur');
      expect(rig.state.phase, RoundPhase.reading);
    });

    for (final synchronous in [false, true]) {
      test(
        'TTS hatası dışarı sızmaz; okuma evresi sürer ve "Hazırım" ile '
        'devam edilir (${synchronous ? 'eşzamanlı' : 'eşzamansız'})',
        () async {
          final reader = _FailingReader(synchronous: synchronous);
          final rig = RoundRig(age: 9, readAloud: reader);
          await rig.open();
          _toReading(rig);
          rig.controller.speakQuestion();
          await rig.settle();
          expect(reader.speakCalls, 1);
          expect(rig.state.speaking, isFalse);
          expect(rig.state.phase, RoundPhase.reading);
          expect(rig.audio.ducked, isFalse);

          rig.controller.ready();
          expect(rig.state.phase, RoundPhase.asking);
        },
      );
    }

    test(
      'okuma sürerken başka soruya geçilince önceki okuma iptal edilir',
      () async {
        final reader = FakeQuestionReadAloud(holdSpeaking: true);
        final rig = RoundRig(readAloud: reader);
        await rig.open();
        rig.enterAsking();
        rig.correctAt(500);
        expect(rig.state.phase, RoundPhase.feedback);
        rig.controller.speakQuestion(); // geri bildirimde "Tekrar dinle"
        expect(reader.isSpeaking, isTrue);

        rig.endFeedback();
        await rig.settle();
        expect(rig.state.questionIndex, 1);
        expect(reader.isSpeaking, isFalse);
        expect(rig.state.speaking, isFalse);
        expect(rig.state.spoken, isFalse, reason: 'yeni soru okunmadı');
      },
    );

    test('okuyucu yoksa düğme yok ve elle okuma bir şey yapmaz', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      expect(rig.state.readAloudAvailable, isFalse);
      rig.controller.speakQuestion();
      expect(rig.state.speaking, isFalse);
    });
  });

  group('okuma sonucu: okuma evresini yalnız doğal bitiş bitirir', () {
    for (final entry in {
      ReadAloudResult.cancelled: 'iptal',
      ReadAloudResult.failed: 'hata',
    }.entries) {
      test(
        '${entry.value}: okuma evresi sürer, "Hazırım" ile devam edilir',
        () async {
          final reader = FakeQuestionReadAloud(holdSpeaking: true);
          final rig = RoundRig(age: 5, readAloud: reader);
          await rig.open();
          _toReading(rig);
          await rig.settle();
          expect(rig.state.speaking, isTrue);

          reader.finish(entry.key);
          await rig.settle();
          expect(rig.state.speaking, isFalse);
          expect(rig.audio.ducked, isFalse);
          expect(
            rig.state.phase,
            RoundPhase.reading,
            reason: 'cevap süresi yok',
          );

          rig.controller.ready();
          expect(rig.state.phase, RoundPhase.asking);
        },
      );
    }

    test('doğal bitiş: cevap evresi başlar', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(age: 5, readAloud: reader);
      await rig.open();
      _toReading(rig);
      await rig.settle();
      reader.finish();
      await rig.settle();
      expect(rig.state.phase, RoundPhase.asking);
    });
  });

  group('gerçek okuyucu (FlutterTtsQuestionReadAloud) + denetleyici', () {
    const offlineVoice = TtsVoice(
      name: 'tr-tr-x-yerel',
      locale: 'tr-TR',
      networkRequired: false,
    );

    ({FakeTtsPort tts, FakeAudioSessionManager session, RoundRig rig}) build() {
      final tts = FakeTtsPort()
        ..availableVoices = const [offlineVoice]
        ..autoComplete = false;
      final session = FakeAudioSessionManager();
      final reader = FlutterTtsQuestionReadAloud(tts: tts, session: session);
      addTearDown(reader.dispose);
      return (
        tts: tts,
        session: session,
        rig: RoundRig(age: 5, readAloud: reader),
      );
    }

    /// Okuma sürdükçe parçaları doğal bitirir (sahte okuyucu otomatik
    /// bitirmez).
    Future<void> finishNaturally(FakeTtsPort tts, RoundRig rig) async {
      for (var i = 0; i < 12 && rig.state.speaking; i++) {
        tts.complete();
        await rig.settle();
      }
    }

    test('doğal bitiş: cevap evresi başlar', () async {
      final (:tts, session: _, :rig) = build();
      await rig.open();
      _toReading(rig);
      await rig.settle();
      expect(rig.state.speaking, isTrue);
      expect(tts.spoken, [rig.question.text]);

      await finishNaturally(tts, rig);
      expect(tts.spoken, hasLength(1 + rig.question.choices.length));
      expect(rig.state.phase, RoundPhase.asking);
    });

    test('TTS motoru hata verirse okuma evresi kendiliğinden bitmez', () async {
      final (:tts, session: _, :rig) = build();
      await rig.open();
      _toReading(rig);
      await rig.settle();
      expect(rig.state.speaking, isTrue);

      tts.fail('motor hatası');
      await rig.settle();
      expect(rig.state.speaking, isFalse);
      expect(rig.state.phase, RoundPhase.reading);
      expect(rig.audio.ducked, isFalse);
      rig.controller.ready();
      expect(rig.state.phase, RoundPhase.asking);
    });

    test('dil ayarlanamazsa (setLanguage hatası) evre sürer', () async {
      final (:tts, session: _, :rig) = build();
      tts.setLanguageError = StateError('dil yok');
      await rig.open();
      _toReading(rig);
      await rig.settle();
      expect(rig.state.speaking, isFalse);
      expect(rig.state.phase, RoundPhase.reading);
      expect(tts.spoken, isEmpty);
    });

    test('ses kesintisi okumayı durdurur; evre kendiliğinden bitmez', () async {
      final (:tts, :session, :rig) = build();
      await rig.open();
      _toReading(rig);
      await rig.settle();
      expect(rig.state.speaking, isTrue);

      session.beginInterruption();
      await rig.settle();
      expect(rig.state.speaking, isFalse);
      expect(rig.state.phase, RoundPhase.reading);
      session.endInterruption();
      await rig.settle();
      expect(rig.state.phase, RoundPhase.reading, reason: 'devam etmez');
    });

    test(
      'kulaklık çıkarılınca okuma durur; evre kendiliğinden bitmez',
      () async {
        final (:tts, :session, :rig) = build();
        await rig.open();
        _toReading(rig);
        await rig.settle();
        expect(rig.state.speaking, isTrue);

        session.unplugHeadphones();
        await rig.settle();
        expect(rig.state.speaking, isFalse);
        expect(rig.state.phase, RoundPhase.reading);
        expect(tts.spoken, hasLength(1));
      },
    );

    test('geri bildirimde "Tekrar dinle", sonraki soruda otomatik okuma: eski '
        'okumanın GEÇ iptali yeni okumayı bitirmez', () async {
      final (:tts, session: _, :rig) = build();
      await rig.open();
      _toReading(rig);
      await rig.settle();
      rig.controller.ready(); // 1. soruda okuma kesilir, cevap evresi
      rig.correctAt(500);
      expect(rig.state.phase, RoundPhase.feedback);
      rig.landDrop();

      rig.controller.speakQuestion(); // "Tekrar dinle"
      await rig.settle();
      expect(rig.state.speaking, isTrue);
      final spokenBefore = tts.spoken.length;

      // Eklentinin olayları (iptal ve başlama) sırayla ama GEÇ gelir.
      tts.deferEvents = true;
      rig.endFeedback(); // sonraki soru: durdur + hemen yeni okuma
      await rig.settle();
      expect(rig.state.questionIndex, 1);
      expect(rig.state.phase, RoundPhase.reading);
      expect(rig.state.speaking, isTrue);
      expect(tts.spoken.length, spokenBefore + 1, reason: 'yeni soru okunuyor');

      tts.flushEvents(); // eski okumanın iptali, sonra yeni okumanın başlaması
      await rig.settle();
      expect(
        rig.state.speaking,
        isTrue,
        reason: 'geç iptal yeni okumayı bitirmez',
      );
      expect(rig.state.phase, RoundPhase.reading);

      tts.deferEvents = false;
      await finishNaturally(tts, rig);
      expect(tts.spoken.skip(spokenBefore), [
        rig.question.text,
        ...[
          for (var i = 0; i < rig.question.choices.length; i++)
            _l10n.roundSpeechChoice(i + 1, rig.question.choices[i]),
        ],
      ], reason: 'soru ve bütün şıklar okundu');
      expect(rig.state.phase, RoundPhase.asking);
    });
  });

  group('kısma (duck)', () {
    test('okuma başlarken arka plan kısılır, bitince normale döner', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(age: 9, readAloud: reader);
      await rig.open();
      _toReading(rig);
      expect(rig.audio.ducked, isFalse);

      rig.controller.speakQuestion();
      expect(rig.audio.ducked, isTrue);
      reader.finish();
      await rig.settle();
      expect(rig.audio.ducked, isFalse);
    });

    test(
      '"Okumayı durdur", "Hazırım" ve ekranın kapanması kısmayı kaldırır',
      () async {
        final reader = FakeQuestionReadAloud(holdSpeaking: true);
        final rig = RoundRig(age: 9, readAloud: reader);
        await rig.open();
        _toReading(rig);
        rig.controller.speakQuestion();
        rig.controller.stopReading();
        expect(rig.audio.ducked, isFalse);

        rig.controller.speakQuestion();
        expect(rig.audio.ducked, isTrue);
        rig.controller.ready();
        expect(rig.audio.ducked, isFalse);

        rig.controller.speakQuestion();
        expect(rig.audio.ducked, isTrue);
        await rig.closeScreen();
        expect(rig.audio.ducked, isFalse);
      },
    );

    test('yeniden okuma kısmayı kesmez (iki okuma üst üste binmez)', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(age: 9, readAloud: reader);
      await rig.open();
      _toReading(rig);
      rig.controller.speakQuestion();
      rig.controller.speakQuestion();
      expect(reader.speakCalls, hasLength(2));
      expect(rig.audio.ducked, isTrue);
      reader.finish();
      await rig.settle();
      expect(rig.audio.ducked, isFalse);
    });
  });

  group('ekran okuyucu yardımı', () {
    test('motora yardım verilir: okuma evresi süresizdir, otomatik okuma '
        'yoktur (tercih açık olsa da)', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(
        readAloud: reader,
        screenReader: true,
        sound: const SoundPrefs(readAloud: true),
      );
      await rig.open();
      _toReading(rig);
      await rig.settle();

      expect(rig.state.screenReader, isTrue);
      expect(rig.state.hasReadingPhase, isTrue);
      expect(rig.state.phase, RoundPhase.reading);
      expect(reader.speakCalls, isEmpty, reason: 'otomatik TTS kapalı');
      // Süresiz: dakikalar geçse de evre kendiliğinden bitmez.
      rig.pass(5 * 60 * 1000);
      expect(rig.state.phase, RoundPhase.reading);
      // Okuma evresinde süre barı beslenmez (motorun evre süresi yok).
      expect(rig.controller.readingRemaining.value, 1.0);
    });

    test('cevap modu değişmez: klasik tur süreli kalır, "Hazırım" cevap '
        'süresini başlatır', () async {
      final rig = RoundRig(screenReader: true);
      await rig.open();
      _toReading(rig);
      expect(rig.state.timed, isTrue);
      rig.pass(60000);
      rig.controller.ready();
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.controller.timer.value.secondsLeft, 10);
      rig.pass(4000);
      expect(rig.controller.timer.value.secondsLeft, 6);
      rig.expire();
      expect(rig.state.result, AnswerResult.timeout);
    });

    test('elle okuma var; okuma bitişi okuma evresini bitirmez', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(readAloud: reader, screenReader: true);
      await rig.open();
      _toReading(rig);
      expect(rig.state.readAloudAvailable, isTrue);

      rig.controller.speakQuestion();
      expect(reader.speakCalls, hasLength(1));
      reader.finish();
      await rig.settle();
      expect(rig.state.phase, RoundPhase.reading, reason: 'yalnız "Hazırım"');
      rig.controller.ready();
      expect(rig.state.phase, RoundPhase.asking);
    });

    test('tek bayrak: readAloudButtonWithScreenReader kapalıyken ekran okuyucu '
        'açıkken uygulama TTS\'i tamamen devre dışıdır', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(
        readAloud: reader,
        screenReader: true,
        readAloudButtonWithScreenReaderFlag: false,
        sound: const SoundPrefs(readAloud: true),
      );
      await rig.open();
      _toReading(rig);
      expect(rig.state.readAloudAvailable, isFalse);
      rig.controller.speakQuestion();
      expect(reader.speakCalls, isEmpty);

      // Ekran okuyucu kapalıyken bayrak etkisizdir.
      final other = RoundRig(
        readAloud: FakeQuestionReadAloud(),
        readAloudButtonWithScreenReaderFlag: false,
      );
      await other.open();
      expect(other.state.readAloudAvailable, isTrue);
    });

    test('klasik tur puanlanır ve kaydedilir; ekran okuyucu puanı ve '
        'kayıttaki modu değiştirmez', () async {
      final normal = RoundRig();
      await normal.open();
      await normal.playAll(exampleC);

      final rig = RoundRig(screenReader: true);
      await rig.open();
      for (final step in exampleC) {
        _playScreenReader(rig, step);
      }
      await rig.settle();

      expect(rig.state.stage, RoundStage.finished);
      expect(rig.state.summary.totalScore, 1105);
      expect(rig.state.summary.totalScore, normal.state.summary.totalScore);
      final saved = rig.fakeRounds.saved.single;
      expect(saved.mode, QuizMode.classic);
      expect(saved.totalScore, normal.fakeRounds.saved.single.totalScore);
      expect(saved.answers, hasLength(10));
    });

    test('geri bildirimden sonra kendiliğinden geçiş yok; "Sonraki soru" '
        '(advance) ilerletir', () async {
      final rig = RoundRig(screenReader: true);
      await rig.open();
      rig.enterAsking();
      rig.correctAt(500);
      expect(rig.state.phase, RoundPhase.feedback);
      rig.pass(60000);
      expect(rig.state.phase, RoundPhase.feedback);
      expect(rig.state.questionIndex, 0);

      rig.controller.advance();
      expect(rig.state.questionIndex, 1);
      expect(rig.state.phase, RoundPhase.reading, reason: 'yeni soru okuması');
    });

    test(
      'advance cevap verilmeden soruyu atlamaz (okuma ve cevap evresi)',
      () async {
        final rig = RoundRig(screenReader: true);
        await rig.open();
        _toReading(rig);
        rig.controller.advance();
        expect(rig.state.questionIndex, 0);
        expect(rig.state.phase, RoundPhase.reading);

        rig.controller.ready();
        rig.controller.advance();
        expect(rig.state.questionIndex, 0);
        expect(rig.state.phase, RoundPhase.asking);
        expect(rig.state.outcome, isNull);
      },
    );

    test('hızlı çift dokunuşta yalnız bir soru ilerler', () async {
      final rig = RoundRig(screenReader: true);
      await rig.open();
      rig.enterAsking();
      rig.correctAt(500);
      rig.controller
        ..advance()
        ..advance();
      expect(rig.state.questionIndex, 1);
      expect(rig.state.phase, RoundPhase.reading);
      expect(rig.state.results, hasLength(1));
    });

    test('son sorudan sonra advance turu bitirir ve kaydeder', () async {
      final rig = RoundRig(screenReader: true, count: 3);
      await rig.open();
      for (var i = 0; i < 3; i++) {
        _playScreenReader(rig, const PlayStep.correct(500));
      }
      await rig.settle();
      expect(rig.state.stage, RoundStage.finished);
      expect(rig.state.saveStatus, RoundSaveStatus.saved);
      expect(rig.audio.backgroundRunning, isTrue);
    });

    test(
      'okuma evresi dakikalarca sürse de reading_ms 10 dakikaya kırpılır',
      () async {
        final rig = RoundRig(screenReader: true, count: 2);
        await rig.open();
        _toReading(rig);
        rig.pass(20 * 60 * 1000); // 20 dakika okuma
        rig.controller.ready();
        rig.correctAt(500);
        rig
          ..landDrop()
          ..controller.advance();
        _playScreenReader(rig, const PlayStep.correct(500));
        await rig.settle();

        final answers = rig.fakeRounds.saved.single.answers.toList();
        expect(answers.first.readingMs, RoundController.maxRecordedReadingMs);
        expect(answers.first.readingMs, 10 * 60 * 1000);
        expect(answers.last.readingMs, 0);
      },
    );

    test('ekran okuyucu kapalıyken de advance güvenlidir (geri bildirimi '
        'erken bitirir, cevapsız atlamaz)', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      rig.controller.advance();
      expect(rig.state.phase, RoundPhase.asking);
      rig.correctAt(500);
      rig.controller.advance();
      expect(rig.state.questionIndex, 1);
    });
  });

  group('duyurular', () {
    test('doğru: "Doğru, +N puan"', () async {
      final rig = RoundRig(screenReader: true);
      await rig.open();
      rig.enterAsking();
      rig.correctAt(500);
      final points = rig.state.outcome!.points;
      expect(rig.announcements, [_l10n.roundAnnounceCorrect(points)]);
      expect(rig.announcements.single, 'Doğru, +$points puan');
    });

    test('yanlış: "Yanlış. Doğru cevap: …" doğru şıkkı söyler', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      final correct = rig.question.choices[rig.correctChoice];
      rig.wrongAt(500);
      expect(rig.announcements, ['Yanlış. Doğru cevap: $correct']);
    });

    test('süre doldu: "Süre doldu. Doğru cevap: …"', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      final correct = rig.question.choices[rig.correctChoice];
      rig.expire();
      expect(rig.announcements, ['Süre doldu. Doğru cevap: $correct']);
    });

    test('her soruda bir duyuru; tur sonunda ya da cevapsızken yok', () async {
      final rig = RoundRig(count: 2);
      await rig.open();
      expect(rig.announcements, isEmpty);
      rig.play(const PlayStep.correct(500));
      rig.play(const PlayStep.wrong(500));
      expect(rig.announcements, hasLength(2));
      rig.pass(5000);
      expect(rig.announcements, hasLength(2));
    });
  });

  group('sesler ve titreşim', () {
    test('şık seçme ve düğme sesleri denetleyiciden gelir; çalıp '
        'çalmayacağına servis karar verir', () async {
      final rig = RoundRig(age: 9);
      await rig.open();
      _toReading(rig);
      rig.audio.clear();
      rig.controller.ready();
      expect(rig.audio.events, [SoundEvent.buttonTap]);

      rig.audio.clear();
      rig.correctAt(500);
      expect(rig.audio.events.first, SoundEvent.answerSelect);
      expect(rig.audio.events, contains(SoundEvent.correct));
      expect(
        SoundRules.effectAudible(
          const SoundPrefs(),
          SoundEvent.answerSelect.category,
        ),
        isTrue,
        reason: 'varsayılanda tık açık',
      );
    });

    test('cevap evresi dışındaki dokunuş şık tıkı çalmaz', () async {
      final rig = RoundRig(age: 9);
      await rig.open();
      _toReading(rig);
      rig.audio.clear();
      rig.controller.answer(0);
      expect(rig.audio.events, isEmpty);
    });

    test('titreşim tercihi kapalıyken titreşim yok, ses yine çalar', () async {
      final rig = RoundRig(sound: const SoundPrefs(haptics: false));
      await rig.open();
      rig.enterAsking();
      rig.haptic.clear();
      rig.correctAt(500);
      expect(rig.audio.events, contains(SoundEvent.correct));
      expect(rig.haptic.played, isEmpty);
    });

    test('"Sesleri kapat" titreşimi susturmaz', () async {
      final rig = RoundRig(sound: const SoundPrefs(muted: true));
      await rig.open();
      rig.enterAsking();
      rig.haptic.clear();
      rig.correctAt(500);
      expect(rig.haptic.played, [HapticKind.light]);
    });
  });

  group('arka plan sesi', () {
    test('tur başında (geri sayımla) başlar; ekran okuyucu bilgisi servise '
        'iletilir', () async {
      final rig = RoundRig();
      await rig.open();
      expect(rig.state.phase, RoundPhase.countdown);
      expect(rig.audio.backgroundRunning, isTrue);
      expect(rig.audio.lastScreenReader, isFalse);

      final sr = RoundRig(screenReader: true);
      await sr.open();
      expect(sr.audio.backgroundRunning, isTrue);
      expect(sr.audio.lastScreenReader, isTrue);
    });

    test('tur bitince ve çıkışta sürer (menülerde de çalar)', () async {
      final rig = RoundRig(count: 1);
      await rig.open();
      rig.play(const PlayStep.correct(500));
      await rig.settle();
      expect(rig.state.stage, RoundStage.finished);
      expect(rig.audio.backgroundRunning, isTrue);

      final exit = RoundRig();
      await exit.open();
      exit.controller
        ..requestExit()
        ..confirmExit();
      expect(exit.audio.backgroundRunning, isTrue);
    });

    test('ekran kapanınca sürer (menülerde de çalar)', () async {
      final rig = RoundRig();
      await rig.open();
      expect(rig.audio.backgroundRunning, isTrue);
      await rig.closeScreen();
      expect(rig.audio.backgroundRunning, isTrue);
    });

    test('hidden/paused sonrası durur; "Devam Et" yeniden başlatır', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      final starts = rig.audio.backgroundStartCount;

      rig.controller.lifecycleChanged(AppLifecycleState.inactive);
      rig.controller.lifecycleChanged(AppLifecycleState.hidden);
      rig.controller.lifecycleChanged(AppLifecycleState.paused);
      expect(rig.state.phase, RoundPhase.paused);
      expect(rig.audio.backgroundRunning, isFalse);

      // Geri dönüş ses başlatmaz: tur "Devam Et"i bekler.
      rig.controller.lifecycleChanged(AppLifecycleState.hidden);
      rig.controller.lifecycleChanged(AppLifecycleState.inactive);
      rig.controller.lifecycleChanged(AppLifecycleState.resumed);
      expect(rig.state.phase, RoundPhase.paused);
      expect(rig.audio.backgroundRunning, isFalse);
      expect(rig.audio.backgroundStartCount, starts);

      rig.controller.resume();
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.audio.backgroundRunning, isTrue);
      expect(rig.audio.backgroundStartCount, starts + 1);
    });

    test('ara verilmeden dönüş (inactive → resumed) kesinti yüzünden '
        'susmuş sesi yeniden başlatır', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      final starts = rig.audio.backgroundStartCount;
      rig.audio.stopBackground(); // servis kesintide kendisi susturdu
      expect(rig.audio.backgroundRunning, isFalse);

      rig.controller.lifecycleChanged(AppLifecycleState.inactive);
      expect(rig.audio.backgroundRunning, isFalse);
      rig.controller.lifecycleChanged(AppLifecycleState.resumed);
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.audio.backgroundRunning, isTrue);
      expect(rig.audio.backgroundStartCount, starts + 1);
    });

    test('arka plana gidince sesli okuma durur', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(age: 9, readAloud: reader);
      await rig.open();
      _toReading(rig);
      rig.controller.speakQuestion();
      rig.controller.lifecycleChanged(AppLifecycleState.paused);
      expect(reader.isSpeaking, isFalse);
      expect(rig.state.speaking, isFalse);
      expect(rig.audio.ducked, isFalse);
    });

    test('tekrar oyna: yeni tur arka planı yeniden başlatır', () async {
      final rig = RoundRig(count: 1);
      await rig.open();
      rig.play(const PlayStep.correct(500));
      await rig.settle();
      expect(rig.audio.backgroundRunning, isTrue);
      final starts = rig.audio.backgroundStartCount;

      await rig.controller.playAgain();
      expect(rig.audio.backgroundRunning, isTrue);
      expect(rig.audio.backgroundStartCount, starts + 1);
    });
  });

  group('ses tercihleri sağlayıcısı', () {
    test(
      '"Sesleri kapat" alt tercihleri silmez; açılınca aynen döner',
      () async {
        const custom = SoundPrefs(
          sfxTap: true,
          sfxVolume: 55,
          background: BackgroundSound.nature,
          backgroundVolume: 20,
          readAloud: true,
          haptics: false,
        );
        final rig = RoundRig(sound: custom);
        final notifier = rig.container.read(soundPrefsProvider.notifier);
        await notifier.setMuted(muted: true);
        expect(
          rig.container.read(soundPrefsProvider),
          custom.copyWith(muted: true),
        );
        await notifier.setMuted(muted: false);
        expect(rig.container.read(soundPrefsProvider), custom);
      },
    );

    test('yazma her zaman güncel profilden: art arda iki değişiklik '
        'birbirini ezmez', () async {
      final rig = RoundRig();
      final notifier = rig.container.read(soundPrefsProvider.notifier);
      final first = notifier.update((p) => p.copyWith(sfxVolume: 40));
      final second = notifier.update(
        (p) => p.copyWith(background: BackgroundSound.softTone),
      );
      // Beklerken de yeni değer görünür.
      final shown = rig.container.read(soundPrefsProvider);
      expect(shown.sfxVolume, 40);
      expect(shown.background, BackgroundSound.softTone);
      await Future.wait([first, second]);
      final profiles =
          rig.container.read(profileRepositoryProvider) as FakeProfiles;
      final stored = (await profiles.byId(kuklaProfileId))!.sound;
      expect(stored.sfxVolume, 40);
      expect(stored.background, BackgroundSound.softTone);
    });

    test('başka tercihi ezmez: profilin diğer alanları korunur', () async {
      final rig = RoundRig();
      final active = rig.container.read(activeProfileProvider.notifier);
      final before = rig.container.read(activeProfileProvider)!;
      await active.save(
        before.copyWith(appearance: const AppearancePrefs(reduceMotion: true)),
      );
      await rig.container
          .read(soundPrefsProvider.notifier)
          .setMuted(muted: true);
      final after = rig.container.read(activeProfileProvider)!;
      expect(after.appearance.reduceMotion, isTrue);
      expect(after.sound.muted, isTrue);
      expect(after.name, before.name);
    });

    test('yazma başarısızsa kayıtlı değere dönülür', () async {
      final profile = sampleProfile(id: kuklaProfileId, age: 12);
      final profiles = FakeProfiles(profiles: [profile]);
      final container = _profileContainer(profiles, active: profile);
      addTearDown(container.dispose);
      final notifier = container.read(soundPrefsProvider.notifier);
      profiles.failUpdates = true;
      await expectLater(
        notifier.setMuted(muted: true),
        throwsA(isA<StateError>()),
      );
      expect(container.read(soundPrefsProvider).muted, isFalse);
    });

    test('profil yokken varsayılanlar; yazma bir şey yapmaz', () async {
      final container = _profileContainer(FakeProfiles());
      addTearDown(container.dispose);
      expect(container.read(soundPrefsProvider), const SoundPrefs());
      expect(container.read(effectiveReadAloudProvider), isFalse);
      await container.read(soundPrefsProvider.notifier).setMuted(muted: true);
      expect(container.read(soundPrefsProvider), const SoundPrefs());
    });
  });
}

/// Yalnız profil sağlayıcılarıyla küçük bir kap.
ProviderContainer _profileContainer(FakeProfiles repo, {Profile? active}) =>
    ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(repo),
        initialProfileProvider.overrideWithValue(active),
      ],
    );
