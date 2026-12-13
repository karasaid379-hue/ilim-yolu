import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/content_pack_writer.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support.dart';

const _writer = ContentPackWriter();

Future<File> _write(
  Directory directory, {
  String name = 'content.db',
  List<Question>? questions,
  bool dev = false,
}) async {
  final file = fileIn(directory, name);
  await _writer.write(
    file,
    catalog: dummyCatalog(),
    questions: questions ?? [fullQuestion(), plainQuestion()],
    packVersion: '9.9.9',
    dev: dev,
  );
  return file;
}

List<Map<String, Object?>> _select(File file, String sql) {
  final database = sqlite3.open(file.path, mode: OpenMode.readOnly);
  try {
    return [for (final row in database.select(sql)) Map.of(row)];
  } finally {
    database.close();
  }
}

void main() {
  test('soruyu ve ilişkili satırları yazar', () async {
    final file = await _write(tempDirectory());

    expect(_select(file, 'SELECT * FROM questions ORDER BY id').first, {
      'id': 'kukla-0001',
      'topic_id': 'kukla.ilk',
      // filiz 2 + yetiskin 8.
      'levels': 10,
      'difficulty': 'orta',
      'text': 'IŞIK kukla sorusu hangisi?',
      'choices_json': '["Kukla A","Kukla B","Kukla C"]',
      'answer_index': 2,
      'explanation': 'Kukla açıklama.',
      'explanation_simple': 'Sade kukla.',
      'tags_json': '["kukla-etiket"]',
      'status': 'onayli',
      'version': 3,
    });
    expect(_select(file, 'SELECT * FROM hadith_refs'), [
      {
        'question_id': 'kukla-0001',
        'collection': 'Kukla Derleme',
        'number': '1',
        'numbering': 'kukla',
        'grade': 'sahih',
        'grader': 'Kukla Kişi',
        'translation_source': 'Kukla Tercüme',
      },
    ]);
    expect(_select(file, 'SELECT * FROM ayah_refs'), [
      {
        'question_id': 'kukla-0001',
        'surah': 'Kukla',
        'ayah': '1-2',
        'translation_source': 'Kukla Meal',
      },
    ]);
    // Ortak eser bir kez yazılır, yer bilgisi soruya aittir.
    expect(_select(file, 'SELECT id, title FROM sources ORDER BY id'), [
      {'id': 1, 'title': 'Başka Eser'},
      {'id': 2, 'title': 'Kukla Eser'},
    ]);
    expect(
      _select(
        file,
        'SELECT question_id, source_id, sort_order, locator '
        'FROM question_sources ORDER BY question_id, sort_order',
      ).map((row) => row.values.toList()),
      [
        ['kukla-0001', 2, 0, 's. 1'],
        ['kukla-0001', 1, 1, null],
        ['ornek-0001', 2, 0, 's. 9'],
      ],
    );
  });

  test('konuları, takma adları ve pack_meta bilgisini yazar', () async {
    final file = await _write(tempDirectory(), dev: true);

    expect(
      _select(
        file,
        'SELECT id, group_id, parent_id, sort_order, min_level '
        'FROM topics ORDER BY id',
      ).map((row) => row.values.toList()),
      [
        ['kukla', 'kukla', null, 0, null],
        ['kukla.ilk', 'kukla', 'kukla', 0, 0],
        ['ornek', 'ornek', null, 1, null],
        ['ornek.iki', 'ornek', 'ornek', 1, 2],
      ],
    );
    // Yinelenen takma ad tek satırdır; konu içindeki sıra korunur.
    expect(
      _select(
        file,
        'SELECT topic_id, alias, alias_norm FROM topic_aliases ORDER BY rowid',
      ).map((row) => row.values.toList()),
      [
        ['kukla', 'Kukla', 'kukla'],
        ['kukla.ilk', "İlk'in adı", 'ilkin adi'],
        ['kukla.ilk', 'birinci', 'birinci'],
        ['ornek.iki', 'ikinci', 'ikinci'],
      ],
    );
    expect(
      {
        for (final row in _select(file, 'SELECT "key", value FROM pack_meta'))
          row['key']: row['value'],
      },
      {
        'dev': 'true',
        'pack_version': '9.9.9',
        'question_count': '2',
        'schema_version': '$contentSchemaVersion',
      },
    );
    expect(_select(file, 'PRAGMA user_version').single.values.single, 1);
    expect(_select(file, 'PRAGMA foreign_key_check'), isEmpty);
  });

  test('FTS sütunları normalize yazılır ve sorguyla eşleşir', () async {
    final file = await _write(tempDirectory());
    final database = sqlite3.open(file.path, mode: OpenMode.readOnly);
    addTearDown(database.close);
    List<Object?> search(String input) => [
      for (final row in database.select(
        'SELECT question_id FROM questions_fts WHERE questions_fts MATCH ? '
        'ORDER BY question_id',
        [buildFtsQuery(input)],
      ))
        row['question_id'],
    ];

    expect(search('ışık'), ['kukla-0001']);
    expect(search('İLK KONU'), ['kukla-0001']);
    expect(search('ornek'), ['ornek-0001']);
    expect(search('konu'), ['kukla-0001', 'ornek-0001']);
    // Grup adı metinde geçmese de aranır.
    expect(search('grup'), ['kukla-0001', 'ornek-0001']);
    expect(search('ÖRNEK GRUP'), ['ornek-0001']);
    expect(search('olmayan'), isEmpty);
  });

  test('aynı girdi, sırası farklı olsa da aynı baytları üretir', () async {
    final directory = tempDirectory();
    final first = await _write(directory, name: 'a.db');
    final second = await _write(
      directory,
      name: 'b.db',
      questions: [plainQuestion(), fullQuestion()],
    );
    expect(second.readAsBytesSync(), first.readAsBytesSync());
  });

  test('var olan dosyanın üzerine yazar ve geçici dosya bırakmaz', () async {
    final directory = tempDirectory();
    final file = fileIn(directory)..writeAsStringSync('eski');
    fileIn(directory, 'content.db.tmp').writeAsStringSync('yarım kalmış');

    await _write(directory);

    expect(_select(file, 'SELECT id FROM questions'), hasLength(2));
    expect(directory.listSync(), hasLength(1));
  });

  test('hata olursa hedef dosya değişmez', () async {
    final directory = tempDirectory();
    final file = await _write(directory);
    final before = file.readAsBytesSync();

    await expectLater(
      _write(directory, questions: [plainQuestion(), plainQuestion()]),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      _writer.write(
        file,
        catalog: TopicCatalog(groups: const [], topics: const []),
        questions: [plainQuestion()],
        packVersion: '1',
        dev: false,
      ),
      throwsArgumentError,
    );

    expect(file.readAsBytesSync(), before);
    expect(directory.listSync(), hasLength(1));
  });

  test('soru olmadan geçerli paket yazılır', () async {
    final file = await _write(tempDirectory(), questions: const []);
    expect(_select(file, 'SELECT id FROM questions'), isEmpty);
    expect(_select(file, 'SELECT id FROM topics'), hasLength(4));
  });

  group('salt okunur açılış', () {
    test('paketi okur, yazmaya izin vermez', () async {
      final file = await _write(tempDirectory());
      final database = ContentDatabase.openReadOnly(file);
      addTearDown(database.close);

      final rows = await database
          .customSelect('SELECT count(*) AS n FROM questions')
          .getSingle();
      expect(rows.read<int>('n'), 2);
      await expectLater(
        database.customStatement('DELETE FROM pack_meta'),
        throwsA(isA<SqliteException>()),
      );
    });

    test('şema sürümü uyuşmazsa hata atar, dosyayı değiştirmez', () async {
      final file = await _write(tempDirectory());
      final raw = sqlite3.open(file.path)
        ..userVersion = contentSchemaVersion + 1;
      raw.close();
      final before = file.readAsBytesSync();

      expect(
        () => ContentDatabase.openReadOnly(file),
        throwsA(
          isA<ContentSchemaMismatch>().having(
            (e) => e.found,
            'found',
            contentSchemaVersion + 1,
          ),
        ),
      );
      expect(file.readAsBytesSync(), before);
    });

    test('olmayan veya veritabanı olmayan dosyada hata atar', () {
      final directory = tempDirectory();
      expect(
        () => ContentDatabase.openReadOnly(fileIn(directory, 'yok.db')),
        throwsA(isA<SqliteException>()),
      );
      final broken = fileIn(directory)..writeAsStringSync('kukla ' * 200);
      expect(
        () => ContentDatabase.openReadOnly(broken),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
