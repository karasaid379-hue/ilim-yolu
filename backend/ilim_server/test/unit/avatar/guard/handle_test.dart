import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Kullanıcı adı ve sosyal medya.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('@ad ve hesap sözcükleri', () {
    for (final text in [
      '@kurgu_kisi beni bul',
      'beni @kurgu.kisi diye bul',
      'instagram kurgu_35 kitap okurum',
      'insta: kurgu.kisi kitap okurum',
      'tiktok kurgu123 videoları çekerim',
      'discord kurgu_kisi oyun oynarım',
      'kullanıcı adım kurgu',
      'Kullanıcı Adım kurgu',
      'kullaniciadim kurgu kitap okurum',
      'nickim kurgu kitap okurum',
      'hesabım kurgu kitap okurum',
      'takip et beni kitap okurum',
      '\u200b@\u200bkurgu kitap okurum',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.handle));
      });
    }
  });
}
