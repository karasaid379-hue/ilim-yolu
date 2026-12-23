import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  test('paketlenen SQLite FTS5 içerir ve drift ayarından eski değildir', () {
    // build.yaml sql sürümü 3.45.
    expect(sqlite3.version.versionNumber, greaterThanOrEqualTo(3045000));
    final database = sqlite3.openInMemory();
    addTearDown(database.close);
    database
      ..execute(
        'CREATE VIRTUAL TABLE t USING fts5'
        "(x, tokenize = 'unicode61 remove_diacritics 2')",
      )
      ..execute("INSERT INTO t (x) VALUES ('kukla metin')");
    expect(
      database.select('SELECT x FROM t WHERE t MATCH ?', ['"kuk"*']),
      hasLength(1),
    );
  });
}
