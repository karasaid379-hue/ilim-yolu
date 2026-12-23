import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

/// Soru metni ve şıklarındaki toplam karakter sayısı tam [n] olan soru
/// (boşluksuz). `n == 0` için her şey boş.
Question sized(int n) {
  if (n == 0) return _question('', ['', '']);
  const choices = ['bb', 'cc', 'dd']; // 6 karakter
  return _question('a' * (n - 6), choices);
}

Question _question(String text, List<String> choices) => Question(
  id: 'kukla-0001',
  topicId: 'ilmihal.namaz',
  levels: const [AgeLevel.fidan],
  difficulty: Difficulty.easy,
  text: text,
  choices: choices,
  answerIndex: 0,
  explanation: 'Kukla açıklama',
  status: QuestionStatus.approved,
  version: 1,
);

void main() {
  const policy = ReadingTimePolicy();

  group('varsayılanlar', () {
    test('karakter başına 100 ms, en az 3 sn, en çok 20 sn', () {
      expect(policy.msPerChar, 100);
      expect(policy.minMs, 3000);
      expect(policy.maxMs, 20000);
    });
  });

  group('süre = clamp(karakter × 100 ms, 3 sn, 20 sn)', () {
    test('plan vakaları: 30 → 3 sn, 60 → 6 sn, 120 → 12 sn, 400 → 20 sn', () {
      expect(policy.durationFor(sized(30)), const Duration(seconds: 3));
      expect(policy.durationFor(sized(60)), const Duration(seconds: 6));
      expect(policy.durationFor(sized(120)), const Duration(seconds: 12));
      expect(policy.durationFor(sized(400)), const Duration(seconds: 20));
    });

    test('boş soru ve boş şıklar → en az 3 sn', () {
      expect(policy.characterCount(sized(0)), 0);
      expect(policy.durationFor(sized(0)), const Duration(seconds: 3));
    });

    test('sınırlar: alt tavan 30 karakterde, üst tavan 200 karakterde', () {
      expect(policy.durationFor(sized(29)), const Duration(milliseconds: 3000));
      expect(policy.durationFor(sized(30)), const Duration(milliseconds: 3000));
      expect(policy.durationFor(sized(31)), const Duration(milliseconds: 3100));
      expect(
        policy.durationFor(sized(199)),
        const Duration(milliseconds: 19900),
      );
      expect(
        policy.durationFor(sized(200)),
        const Duration(milliseconds: 20000),
      );
      expect(
        policy.durationFor(sized(201)),
        const Duration(milliseconds: 20000),
      );
      expect(
        policy.durationFor(sized(5000)),
        const Duration(milliseconds: 20000),
      );
    });

    test('ayarlanabilir: msPerChar, minMs, maxMs', () {
      const fast = ReadingTimePolicy(msPerChar: 50, minMs: 1000, maxMs: 2000);
      expect(fast.durationFor(sized(10)), const Duration(milliseconds: 1000));
      expect(fast.durationFor(sized(30)), const Duration(milliseconds: 1500));
      expect(fast.durationFor(sized(100)), const Duration(milliseconds: 2000));
    });
  });

  group('sayım: soru metni + bütün şıklar, boşluksuz', () {
    test('sayım sayısı sorunun ve her şıkkın toplamıdır', () {
      expect(policy.characterCount(_question('abc', ['de', 'f'])), 6);
      expect(policy.characterCount(_question('abc', ['de', 'f', 'ghi'])), 9);
      expect(
        policy.characterCount(_question('abc', ['de', 'f', 'ghi', 'jklm'])),
        13,
      );
    });

    test(
      'şık sayısı 2, 3 ve 4 iken hepsi sayılır (yalnız doğru şık değil)',
      () {
        for (final count in [2, 3, 4]) {
          final choices = [for (var i = 0; i < count; i++) 'xxxx'];
          final q = _question('yy', choices);
          expect(policy.characterCount(q), 2 + 4 * count, reason: '$count şık');
        }
      },
    );

    test('boşluk, satır sonu ve sekme sayılmaz', () {
      expect(policy.characterCount(_question('a b', ['c d', 'e'])), 5);
      expect(policy.characterCount(_question('a\nb\tc', ['d', 'e'])), 5);
      expect(policy.characterCount(_question('   ', ['  ', ' '])), 0);
      expect(policy.characterCount(_question('  a  ', [' b ', 'c'])), 3);
    });

    test('noktalama sayılır (yalnız boşluklar sayılmaz)', () {
      expect(policy.characterCount(_question('a?', ['b.', 'c,'])), 6);
    });
  });

  group('Unicode grapheme cluster', () {
    test('harekeli Arapça kelime: hareke ayrı sayılmaz (4 harf, 3 hareke)', () {
      // kâf+kesre, te+üstün, elif, be+dammetân: 7 kod noktası, 4 grapheme.
      const word = 'كِتَابٌ';
      expect(word.runes.length, 7);
      expect(policy.characterCount(_question(word, ['x', 'y'])), 4 + 2);
      // Harekesiz yazım aynı sayıyı verir.
      const plain = 'كتاب';
      expect(
        policy.characterCount(_question(plain, ['x', 'y'])),
        policy.characterCount(_question(word, ['x', 'y'])),
      );
    });

    test('şıkta harekeli Arapça kelime de grapheme olarak sayılır', () {
      const word = 'كِتَابٌ';
      expect(policy.characterCount(_question('', [word, word])), 8);
    });

    test('birleşik emoji (ZWJ dizisi) 1 sayılır', () {
      const family = '\u{1F468}‍\u{1F469}‍\u{1F467}';
      expect(family.runes.length, 5);
      expect(policy.characterCount(_question(family, ['x', 'y'])), 1 + 2);
      // Ten tonlu emoji de tek.
      const thumbs = '\u{1F44D}\u{1F3FD}';
      expect(policy.characterCount(_question(thumbs, ['x', 'y'])), 1 + 2);
    });

    test('Türkçe İ ve ı tek karakterdir; birleşik I + nokta da tek', () {
      expect(policy.characterCount(_question('İıİı', ['x', 'y'])), 4 + 2);
      expect(
        policy.characterCount(_question('İstanbul ıslak', ['x', 'y'])),
        // İstanbul (8) + ıslak (5) + 2 şık.
        13 + 2,
      );
      // I + birleştirici üst nokta (U+0307) tek grapheme.
      expect(policy.characterCount(_question('İ', ['x', 'y'])), 1 + 2);
      // Büyük/küçük harf dönüşümü sayımı değiştirmez.
      expect(
        policy.characterCount(_question('IİıiŞşĞğ', ['x', 'y'])),
        policy.characterCount(_question('ııiiççğğ', ['x', 'y'])),
      );
    });

    test('süre de grapheme sayısına göre: 30 grapheme = 3 sn', () {
      // 30 harekeli harf: 90 kod noktası, 30 grapheme.
      final text = 'كِتَبٌ' * 5; // 5 × 3 = 15
      final q = _question(text + text, ['', '']); // 30 grapheme
      expect(policy.characterCount(q), 30);
      expect(policy.durationFor(q), const Duration(seconds: 3));
      // 60 grapheme → 6 sn.
      final q60 = _question(text * 4, ['', '']);
      expect(policy.characterCount(q60), 60);
      expect(policy.durationFor(q60), const Duration(seconds: 6));
    });
  });
}
