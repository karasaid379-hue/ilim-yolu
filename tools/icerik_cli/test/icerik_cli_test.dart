import 'dart:convert';
import 'dart:io';

import 'package:icerik_cli/icerik_cli.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('sürüm tanımlı', () {
    expect(icerikCliVersion, isNotEmpty);
  });

  test('--help komutları listeler', () async {
    final result = await runCli(['--help']);
    expect(result.code, exitOk);
    expect(result.out, contains('validate'));
    expect(result.out, contains('stats'));
    expect(result.out, contains('build'));
    final command = await runCli(['validate', '--help']);
    expect(command.code, exitOk);
    expect(command.out, contains('validate'));
  });

  test('bilinmeyen komut veya kök 64 döner', () async {
    final unknown = await runCli(['yok']);
    expect(unknown.code, exitUsage);
    expect(unknown.err, contains('yok'));
    final missing = await runCli(['--root', 'olmayan-klasor', 'validate']);
    expect(missing.code, exitUsage);
    expect(missing.err, contains('Depo kökü bulunamadı'));
  });

  test('gerçek içerik hatasız doğrulanır', () async {
    // Beklenen niyet satırı sayısı klasördeki bütün *.jsonl dosyalarının
    // (geliştirme ve kabul setleri) boş olmayan satırlarıdır; hepsi
    // doğrulanmış ve hiçbiri hatalı olmamalıdır. Satır içeriği yazılmaz.
    final folder = Directory(
      p.join(repoRoot.path, 'content', 'yz-degerlendirme'),
    );
    var lines = 0;
    for (final entry in folder.listSync(recursive: true)) {
      if (entry is! File || p.extension(entry.path).toLowerCase() != '.jsonl') {
        continue;
      }
      lines += const LineSplitter()
          .convert(entry.readAsStringSync())
          .where((line) => line.trim().isNotEmpty)
          .length;
    }
    expect(lines, greaterThanOrEqualTo(90), reason: 'geliştirme seti');

    final result = await runCli(['--root', repoRoot.path, 'validate']);
    expect(result.code, exitOk);
    expect(result.out, contains('$lines niyet satırı: 0 hata'));
  });

  test('hatalı içerik 1 döner ve dosya:satır yazar', () async {
    final root = tempRoot(fixture('hatali/07_id_onek.yaml'));
    final result = await runCli(['--root', root.path, 'validate']);
    expect(result.code, exitFailure);
    expect(
      result.out,
      contains('content/sorular/kukla.yaml:2:7: HATA [id-onek]'),
    );
    expect(result.out, contains('1 hata'));
  });

  test('eksik ya da bozuk şema dosyası hata verir', () async {
    final root = tempRoot(fixture('gecerli/sorular.yaml'));
    final schemaDir = p.join(root.path, 'content', 'schema');
    File(p.join(schemaDir, 'soru.schema.json')).writeAsStringSync('{');
    File(p.join(schemaDir, 'niyet.schema.json'))
        .writeAsStringSync('{"anyOf": []}');
    var result = await runCli(['--root', root.path, 'validate']);
    expect(result.code, exitFailure);
    expect(result.out, contains('soru.schema.json:1:1: HATA [sema-dosyasi]'));
    expect(result.out, contains('desteklenmeyen şema sözcükleri: #: anyOf'));

    File(p.join(schemaDir, 'niyet.schema.json')).deleteSync();
    result = await runCli(['--root', root.path, 'validate']);
    expect(result.out, contains('niyet.schema.json:1:1: HATA [dosya]'));
  });

  test('stats tabloyu yazar', () async {
    final root = tempRoot(fixture('gecerli/sorular.yaml'));
    final result = await runCli(['--root', root.path, 'stats']);
    expect(result.code, exitOk, reason: result.err);
    final lines = result.out.split('\n');
    String row(String topic) =>
        lines.singleWhere((line) => line.startsWith('$topic '));
    // Hadis konusu fidana sorulmaz (-), olmayan hücre nokta ile gösterilir.
    expect(
      row('kuran_hadis.hadis').replaceAll(RegExp(r'\s+'), ' '),
      'kuran_hadis.hadis | - - - | 1 . . | . . 1 | . . . | 2',
    );
    expect(result.out, contains('Toplam 3 soru'));
    expect(
      result.out,
      contains('Durum: taslak 1, inceleme 0, onayli 2, geri_cekildi 0'),
    );
  });

  test('stats hatalı içerikte uyarır ve 1 döner', () async {
    final root = tempRoot(fixture('hatali/07_id_onek.yaml'));
    final result = await runCli(['--root', root.path, 'stats']);
    expect(result.code, exitFailure);
    expect(result.err, contains('id-onek'));
    expect(result.out, contains('Toplam 0 soru'));
  });

  test('geri çekilen soru tabloya girmez', () {
    final table = formatStats(realTree().catalog, const [
      ParsedQuestion(
        file: 'x',
        line: 1,
        id: 'namaz-9001',
        topicId: 'ilmihal.namaz',
        levels: {},
        difficulty: Difficulty.easy,
        status: QuestionStatus.withdrawn,
        data: {},
      ),
    ]);
    expect(table, contains('Toplam 0 soru'));
    expect(table, contains('geri_cekildi 1'));
  });
}
