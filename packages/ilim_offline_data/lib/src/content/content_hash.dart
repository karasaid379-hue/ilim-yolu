/// Paketin dosya biçiminden bağımsız içerik özeti (ADR 0028).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'content_database.dart';

// Her sorgu bir bölümdür. Kaynak satır kimliği özete girmez; eserin alanları
// sorunun yerine gömülür. `pack_meta` (sürüm ve işaretler) içerik değildir.
const Map<String, String> _sections = {
  'topics': 'SELECT * FROM topics',
  'aliases': 'SELECT * FROM topic_aliases',
  'questions': 'SELECT * FROM questions',
  'question_sources':
      'SELECT q.question_id, q.sort_order, q.locator, s.title, s.author, '
      's.publisher, s.year, s.url, s.license '
      'FROM question_sources q LEFT JOIN sources s ON s.id = q.source_id',
  'sources': 'SELECT title, author, publisher, year, url, license FROM sources',
  'hadith': 'SELECT * FROM hadith_refs',
  'ayah': 'SELECT * FROM ayah_refs',
  'search': 'SELECT question_id, text, topic_name FROM questions_fts',
};

/// [database] içeriğinin SHA-256 özeti (küçük harf, onaltılık).
///
/// Kanonik biçim: bölüm adları sabit sırada; her satır, anahtarları sıralı bir
/// JSON nesnesi; satırlar bu JSON metnine göre sıralı. Sayfa düzeni, satır
/// ekleme sırası ve SQLite sürümü özeti değiştirmez.
Future<String> contentHashOf(ContentDatabase database) async {
  final canonical = StringBuffer();
  for (final MapEntry(key: name, value: sql) in _sections.entries) {
    final rows = [
      for (final row in await database.customSelect(sql).get())
        jsonEncode({
          for (final column in row.data.keys.toList()..sort())
            column: row.data[column],
        }),
    ]..sort();
    canonical
      ..writeln('#$name ${rows.length}')
      ..writeAll(rows, '\n')
      ..writeln();
  }
  return '${sha256.convert(utf8.encode('$canonical'))}';
}
