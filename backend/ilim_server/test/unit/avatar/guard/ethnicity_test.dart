import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Birinci şahıs etnik köken beyanı.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('ek ve köken kalıpları', () {
    for (final text in [
      'Kürdüm, bahçe severim',
      'KÜRDÜM, bahçe severim',
      r"Türk'üm, bahçe severim",
      'Türküm, bahçe severim',
      'Arabım ve bahçe severim',
      'Arap kökenliyim, bahçe severim',
      'Türk kökenliyim, bahçe severim',
      'Çerkes asıllıyım, bahçe severim',
      'Ermeniyim, bahçe severim',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedSensitive);
        expect(verdict.cleanText, isEmpty);
      });
    }
  });

  group('dil ve yemek adları köken beyanı değildir', () {
    for (final text in [
      'Türk kahvesi severim',
      'Arapça öğretmeniyim',
      'Kürtçe kitap okurum',
      'Lazım olan sabır, resim yaparım',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });

  group('yumuşayan köken adı ve "X bir Y\'yim" biçimi', () {
    for (final text in [
      'Boşnağım, bahçe severim',
      'Özbeğim, bahçe severim',
      'ben Kürt bir aşçıyım',
      'Kürt bir öğretmenim',
    ]) {
      test(text, () {
        expect(guard.check(text).status, AvatarApiStatus.rejectedSensitive);
      });
    }
  });
}
