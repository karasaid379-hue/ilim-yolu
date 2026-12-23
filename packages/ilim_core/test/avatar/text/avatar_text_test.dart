import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  group('normalizeAvatarText', () {
    test('sıfır genişlikli ve biçim karakterleri silinir', () {
      expect(normalizeAvatarText('im\u200Bam\u200Dim\u00ADx\uFEFF'), 'imamimx');
      expect(normalizeAvatarText('a\u202Eb'), 'ab');
    });

    test('tam genişlikli ASCII ve Arapça-Hint rakamlar katlanır', () {
      expect(normalizeAvatarText('０５００'), '0500');
      expect(normalizeAvatarText('ＡＢＣ'), 'ABC');
      expect(normalizeAvatarText('\u0660\u0665'), '05');
      expect(normalizeAvatarText('\u06F1\u06F2'), '12');
      expect(normalizeAvatarText('a\u3000b'), 'a b');
    });

    test('ayrık yazılmış Türkçe harfler birleştirilir', () {
      expect(normalizeAvatarText('o\u0308g\u0306retmen'), 'öğretmen');
      expect(normalizeAvatarText('s\u0327'), 'ş');
      expect(normalizeAvatarText('I\u0307'), 'İ');
      expect(normalizeAvatarText('u\u0302'), 'û');
    });

    test('olağan metin değişmez', () {
      expect(
        normalizeAvatarText('Kitap okurum, 3 kedim var.'),
        'Kitap okurum, 3 kedim var.',
      );
    });
  });

  group('isAvatarTextTooLong', () {
    test('200 karakter sınırı Unicode karakter kümesiyle sayılır', () {
      expect(kAvatarMaxTextChars, 200);
      expect(isAvatarTextTooLong('a' * 200), isFalse);
      expect(isAvatarTextTooLong('a' * 201), isTrue);
      // 200 emoji (UTF-16'da 400 kod birimi) hâlâ 200 karakter.
      expect(isAvatarTextTooLong('😀' * 200), isFalse);
      expect(isAvatarTextTooLong('😀' * 201), isTrue);
    });
  });

  group('tokenizeAvatarText', () {
    test('sözcükler, katlanmış biçim ve büyük harf bilgisi', () {
      final tokens = tokenizeAvatarText('Ahmet kitap okur. Ben İlker.');
      expect(tokens.map((t) => t.folded), [
        'ahmet',
        'kitap',
        'okur',
        'ben',
        'ilker',
      ]);
      expect(tokens.map((t) => t.capitalized), [
        true,
        false,
        false,
        true,
        true,
      ]);
      expect(tokens.map((t) => t.sentenceInitial), [
        true,
        false,
        false,
        true,
        false,
      ]);
    });

    test('kesme işareti: taban ve ek ayrılır', () {
      final t = tokenizeAvatarText("Malatya'da yaşıyorum").first;
      expect(t.hasApostrophe, isTrue);
      expect(t.base, 'malatya');
      expect(t.folded, 'malatyada');
      expect(t.capitalized, isTrue);
      final plain = tokenizeAvatarText('kitap').single;
      expect(plain.hasApostrophe, isFalse);
      expect(plain.base, 'kitap');
    });

    test('i/İ ve ı/I büyük harf kuralları', () {
      expect(tokenizeAvatarText('İlker').single.capitalized, isTrue);
      expect(tokenizeAvatarText('Işık').single.capitalized, isTrue);
      expect(tokenizeAvatarText('ışık').single.capitalized, isFalse);
      expect(tokenizeAvatarText('şeker').single.capitalized, isFalse);
      expect(tokenizeAvatarText('3 kedi').first.capitalized, isFalse);
    });

    test('sıra sayısı noktası cümle sonu sayılmaz', () {
      final tokens = tokenizeAvatarText('3. Sınıf kitap');
      expect(tokens[1].sentenceInitial, isFalse);
    });

    test('tek harfli parçalar (en az 4) birleştirilir', () {
      expect(avatarWords('İ m a m ı m'), ['imamim']);
      expect(avatarWords('i.m.a.m.ı.m'), ['imamim']);
      expect(avatarWords('i-m-a-m'), ['imam']);
      // 3 tek harf birleşmez.
      expect(avatarWords('a b c'), ['a', 'b', 'c']);
      // Sözcüklerle karışık.
      expect(avatarWords('ben h a f ı z ı m'), ['ben', 'hafizim']);
    });

    test('rakamlar sayı parçasıdır; boş metin boş liste', () {
      expect(tokenizeAvatarText('12 kitap').first.isNumber, isTrue);
      expect(tokenizeAvatarText('kitap').single.isNumber, isFalse);
      expect(tokenizeAvatarText(''), isEmpty);
      expect(tokenizeAvatarText('!!! ...'), isEmpty);
    });
  });

  group('isSuffixChain / suffixAfterRoot', () {
    test('ek dizileri', () {
      expect(isSuffixChain(''), isTrue);
      expect(isSuffixChain('im'), isTrue);
      expect(isSuffixChain('iyim'), isTrue); // i + yim
      expect(isSuffixChain('ligi'), isTrue); // lig + i
      expect(isSuffixChain('bayildi'), isFalse);
      expect(isSuffixChain('xyz'), isFalse);
      expect(isSuffixChain('im', maxAtoms: 0), isFalse);
    });

    test('kök + ek', () {
      expect(suffixAfterRoot('imamim', 'imam'), 'im');
      expect(suffixAfterRoot('imam', 'imam'), '');
      expect(suffixAfterRoot('imambayildi', 'imam'), isNull);
      expect(suffixAfterRoot('namaz', 'imam'), isNull);
    });
  });
}
