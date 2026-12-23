import 'dart:convert';
import 'dart:io';

import 'package:icerik_cli/icerik_cli.dart' show JsonSchema, parseTopicTree;
import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import '../../tool/src/niyet_olcum/cli.dart';
import '../../tool/src/niyet_olcum/freeze.dart' show promptDigest;

/// Gerçek depo kökü (`dart test` paket klasöründen koşar).
final Directory repoRoot = Directory.current.parent.parent;

/// Depo köküne göre dosya.
File repoFile(String path) => File('${repoRoot.path}/$path');

/// Gerçek konu kataloğu.
TopicCatalog realCatalog() => parseTopicTree(
  repoFile('content/schema/konu-agaci.yaml').readAsStringSync(),
  'konu-agaci.yaml',
).tree!.catalog;

/// Gerçek niyet şeması.
JsonSchema realSchema() => JsonSchema(
  jsonDecode(repoFile('content/schema/niyet.schema.json').readAsStringSync())
      as Map<String, Object?>,
);

/// Test sonunda silinen geçici klasör.
Directory tempDir() {
  final dir = Directory.systemTemp.createTempSync('niyet_olcum_test');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return dir;
}

/// Şema ve konu ağacı kopyalanmış geçici depo kökü.
Directory tempRepo({bool withPrompts = true}) {
  final root = tempDir();
  Directory('${root.path}/content/schema').createSync(recursive: true);
  Directory('${root.path}/content/yz-degerlendirme').createSync();
  for (final name in ['konu-agaci.yaml', 'niyet.schema.json']) {
    repoFile('content/schema/$name')
        .copySync('${root.path}/content/schema/$name');
  }
  if (withPrompts) writePromptFixture(root);
  return root;
}

/// Sabit istem fikstürü: depodaki `SURUMLER.json`'a bağlı değildir (oradaki
/// `durum` alanı değişebilir). İki istem dosyası ve onların özetiyle yazılmış
/// bir `SURUMLER.json` (v1 emekli, v2 aktif).
void writePromptFixture(Directory root) {
  final prompts = Directory('${root.path}/backend/ilim_server/prompts')
    ..createSync(recursive: true);
  const files = {
    'quiz_intent_v1': 'Sabit fikstür istemi v1.\n{{KATALOG}}\n',
    'quiz_intent_v2': 'Sabit fikstür istemi v2.\n{{KATALOG}}\n',
  };
  const statuses = {'quiz_intent_v1': 'emekli', 'quiz_intent_v2': 'aktif'};
  final surumler = <String, Object?>{};
  for (final MapEntry(:key, :value) in files.entries) {
    File('${prompts.path}/$key.md').writeAsStringSync(value);
    surumler[key] = {
      'sha256': promptDigest(value),
      'tarih': '2026-12-19',
      'durum': statuses[key],
    };
  }
  File('${prompts.path}/SURUMLER.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(surumler));
}

/// Bir satır.
String row(
  String request,
  Map<String, Object?> expected, [
  List<String> tags = const ['normal'],
]) => jsonEncode({'istek': request, 'beklenen': expected, 'etiket': tags});

/// Niyet JSON'u.
Map<String, Object?> intent(
  String kind, {
  Object? topics,
  int? count,
  String? difficulty,
  String? mode,
  String? reason,
}) => {
  'intent': kind,
  'topics': topics,
  'question_count': count,
  'difficulty': difficulty,
  'time_mode': mode,
  'refusal_reason': reason,
};

/// Komut sonucu.
typedef CliResult = ({int code, String out, String err});

/// Aracı çalıştırır.
Future<CliResult> run(
  List<String> args, {
  Map<String, String> env = const {},
  Directory? cwd,
  ProviderOverride? provider,
  DateTime? at,
  Directory? resumeDir,
}) async {
  final out = StringBuffer();
  final err = StringBuffer();
  final code = await runNiyetOlcum(
    args,
    out: out,
    err: err,
    environment: env,
    workingDirectory: cwd,
    providerOverride: provider,
    git: (_) async => (commit: 'abc123', dirty: false),
    now: () => at ?? DateTime.utc(2026, 12, 19, 10),
    sleep: (_) async {},
    resumeDirectory: resumeDir,
  );
  return (code: code, out: out.toString(), err: err.toString());
}

/// Klasördeki bütün dosyaların metni (gizli içerik aramak için).
String allFileText(Directory dir) {
  final b = StringBuffer();
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is File) {
      b.writeln(utf8.decode(entity.readAsBytesSync(), allowMalformed: true));
    }
  }
  return b.toString();
}
