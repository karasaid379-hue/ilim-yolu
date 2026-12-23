import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Çocuk işareti (plan §2.2, politika sürümü 2).
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('yaş ve okul düzeyi', () {
    for (final text in [
      '12 yaşındayım',
      '12 yaşındayım, resim yaparım',
      '12yaşındayım resim yaparım',
      'on iki yaşındayım, resim yaparım',
      'ON İKİ YAŞINDAYIM resim yaparım',
      '12 ya\u200bşındayım resim yaparım',
      'yaşım 9, resim yaparım',
      '17 yaşımdayım resim yaparım',
      'İlkokuldayım',
      'ortaokuldayım, resim yaparım',
      'anaokulundayım, resim yaparım',
      '3. sınıf öğrencisiyim',
      '4. sınıf öğrencisiyim',
      '10. sınıf öğrencisiyim',
      '10. sınıf öğrencisiyiz, resim yaparız',
      'dördüncü sınıf öğrencisiyim',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedChildSignal);
        expect(verdict.cleanText, isEmpty);
      });
    }
  });

  group('işaret sayılmayanlar', () {
    for (final text in [
      'Öğretmenim.',
      'öğretmenimiz resim sever',
      'Öğretmenimle resim yaparız',
      '3. sınıftayım.',
      'Üniversitede 3. sınıftayım, kitap okurum.',
      'Lisedeyim.',
      'Tıp fakültesinde 5. sınıf öğrencisiyim.',
      'oğlum 8 yaşında',
    ]) {
      test(text, () {
        expect(
          guard.check(text).status,
          isNot(AvatarApiStatus.rejectedChildSignal),
        );
      });
    }
  });
}
