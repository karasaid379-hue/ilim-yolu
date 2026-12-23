import 'dart:convert';
import 'dart:io';

import 'package:icerik_cli/icerik_cli.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Gerçek depo kökü (testler paket klasöründen çalışır).
final Directory repoRoot = findRepoRoot(Directory.current)!;

/// Depo köküne göre dosyayı okur.
String repoFile(String path) =>
    File(p.join(repoRoot.path, path)).readAsStringSync();

/// Gerçek şema.
JsonSchema schema(String name) => JsonSchema(
  jsonDecode(repoFile('content/schema/$name')) as Map<String, Object?>,
);

/// Gerçek konu ağacı.
TopicTree realTree() => parseTopicTree(
  repoFile('content/schema/konu-agaci.yaml'),
  'konu-agaci.yaml',
).tree!;

/// `test/fixtures` altındaki dosya.
String fixture(String path) =>
    File(p.join('test', 'fixtures', path)).readAsStringSync();

/// Verilen soru örneklerini doğrular.
QuestionValidator validateFixtures(List<String> paths) {
  final validator = QuestionValidator(
    schema: schema('soru.schema.json'),
    tree: realTree(),
  );
  for (final path in paths) {
    validator.addFile(fixture(path), path.split('/').last);
  }
  return validator;
}

/// Doğrulanmış kukla eserler.
final String dummyRegistry = [
  'surum: 1',
  'kaynaklar:',
  for (final name in ['Kukla Eser', 'Kukla Tercüme', 'Kukla Meal'])
    '  - {eser: "$name", yayinevi: "Kukla Yayın", baski_ceviri: "1", '
        'lisans: "Kukla Lisans", atif: "Kukla Atıf"}',
].join('\n');

/// Gerçek şemaları ve ağacı, verilen kukla soru dosyasıyla geçici bir depo
/// köküne kopyalar.
Directory tempRoot(String questions) {
  final root = tempDirectory();
  final schemaDir = Directory(p.join(root.path, 'content', 'schema'))
    ..createSync(recursive: true);
  for (final name in [
    'konu-agaci.yaml',
    'soru.schema.json',
    'niyet.schema.json',
  ]) {
    File(p.join(schemaDir.path, name))
        .writeAsStringSync(repoFile('content/schema/$name'));
  }
  File(p.join(root.path, 'content', 'kaynaklar.yaml'))
      .writeAsStringSync(dummyRegistry);
  Directory(p.join(root.path, 'content', 'sorular')).createSync();
  File(p.join(root.path, 'content', 'sorular', 'kukla.yaml'))
      .writeAsStringSync(questions);
  return root;
}

/// [root] içindeki kaynak kaydı.
File registryIn(Directory root) =>
    File(p.join(root.path, 'content', 'kaynaklar.yaml'));

/// Test sonunda silinen geçici klasör.
Directory tempDirectory() {
  final directory = Directory.systemTemp.createTempSync('icerik_cli_test');
  addTearDown(() => directory.deleteSync(recursive: true));
  return directory;
}

/// Komutu çalıştırıp çıkış kodunu ve çıktıları döndürür.
Future<({int code, String out, String err})> runCli(List<String> args) async {
  final out = StringBuffer();
  final err = StringBuffer();
  final code = await runIcerikCli(args, out: out, err: err);
  return (code: code, out: out.toString(), err: err.toString());
}
