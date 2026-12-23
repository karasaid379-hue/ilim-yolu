import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Yanlış pozitif seti (plan §11): hepsi geçmeli.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('geçmesi gerekenler', () {
    for (final text in [
      'Öğretmenim, kitap okurum.',
      'Hemşireyim, yürüyüş severim.',
      'kitap okuyorum',
      'bahçeyle uğraşıyorum',
      'Kitap okuyorum, bahçeyle uğraşıyorum.',
      'Türk kahvesi severim',
      'Arapça öğretmeniyim',
      'turkuaz gözlüklü kedi motifi',
      'Gül yetiştiririm ve arıcılık yaparım',
      'Güneş doğarken koşarım',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });

  group('tek sözcüklü meslek ve uğraş gider (plan §2.2)', () {
    for (final text in ['Öğretmenim.', 'Hemşireyim.', 'Aşçıyım', 'kitap']) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });

  group('tek başına başka sözcük gitmez', () {
    for (final text in ['Merhaba', 'Kırmızı', 'Lisedeyim.', 'Zıplamak']) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.nothingToSend);
        expect(verdict.piiCategories, isEmpty);
      });
    }
  });

  group('boş ve anlamsız', () {
    for (final text in ['', '   ', '!!!', 'ben de', '42 7']) {
      test('"$text"', () {
        expect(guard.check(text).status, AvatarApiStatus.nothingToSend);
      });
    }
  });

  group('inceleme düzeltmeleri', () {
    for (final text in [
      'adım adım yürürüm',
      'KİTAP OKURUM VE YÜZERİM',
      'kızım deniz sever, birlikte yüzeriz',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });
}
