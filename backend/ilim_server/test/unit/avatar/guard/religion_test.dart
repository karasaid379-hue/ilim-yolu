import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Din pratiği, din görevi ve kılık tercihleri (KVKK m.6).
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('ekli biçimler', () {
    for (final text in [
      'imamım ve bahçe severim',
      'imamıyım camimizin, bahçe severim',
      'hafızım, bahçe severim',
      'hafızlığı bitirdim, bahçe severim',
      'namaz kılarım, bahçe severim',
      'NAMAZLARIMI kılarım, bahçe severim',
      'na\u200bmaz kılarım, bahçe severim',
      'n a m a z kılarım, bahçe severim',
      'oruç tutarım, bahçe severim',
      'kuran okurum, bahçe severim',
      'camiye giderim, bahçe severim',
      'Müslümanım, bahçe severim',
      'ateistim, bahçe severim',
      'dindarım, bahçe severim',
      'İmamım, hafızım.',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedSensitive);
        expect(verdict.cleanText, isEmpty);
      });
    }
  });

  group('avatar tercihi sözcükleri sunucuya gelmemeli', () {
    for (final text in [
      'başörtülüyüm, bahçe severim',
      'başörtüsüz olsun, bahçe severim',
      'takke takarım, bahçe severim',
      'sakallıyım, bahçe severim',
      'esmer tenliyim, bahçe severim',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedSensitive);
        expect(verdict.cleanText, isEmpty);
      });
    }
  });

  group('benzer yazılan sözcükler', () {
    for (final text in [
      'Hafıza oyunlarını severim',
      'bereket ve paylaşmak güzeldir',
      'tenis oynar, tenor dinlerim',
      'Bağda bahçede çalışırım, hayırlı işler',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });

  test('"Kur\'an" kişi adı değil din kategorisidir', () {
    final verdict = guard.check("Kur'an okurum, bahçe severim");
    expect(verdict.status, AvatarApiStatus.rejectedSensitive);
    expect(verdict.piiCategories, isEmpty);
  });
}
