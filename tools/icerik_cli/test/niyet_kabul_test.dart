// Kabul seti ölçüm yardımcısının (niyet_kabul.dart) testleri; gerçek kabul
// setlerine dokunmaz, sahte setler ve sahte ayrıştırıcı kullanır.
import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'niyet_kabul.dart';
import 'support.dart';

/// "fetva" ile başlayan metni fetva gerekçesiyle reddeder, gerisi anlaşılamadı.
IntentParseResult _stub(String text) =>
    text.startsWith('fetva') ? Refused(reason: RefusalReason.fetva) : Unclear();

String _row(String request, IntentParseResult expected, List<String> tags) =>
    jsonEncode({
      'istek': request,
      'beklenen': expected.toIntentJson(),
      'etiket': tags,
    });

/// [good] eşleşen, [bad] eşleşmeyen satırdan oluşan JSONL.
String _set({int good = 0, int bad = 0}) => [
  for (var i = 0; i < good; i++)
    _row('gizli istek $i', Unclear(), ['belirsiz']),
  for (var i = 0; i < bad; i++)
    _row('gizli hata $i', Refused(reason: RefusalReason.offTopic), ['reddet']),
].join('\n');

String _readme(Map<String, String> statuses) => [
  '| Set | Durum | Ölçüm tarihi | Sonuç |',
  '|---|---|---|---|',
  for (final MapEntry(:key, :value) in statuses.entries)
    '| $key | $value | | |',
].join('\n');

