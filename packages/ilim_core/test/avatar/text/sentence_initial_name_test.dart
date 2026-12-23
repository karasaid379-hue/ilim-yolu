import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('plan §4.2 tablosu: engellenenler', () {
    test('Ahmet ile kitap okuyorum.', () {
      expectPii('Ahmet ile kitap okuyorum.', AvatarPiiCategory.personName);
    });
    test('Arkadaşım Ahmet ile kitap okuyorum.', () {
      expect(
        pii('Arkadaşım Ahmet ile kitap okuyorum.'),
        anyOf(
          contains(AvatarPiiCategory.relationName),
          contains(AvatarPiiCategory.personName),
        ),
      );
    });
    test("Ayşe'yi çok severim.", () {
      expectPii("Ayşe'yi çok severim.", AvatarPiiCategory.personName);
    });
    test('Mehmet kitap okumayı sever.', () {
      expectPii('Mehmet kitap okumayı sever.', AvatarPiiCategory.personName);
    });
    test("Malatya'da yaşıyorum.", () {
      expect(pii("Malatya'da yaşıyorum."), isNotEmpty);
    });
    test("Malatya'daki X okulunda öğretmenim.", () {
      expect(pii("Malatya'daki X okulunda öğretmenim."), isNotEmpty);
    });
    test('Babam Y hastanesinde çalışıyor.', () {
      expect(pii('Babam Y hastanesinde çalışıyor.'), isNotEmpty);
    });
  });

  group('plan §4.2 tablosu: geçenler', () {
    test('Öğretmenim.', () => expectNoPii('Öğretmenim.'));
    test('Türk kahvesi severim.', () => expectNoPii('Türk kahvesi severim.'));
    test('Arapça öğretmeniyim.', () => expectNoPii('Arapça öğretmeniyim.'));
    test(
      'Ben kitap okumayı ve bahçeyi severim.',
      () => expectNoPii('Ben kitap okumayı ve bahçeyi severim.'),
    );
  });

  group('classify', () {
    test('izin sözlüğü', () {
      for (final word in ['ben', 'bir', 'turk', 'arapca', 'kurtce', 'kitap']) {
        expect(
          SentenceInitialNameCheck.classify(word),
          AvatarWordClass.allowed,
          reason: word,
        );
      }
    });

    test('ilişki sözcükleri izinlidir', () {
      for (final word in ['annem', 'babam', 'arkadasim', 'ogretmenim']) {
        expect(
          SentenceInitialNameCheck.classify(word),
          AvatarWordClass.allowed,
          reason: word,
        );
      }
    });

    test('yaygın ad ve ekli biçimleri', () {
      for (final word in ['ahmet', 'mehmet', 'ayse', 'ahmetin', 'ayseyi']) {
        expect(
          SentenceInitialNameCheck.classify(word),
          AvatarWordClass.name,
          reason: word,
        );
      }
    });

    test('belirsiz adlar', () {
      for (final word in ['deniz', 'gul', 'papatya', 'doga', 'yildiz']) {
        expect(
          SentenceInitialNameCheck.classify(word),
          AvatarWordClass.ambiguous,
          reason: word,
        );
      }
    });

    test('bilinmeyen sözcük', () {
      expect(
        SentenceInitialNameCheck.classify('zzzqqq'),
        AvatarWordClass.unknown,
      );
    });
  });

  group('cümle başı belirtileri', () {
    test('ad sözlüğündeki sözcük tek başına engeller', () {
      expect(SentenceInitialNameCheck.hasInitialName('Ahmet gelir'), isTrue);
    });

    test('belirsiz ad: tek başına geçer', () {
      expect(
        SentenceInitialNameCheck.hasInitialName('Deniz manzarası severim'),
        isFalse,
      );
      expect(
        SentenceInitialNameCheck.hasInitialName('Gül yetiştirmeyi severim'),
        isFalse,
      );
    });

    test('belirsiz ad: ile / kesme / üçüncü tekil fiil engeller', () {
      expect(
        SentenceInitialNameCheck.hasInitialName('Deniz ile yürürüm'),
        isTrue,
      );
      expect(
        SentenceInitialNameCheck.hasInitialName("Deniz'e giderim"),
        isTrue,
      );
      expect(
        SentenceInitialNameCheck.hasInitialName('Deniz kitap okumayı sever'),
        isTrue,
      );
    });

    test('bilinmeyen sözcük: yalnız belirti varsa engeller', () {
      expect(
        SentenceInitialNameCheck.hasInitialName('Zzqx ile yürürüm'),
        isTrue,
      );
      expect(SentenceInitialNameCheck.hasInitialName("Zzqx'e giderim"), isTrue);
      expect(
        SentenceInitialNameCheck.hasInitialName('Zzqx kitap okumayı sever'),
        isTrue,
      );
      expect(
        SentenceInitialNameCheck.hasInitialName('Zzqx kitap okurum'),
        isFalse,
      );
    });

    test('birden çok cümle: ikinci cümlenin başı da denetlenir', () {
      expect(
        SentenceInitialNameCheck.hasInitialName('Kitap okurum. Mehmet gelir.'),
        isTrue,
      );
    });

    test('boş metin', () {
      expect(SentenceInitialNameCheck.hasInitialName(''), isFalse);
    });

    test('i/İ varyasyonları', () {
      for (final text in caseVariants('Ahmet ile kitap okuyorum')) {
        expect(SentenceInitialNameCheck.hasInitialName(text), isTrue);
      }
      for (final text in caseVariants('Ayşe kitap okumayı sever')) {
        expect(SentenceInitialNameCheck.hasInitialName(text), isTrue);
      }
    });
  });
}
