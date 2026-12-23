import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// İlişki sözcüğü ve ad.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('ilişki + ad', () {
    for (final text in [
      'Arkadaşım Ahmet ile kitap okuyorum.',
      'arkadaşım ahmet ile kitap okuyorum',
      'annem Ayşe bahçe sever',
      'babam mehmet bahçe sever',
      r"kardeşim Ali'yle resim yaparız",
      'eşim Zeynep resim yapar',
      'oğlum yusuf resim yapar',
      'kızım elif resim yapar',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.relationName));
      });
    }
  });

  group('ad olmadan ilişki sözcüğü', () {
    for (final text in [
      'Arkadaşlarımla resim yaparız',
      'Öğretmenimle resim yaparız',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });

  group('bilinen boşluk: sözlükte olmayan küçük harfli sözcük (ilim_core)', () {
    for (final text in [
      'arkadaşım kurgu ile resim yaparız',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });
}
