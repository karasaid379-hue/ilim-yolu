import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  group('trLower / trUpper', () {
    test('I ve İ ayrı harflerdir', () {
      expect(trLower('İSTANBUL'), 'istanbul');
      expect(trLower('IŞIK'), 'ışık');
      expect(trLower('ıIİi'), 'ııii');
      // Ayrışık yazılmış İ (I + U+0307).
      expect(trLower('İZ'), 'iz');
    });

    test('büyütme i → İ, ı → I yapar', () {
      expect(trUpper('istanbul'), 'İSTANBUL');
      expect(trUpper('ışık'), 'IŞIK');
      expect(trUpper('ıIİi'), 'IIİİ');
    });
  });

  group('normalizeForSearch', () {
    test('Türkçe harfler, kesme ve tire', () {
      expect(normalizeForSearch("Kur'an-ı Kerim"), 'kuran i kerim');
      expect(normalizeForSearch('Kur’an'), 'kuran');
      expect(normalizeForSearch('Oruç'), 'oruc');
      expect(normalizeForSearch('OruÇ'), 'oruc');
      expect(normalizeForSearch('İhlâs'), 'ihlas');
      expect(normalizeForSearch('ĞÖŞÜ îû'), 'gosu iu');
      expect(normalizeForSearch('RİSALE'), 'risale');
      expect(normalizeForSearch('RISALE'), 'risale');
    });

    test('birleştirici işaretler silinir', () {
      // c + U+0327 (ayrışık ç), a + U+0302 (ayrışık â).
      expect(normalizeForSearch('oruç hâl'), 'oruc hal');
    });

    test('noktalama ve fazla boşluk tek boşluk olur', () {
      expect(normalizeForSearch('  Kukla,   metin!? (3)  '), 'kukla metin 3');
      expect(normalizeForSearch('?!…'), '');
    });

    test('aynı girdi iki kez normalleştirilince değişmez', () {
      final once = normalizeForSearch("İslâm'ın Şartları");
      expect(normalizeForSearch(once), once);
    });
  });

  group('buildFtsQuery', () {
    test('her sözcük tırnaklı önek sorgusu olur', () {
      expect(buildFtsQuery('Risale-i Nur'), '"risale"* "i"* "nur"*');
    });

    test('FTS işleçleri ve tırnaklar kaçırılır', () {
      expect(
        buildFtsQuery('oruç" OR "x* -y text:z NEAR('),
        '"oruc"* "or"* "x"* "y"* "text"* "z"* "near"*',
      );
    });

    test('aranacak sözcük yoksa null', () {
      expect(buildFtsQuery(''), isNull);
      expect(buildFtsQuery(' "* '), isNull);
    });
  });
}
