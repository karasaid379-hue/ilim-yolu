import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/speech_testing.dart';
import 'package:test/test.dart';

SpeechCapabilities _caps({
  bool available = true,
  bool onDevice = true,
  List<String> locales = const ['tr-TR'],
}) => SpeechCapabilities(
  available: available,
  onDevice: onDevice,
  locales: locales,
);

void main() {
  const policy = VoicePolicy();

  bool visible(
    SpeechCapabilities caps, {
    SpeechPermission permission = SpeechPermission.granted,
  }) => policy.micVisible(capabilities: caps, permission: permission);

  group('VoicePolicy', () {
    test('cihaz üstü + tr-TR + izin: görünür', () {
      expect(visible(_caps()), isTrue);
      // İzin henüz sorulmadıysa görünür; ilk dokunuşta sorulur.
      expect(
        visible(_caps(), permission: SpeechPermission.notDetermined),
        isTrue,
      );
    });

    test('izin reddedildiyse gizli', () {
      expect(visible(_caps(), permission: SpeechPermission.denied), isFalse);
    });

    test('tanıyıcı yoksa gizli', () {
      expect(visible(_caps(available: false)), isFalse);
      expect(visible(SpeechCapabilities.none), isFalse);
    });

    test('tr-TR yoksa gizli; yazım farkı önemsiz', () {
      expect(visible(_caps(locales: ['en-US'])), isFalse);
      expect(visible(_caps(locales: const [])), isFalse);
      expect(visible(_caps(locales: ['tr_tr'])), isTrue);
    });

    test('cihaz üstü değilse gizli: sunucu tanıma yolu yok', () {
      expect(visible(_caps(onDevice: false)), isFalse);
      expect(
        visible(
          _caps(onDevice: false),
          permission: SpeechPermission.notDetermined,
        ),
        isFalse,
      );
    });

    test('dört şartın her birinin eksikliği tek başına gizler', () {
      for (final available in [true, false]) {
        for (final onDevice in [true, false]) {
          for (final tr in [true, false]) {
            for (final permission in SpeechPermission.values) {
              final caps = _caps(
                available: available,
                onDevice: onDevice,
                locales: tr ? const ['tr-TR'] : const ['en-US'],
              );
              expect(
                visible(caps, permission: permission),
                available &&
                    onDevice &&
                    tr &&
                    permission != SpeechPermission.denied,
                reason: '$caps $permission',
              );
            }
          }
        }
      }
    });
  });

  group('NoSpeechRecognizer', () {
    test('üretim varsayılanı: yetenek yok, izin yok, metin yok', () async {
      const recognizer = NoSpeechRecognizer();
      expect(await recognizer.capabilities(), SpeechCapabilities.none);
      expect(await recognizer.permission(), SpeechPermission.denied);
      expect(await recognizer.requestPermission(), SpeechPermission.denied);
      expect(await recognizer.listen(locale: speechLocaleTr), isEmpty);
      await recognizer.stop();
      expect(
        visible(
          await recognizer.capabilities(),
          permission: await recognizer.permission(),
        ),
        isFalse,
      );
    });
  });

  group('FakeSpeechRecognizer', () {
    test('duyulan metni döndürür; en çok 10 sn ister', () async {
      final fake = FakeSpeechRecognizer(heard: 'Bana namazdan 20 soru sor');
      expect(
        await fake.listen(locale: speechLocaleTr),
        'Bana namazdan 20 soru sor',
      );
      expect(fake.listenCalls.single, (
        speechLocaleTr,
        const Duration(seconds: 10),
      ));
    });

    test('bekletilen dinleme stop ile biter', () async {
      final fake = FakeSpeechRecognizer(heard: 'oruç')..holdListening = true;
      final future = fake.listen(locale: speechLocaleTr);
      await fake.stop();
      expect(await future, 'oruç');
      expect(fake.stopCalls, 1);
    });

    test('izin isteği verilen cevabı kaydeder', () async {
      final fake = FakeSpeechRecognizer(
        permissionState: SpeechPermission.notDetermined,
        permissionAnswer: SpeechPermission.denied,
      );
      expect(await fake.requestPermission(), SpeechPermission.denied);
      expect(await fake.permission(), SpeechPermission.denied);
    });
  });

  test('yetenek eşitliği ve metin', () {
    expect(_caps(), _caps());
    expect(_caps().hashCode, _caps().hashCode);
    expect(_caps(), isNot(_caps(onDevice: false)));
    expect('${_caps()}', contains('tr-TR'));
  });
}
