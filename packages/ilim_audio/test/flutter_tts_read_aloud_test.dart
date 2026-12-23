import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';

const _tr = readAloudLocaleTr;
const _offlineVoice = TtsVoice(
  name: 'tr-tr-x-yerel',
  locale: 'tr-TR',
  networkRequired: false,
);

class _Rig {
  _Rig({AudioPlatform platform = AudioPlatform.android})
    : tts = FakeTtsPort(platform: platform),
      session = FakeAudioSessionManager(platform: platform) {
    tts.availableVoices = [_offlineVoice];
    reader = FlutterTtsQuestionReadAloud(tts: tts, session: session);
  }

  final FakeTtsPort tts;
  final FakeAudioSessionManager session;
  late final FlutterTtsQuestionReadAloud reader;
}

void main() {
  group('capabilities', () {
    test(
      'Android: yüklü dil + çevrimdışı ses: kullanılabilir ve cihaz üstü',
      () async {
        final rig = _Rig();
        final caps = await rig.reader.capabilities();
        expect(caps.available, isTrue);
        expect(caps.onDevice, isTrue);
        expect(caps.supports(_tr), isTrue);
        expect(const ReadAloudPolicy().enabled(caps), isTrue);
        expect(rig.reader.availability, TtsAvailability.ready);
        expect(rig.tts.installedChecks, [
          _tr,
        ], reason: 'önce isLanguageInstalled');
        expect(rig.tts.availableChecks, isEmpty);
      },
    );

    test('Android: Türkçe ses paketi yok: okuma kapanır', () async {
      final rig = _Rig()..tts.languageInstalled = false;
      final caps = await rig.reader.capabilities();
      expect(caps.available, isFalse);
      expect(caps.onDevice, isFalse);
      expect(const ReadAloudPolicy().enabled(caps), isFalse);
      expect(rig.reader.availability, TtsAvailability.languageMissing);
    });

    test(
      'Android: yalnız ağ gerektiren sesler: onDevice false, okuma kapanır',
      () async {
        final rig = _Rig()
          ..tts.availableVoices = [
            const TtsVoice(name: 'ag', locale: 'tr-TR', networkRequired: true),
          ];
        final caps = await rig.reader.capabilities();
        expect(caps.onDevice, isFalse);
        expect(caps.supports(_tr), isTrue);
        expect(const ReadAloudPolicy().enabled(caps), isFalse);
        expect(rig.reader.availability, TtsAvailability.onlineVoiceOnly);
      },
    );

    test('Android: ses alanı bilinmiyorsa yüklü dil kabul edilir', () async {
      final rig = _Rig()
        ..tts.availableVoices = [
          const TtsVoice(name: 'belirsiz', locale: 'tr-TR'),
        ];
      final caps = await rig.reader.capabilities();
      expect(const ReadAloudPolicy().enabled(caps), isTrue);
      await rig.reader.speak('Merhaba', locale: _tr);
      expect(rig.tts.selectedVoices, isEmpty, reason: 'varsayılan ses kalır');
    });

    test(
      'iOS: isLanguageInstalled çağrılmaz, isLanguageAvailable kullanılır',
      () async {
        final rig = _Rig(platform: AudioPlatform.ios);
        final caps = await rig.reader.capabilities();
        expect(caps.onDevice, isTrue);
        expect(rig.tts.installedChecks, isEmpty);
        expect(rig.tts.availableChecks, [_tr]);

        final missing = _Rig(platform: AudioPlatform.ios)
          ..tts.languageAvailable = false;
        expect(
          const ReadAloudPolicy().enabled(await missing.reader.capabilities()),
          isFalse,
        );
      },
    );

    test('diğer platformlar: okuyucu yok', () async {
      final rig = _Rig(platform: AudioPlatform.other);
      final caps = await rig.reader.capabilities();
      expect(caps.available, isFalse);
      expect(const ReadAloudPolicy().enabled(caps), isFalse);
    });

    test('eklenti hatası okumayı kapatır ve dışarı sızmaz', () async {
      final rig = _Rig()..tts.voicesError = StateError('motor yok');
      final caps = await rig.reader.capabilities();
      expect(const ReadAloudPolicy().enabled(caps), isFalse);
      expect(rig.reader.availability, TtsAvailability.unavailable);
    });

    test(
      'çalışmayan durum saklanmaz: ses paketi yüklenince yeniden denetlenir',
      () async {
        final rig = _Rig()..tts.languageInstalled = false;
        expect(
          const ReadAloudPolicy().enabled(await rig.reader.capabilities()),
          isFalse,
        );
        rig.tts.languageInstalled = true;
        expect(
          const ReadAloudPolicy().enabled(await rig.reader.capabilities()),
          isTrue,
        );
        final checks = rig.tts.installedChecks.length;
        await rig.reader.capabilities(); // çalışan durum saklanır
        expect(rig.tts.installedChecks, hasLength(checks));
      },
    );

    test('kimlik', () {
      expect(_Rig().reader.id, 'flutter_tts');
    });
  });

  group('speak', () {
    test('çevrimdışı tr-TR ses seçilir; dil ayarlanır; focus false', () async {
      final rig = _Rig();
      await rig.reader.speak('Soru', locale: _tr);
      expect(rig.tts.languages, [_tr]);
      expect(rig.tts.selectedVoices, [_offlineVoice]);
      expect(rig.tts.focusArguments, [false]);
      expect(rig.tts.spoken, ['Soru']);
    });

    test('ses ve dil yalnız bir kez ayarlanır', () async {
      final rig = _Rig();
      await rig.reader.speak('Bir', locale: _tr);
      await rig.reader.speak('İki', locale: _tr);
      expect(rig.tts.languages, hasLength(1));
      expect(rig.tts.selectedVoices, hasLength(1));
      expect(rig.tts.spoken, ['Bir', 'İki']);
    });

    test(
      'satırlarla ayrılmış parçalar sırayla okunur; boş satırlar atlanır',
      () async {
        final rig = _Rig();
        await rig.reader.speak('Soru metni\n A şıkkı \n\nB şıkkı', locale: _tr);
        expect(rig.tts.spoken, ['Soru metni', 'A şıkkı', 'B şıkkı']);
      },
    );

    test(
      'okuma tamamlanma işleyicisini bekler (speak dönüşüne güvenilmez)',
      () async {
        final rig = _Rig()..tts.autoComplete = false;
        var done = false;
        final future = rig.reader.speak('Soru\nŞık', locale: _tr).then((_) {
          done = true;
        });
        await pumpEventQueue();
        expect(rig.tts.spoken, ['Soru']);
        expect(done, isFalse);
        rig.tts.complete();
        await pumpEventQueue();
        expect(rig.tts.spoken, ['Soru', 'Şık']);
        expect(done, isFalse);
        rig.tts.complete();
        await future;
        expect(done, isTrue);
      },
    );

    test(
      'iptal kalan parçaları okumaz ve speak "iptal" sonucuyla biter',
      () async {
        final rig = _Rig()..tts.autoComplete = false;
        final future = rig.reader.speak('Bir\nİki\nÜç', locale: _tr);
        await pumpEventQueue();
        rig.tts.cancel();
        expect(await future, ReadAloudResult.cancelled);
        expect(rig.tts.spoken, ['Bir']);
      },
    );

    test('hata dışarı sızmaz; kalan parçalar okunmaz; sonuç "hata"', () async {
      final rig = _Rig()..tts.autoComplete = false;
      final future = rig.reader.speak('Bir\nİki', locale: _tr);
      await pumpEventQueue();
      rig.tts.fail('motor hatası');
      expect(await future, ReadAloudResult.failed);
      expect(rig.tts.spoken, ['Bir']);
    });

    test(
      'speak eklenti hatası fırlatırsa da tamamlanır; sonuç "hata"',
      () async {
        final rig = _Rig()..tts.speakError = StateError('bağlantı yok');
        expect(
          await rig.reader.speak('Soru', locale: _tr),
          ReadAloudResult.failed,
        );
      },
    );

    test('dil ayarlanamazsa (setLanguage hatası) sonuç "hata"', () async {
      final rig = _Rig()..tts.setLanguageError = StateError('dil yok');
      expect(
        await rig.reader.speak('Soru', locale: _tr),
        ReadAloudResult.failed,
      );
      expect(rig.tts.spoken, isEmpty);
    });

    test('stop okumayı ve kalan parçaları iptal eder', () async {
      final rig = _Rig()..tts.autoComplete = false;
      final future = rig.reader.speak('Bir\nİki\nÜç', locale: _tr);
      await pumpEventQueue();
      await rig.reader.stop();
      expect(await future, ReadAloudResult.cancelled);
      expect(rig.tts.spoken, ['Bir']);
      expect(rig.tts.stopCount, 1);
    });

    test('bütün parçalar doğal biterse sonuç "tamamlandı"', () async {
      final rig = _Rig();
      expect(
        await rig.reader.speak('Bir\nİki', locale: _tr),
        ReadAloudResult.completed,
      );
    });

    test('okuma kapalıyken (çevrimdışı ses yok) sonuç "hata"', () async {
      final rig = _Rig()
        ..tts.availableVoices = [
          const TtsVoice(name: 'ag', locale: 'tr-TR', networkRequired: true),
        ];
      expect(
        await rig.reader.speak('Soru', locale: _tr),
        ReadAloudResult.failed,
      );
    });

    test('yeni okuma öncekini iptal eder (başka soruya geçiş)', () async {
      final rig = _Rig()..tts.autoComplete = false;
      final first = rig.reader.speak('Eski soru\nEski şık', locale: _tr);
      await pumpEventQueue();
      final second = rig.reader.speak('Yeni soru', locale: _tr);
      await pumpEventQueue();
      await first;
      expect(rig.tts.spoken, ['Eski soru', 'Yeni soru']);
      rig.tts.complete();
      await second;
      expect(rig.tts.spoken, ['Eski soru', 'Yeni soru']);
    });

    testWidgets('maxDuration dolunca okuma durdurulur', (tester) async {
      final rig = _Rig()..tts.autoComplete = false;
      var done = false;
      final future = rig.reader
          .speak(
            'Bir\nİki',
            locale: _tr,
            maxDuration: const Duration(seconds: 5),
          )
          .then((result) {
            done = true;
            return result;
          });
      await tester.pump(const Duration(seconds: 4));
      expect(done, isFalse);
      await tester.pump(const Duration(seconds: 2));
      expect(await future, ReadAloudResult.cancelled);
      expect(done, isTrue);
      expect(rig.tts.stopCount, greaterThanOrEqualTo(1));
      expect(rig.tts.spoken, ['Bir']);
    });

    test('okuma kapalıysa (çevrimdışı ses yok) hiçbir şey okunmaz', () async {
      final rig = _Rig()
        ..tts.availableVoices = [
          const TtsVoice(name: 'ag', locale: 'tr-TR', networkRequired: true),
        ];
      await rig.reader.speak('Soru', locale: _tr);
      expect(rig.tts.spoken, isEmpty);
      expect(rig.tts.focusArguments, isEmpty);
    });

    test('desteklenmeyen dil okunmaz; boş metin hiçbir şey yapmaz', () async {
      final rig = _Rig();
      await rig.reader.speak('Hello', locale: 'en-US');
      await rig.reader.speak('  \n ', locale: _tr);
      expect(rig.tts.spoken, isEmpty);
    });
  });

  group('geç gelen iptal olayı (eşzamansız stop)', () {
    test(
      'durdur, hemen yeni okumayı başlat, sonra geç iptal gelsin: yeni okuma '
      'bozulmaz ve sonuna kadar okunur',
      () async {
        final rig = _Rig()
          ..tts.autoComplete = false
          ..tts.deferEvents = true;
        final first = rig.reader.speak('Eski soru\nEski şık', locale: _tr);
        await pumpEventQueue();
        rig.tts.flushEvents(); // eski okumanın başlaması
        expect(rig.tts.spoken, ['Eski soru']);

        // Denetleyicinin yaptığı: durdur ve HEMEN yeni okumayı başlat.
        unawaited(rig.reader.stop());
        final second = rig.reader.speak('Yeni soru\nYeni şık', locale: _tr);
        await pumpEventQueue();
        expect(await first, ReadAloudResult.cancelled);
        expect(rig.tts.spoken, ['Eski soru', 'Yeni soru']);

        // Eski okumanın iptali şimdi gelir; yeni parça henüz başlamadı.
        rig.tts.flushEvents();
        await pumpEventQueue();
        expect(rig.tts.spoken, [
          'Eski soru',
          'Yeni soru',
        ], reason: 'geç iptal yeni okumayı bitirmemeli');
        // Yeni okuma başladı ve sırayla doğal biter.
        rig.tts
          ..complete()
          ..deferEvents = false;
        await pumpEventQueue();
        expect(rig.tts.spoken, ['Eski soru', 'Yeni soru', 'Yeni şık']);
        rig.tts.complete();
        expect(await second, ReadAloudResult.completed);
      },
    );

    test('olay sırası: iptal, başlama, tamamlanma (otomatik bitiş)', () async {
      final rig = _Rig()..tts.deferEvents = true;
      final first = rig.reader.speak('Eski', locale: _tr);
      await pumpEventQueue();
      rig.tts.flushEvents();
      unawaited(rig.reader.stop());
      final second = rig.reader.speak('Yeni\nİkinci', locale: _tr);
      await pumpEventQueue();
      expect(await first, ReadAloudResult.cancelled);
      rig.tts.deferEvents = false;
      rig.tts.flushEvents();
      await pumpEventQueue();
      expect(await second, ReadAloudResult.completed);
      expect(rig.tts.spoken, ['Eski', 'Yeni', 'İkinci']);
    });

    test('başlamamış parçanın tamamlanma/iptal olayı yok sayılır; hata '
        'sayılır', () async {
      final rig = _Rig()
        ..tts.autoStart = false
        ..tts.autoComplete = false;
      final future = rig.reader.speak('Bir', locale: _tr);
      await pumpEventQueue();
      rig.tts
        ..cancel() // eski okumanın geç iptali
        ..complete(); // eski okumanın geç tamamlanması
      await pumpEventQueue();
      var done = false;
      unawaited(future.then((_) => done = true));
      await pumpEventQueue();
      expect(done, isFalse, reason: 'başlamayan parça bitmiş sayılmaz');
      rig.tts.fail('motor başlayamadı');
      expect(await future, ReadAloudResult.failed);
    });

    test('stop çağrısı süren okuma yokken iptal olayı üretmez', () async {
      final rig = _Rig()..tts.deferEvents = true;
      await rig.reader.stop();
      rig.tts.flushEvents();
      expect(rig.tts.stopCount, 1);
      rig.tts.deferEvents = false;
      expect(
        await rig.reader.speak('Soru', locale: _tr),
        ReadAloudResult.completed,
      );
    });
  });

  group('kesinti ve kulaklık', () {
    test(
      'kesinti okumayı durdurur; bitince kendiliğinden devam etmez',
      () async {
        final rig = _Rig()..tts.autoComplete = false;
        final future = rig.reader.speak('Bir\nİki', locale: _tr);
        await pumpEventQueue();
        rig.session.beginInterruption();
        expect(await future, ReadAloudResult.cancelled);
        rig.session.endInterruption();
        await pumpEventQueue();
        expect(rig.tts.spoken, ['Bir']);
        expect(rig.tts.stopCount, 1);
      },
    );

    test('kulaklık çıkarılınca okuma durur ve devam etmez', () async {
      final rig = _Rig()..tts.autoComplete = false;
      final future = rig.reader.speak('Bir\nİki', locale: _tr);
      await pumpEventQueue();
      rig.session.unplugHeadphones();
      expect(await future, ReadAloudResult.cancelled);
      await pumpEventQueue();
      expect(rig.tts.spoken, ['Bir']);
    });

    test('dispose dinleyicileri bırakır ve okumayı durdurur', () async {
      final rig = _Rig()..tts.autoComplete = false;
      final future = rig.reader.speak('Bir', locale: _tr);
      await pumpEventQueue();
      await rig.reader.dispose();
      await future;
      final stops = rig.tts.stopCount;
      rig.session.beginInterruption();
      expect(rig.tts.stopCount, stops);
    });
  });
}
