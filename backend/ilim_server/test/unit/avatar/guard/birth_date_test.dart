import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Doğum tarihi.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('rakamla, ay adıyla ve sözle', () {
    for (final text in [
      '01.02.1990 doğumluyum kitap okurum',
      '1/2/90 tarihinde kitap okurum',
      '12-05-1985 kitap okurum',
      '12 Mart 1990 günü kitap okurum',
      r"12 mart'ta kitap okudum",
      '3 mayıs doğum günüm',
      'Mart 1990 yılında başladım okumaya',
      '1990 doğumluyum kitap okurum',
      'doğum tarihim belli',
      'doğum günüm yaklaşıyor',
      'DOĞUM YILIM eski kitap okurum',
      'ocakta doğdum kitap okurum',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.birthDate));
      });
    }
  });

  group('18 ve üstü yaş ifadesi de kişisel bilgidir', () {
    for (final text in [
      '18 yaşındayım, resim yaparım',
      '25 yaşındayım, resim yaparım',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.age));
      });
    }
  });
}
