import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Ad ve soyad (plan §4.2 tablosu).
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('plan tablosu ve varyasyonlar', () {
    for (final text in [
      'Ahmet ile kitap okuyorum.',
      r"Ayşe'yi çok severim.",
      'Mehmet kitap okumayı sever.',
      'ahmet ile kitap okuyorum',
      'AHMET İLE KİTAP OKUYORUM',
      'A\u200bhmet ile kitap okuyorum.',
      'kitap okurum, Zeynep ile',
      'adım Kurgu kitap okurum',
      'benim adım kurgu',
      'İsmim kurgu kitap okurum',
      'İSMİM KURGU kitap okurum',
      'soyadım kurgu kitap okurum',
      'lakabım kurgu kitap okurum',
      'Ben Kurgu Zübeyde, bahçe severim',
      'Fatmanur bahçede çalışır ve okur',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.personName));
      });
    }
  });

  group('cümle başı izinli sözcükler', () {
    for (final text in [
      'Ben kitap okumayı ve bahçeyi severim.',
      'Aşçıyım, mavi rengi severim',
      'Marangozum, ahşap oyuncak yaparım',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });
}
