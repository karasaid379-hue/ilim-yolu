import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// E-posta biçimleri.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('düz ve gizlenmiş yazım', () {
    for (final text in [
      'bana kurgu@example.com yaz',
      'kurgu.kisi+a@ornek.com.tr kitap okurum',
      'kurgu @ example . com kitap okurum',
      'kurgu at example nokta com kitap okurum',
      'kurgu (at) example (dot) com kitap okurum',
      'KURGU@EXAMPLE.COM kitap okurum',
      'kurgu\u200b@exa\u200bmple.com kitap okurum',
      'gmail adresim kurgu',
      'hotmail kullanıyorum, kitap okurum',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.email));
      });
    }
  });
}
