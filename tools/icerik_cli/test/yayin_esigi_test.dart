// `build --release` eşikleri, sayım kuralları ve manifest (ADR 0028).
import 'dart:convert';
import 'dart:io';

import 'package:icerik_cli/icerik_cli.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support.dart';
import 'yapay.dart';

/// Kimlik öneki sıraya göre değiştirilmiş kayıt listesi üzerinde eşikler.
List<String> _problems(List<Map<String, Object?>> records) =>
    releaseProblems(records.map(parsedRecord).toList(), realTree().catalog);

/// Koşulu sağlayan kayıtlardan yalnız [keep] tanesini bırakır; geri kalanını
/// [change] ile başka kovaya taşır.
List<Map<String, Object?>> _limit(
  bool Function(Map<String, Object?>) matches,
  int keep,
  Map<String, Object?> Function(Map<String, Object?>) change,
) {
  var seen = 0;
  return [
    for (final record in syntheticRecords())
      if (matches(record) && seen++ >= keep) change(record) else record,
  ];
}

Future<({int code, String out, String err})> _release(
  Directory root,
  Directory out, [
  List<String> options = const [],
]) => runCli([
  '--root',
  root.path,
  'build',
  '--release',
  '--out',
  out.path,
  '--created-at',
  '2026-02-01T00:00:00Z',
  ...options,
]);

