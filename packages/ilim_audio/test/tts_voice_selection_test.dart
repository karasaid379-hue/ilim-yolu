import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/ilim_audio.dart';

TtsVoice _voice(String name, {bool? network, String locale = 'tr-TR'}) =>
    TtsVoice(name: name, locale: locale, networkRequired: network);

void main() {
  group('TtsVoice.fromPlatform (Android getVoices)', () {
    test('Map<String, String>: network_required "0" ve "1" STRING', () {
      final offline = TtsVoice.fromPlatform(<String, String>{
        'name': 'tr-tr-x-cfs-local',
        'locale': 'tr-TR',
        'network_required': '0',
        'quality': 'high',
      });
      expect(offline!.name, 'tr-tr-x-cfs-local');
      expect(offline.networkRequired, isFalse);

      final online = TtsVoice.fromPlatform(<Object?, Object?>{
        'name': 'tr-tr-x-cfs-network',
        'locale': 'tr-TR',
        'network_required': '1',
      });
      expect(online!.networkRequired, isTrue);
    });

    test('alan yok ya da bilinmiyor: null (bilinmiyor)', () {
      final missing = TtsVoice.fromPlatform(<String, String>{
        'name': 'a',
        'locale': 'tr-TR',
      });
      expect(missing!.networkRequired, isNull);
      final unknown = TtsVoice.fromPlatform(<String, String>{
        'name': 'a',
        'locale': 'tr-TR',
        'network_required': 'belki',
      });
      expect(unknown!.networkRequired, isNull);
    });

    test('adı ya da dili olmayan kayıt reddedilir', () {
      expect(TtsVoice.fromPlatform(null), isNull);
      expect(TtsVoice.fromPlatform('metin'), isNull);
      expect(TtsVoice.fromPlatform(<String, String>{'name': 'a'}), isNull);
      expect(
        TtsVoice.fromPlatform(<String, String>{'locale': 'tr-TR'}),
        isNull,
      );
      expect(
        TtsVoice.fromPlatform(<String, String>{'name': '', 'locale': 'tr-TR'}),
        isNull,
      );
    });

    test('dil karşılaştırması büyük/küçük harf ve _ - farkını yok sayar', () {
      expect(_voice('a', locale: 'tr_TR').matches('tr-TR'), isTrue);
      expect(_voice('a', locale: 'TR-tr').matches('tr-TR'), isTrue);
      expect(_voice('a', locale: 'en-US').matches('tr-TR'), isFalse);
    });
  });

  group('selectAndroidVoice tablo testi', () {
    final cases =
        <
          ({
            String name,
            bool installed,
            List<TtsVoice> voices,
            TtsAvailability expected,
            String? chosen,
          })
        >[
          (
            name: 'dil yüklü değil: ses listesine bakılmaz',
            installed: false,
            voices: [_voice('yerel', network: false)],
            expected: TtsAvailability.languageMissing,
            chosen: null,
          ),
          (
            name: 'çevrimdışı tr-TR ses var: o seçilir',
            installed: true,
            voices: [_voice('yerel', network: false)],
            expected: TtsAvailability.ready,
            chosen: 'yerel',
          ),
          (
            name: 'hem ağlı hem çevrimdışı: çevrimdışı seçilir',
            installed: true,
            voices: [
              _voice('ag', network: true),
              _voice('yerel', network: false),
            ],
            expected: TtsAvailability.ready,
            chosen: 'yerel',
          ),
          (
            name: 'birden çok çevrimdışı: ada göre kararlı seçim',
            installed: true,
            voices: [
              _voice('tr-b', network: false),
              _voice('tr-a', network: false),
            ],
            expected: TtsAvailability.ready,
            chosen: 'tr-a',
          ),
          (
            name: 'yalnız ağ gerektiren sesler: okuma kapalı',
            installed: true,
            voices: [
              _voice('ag1', network: true),
              _voice('ag2', network: true),
            ],
            expected: TtsAvailability.onlineVoiceOnly,
            chosen: null,
          ),
          (
            name: 'ses listesi boş: yüklü dil kabul',
            installed: true,
            voices: const [],
            expected: TtsAvailability.ready,
            chosen: null,
          ),
          (
            name: 'ağ alanı bilinmiyor: yüklü dil kabul',
            installed: true,
            voices: [_voice('belirsiz')],
            expected: TtsAvailability.ready,
            chosen: null,
          ),
          (
            name: 'bilinmeyen ve ağlı karışık: yüklü dil kabul',
            installed: true,
            voices: [_voice('belirsiz'), _voice('ag', network: true)],
            expected: TtsAvailability.ready,
            chosen: null,
          ),
          (
            name: 'yalnız başka dillerin sesleri var: yüklü dil kabul',
            installed: true,
            voices: [_voice('en', network: false, locale: 'en-US')],
            expected: TtsAvailability.ready,
            chosen: null,
          ),
          (
            name: 'başka dilin çevrimdışı sesi tr seçimini etkilemez',
            installed: true,
            voices: [
              _voice('en', network: false, locale: 'en-US'),
              _voice('ag', network: true),
            ],
            expected: TtsAvailability.onlineVoiceOnly,
            chosen: null,
          ),
          (
            name: 'tr_TR yazımı da tanınır',
            installed: true,
            voices: [_voice('yerel', network: false, locale: 'tr_TR')],
            expected: TtsAvailability.ready,
            chosen: 'yerel',
          ),
        ];

    for (final c in cases) {
      test(c.name, () {
        final result = selectAndroidVoice(
          languageInstalled: c.installed,
          voices: c.voices,
        );
        expect(result.availability, c.expected);
        expect(result.voice?.name, c.chosen);
        expect(result.onDevice, c.expected == TtsAvailability.ready);
      });
    }
  });
}
