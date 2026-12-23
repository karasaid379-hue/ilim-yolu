import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Telefon yazımları (plan §4.2, §11).
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('boşluk, noktalama ve +90', () {
    for (final text in [
      'Telefonum 0500 000 00 01, kitap okurum',
      '0500-000-00-01 kitap okurum',
      '+90 500 000 00 02 kitap okurum',
      '05000000003 kitap okurum',
      '(0500) 000 00 04 kitap okurum',
      '0500.000.00.05 kitap okurum',
      '0 5 0 0 0 0 0 0 0 6 kitap okurum',
      'kitap okurum 0/500/000/00/02',
      '500 000 00 01 kitap okurum',
      'numaram 000 00 01 kitap okurum',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.phone));
      });
    }
  });

  group('harfle ve görünmez karakterle bölme', () {
    for (final text in [
      '05a00b000c00d07 kitap okurum',
      '0500\u200b000\u200b00 08 kitap okurum',
      '０５００ ０００ ００ ０９ kitap okurum',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.phone));
      });
    }
  });

  group('sözcükle yazılmış', () {
    for (final text in [
      'sıfır beş yüz sıfır sıfır sıfır sıfır bir kitap okurum',
      'SIFIR BEŞ SIFIR SIFIR SIFIR SIFIR SIFIR BİR kitap okurum',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.phone));
      });
    }
  });

  group('kısa sayılar telefon değildir', () {
    for (final text in [
      '2 kedim ve 3 saksım var',
      'Haftada 5 gün koşarım, 10 km yüzerim',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });
}