void main() {
  test('yapay küme bütün eşikleri karşılar', () {
    expect(_problems(syntheticRecords()), isEmpty);
  });

  test('toplam: 299 düşer, 300 geçer', () {
    final records = syntheticRecords();
    expect(_problems(records.sublist(0, 299)), [
      'yayın eşiği: toplam onaylı soru 299/300',
    ]);
  });

  test('grup: 40 geçer, 39 düşer', () {
    bool siyer(Map<String, Object?> r) => r['konu'] == 'siyer_ahlak.siyer';
    Map<String, Object?> move(Map<String, Object?> r) => {
      ...r,
      'konu': 'risale.sozler',
    };
    expect(_problems(_limit(siyer, 40, move)), isEmpty);
    expect(_problems(_limit(siyer, 39, move)), [
      'yayın eşiği: grup siyer_ahlak 39/40',
    ]);
  });

  for (final (name, minimum, other) in [
    ('kolay', 90, 'orta'),
    ('orta', 90, 'kolay'),
    ('zor', 60, 'kolay'),
  ]) {
    test('zorluk $name: $minimum geçer, ${minimum - 1} düşer', () {
      bool matches(Map<String, Object?> r) => r['zorluk'] == name;
      // Her gruptan eşit bırakılır ki hücre eşiği etkilenmesin.
      List<Map<String, Object?>> only(int keep) {
        final perGroup = <Object?, int>{};
        var total = 0;
        return [
          for (final record in syntheticRecords())
            if (matches(record) &&
                (total >= keep ||
                    (perGroup[record['konu']] =
                            1 + (perGroup[record['konu']] ?? 0)) >
                        (keep + 4) ~/ 5 ||
                    ++total > keep))
              {...record, 'zorluk': other}
            else
              record,
        ];
      }

      expect(_problems(only(minimum)), isEmpty);
      expect(_problems(only(minimum - 1)), [
        'yayın eşiği: zorluk $name ${minimum - 1}/$minimum',
      ]);
    });
  }

  test('hücre: 8 geçer, 7 düşer', () {
    bool cell(Map<String, Object?> r) =>
        r['konu'] == 'risale.sozler' && r['zorluk'] == 'zor';
    Map<String, Object?> move(Map<String, Object?> r) => {
      ...r,
      'zorluk': 'kolay',
    };
    expect(_problems(_limit(cell, 8, move)), isEmpty);
    expect(_problems(_limit(cell, 7, move)), [
      'yayın eşiği: hücre risale × zor 7/8',
    ]);
  });

  test('seviyeler: 40 / 40 / 120; ortak soru birleşimde bir kez', () {
    // 40 fidan, 40 filiz, ikisine de uygun 0 → birleşim 80.
    List<Map<String, Object?>> levels({
      required int fidan,
      required int filiz,
      required int both,
    }) => [
      for (final (i, record) in syntheticRecords().indexed)
        {
          ...record,
          'seviye': i < both
              ? ['fidan', 'filiz']
              : i < both + fidan
              ? ['fidan']
              : i < both + fidan + filiz
              ? ['filiz']
              : ['genc'],
        },
    ];

    expect(_problems(levels(fidan: 40, filiz: 80, both: 0)), isEmpty);
    expect(_problems(levels(fidan: 39, filiz: 81, both: 0)), [
      'yayın eşiği: seviye fidan 39/40',
    ]);
    expect(_problems(levels(fidan: 81, filiz: 39, both: 0)), [
      'yayın eşiği: seviye filiz 39/40',
    ]);
    // Ortak 20 soru her iki seviyede sayılır (60 ve 80), birleşimde bir kez.
    expect(_problems(levels(fidan: 40, filiz: 60, both: 20)), isEmpty);
    expect(_problems(levels(fidan: 39, filiz: 60, both: 20)), [
      'yayın eşiği: fidan ∪ filiz (benzersiz) 119/120',
    ]);
  });

  test('fidan sınırı: 12 sözcük ve 3 şık geçer, fazlası düşer', () {
    List<String> withFirst(Map<String, Object?> changes) {
      final records = syntheticRecords();
      records[0] = {...records[0], ...changes};
      return _problems(records);
    }

    String words(int count) => List.filled(count, 'kukla').join(' ');
    expect(withFirst({'soru': '${words(12)} ?'}), isEmpty);
    expect(withFirst({'soru': words(13)}), [
      'fidan sınırı: namaz-0001 13 sözcük (en çok 12)',
    ]);
    expect(
      withFirst({
        'siklar': ['1', '2', '3'],
      }),
      isEmpty,
    );
    expect(
      withFirst({
        'siklar': ['1', '2', '3', '4'],
      }),
      ['fidan sınırı: namaz-0001 4 şık (2–3)'],
    );
  });

  group('build --release', () {
    test('eksik her koşul ayrı satırda; paket üretilmez', () async {
      final root = tempRoot(syntheticSource([syntheticRecord(0)]));
      final out = Directory(p.join(tempDirectory().path, 'out'));
      final result = await _release(root, out);

      expect(result.code, exitFailure);
      expect(out.existsSync(), isFalse);
      final lines = const LineSplitter().convert(result.err);
      // toplam, 5 grup, 3 zorluk, 15 hücre, 2 seviye, birleşim.
      expect(lines.where((l) => l.startsWith('HATA: ')), hasLength(27));
      expect(lines, contains('HATA: yayın eşiği: toplam onaylı soru 1/300'));
      expect(lines.last, contains('27 yayın koşulu'));
    });

    test('--include-drafts ile birlikte kullanılamaz', () async {
      final result = await _release(
        tempRoot(syntheticSource()),
        tempDirectory(),
        ['--include-drafts'],
      );
      expect(result.code, exitUsage);
    });

    test('eşikleri karşılayan küme yayın paketi üretir', () async {
      final records = syntheticRecords()
        ..add({...syntheticRecord(300), 'durum': 'taslak'});
      final root = tempRoot(syntheticSource(records));
      final first = Directory(p.join(tempDirectory().path, 'a'));
      final second = Directory(p.join(tempDirectory().path, 'b'));
      for (final out in [first, second]) {
        final result = await _release(root, out);
        expect(result.code, exitOk, reason: result.err);
      }
      for (final name in [contentDbFileName, manifestFileName]) {
        expect(
          File(p.join(first.path, name)).readAsBytesSync(),
          File(p.join(second.path, name)).readAsBytesSync(),
          reason: name,
        );
      }

      final manifest = ContentPackManifest.fromJson(
        jsonDecode(
          File(p.join(first.path, manifestFileName)).readAsStringSync(),
        ) as Map<String, Object?>,
      );
      expect(manifest.dev, isFalse);
      expect(manifest.trial, isFalse);
      expect(manifest.contentLocale, 'tr');
      expect(manifest.questionCount, 300);
      expect(manifest.approvedQuestionIds, hasLength(300));
      expect(
        manifest.approvedQuestionIds,
        [...manifest.approvedQuestionIds]..sort(),
      );
      expect(manifest.topicCounts, {
        for (final (topic, _) in syntheticTopics) topic: 60,
      });
      expect(manifest.difficultyCounts, {
        'kolay': 100,
        'orta': 100,
        'zor': 100,
      });
      expect(manifest.contentHash, hasLength(64));
      expect(manifest.sources, const [
        PackSourceCredit(
          title: 'Kukla Eser',
          publisher: 'Kukla Yayın',
          edition: '1',
          license: 'Kukla Lisans',
          attribution: 'Kukla Atıf',
        ),
      ]);

      // Onaylayanın adı ne bildirime ne veritabanına girer.
      final needle = latin1.decode(utf8.encode(syntheticApprover));
      for (final name in [contentDbFileName, manifestFileName]) {
        expect(
          latin1.decode(File(p.join(first.path, name)).readAsBytesSync()),
          isNot(contains(needle)),
          reason: name,
        );
      }
    });
  });
}
