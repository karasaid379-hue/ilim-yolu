import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_core/speech_testing.dart';
import 'package:test/test.dart';

ReadAloudCapabilities _caps({
  bool available = true,
  bool onDevice = true,
  List<String> locales = const ['tr-TR'],
}) => ReadAloudCapabilities(
  available: available,
  onDevice: onDevice,
  locales: locales,
);

/// Dart kaynağındaki yorum olmayan satırlar.
List<String> _codeLines(String path) =>
    File(path)
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .toList();

void main() {
  group('ReadAloudCapabilities', () {
    test('yok: kullanılamaz, cihaz üstü değil, dil yok', () {
      final none = ReadAloudCapabilities.none;
      expect(none.available, isFalse);
      expect(none.onDevice, isFalse);
      expect(none.locales, isEmpty);
      expect(none.supports('tr-TR'), isFalse);
    });

    test('dil karşılaştırması yazım farkını yok sayar', () {
      final caps = _caps(locales: ['tr_TR']);
      expect(caps.supports('tr-TR'), isTrue);
      expect(caps.supports('TR-tr'), isTrue);
      expect(caps.supports('en-US'), isFalse);
    });

    test('değer eşitliği: aynı yetenekler eşit, dil sırası önemsiz', () {
      expect(
        _caps(locales: ['tr-TR', 'en-US']),
        _caps(locales: ['en-US', 'tr-TR']),
      );
      expect(_caps().hashCode, _caps().hashCode);
      expect(_caps(), isNot(_caps(onDevice: false)));
      expect(_caps(), isNot(_caps(available: false)));
      expect(_caps(), isNot(_caps(locales: ['en-US'])));
    });

    test('dil kümesi dışarıdan değiştirilemez', () {
      final caps = _caps();
      expect(() => caps.locales.add('en-US'), throwsUnsupportedError);
    });

    test('yerel ayar sabiti tr-TR', () {
      expect(readAloudLocaleTr, 'tr-TR');
    });
  });

  group('ReadAloudPolicy', () {
    const policy = ReadAloudPolicy();

    test('yetenek var, cihaz üstü ve tr-TR: etkin', () {
      expect(policy.enabled(_caps()), isTrue);
      expect(policy.enabled(_caps(locales: ['en-US', 'tr_TR'])), isTrue);
    });

    test('tanıyıcı yoksa kapalı', () {
      expect(policy.enabled(_caps(available: false)), isFalse);
      expect(policy.enabled(ReadAloudCapabilities.none), isFalse);
    });

    test('cihaz üstü değilse kapalı: soru metni cihazdan çıkmaz', () {
      expect(policy.enabled(_caps(onDevice: false)), isFalse);
    });

    test('tr-TR yoksa kapalı', () {
      expect(policy.enabled(_caps(locales: ['en-US'])), isFalse);
      expect(policy.enabled(_caps(locales: const [])), isFalse);
    });

    test('üç şartın her birinin eksikliği tek başına kapatır', () {
      for (final available in [true, false]) {
        for (final onDevice in [true, false]) {
          for (final tr in [true, false]) {
            final caps = _caps(
              available: available,
              onDevice: onDevice,
              locales: tr ? const ['tr-TR'] : const ['en-US'],
            );
            expect(
              policy.enabled(caps),
              available && onDevice && tr,
              reason: '$caps',
            );
          }
        }
      }
    });
  });

  group('NoQuestionReadAloud (Dal 1 üretimi)', () {
    const reader = NoQuestionReadAloud();

    test('kimlik none; yetenek yok; politika kapalı', () async {
      expect(reader.id, 'none');
      final caps = await reader.capabilities();
      expect(caps, ReadAloudCapabilities.none);
      expect(const ReadAloudPolicy().enabled(caps), isFalse);
    });

    test(
      'speak ve stop hiçbir şey yapmaz ve hata atmaz; sonuç "hata"',
      () async {
        expect(
          await reader.speak('Kukla soru metni', locale: readAloudLocaleTr),
          ReadAloudResult.failed,
        );
        await reader.speak('', locale: 'en-US', maxDuration: Duration.zero);
        await reader.stop();
        await reader.stop();
      },
    );

    test('QuestionReadAloud arayüzünü uygular', () {
      const QuestionReadAloud asInterface = NoQuestionReadAloud();
      expect(asInterface, isA<QuestionReadAloud>());
    });
  });

  group('QuestionReadAloud sözleşmesi', () {
    test('en uzun okuma süresi okuma evresinin üst sınırıyla aynı (20 sn)', () {
      expect(QuestionReadAloud.maxSpeakDuration, const Duration(seconds: 20));
      expect(
        QuestionReadAloud.maxSpeakDuration,
        const ReadingTimePolicy().maxDuration,
      );
    });
  });

  group('FakeQuestionReadAloud', () {
    test('varsayılan yetenek: cihaz üstü ve tr-TR; politika etkin', () async {
      final reader = FakeQuestionReadAloud();
      expect(reader.id, 'fake');
      expect(
        const ReadAloudPolicy().enabled(await reader.capabilities()),
        isTrue,
      );
    });

    test('verilen yetenekler olduğu gibi bildirilir', () async {
      final reader = FakeQuestionReadAloud(
        capabilities: _caps(onDevice: false),
      );
      expect((await reader.capabilities()).onDevice, isFalse);
      reader.capabilitiesValue = ReadAloudCapabilities.none;
      expect(await reader.capabilities(), ReadAloudCapabilities.none);
    });

    test(
      'speak çağrılarını sırayla kaydeder (metin, dil, azami süre)',
      () async {
        final reader = FakeQuestionReadAloud();
        await reader.speak('Kukla soru bir', locale: readAloudLocaleTr);
        await reader.speak(
          'Kukla soru iki',
          locale: readAloudLocaleTr,
          maxDuration: const Duration(seconds: 7),
        );
        expect(reader.speakCalls, hasLength(2));
        expect(reader.speakCalls[0].text, 'Kukla soru bir');
        expect(reader.speakCalls[0].locale, 'tr-TR');
        expect(reader.speakCalls[0].maxDuration, const Duration(seconds: 20));
        expect(reader.speakCalls[1].text, 'Kukla soru iki');
        expect(reader.speakCalls[1].maxDuration, const Duration(seconds: 7));
      },
    );

    test('bekletilmezse speak hemen biter ve konuşma sürmez', () async {
      final reader = FakeQuestionReadAloud();
      await reader.speak('Kukla', locale: readAloudLocaleTr);
      expect(reader.isSpeaking, isFalse);
    });

    test('holdSpeaking: finish çağrılana kadar speak tamamlanmaz', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      var done = false;
      final future = reader
          .speak('Kukla soru', locale: readAloudLocaleTr)
          .then((_) => done = true);
      await Future<void>.delayed(Duration.zero);
      expect(done, isFalse);
      expect(reader.isSpeaking, isTrue);

      reader.finish(); // bitişi tetikle
      await future;
      expect(done, isTrue);
      expect(reader.isSpeaking, isFalse);
      expect(reader.stopCalls, 0, reason: 'doğal bitiş stop sayılmaz');
    });

    test('stop kaydedilir ve süren konuşmayı bitirir', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      var done = false;
      final future = reader
          .speak('Kukla soru', locale: readAloudLocaleTr)
          .then((_) => done = true);
      await Future<void>.delayed(Duration.zero);
      expect(done, isFalse);

      await reader.stop();
      await future;
      expect(done, isTrue);
      expect(reader.stopCalls, 1);
      expect(reader.isSpeaking, isFalse);
    });

    test(
      'sonuç: doğal bitiş "tamamlandı", stop "iptal", elle verilen sonuç',
      () async {
        final reader = FakeQuestionReadAloud(holdSpeaking: true);
        final natural = reader.speak('bir', locale: readAloudLocaleTr);
        reader.finish();
        expect(await natural, ReadAloudResult.completed);

        final stopped = reader.speak('iki', locale: readAloudLocaleTr);
        await reader.stop();
        expect(await stopped, ReadAloudResult.cancelled);

        final failed = reader.speak('üç', locale: readAloudLocaleTr);
        reader.finish(ReadAloudResult.failed);
        expect(await failed, ReadAloudResult.failed);

        reader.holdSpeaking = false;
        expect(
          await reader.speak('dört', locale: readAloudLocaleTr),
          ReadAloudResult.completed,
        );
        reader.immediateResult = ReadAloudResult.failed;
        expect(
          await reader.speak('beş', locale: readAloudLocaleTr),
          ReadAloudResult.failed,
        );
      },
    );

    test('konuşma yokken finish ve stop zararsızdır', () async {
      final reader = FakeQuestionReadAloud();
      reader.finish();
      await reader.stop();
      expect(reader.stopCalls, 1);
      expect(reader.speakCalls, isEmpty);
    });

    test('bir konuşma bitince sonraki yeniden beklenir', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final first = reader.speak('bir', locale: readAloudLocaleTr);
      reader.finish();
      await first;
      var secondDone = false;
      final second = reader
          .speak('iki', locale: readAloudLocaleTr)
          .then((_) => secondDone = true);
      await Future<void>.delayed(Duration.zero);
      expect(secondDone, isFalse);
      reader.finish();
      await second;
      expect(secondDone, isTrue);
      expect(reader.speakCalls.map((c) => c.text), ['bir', 'iki']);
    });
  });

  group('SpeechRecognizer ile ortak tip yok', () {
    test('çalışma zamanı: okuyucu tanıyıcı değildir, yetenek tipi ayrıdır', () {
      expect(const NoQuestionReadAloud(), isNot(isA<SpeechRecognizer>()));
      expect(FakeQuestionReadAloud(), isNot(isA<SpeechRecognizer>()));
      expect(FakeSpeechRecognizer(), isNot(isA<QuestionReadAloud>()));
      expect(ReadAloudCapabilities.none, isNot(isA<SpeechCapabilities>()));
      expect(SpeechCapabilities.none, isNot(isA<ReadAloudCapabilities>()));
      expect(const ReadAloudPolicy(), isNot(isA<VoicePolicy>()));
    });

    test('kaynak: okuyucu dosyası konuşma tanıma dosyasını içe aktarmaz', () {
      final code = _codeLines('lib/src/round/question_read_aloud.dart');
      final imports = code.where(
        (l) =>
            l.trimLeft().startsWith('import') ||
            l.trimLeft().startsWith('export'),
      );
      for (final line in imports) {
        expect(line, isNot(contains('speech')), reason: line);
        expect(line, isNot(contains('assistant/')), reason: line);
      }
      final body = code.join('\n');
      for (final name in [
        'SpeechRecognizer',
        'SpeechCapabilities',
        'SpeechPermission',
        'VoicePolicy',
        'speechLocaleTr',
      ]) {
        expect(body, isNot(contains(name)), reason: '$name kullanılmamalı');
      }
    });

    test('kaynak: sahte okuyucu, sahte tanıyıcıyı kullanmaz', () {
      final body = _codeLines('lib/round_testing.dart').join('\n');
      expect(body, isNot(contains('speech_testing')));
      expect(body, isNot(contains('FakeSpeechRecognizer')));
      expect(body, isNot(contains('SpeechCapabilities')));
    });
  });
}
