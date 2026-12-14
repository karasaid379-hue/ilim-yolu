import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;
import 'package:svg_kod/svg_kod.dart';

/// Kullanım:
///   dart run tools/svg_kod/bin/svg_kod.dart --in design/assets/avatars \
///     --out packages/ilim_ui/lib/src/avatars/generated --map generatedAvatarArt
///   ... --check   (dosyaları yazmaz; güncel değilse 1 ile çıkar)
Future<void> main(List<String> args) async {
  final parser = ArgParser()
    ..addOption('in', help: 'SVG klasörü', mandatory: true)
    ..addOption('out', help: 'Dart çıktı klasörü', mandatory: true)
    ..addOption('map', help: 'Üretilen sözlüğün adı', mandatory: true)
    ..addOption('import', defaultsTo: '../vector_art.dart')
    ..addOption('index', defaultsTo: 'index.g.dart')
    ..addOption(
      'source-prefix',
      help: 'Başlıkta gösterilen kaynak yol öneki',
      defaultsTo: '',
    )
    ..addFlag('check', negatable: false, help: 'Yalnızca güncellik denetimi');
  final ArgResults r;
  try {
    r = parser.parse(args);
  } on FormatException catch (e) {
    stderr
      ..writeln(e.message)
      ..writeln(parser.usage);
    exitCode = 64;
    return;
  }
  final inDir = Directory(r['in'] as String);
  final outDir = Directory(r['out'] as String);
  final prefix = r['source-prefix'] as String;
  final importPath = r['import'] as String;
  final indexName = r['index'] as String;
  final check = r['check'] as bool;

  final svgs =
      inDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.svg'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  if (svgs.isEmpty) {
    stderr.writeln('HATA: ${inDir.path} içinde SVG yok');
    exitCode = 1;
    return;
  }

  final outputs = <String, String>{};
  final names = <String>[];
  for (final f in svgs) {
    final base = p.basenameWithoutExtension(f.path);
    names.add(base);
    outputs['$base.g.dart'] = generateDart(
      svg: f.readAsStringSync().replaceAll('\r\n', '\n'),
      name: base,
      source: '$prefix${p.basename(f.path)}',
      vectorArtImport: importPath,
    );
  }
  outputs[indexName] = generateIndex(
    names: names,
    mapName: r['map'] as String,
    vectorArtImport: importPath,
  );

  if (check) {
    var stale = false;
    for (final e in outputs.entries) {
      final file = File(p.join(outDir.path, e.key));
      final current = file.existsSync()
          ? file.readAsStringSync().replaceAll('\r\n', '\n')
          : null;
      if (current != e.value) {
        stderr.writeln('HATA: ${file.path} güncel değil');
        stale = true;
      }
    }
    if (outDir.existsSync()) {
      for (final f in outDir.listSync().whereType<File>()) {
        if (f.path.endsWith('.g.dart') &&
            !outputs.containsKey(p.basename(f.path))) {
          stderr.writeln('HATA: ${f.path} için kaynak SVG yok');
          stale = true;
        }
      }
    }
    if (stale) {
      stderr.writeln(
        'Düzeltme: dart run tools/svg_kod/bin/svg_kod.dart ... (bkz. tool/svg_kontrol.sh)',
      );
      exitCode = 1;
    } else {
      stdout.writeln('svg_kod: ${outputs.length} dosya güncel');
    }
    return;
  }

  outDir.createSync(recursive: true);
  for (final f in outDir.listSync().whereType<File>()) {
    if (f.path.endsWith('.g.dart') &&
        !outputs.containsKey(p.basename(f.path))) {
      f.deleteSync();
    }
  }
  for (final e in outputs.entries) {
    File(p.join(outDir.path, e.key)).writeAsStringSync(e.value);
  }
  stdout.writeln('svg_kod: ${outputs.length} dosya yazıldı -> ${outDir.path}');
}