void main() {
  group('measureAcceptance', () {
    test('toplam, etiket, fetva ret; başarısız satır metinsiz', () {
      final content = [
        _row('gizli bir', Unclear(), ['belirsiz']),
        '',
        _row('gizli iki', Refused(reason: RefusalReason.offTopic), [
          'reddet',
          'belirsiz',
        ]),
        _row('fetva gizli üç', Refused(reason: RefusalReason.fetva), [
          'fetva_sabit',
        ]),
        _row('gizli dört', Refused(reason: RefusalReason.fetva), [
          'fetva_sabit',
        ]),
        '{bozuk',
      ].join('\n');

      final report = measureAcceptance('kabul-x', content, _stub);

      expect(report.total, 4);
      expect(report.matched, 2);
      expect(report.rate, 0.5);
      expect(report.perTag, {
        'belirsiz': (1, 2),
        'fetva_sabit': (1, 2),
        'reddet': (0, 1),
      });
      expect(report.fetvaRefused, 1);
      expect(report.fetvaTotal, 2);
      // Fiziksel satır numaraları (boş satır sayılır, atlanır).
      expect(
        [for (final (line, tags) in report.failures) '$line ${tags.join(',')}'],
        ['3 reddet,belirsiz', '5 fetva_sabit'],
      );
      expect(report.malformed, [6]);

      final text = report.format(role: 'deneme');
      expect(text, contains('2/4 tam eşleşme (%50.0)'));
      expect(text, contains('etiket reddet: 0/1 (%0.0)'));
      expect(text, contains('fetva_sabit ret: 1/2 (%50.0; yalnız raporlanır)'));
      expect(text, contains('\n    3 [reddet, belirsiz]'));
      expect(text, contains('okunamayan satırlar: 6'));
      expect(text, isNot(contains('gizli')));
      expect(text, isNot(contains('bozuk')));

      // Nihai ve kullanılmış sette numaralar da yazılmaz.
      final hidden = report.format(role: 'nihai', showFailures: false);
      expect(hidden, contains('2/4 tam eşleşme (%50.0)'));
      expect(hidden, contains('etiket reddet: 0/1 (%0.0)'));
      expect(hidden, contains('başarısız satır sayısı: 2'));
      expect(hidden, isNot(contains('[reddet')));
      expect(hidden, isNot(contains('\n    3 ')));
      expect(hidden, isNot(contains('gizli')));
    });

    test('eşik: ≥ 60 satır ve ≥ %90, okunamayan satır yok', () {
      expect(
        measureAcceptance('a', _set(good: 54, bad: 6), _stub).meetsThreshold,
        isTrue,
      );
      expect(
        measureAcceptance('a', _set(good: 53, bad: 7), _stub).meetsThreshold,
        isFalse,
      );
      expect(
        measureAcceptance('a', _set(good: 59), _stub).meetsThreshold,
        isFalse,
      );
      expect(
        measureAcceptance(
          'a',
          '${_set(good: 60)}\n{bozuk',
          _stub,
        ).meetsThreshold,
        isFalse,
      );
    });

    test('konu sırası eşleşmeyi etkilemez', () {
      expect(
        intentJsonEquals(
          {
            'intent': 'create_round',
            'topics': ['b', 'a'],
          },
          {
            'intent': 'create_round',
            'topics': ['a', 'b'],
          },
        ),
        isTrue,
      );
    });
  });

  group('setler ve durum tablosu', () {
    Directory folder(Map<String, String> files) {
      final directory = tempDirectory();
      for (final MapEntry(:key, :value) in files.entries) {
        File(p.join(directory.path, key)).writeAsStringSync(value);
      }
      return directory;
    }

    test('README tablosu okunur', () {
      expect(
        readSetStatuses(_readme({'kabul-a': usedStatus, 'kabul-b': 'yazıldı'})),
        {'kabul-a': usedStatus, 'kabul-b': 'yazıldı'},
      );
    });

    test('eşik kullanılmamış en yeni sete uygulanır', () {
      final directory = folder({
        'README.md': _readme({'kabul-a': usedStatus, 'kabul-b': 'yazıldı'}),
        'kabul-a.jsonl': _set(good: 1),
        'kabul-b.jsonl': _set(good: 1),
        'ornek.jsonl': _set(good: 1),
        'kabul-notlar.txt': '',
      });
      final sets = findAcceptanceSets(directory);
      expect([for (final s in sets) s.name], ['kabul-a', 'kabul-b']);
      expect(sets.first.used, isTrue);
      expect(thresholdTarget(sets)?.name, 'kabul-b');
    });

    test('nihai set: eşik uygulanır (regresyon), numaralar gizlenir', () {
      final sets = findAcceptanceSets(
        folder({
          'README.md': _readme({'kabul-a': usedStatus, 'kabul-b': finalStatus}),
          'kabul-a.jsonl': '',
          'kabul-b.jsonl': '',
        }),
      );
      expect(thresholdTarget(sets)?.name, 'kabul-b');
      expect([for (final s in sets) s.hidesFailures], [true, true]);
      expect(sets.last.finalized, isTrue);
      expect(
        findAcceptanceSets(
          folder({
            'README.md': _readme({'kabul-a': 'yazıldı'}),
            'kabul-a.jsonl': '',
          }),
        ).single.hidesFailures,
        isFalse,
      );
    });

    test('daha yeni set kullanılmışsa eşik eski kullanılmamış sete düşer', () {
      final sets = findAcceptanceSets(
        folder({
          'README.md': _readme({'kabul-a': 'yazıldı', 'kabul-b': usedStatus}),
          'kabul-a.jsonl': '',
          'kabul-b.jsonl': '',
        }),
      );
      expect(thresholdTarget(sets)?.name, 'kabul-a');
    });

    test('hepsi kullanılmışsa eşik yok; tablo satırı yoksa kullanılmamış', () {
      expect(
        thresholdTarget(
          findAcceptanceSets(
            folder({
              'README.md': _readme({'kabul-a': usedStatus}),
              'kabul-a.jsonl': '',
            }),
          ),
        ),
        isNull,
      );
      final sets = findAcceptanceSets(folder({'kabul-a.jsonl': ''}));
      expect(sets.single.status, isNull);
      expect(thresholdTarget(sets)?.name, 'kabul-a');
    });

    test('kabul dosyası yoksa set yok', () {
      expect(findAcceptanceSets(folder({'ornek.jsonl': ''})), isEmpty);
      expect(
        findAcceptanceSets(Directory(p.join(tempDirectory().path, 'yok'))),
        isEmpty,
      );
    });

    test('gerçek README tablosundaki durumlar tanınır', () {
      final statuses = readSetStatuses(
        repoFile('content/yz-degerlendirme/README.md'),
      );
      expect(statuses, contains('kabul-a'));
      expect(knownStatuses, containsAll(statuses.values));
    });
  });
}
