import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;
import 'package:svg_kod/svg_kod.dart';

/// Kullanım:
///
/// Tam figürler (varsayılan kip):
///   dart run tools/svg_kod/bin/svg_kod.dart --in design/assets/avatars \
///     --out packages/ilim_ui/lib/src/avatars/generated --map generatedAvatarArt
///
/// Avatar parçaları ve katalog (B6):
///   dart run tools/svg_kod/bin/svg_kod.dart --mode parts \
///     --in design/assets/avatar-parts \
///     --out packages/ilim_ui/lib/src/avatars/parts/generated \
///     --catalog-out packages/ilim_core/lib/src/avatar/catalog_v1.g.dart \
///     --source-prefix design/assets/avatar-parts/ [--allow-missing]
///
/// Her iki kipte de `--check` dosyaları yazmaz; güncel değilse 1 ile çıkar.
Future<void> main(List<String> args) async {
  final parser = ArgParser()
    ..addOption(
      'mode',
      help: 'figures: tam figürler; parts: avatar parçaları ve katalog',
      allowed: ['figures', 'parts'],
      defaultsTo: 'figures',
    )
    ..addOption('in', help: 'SVG klasörü')
    ..addOption('out', help: 'Dart çıktı klasörü')
    ..addOption('map', help: 'Üretilen sözlüğün adı (figures)')
    ..addOption('import', defaultsTo: '../vector_art.dart')
    ..addOption('index', defaultsTo: 'index.g.dart')
    ..addOption('catalog-out', help: 'Katalog Dart dosyası (parts)')
    ..addOption(
      'source-prefix',
      help: 'Başlıkta gösterilen kaynak yol öneki',
      defaultsTo: '',
    )
    ..addFlag(
      'allow-missing',
      negatable: false,
      help: 'parts: çizimi olmayan parçaları uyarıyla geçir (geçici)',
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
  final inValue = r['in'] as String?;
  final outValue = r['out'] as String?;
  if (inValue == null || outValue == null) {
    stderr
      ..writeln('--in ve --out zorunlu')
      ..writeln(parser.usage);
    exitCode = 64;
    return;
  }
  try {
    if (r['mode'] == 'parts') {
      final catalogOut = r['catalog-out'] as String?;
      if (catalogOut == null) {
        stderr.writeln('--mode parts için --catalog-out zorunlu');
        exitCode = 64;
        return;
      }
      _runParts(
        inDir: Directory(inValue),
        outDir: Directory(outValue),
        catalogOut: File(catalogOut),
        prefix: r['source-prefix'] as String,
        allowMissing: r['allow-missing'] as bool,
        check: r['check'] as bool,
      );
    } else {
      final map = r['map'] as String?;
      if (map == null) {
        stderr.writeln('--mode figures için --map zorunlu');
        exitCode = 64;
        return;
      }
      _runFigures(
        inDir: Directory(inValue),
        outDir: Directory(outValue),
        mapName: map,
        prefix: r['source-prefix'] as String,
        importPath: r['import'] as String,
        indexName: r['index'] as String,
        check: r['check'] as bool,
      );
    }
  } on SvgKodException catch (e) {
    stderr.writeln('HATA: ${e.message}');
    exitCode = 1;
  }
}

String _normalized(String s) => s.replaceAll('\r\n', '\n');

void _runFigures({
  required Directory inDir,
  required Directory outDir,
  required String mapName,
  required String prefix,
  required String importPath,
  required String indexName,
  required bool check,
}) {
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
      svg: _normalized(f.readAsStringSync()),
      name: base,
      source: '$prefix${p.basename(f.path)}',
      vectorArtImport: importPath,
    );
  }
  outputs[indexName] = generateIndex(
    names: names,
    mapName: mapName,
    vectorArtImport: importPath,
  );

  if (check) {
    final stale = _checkOutputs(outDir, outputs);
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

  _writeOutputs(outDir, outputs);
  stdout.writeln('svg_kod: ${outputs.length} dosya yazıldı -> ${outDir.path}');
}

void _runParts({
  required Directory inDir,
  required Directory outDir,
  required File catalogOut,
  required String prefix,
  required bool allowMissing,
  required bool check,
}) {
  final manifestFile = File(p.join(inDir.path, 'parcalar.json'));
  if (!manifestFile.existsSync()) {
    throw SvgKodException('${manifestFile.path} yok');
  }
  final manifest = PartsManifest.parse(
    _normalized(manifestFile.readAsStringSync()),
    source: '${prefix}parcalar.json',
  );

  // Bildirilmemiş SVG dosyası hatadır (sessizce yok sayılmaz).
  final declared = {for (final a in manifest.allArts) a.path};
  for (final f in inDir.listSync(recursive: true).whereType<File>()) {
    if (!f.path.endsWith('.svg')) continue;
    final rel = p.posix.joinAll(p.split(p.relative(f.path, from: inDir.path)));
    if (!declared.contains(rel)) {
      throw SvgKodException(
        '$rel parcalar.json içinde bildirilmemiş (artık ya da yanlış ad)',
      );
    }
  }

  final result = generateParts(
    manifest: manifest,
    readSvg: (rel) {
      final f = File(p.join(inDir.path, rel));
      return f.existsSync() ? _normalized(f.readAsStringSync()) : null;
    },
    sourcePrefix: prefix,
    allowMissing: allowMissing,
  );
  if (result.missing.isNotEmpty) {
    stderr.writeln(
      'UYARI: ${result.missing.length} çizim bekliyor (--allow-missing): '
      '${result.missing.join(', ')}',
    );
  }

  final outputs = <String, String>{...result.uiFiles};
  if (check) {
    final stale =
        _checkOutputs(outDir, outputs) |
        _checkOutputs(catalogOut.parent, {
          p.basename(catalogOut.path): result.catalogFile,
        }, listStale: false);
    if (stale) {
      stderr.writeln(
        'Düzeltme: dart run tools/svg_kod/bin/svg_kod.dart --mode parts ... (bkz. tool/svg_kontrol.sh)',
      );
      exitCode = 1;
    } else {
      stdout.writeln(
        'svg_kod (parts): ${outputs.length + 1} dosya güncel, '
        '${result.missing.length} çizim bekliyor',
      );
    }
    return;
  }
  _writeOutputs(outDir, outputs);
  catalogOut.parent.createSync(recursive: true);
  catalogOut.writeAsStringSync(result.catalogFile);
  stdout.writeln(
    'svg_kod (parts): ${outputs.length + 1} dosya yazıldı -> ${outDir.path}, '
    '${catalogOut.path} (${result.missing.length} çizim bekliyor)',
  );
}

/// Çıktılar diskle aynı mı; farklıysa `true` (bayat) döner ve nedenini yazar.
bool _checkOutputs(
  Directory outDir,
  Map<String, String> outputs, {
  bool listStale = true,
}) {
  var stale = false;
  for (final e in outputs.entries) {
    final file = File(p.join(outDir.path, e.key));
    final current = file.existsSync()
        ? _normalized(file.readAsStringSync())
        : null;
    if (current != e.value) {
      stderr.writeln('HATA: ${file.path} güncel değil');
      stale = true;
    }
  }
  if (listStale && outDir.existsSync()) {
    for (final f in outDir.listSync().whereType<File>()) {
      if (f.path.endsWith('.g.dart') &&
          !outputs.containsKey(p.basename(f.path))) {
        stderr.writeln('HATA: ${f.path} için kaynak SVG yok');
        stale = true;
      }
    }
  }
  return stale;
}

void _writeOutputs(Directory outDir, Map<String, String> outputs) {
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
}
