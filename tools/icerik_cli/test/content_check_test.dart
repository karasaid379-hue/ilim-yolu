// content/sorular klasöründeki dosyaların bulunması.
import 'dart:io';

import 'package:icerik_cli/icerik_cli.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support.dart';

void main() {
  Directory questionsIn(Directory root) =>
      Directory(p.join(root.path, 'content', 'sorular'));

  test('büyük harfli uzantılar da okunur, tanınmayan dosya uyarılır', () {
    final root = tempRoot(fixture('hatali/07_id_onek.yaml'));
    final folder = questionsIn(root).path;
    File(p.join(folder, 'kukla.yaml')).renameSync(p.join(folder, 'kukla.YAML'));
    File(p.join(folder, 'ek.Yml')).writeAsStringSync('# boş\n');
    File(p.join(folder, 'unutulan.yaml.txt')).writeAsStringSync('');
    // Belge ve gizli dosyalar sessizce atlanır.
    File(p.join(folder, 'README.md')).writeAsStringSync('');
    File(p.join(folder, '.gitkeep')).writeAsStringSync('');

    final report = checkContent(root);

    expect(report.questionFileCount, 2);
    expect(
      // Konu ağacının kendi uyarıları bu testin konusu değil.
      report.diagnostics
          .where((d) => d.file.startsWith('content/sorular/'))
          .map((d) => (d.file, d.code, d.isError)),
      unorderedEquals([
        ('content/sorular/ek.Yml', 'bos-dosya', false),
        ('content/sorular/kukla.YAML', 'id-onek', true),
        ('content/sorular/unutulan.yaml.txt', 'taninmayan-dosya', false),
      ]),
    );
  });

  for (final (name, change) in [
    ('boş', (Directory folder) => folder.listSync().single.deleteSync()),
    ('eksik', (Directory folder) => folder.deleteSync(recursive: true)),
  ]) {
    test('soru klasörü $name ise hata verir', () async {
      final root = tempRoot('');
      change(questionsIn(root));

      final result = await runCli(['--root', root.path, 'validate']);

      expect(result.code, exitFailure);
      expect(
        result.out,
        contains('content/sorular:1:1: HATA [soru-dosyasi-yok]'),
      );
    });
  }
}
