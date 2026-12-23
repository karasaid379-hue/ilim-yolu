import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Adres ve konum.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('adres kalıpları', () {
    for (final text in [
      'adresim belli kitap okurum',
      'ADRESİM gizli, bahçe severim',
      'Gül Sokak üzerinde otururum',
      'gül sokak üzerinde otururum',
      'Atatürk Caddesi üzerinde yürürüm',
      'gül mahallesi, bahçe severim',
      'Yeşil Mah. bahçe severim',
      'Gül Apt. bahçe severim',
      'no: 5 daire 3 kitap okurum',
      'kat:2 numara 7 bahçe severim',
      'posta kodu bende, bahçe severim',
      'sok\u200bak no 4 bahçe severim',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.address));
      });
    }
  });

  group('konum', () {
    for (final text in [
      r"Malatya'da yaşıyorum.",
      r"malatya'da yaşıyorum ve okurum",
      'Ben Ankara şehrinde bahçe severim',
      'memleketim dağlık bir yer',
      'MEMLEKETİM dağlık bir yer',
      'ikamet ettiğim yerde bahçe var',
      'semtimizde bahçe işleri yaparım',
      'mahallemde bahçe işleri yaparım',
      'sitemizde bahçe işleri yaparım',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.location));
      });
    }
  });

  group('sokak hayvanları adres değildir', () {
    for (final text in [
      'Sokak hayvanlarını severim',
      'SOKAK KEDİLERİ besliyorum',
      'sokak köpeklerine mama veririm',
      'Deniz kıyısında yürürüm',
    ]) {
      test(text, () => expect(guard.check(text).status, isNull));
    }
  });

  group('ilçe adı konum kalıbıyla', () {
    for (final text in [
      'Kadıköy tarafında bahçe severim',
      'Kadıköyde oturuyorum',
      'gül caddesindeki evde resim yaparım',
      'lades sokağında bahçe severim',
    ]) {
      test(text, () {
        expect(guard.check(text).status, AvatarApiStatus.rejectedPii);
      });
    }
  });
}
