import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../tool/src/niyet_olcum/freeze.dart';
import 'support.dart';

/// Dondurma kaydındaki istem özeti denetimi (kod incelemesi küçük 9).
void main() {
  Future<FreezeRecord> collect(Directory root) => FreezeRecord.collect(
    root: root,
    setBytes: utf8.encode('x'),
    catalogVersion: 'k1',
    outcomes: const [],
    now: DateTime.utc(2026, 12, 19),
    git: (_) async => (commit: 'abc', dirty: false),
  );

  test('promptDigest sunucudakiyle aynı tanım: depodaki her istem kendi '
      'SURUMLER.json özetiyle eşleşir', () {
    final dir = repoFile('backend/ilim_server/prompts');
    final versions = jsonDecode(
      File('${dir.path}/SURUMLER.json').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(versions, isNotEmpty);
    for (final MapEntry(:key, :value) in versions.entries) {
      final declared = (value! as Map<String, Object?>)['sha256'];
      expect(
        promptDigest(File('${dir.path}/$key.md').readAsStringSync()),
        declared,
        reason: key,
      );
    }
  });

  test('CRLF ile çıkarılmış istem dosyası eşleşiyor sayılır', () async {
    final root = tempRepo();
    final file = File(
      '${root.path}/backend/ilim_server/prompts/quiz_intent_v2.md',
    );
    file.writeAsStringSync(file.readAsStringSync().replaceAll('\n', '\r\n'));
    final record = await collect(root);
    final v2 = record.prompts.singleWhere((p) => p.name == 'quiz_intent_v2');
    expect(v2.fileMatches, isTrue);
  });

  test('içeriği değişen istem dosyası EŞLEŞMİYOR', () async {
    final root = tempRepo();
    File('${root.path}/backend/ilim_server/prompts/quiz_intent_v2.md')
        .writeAsStringSync('Değişmiş istem.\n');
    final record = await collect(root);
    final v2 = record.prompts.singleWhere((p) => p.name == 'quiz_intent_v2');
    expect(v2.fileMatches, isFalse);
    final b = StringBuffer();
    record.writeTo(b);
    expect(b.toString(), contains('quiz_intent_v2: aktif'));
    expect(b.toString(), contains('EŞLEŞMİYOR'));
  });
}
