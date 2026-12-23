import 'package:ilim_core/src/assistant/text/turkish_tokens.dart';
import 'package:test/test.dart';

void main() {
  group('tokenize', () {
    test('normalleştirip ayırır; kesme işareti eki ayırmaz', () {
      expect(tokenize("Risale-i Nur'dan 20 SORU!"), [
        'risale',
        'i',
        'nurdan',
        '20',
        'soru',
      ]);
    });

    test('boş metin boş liste', () {
      expect(tokenize(''), isEmpty);
      expect(tokenize('  ?! '), isEmpty);
    });
  });

  group('stemsOf', () {
    test('çoğul ve hâl eklerini atar', () {
      expect(stemsOf('meleklerden'), containsAll(['melek', 'meleklerden']));
      expect(stemsOf('namazdan'), contains('namaz'));
      expect(stemsOf('oructan'), contains('oruc'));
    });

    test('en uzun kök önce gelir', () {
      final stems = stemsOf('meleklerden');
      expect(stems.first, 'meleklerden');
      for (var i = 1; i < stems.length; i++) {
        expect(stems[i].length, lessThanOrEqualTo(stems[i - 1].length));
      }
    });

    test('kök en az iki harf kalır', () {
      for (final stem in stemsOf('ada')) {
        expect(stem.length, greaterThanOrEqualTo(2));
      }
    });

    test('yapım eki -luk atılmaz: zorluk zor sayılmaz', () {
      expect(stemsOf('zorluk'), isNot(contains('zor')));
    });
  });

  group('readNumber', () {
    NumberMatch? read(String text, [int start = 0]) =>
        readNumber(tokenize(text), start);

    test('rakamlar', () {
      expect(read('25 soru'), (value: 25, start: 0, end: 1));
      expect(read('100'), (value: 100, start: 0, end: 1));
      expect(read('12345'), isNull);
    });

    test('birler, onlar ve bileşikler', () {
      expect(read('sifir')?.value, 0);
      expect(read('dokuz')?.value, 9);
      expect(read('on')?.value, 10);
      expect(read('yirmi beş tane'), (value: 25, start: 0, end: 2));
      expect(read('doksan dokuz')?.value, 99);
      expect(read('kırk'), (value: 40, start: 0, end: 1));
    });

    test('"on sıfır" bileşik sayılmaz', () {
      expect(read('on sıfır'), (value: 10, start: 0, end: 1));
    });

    test('yüz', () {
      expect(read('yüz soru')?.value, 100);
    });

    test('0–99 sözcükle eksiksiz', () {
      const units = [
        '',
        'bir',
        'iki',
        'üç',
        'dört',
        'beş',
        'altı',
        'yedi',
        'sekiz',
        'dokuz',
      ];
      const tens = [
        '',
        'on',
        'yirmi',
        'otuz',
        'kırk',
        'elli',
        'altmış',
        'yetmiş',
        'seksen',
        'doksan',
      ];
      for (var n = 1; n < 100; n++) {
        final text = [
          tens[n ~/ 10],
          units[n % 10],
        ].where((w) => w.isNotEmpty).join(' ');
        expect(read(text)?.value, n, reason: text);
      }
    });

    test('başlangıç konumu ve sayı olmayan sözcük', () {
      expect(read('namazdan otuz soru', 1), (value: 30, start: 1, end: 2));
      expect(read('namaz'), isNull);
      expect(read('namaz', 5), isNull);
    });
  });

  group('damerauLevenshtein', () {
    test('temel durumlar', () {
      expect(damerauLevenshtein('namaz', 'namaz'), 0);
      expect(damerauLevenshtein('', 'abc'), 3);
      expect(damerauLevenshtein('abc', ''), 3);
      expect(damerauLevenshtein('namz', 'namaz'), 1);
      expect(damerauLevenshtein('namaz', 'nemaz'), 1);
      expect(damerauLevenshtein('namaz', 'namazz'), 1);
    });

    test('komşu harf yer değiştirmesi tek adım', () {
      expect(damerauLevenshtein('melekler', 'meelkler'), 1);
    });

    test('simetrik', () {
      expect(
        damerauLevenshtein('bediuzzaman', 'bediuzaman'),
        damerauLevenshtein('bediuzaman', 'bediuzzaman'),
      );
    });
  });

  group('typoDistance', () {
    test('klavyede komşu harf değişimi 1, komşu olmayan 2', () {
      expect(keyboardNeighbours('a', 's'), isTrue);
      expect(keyboardNeighbours('r', 't'), isTrue);
      expect(keyboardNeighbours('r', 'f'), isTrue);
      expect(keyboardNeighbours('r', 'v'), isFalse);
      expect(keyboardNeighbours('a', 'e'), isFalse);
      expect(typoDistance('namsz', 'namaz'), 1);
      expect(typoDistance('taraf', 'tavaf'), 2);
      expect(typoDistance('yarin', 'yasin'), 2);
      expect(typoDistance('kadar', 'kader'), 2);
    });

    test('silme, ekleme ve yer değiştirme 1', () {
      expect(typoDistance('namaz', 'namaz'), 0);
      expect(typoDistance('namz', 'namaz'), 1);
      expect(typoDistance('namaz', 'namazz'), 1);
      expect(typoDistance('melekler', 'meelkler'), 1);
      expect(typoDistance('', 'abc'), 3);
      expect(typoDistance('abc', ''), 3);
    });

    test('simetrik', () {
      for (final (a, b) in [('taraf', 'tavaf'), ('namsz', 'namaz')]) {
        expect(typoDistance(a, b), typoDistance(b, a));
      }
    });
  });
}
