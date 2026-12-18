import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

void main() {
  AppVersion v(String text) => AppVersion.parse(text);

  group('ayrıştırma', () {
    test('çekirdek, önsürüm ve yapı parçalarını ayırır', () {
      final version = v('1.2.3-rc.1+build.5');
      expect(version.major, 1);
      expect(version.minor, 2);
      expect(version.patch, 3);
      expect(version.preRelease, ['rc', '1']);
      expect(version.build, ['build', '5']);
    });

    test('kararlı sürümde önsürüm ve yapı boştur', () {
      final version = v('10.20.30');
      expect(version.preRelease, isEmpty);
      expect(version.build, isEmpty);
      expect(version.toString(), '10.20.30');
    });

    test('toString girdiyi geri üretir', () {
      expect(v('1.0.0-alpha.1+x.y').toString(), '1.0.0-alpha.1+x.y');
    });

    for (final bad in [
      '',
      ' ',
      '1',
      '1.2',
      '1.2.3.4',
      'v1.2.3',
      ' 1.2.3',
      '1.2.3 ',
      '01.2.3',
      '1.02.3',
      '1.2.03',
      '1.2.-3',
      '-1.2.3',
      '1.2.3-',
      '1.2.3-01',
      '1.2.3-rc..1',
      '1.2.3+',
      '1.2.3+a..b',
      '1.2.3-rc_1',
      'a.b.c',
      '1.2.3\n',
      '99999999999999999999.0.0',
    ]) {
      test('geçersiz girdi reddedilir: "${bad.replaceAll('\n', r'\n')}"', () {
        expect(AppVersion.tryParse(bad), isNull);
        expect(() => AppVersion.parse(bad), throwsFormatException);
      });
    }

    test('çok uzun girdi reddedilir', () {
      final long = '1.0.0-${'a' * AppVersion.maxLength}';
      expect(AppVersion.tryParse(long), isNull);
    });

    test('hata iletisi girdiyi içermez', () {
      try {
        AppVersion.parse('gizli-deger');
        fail('FormatException bekleniyordu');
      } on FormatException catch (e) {
        expect(e.message.contains('gizli-deger'), isFalse);
      }
    });
  });

  group('öncelik', () {
    test('1.2.10 > 1.2.9 (sayısal, metinsel değil)', () {
      expect(v('1.2.10') > v('1.2.9'), isTrue);
      expect(v('1.2.9') < v('1.2.10'), isTrue);
      expect(v('1.10.0') > v('1.9.0'), isTrue);
      expect(v('10.0.0') > v('9.0.0'), isTrue);
    });

    test('1.0.0-rc.1 < 1.0.0', () {
      expect(v('1.0.0-rc.1') < v('1.0.0'), isTrue);
      expect(v('1.0.0') > v('1.0.0-rc.1'), isTrue);
    });

    test('SemVer 2.0.0 örnek sırası', () {
      final ordered = [
        '1.0.0-alpha',
        '1.0.0-alpha.1',
        '1.0.0-alpha.beta',
        '1.0.0-beta',
        '1.0.0-beta.2',
        '1.0.0-beta.11',
        '1.0.0-rc.1',
        '1.0.0',
      ];
      for (var i = 0; i < ordered.length - 1; i++) {
        expect(
          v(ordered[i]) < v(ordered[i + 1]),
          isTrue,
          reason: '${ordered[i]} < ${ordered[i + 1]}',
        );
      }
    });

    test('sayısal önsürüm kimliği harfli kimlikten küçük', () {
      expect(v('1.0.0-1') < v('1.0.0-a'), isTrue);
      expect(v('1.0.0-2') < v('1.0.0-10'), isTrue);
    });

    test('çok büyük sayısal önsürüm kimliği taşmadan karşılaştırılır', () {
      final big = '9' * 40;
      expect(v('1.0.0-$big') > v('1.0.0-1'), isTrue);
    });

    test('+yapı yok sayılır: eşit ve aynı sıra', () {
      expect(v('1.2.3+4') == v('1.2.3+5'), isTrue);
      expect(v('1.2.3+4').compareTo(v('1.2.3+99')), 0);
      expect(v('1.2.3+4').hashCode, v('1.2.3+5').hashCode);
      expect(v('1.2.3+1') < v('1.2.4+0'), isTrue);
    });

    test('operatörler tutarlı', () {
      expect(v('1.0.0') <= v('1.0.0'), isTrue);
      expect(v('1.0.0') >= v('1.0.0'), isTrue);
      expect(v('1.0.0') > v('1.0.0'), isFalse);
      expect(v('1.0.0') < v('1.0.0'), isFalse);
      expect(v('2.0.0') != v('1.0.0'), isTrue);
    });
  });

  group('isSupported', () {
    test('asgari sürüme eşit ya da yeni olan desteklenir', () {
      expect(
        AppVersion.isSupported('1.2.0', minimumSupported: '1.2.0'),
        isTrue,
      );
      expect(
        AppVersion.isSupported('1.3.0', minimumSupported: '1.2.0'),
        isTrue,
      );
      expect(
        AppVersion.isSupported('2.0.0', minimumSupported: '1.2.0'),
        isTrue,
      );
    });

    test('asgari sürümden eski olan desteklenmez', () {
      expect(
        AppVersion.isSupported('1.1.9', minimumSupported: '1.2.0'),
        isFalse,
      );
      expect(
        AppVersion.isSupported('1.2.0-rc.1', minimumSupported: '1.2.0'),
        isFalse,
      );
    });

    test('yapı numarası sonucu değiştirmez (1.2.0+1 == 1.2.0)', () {
      expect(
        AppVersion.isSupported('1.2.0+1', minimumSupported: '1.2.0'),
        isTrue,
      );
      expect(
        AppVersion.isSupported('1.1.9+99', minimumSupported: '1.2.0'),
        isFalse,
      );
    });

    test('geçersiz uygulama sürümü desteklenmez sayılır', () {
      expect(AppVersion.isSupported('abc', minimumSupported: '1.0.0'), isFalse);
      expect(AppVersion.isSupported('', minimumSupported: '1.0.0'), isFalse);
    });

    test('geçersiz asgari sürüm yapılandırma hatasıdır (sessizce geçmez)', () {
      expect(
        () => AppVersion.isSupported('1.0.0', minimumSupported: 'bozuk'),
        throwsFormatException,
      );
    });
  });
}
