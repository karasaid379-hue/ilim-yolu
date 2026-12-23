import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Bağlantılar.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('adres ve alan adı', () {
    for (final text in [
      'sitem https://ornek.com kitap okurum',
      'HTTP://ORNEK.COM kitap okurum',
      'www.ornek.net adresine bak',
      'ornek.org sitesinde yazarım',
      'ornek.com.tr kitap okurum',
      'ornek nokta com sitesinde yazarım',
      'ornek\u200b.com sitesinde yazarım',
      'bit.ly/abc adresine bak',
      't.me/kurgu kitap okurum',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.url));
      });
    }
  });
}
