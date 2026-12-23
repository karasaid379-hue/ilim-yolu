import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:icerik_cli/icerik_cli.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support.dart';

/// Kukla soru kaydı (dinî bilgi içermez).
String _record(String id, String status, {String note = 'Kukla'}) =>
    '''
- id: $id
  konu: ilmihal.namaz
  seviye: [filiz]
  zorluk: kolay
  soru: "Kukla soru metni hangisi?"
  siklar: ["Kukla A", "Kukla B"]
  dogru: 0
  aciklama: "Kukla açıklama metni."
  kaynak: [{ eser: "Kukla Eser", bolum: "Kukla Bölüm", not: "$note" }]
  durum: $status
  yazar: kukla-yazar
  onaylayan: kukla-onay
  onay_tarihi: "2026-01-15"
  surum: 1
''';

final String _allStatuses = [
  _record('namaz-9001', 'taslak'),
  _record('namaz-9002', 'inceleme'),
  _record('namaz-9003', 'onayli'),
  _record('namaz-9004', 'geri_cekildi'),
].join();

/// `build` çalıştırır ve çıktı klasörünü döndürür.
Future<Directory> _build(Directory root, List<String> options) async {
  final out = Directory(p.join(tempDirectory().path, 'out'));
  final result = await runCli([
    '--root',
    root.path,
    'build',
    '--out',
    out.path,
    ...options,
  ]);
  expect(result.code, exitOk, reason: '${result.out}${result.err}');
  return out;
}

File _database(Directory out) => File(p.join(out.path, contentDbFileName));

ContentPackManifest _manifest(Directory out) => ContentPackManifest.fromJson(
  jsonDecode(File(p.join(out.path, manifestFileName)).readAsStringSync())
      as Map<String, Object?>,
);

List<List<Object?>> _select(
  Directory out,
  String sql, [
  List<Object?> parameters = const [],
]) {
  final database = sqlite3.open(_database(out).path, mode: OpenMode.readOnly);
  try {
    return [
      for (final row in database.select(sql, parameters)) row.values.toList(),
    ];
  } finally {
    database.close();
  }
}

List<Object?> _ids(Directory out) => [
  for (final row in _select(out, 'SELECT id FROM questions ORDER BY id'))
    row.single,
];

Map<Object?, Object?> _meta(Directory out) => {
  for (final row in _select(out, 'SELECT "key", value FROM pack_meta'))
    row.first: row.last,
};

