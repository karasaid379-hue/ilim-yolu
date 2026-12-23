import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/alias_catalog.dart';

/// `hasExplicitRoundCue`: kural ayrıştırıcısının yarışma sözcüğü denetimi
/// (ADR 0024 §8.1). Ayrıştırıcı davranışı değişmez; yalnız dışa açılır.
void main() {
  group('hasExplicitRoundCue', () {
    test('"sor" fiil biçimleri', () {
      for (final text in [
        'Bana namazdan 20 soru sor',
        'abdest hakkında sorar mısın',
        'oruçtan sorsana',
        'siyerden sorabilir misin',
        'sorabilirmisin',
        'sorarmisin',
      ]) {
        expect(hasExplicitRoundCue(text), isTrue, reason: text);
      }
    });

    test('önekler: soru, yarışma, hazırla, oluştur, başlat, test, quiz, '
        'sınav', () {
      for (final text in [
        'ilmihalden 20 kolay soru',
        'bir yarışma',
        'namaz testi hazırla',
        'karışık oluştur',
        'başlat',
        'quiz',
        'SINAV olsun',
        'YARIŞMA',
        'Sorular gelsin',
      ]) {
        expect(hasExplicitRoundCue(text), isTrue, reason: text);
      }
    });

    test('yarışma sözcüğü yoksa yanlış', () {
      for (final text in [
        '',
        '   ',
        'namaz',
        'namazdan 20 tane kolay',
        'Yanlış yaptıklarımı tekrar et',
        'abdesti ne bozar',
        'süresiz zor',
      ]) {
        expect(hasExplicitRoundCue(text), isFalse, reason: text);
      }
    });

    test('Türkçe büyük harf ve noktalama ayrıştırıcıyla aynı katlanır', () {
      expect(hasExplicitRoundCue('SORU!'), isTrue);
      expect(hasExplicitRoundCue('Sınav?'), isTrue);
      expect(hasExplicitRoundCue('İMAN; HAZIRLA.'), isTrue);
    });
  });

  group('ayrıştırıcıyla tutarlılık (davranış değişmedi)', () {
    final catalog = aliasCatalog();
    final parser = RuleBasedIntentParser();

    test('yarışma sözcüğü olmayan soru biçimli metin yarışmaya çevrilmez; '
        'sözcük eklenince çevrilir', () {
      const question = 'namaz nedir?';
      expect(hasExplicitRoundCue(question), isFalse);
      expect(parser.parseText(question, catalog), isNot(isA<Parsed>()));
      const asked = 'namaz nedir, soru sor?';
      expect(hasExplicitRoundCue(asked), isTrue);
    });

    test('yalnız konu: varsayılan create_round, açık işaret yok', () {
      const text = 'namaz';
      final result = parser.parseText(text, catalog);
      expect(result, isA<Parsed>());
      expect((result as Parsed).intent.kind, QuizIntentKind.createRound);
      expect(hasExplicitRoundCue(text), isFalse);
    });

    test('açık istek: create_round ve açık işaret', () {
      const text = 'Bana namazdan 20 soru sor';
      final result = parser.parseText(text, catalog);
      expect(result, isA<Parsed>());
      expect(hasExplicitRoundCue(text), isTrue);
    });
  });
}
