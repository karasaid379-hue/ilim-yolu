import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Kurum adı.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('kurum sözcüğü ve şirket eki', () {
    for (final text in [
      r"Malatya'daki X okulunda öğretmenim.",
      'Babam Y hastanesinde çalışıyor.',
      'Kurgu Lisesi öğretmeniyim',
      'kurgu lisesi öğretmeniyim',
      'Mavi Şirketi çalışanıyım',
      'Yıldız Koleji bahçesinde yürürüm',
      'Zirve A.Ş. çalışanıyım',
      'Zirve Ltd çalışanıyım',
      'Çınar Hastanesi hemşiresiyim',
      'Kurgu Üniversitesi mezunuyum',
      'Kurgu Belediyesi bahçıvanıyım',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(
          verdict.piiCategories,
          contains(AvatarPiiCategory.institutionName),
        );
      });
    }
  });

  group('adsız kurum ve öğrencilik', () {
    for (final text in [
      'Üniversite öğrencisiyim, kitap okurum.',
      'Hastanede çalışırım, yürüyüş severim',
      'Sınıfımda bahçe kurduk, öğretmenim.',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });
}