void main() {
  test('iki derleme aynı sha256; tarih yalnızca manifestte', () async {
    final root = tempRoot(fixture('gecerli/sorular.yaml'));
    final first = await _build(root, ['--created-at', '2026-01-01T00:00:00Z']);
    final second = await _build(root, ['--created-at', '2027-06-30T12:00:00Z']);

    final manifest = _manifest(first);
    expect(manifest.sha256, _manifest(second).sha256);
    expect(
      _database(second).readAsBytesSync(),
      _database(first).readAsBytesSync(),
    );
    expect(
      manifest.sha256,
      '${sha256.convert(_database(first).readAsBytesSync())}',
    );
    expect(manifest.createdAt, DateTime.utc(2026));
    expect(_manifest(second).createdAt, DateTime.utc(2027, 6, 30, 12));
    expect(manifest.packVersion, defaultPackVersion);
    expect(manifest.schemaVersion, contentSchemaVersion);
    expect(first.listSync(), hasLength(2));
  });

  test('yayın paketine yalnızca onaylılar girer', () async {
    final out = await _build(tempRoot(_allStatuses), [
      '--pack-version',
      '2.0.0',
    ]);
    expect(_ids(out), ['namaz-9003']);
    expect(_manifest(out).dev, isFalse);
    expect(_manifest(out).questionCount, 1);
    expect(_manifest(out).packVersion, '2.0.0');
    expect(_meta(out), containsPair('dev', 'false'));
    expect(_meta(out), containsPair('pack_version', '2.0.0'));
  });

  test('--include-drafts paketi dev yapar, geri çekilen girmez', () async {
    final out = await _build(tempRoot(_allStatuses), ['--include-drafts']);
    expect(_ids(out), ['namaz-9001', 'namaz-9002', 'namaz-9003']);
    expect(_manifest(out).dev, isTrue);
    expect(_meta(out), containsPair('dev', 'true'));
  });

  test('onaylı soru yoksa uyarıyla geçerli boş paket üretir', () async {
    final root = tempRoot(_record('namaz-9001', 'taslak'));
    final out = Directory(p.join(tempDirectory().path, 'out'));
    final result = await runCli([
      '--root',
      root.path,
      'build',
      '--out',
      out.path,
    ]);

    expect(result.code, exitOk, reason: result.err);
    expect(result.out, contains('UYARI: pakete girecek soru yok'));
    expect(_manifest(out).questionCount, 0);
    expect(_ids(out), isEmpty);
    expect(_select(out, 'SELECT count(*) FROM topics').single.single, 33);
  });

  group('doğrulama hatasında paket üretilmez', () {
    Future<void> expectNoPack(String questions, String code) async {
      final root = tempRoot(questions);
      final out = Directory(p.join(tempDirectory().path, 'out'));
      for (final options in [
        <String>[],
        ['--include-drafts'],
      ]) {
        final result = await runCli([
          '--root',
          root.path,
          'build',
          '--out',
          out.path,
          ...options,
        ]);
        expect(result.code, exitFailure);
        expect(result.err, contains('[$code]'));
        expect(result.err, contains('paket üretilmedi'));
        expect(out.existsSync(), isFalse);
      }
    }

    test('kural hatası', () async {
      await expectNoPack(fixture('hatali/07_id_onek.yaml'), 'id-onek');
    });

    test('onaylı soruda DOĞRULANACAK notu', () async {
      await expectNoPack(
        _record('namaz-9001', 'onayli', note: 'DOĞRULANACAK: sayfa'),
        'dogrulanacak-notu',
      );
    });
  });

  test('yayın paketi taslaktaki DOĞRULANACAK notundan etkilenmez', () async {
    final out = await _build(
      tempRoot(
        _record('namaz-9001', 'taslak', note: 'DOĞRULANACAK') +
            _record('namaz-9002', 'onayli'),
      ),
      const [],
    );
    expect(_ids(out), ['namaz-9002']);
  });

  test('bozuk seçenekler 64 döner', () async {
    for (final options in [
      ['--created-at', 'dun'],
      ['--pack-version', '  '],
    ]) {
      final result = await runCli([
        '--root',
        repoRoot.path,
        'build',
        ...options,
      ]);
      expect(result.code, exitUsage, reason: '$options');
      expect(result.err, contains(options.first));
    }
  });

  test('yazılamayan klasörde 1 döner', () async {
    final blocker = File(p.join(tempDirectory().path, 'dosya'))
      ..writeAsStringSync('kukla');
    final result = await runCli([
      '--root',
      tempRoot(_allStatuses).path,
      'build',
      '--out',
      blocker.path,
    ]);
    expect(result.code, exitFailure);
    expect(result.err, contains('paket yazılamadı'));
  });

  test('--out verilmezse tools/icerik_cli/out kullanılır', () async {
    final root = tempRoot(_allStatuses);
    final result = await runCli(['--root', root.path, 'build']);
    expect(result.code, exitOk, reason: result.err);
    expect(
      _database(Directory(p.join(root.path, 'tools', 'icerik_cli', 'out')))
          .existsSync(),
      isTrue,
    );
  });

  test('YAML alanları modele eşlenir; editör notu pakete girmez', () {
    final question = toQuestion(
      const ParsedQuestion(
        file: 'x',
        line: 1,
        id: 'namaz-9001',
        topicId: 'ilmihal.namaz',
        levels: {AgeLevel.filiz},
        difficulty: Difficulty.easy,
        status: QuestionStatus.approved,
        data: {
          'soru': 'Kukla soru?',
          'siklar': ['A', 'B'],
          'dogru': 1.0,
          'aciklama': 'Kukla açıklama.',
          'aciklama_sade': null,
          'kaynak': [
            {
              'eser': 'Kukla Eser',
              'yayinevi': 'Kukla Yayın',
              'baski': '2',
              'cilt': 1,
              'sayfa': 34.0,
              'bolum': 'Kukla Bölüm',
              'url': 'https://example.org/kukla',
              'not': 'editör notu',
            },
            {'eser': 'İkinci Eser', 'sayfa': '5-6', 'bolum': null},
          ],
          'ayet': {'sure': 'Kukla', 'ayet': '1', 'meal_kaynagi': 'Kukla Meal'},
          'etiketler': ['bir'],
          'inceleme_notu': 'editör notu',
          'surum': 2,
        },
      ),
    );

    expect(question.answerIndex, 1);
    expect(question.explanationSimple, isNull);
    expect(question.sources, const [
      SourceRef(
        title: 'Kukla Eser',
        publisher: 'Kukla Yayın',
        url: 'https://example.org/kukla',
        locator: 'Baskı: 2, Cilt 1, s. 34, Kukla Bölüm',
      ),
      SourceRef(title: 'İkinci Eser', locator: 's. 5-6'),
    ]);
    expect(question.hadith, isNull);
    expect(
      question.ayah,
      const AyahRef(surah: 'Kukla', ayah: '1', translationSource: 'Kukla Meal'),
    );
    expect(question.tags, ['bir']);
    expect(question.version, 2);
  });

  group('gerçek içerik, --include-drafts', () {
    late Directory out;

    setUpAll(() async {
      // tearDown grup sonuna kadar beklemeli; klasörü elle yönetiyoruz.
      out = Directory.systemTemp.createTempSync('icerik_cli_gercek');
      final result = await runCli([
        '--root',
        repoRoot.path,
        'build',
        '--include-drafts',
        '--out',
        out.path,
      ]);
      expect(result.code, exitOk, reason: '${result.out}${result.err}');
    });

    tearDownAll(() => out.deleteSync(recursive: true));

    test('geri çekilmemiş soruların hepsi pakette', () {
      // Sayı elle yazılmaz: soru bankası büyüdükçe beklenti content/'ten gelir.
      final expected = [
        for (final question in checkContent(repoRoot).questions)
          if (question.status != QuestionStatus.withdrawn) question.id,
      ]..sort();
      expect(expected, isNotEmpty);
      expect(_manifest(out).questionCount, expected.length);
      expect([..._ids(out)]..sort(), expected);
      expect(
        _select(out, 'SELECT count(*) FROM hadith_refs').single.single,
        greaterThan(0),
      );
      expect(_select(out, 'PRAGMA foreign_key_check'), isEmpty);
    });

    test('topic_aliases konu ağacındaki bütün anahtar kelimeleri içerir', () {
      final aliases = realTree().catalog.aliases;
      expect(
        {
          for (final row in _select(
            out,
            'SELECT topic_id, alias FROM topic_aliases',
          ))
            (row.first, row.last),
        },
        {
          for (final MapEntry(:key, :value) in aliases.entries)
            for (final alias in value) (key, alias),
        },
      );
      expect(aliases, hasLength(33));
    });

    test('FTS araması Türkçe karakterlerle uçtan uca çalışır', () {
      List<Object?> search(String input) => [
        for (final row in _select(
          out,
          'SELECT question_id FROM questions_fts WHERE questions_fts MATCH ? '
          'ORDER BY question_id',
          [buildFtsQuery(input)],
        ))
          row.single,
      ];

      expect(search('namaz'), contains('namaz-0001'));
      expect(search('oruç'), containsAll(['oruc-0001', 'oruc-0002']));
      expect(search('OruÇ'), search('oruç'));
      expect(search('oruc'), search('oruç'));
      expect(search('Risale'), contains('bediuzzaman-0001'));
      expect(search('risale-i nur'), contains('bediuzzaman-0001'));
      // Metninde ve konu adında geçmez; grup adıyla bulunur.
      expect(search('Risale'), contains('soz-0001'));
      expect(search('kuran'), contains('kuran-0001'));
      expect(search('namaz'), isNot(contains('oruc-0001')));
    });
  });
}
