/// Komut satırı arayüzü. Çıkış kodları: 0 başarılı, 1 hata, 64 kullanım.
library;

import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

import 'content_check.dart';
import 'pack/pack_builder.dart';
import 'pack/release_gate.dart';
import 'pack/trial_pack.dart';
import 'repo_root.dart';
import 'stats.dart';
import 'verify/verify_pack.dart';

/// Başarılı.
const int exitOk = 0;

/// İçerik hatası.
const int exitFailure = 1;

/// Kullanım hatası.
const int exitUsage = 64;

/// [args] komutunu çalıştırır ve çıkış kodunu döndürür.
Future<int> runIcerikCli(
  List<String> args, {
  required StringSink out,
  required StringSink err,
}) async {
  final runner = _Runner(out)
    ..addCommand(_BuildCommand(out, err))
    ..addCommand(_BuildTrialCommand(out, err))
    ..addCommand(_ValidateCommand(out))
    ..addCommand(_VerifyPackCommand(out, err))
    ..addCommand(_StatsCommand(out, err));
  try {
    return await runner.run(args) ?? exitOk;
  } on UsageException catch (e) {
    err.writeln(e);
    return exitUsage;
  }
}

final class _Runner extends CommandRunner<int> {
  _Runner(this._out)
    : super(
        'icerik_cli',
        'İlim Yolu içerik aracı: doğrulama, paketleme ve dağılım.',
      ) {
    argParser.addOption(
      'root',
      help: 'content/ klasörünü barındıran depo kökü.',
    );
  }

  final StringSink _out;

  // Varsayılan uygulama print() kullanır; çıktı tek yerden geçmeli.
  @override
  void printUsage() => _out.writeln(usage);
}

abstract class _ContentCommand extends Command<int> {
  _ContentCommand(this.out);

  final StringSink out;

  @override
  void printUsage() => out.writeln(usage);

  ContentReport check() {
    final option = globalResults?.option('root');
    final root = option != null
        ? Directory(option)
        : findRepoRoot(Directory.current);
    if (root == null || !root.existsSync()) {
      usageException('Depo kökü bulunamadı; --root ile verin.');
    }
    return checkContent(root);
  }

  void writeDiagnostics(ContentReport report, StringSink sink) {
    report.diagnostics.forEach(sink.writeln);
  }
}

final class _ValidateCommand extends _ContentCommand {
  _ValidateCommand(super.out);

  @override
  String get name => 'validate';

  @override
  String get description =>
      'Soru dosyalarını, konu ağacını ve değerlendirme setini doğrular.';

  @override
  Future<int> run() async {
    final report = check();
    writeDiagnostics(report, out);
    out.writeln(
      '${report.questionFileCount} soru dosyası, '
      '${report.questions.length} geçerli soru, '
      '${report.intentLineCount} niyet satırı: '
      '${report.errorCount} hata, ${report.warningCount} uyarı',
    );
    return report.errorCount == 0 ? exitOk : exitFailure;
  }
}

final class _BuildCommand extends _ContentCommand {
  _BuildCommand(super.out, this.err) {
    argParser
      ..addFlag(
        'include-drafts',
        negatable: false,
        help:
            'Taslak ve inceleme sorularını da alır; paket "dev" olur '
            '(yalnızca geliştirme).',
      )
      ..addFlag(
        'release',
        negatable: false,
        help:
            'Yayın eşiklerini uygular (docs/04); biri eksikse paket '
            'üretilmez.',
      )
      ..addOption(
        'out',
        help: 'Çıktı klasörü (varsayılan: <kök>/tools/icerik_cli/out).',
      )
      ..addOption(
        'pack-version',
        defaultsTo: defaultPackVersion,
        help: 'Paket sürümü.',
      )
      ..addOption(
        'created-at',
        help: 'Manifestteki üretim anı, ISO 8601 (varsayılan: şimdi).',
      );
  }

  final StringSink err;

  @override
  String get name => 'build';

  @override
  String get description => 'content.db ve manifest.json üretir.';

  @override
  Future<int> run() async {
    final options = argResults!;
    final includeDrafts = options.flag('include-drafts');
    final release = options.flag('release');
    if (release && includeDrafts) {
      usageException('--release ile --include-drafts birlikte kullanılamaz.');
    }
    final packVersion = options.option('pack-version')!.trim();
    if (packVersion.isEmpty) usageException('--pack-version boş olamaz.');
    var createdAt = DateTime.now();
    if (options.option('created-at') case final text?) {
      createdAt =
          DateTime.tryParse(text) ??
          usageException('--created-at ISO 8601 biçiminde olmalı: $text');
    }

    final report = check();
    final tree = report.tree;
    if (tree == null || report.errorCount > 0) {
      writeDiagnostics(report, err);
      err.writeln('${report.errorCount} hata var; paket üretilmedi.');
      return exitFailure;
    }
    writeDiagnostics(report, out);

    final questions = selectForPack(
      report.questions,
      includeDrafts: includeDrafts,
    );
    if (release) {
      final problems = releaseProblems(questions, tree.catalog);
      if (problems.isNotEmpty) {
        for (final problem in problems) {
          err.writeln('HATA: $problem');
        }
        err.writeln(
          '${problems.length} yayın koşulu karşılanmıyor; paket üretilmedi.',
        );
        return exitFailure;
      }
    }
    if (questions.isEmpty) {
      out.writeln(
        'UYARI: pakete girecek soru yok '
        '(yayın paketine yalnızca onaylı sorular girer).',
      );
    }
    final directory = Directory(
      options.option('out') ??
          p.join(report.root.path, 'tools', 'icerik_cli', 'out'),
    );
    try {
      final manifest = await buildPack(
        catalog: tree.catalog,
        questions: questions,
        out: directory,
        includeDrafts: includeDrafts,
        packVersion: packVersion,
        createdAt: createdAt,
        sources: report.sources,
      );
      out
        ..writeln(
          '${manifest.dev ? 'Geliştirme paketi' : 'Yayın paketi'}: '
          '${manifest.questionCount} soru, sürüm ${manifest.packVersion}',
        )
        ..writeln('sha256: ${manifest.sha256}')
        ..writeln('Klasör: ${directory.path}');
    } on FileSystemException catch (e) {
      err.writeln('HATA: paket yazılamadı: ${e.message} (${e.path})');
      return exitFailure;
    }
    return exitOk;
  }
}

final class _BuildTrialCommand extends _ContentCommand {
  _BuildTrialCommand(super.out, this.err) {
    argParser
      ..addOption('out', help: 'Çıktı klasörü (zorunlu).')
      ..addOption(
        'pack-version',
        defaultsTo: defaultPackVersion,
        help: 'Paket sürümü.',
      );
  }

  final StringSink err;

  @override
  String get name => 'build-trial';

  @override
  String get description =>
      'Yapay, dini olmayan sorulardan deneme paketi (trial) üretir; '
      'yayına giremez.';

  @override
  Future<int> run() async {
    final target = argResults!.option('out');
    if (target == null) usageException('--out verin.');
    final packVersion = argResults!.option('pack-version')!.trim();
    if (packVersion.isEmpty) usageException('--pack-version boş olamaz.');
    final report = check();
    final tree = report.tree;
    if (tree == null) {
      writeDiagnostics(report, err);
      err.writeln('Konu ağacı okunamadı; paket üretilmedi.');
      return exitFailure;
    }
    try {
      final manifest = await buildTrialPack(
        catalog: tree.catalog,
        out: Directory(target),
        packVersion: packVersion,
      );
      out
        ..writeln('Deneme paketi: ${manifest.questionCount} yapay soru')
        ..writeln('sha256: ${manifest.sha256}')
        ..writeln('Klasör: $target');
    } on FileSystemException catch (e) {
      err.writeln('HATA: paket yazılamadı: ${e.message} (${e.path})');
      return exitFailure;
    }
    return exitOk;
  }
}

final class _VerifyPackCommand extends _ContentCommand {
  _VerifyPackCommand(super.out, this.err) {
    argParser.addFlag(
      'deneme',
      negatable: false,
      help:
          'Deneme paketini doğrular: trial işaretli, özetleri tutarlı ve '
          'içeriği yapay deneme sorularıyla birebir.',
    );
  }

  final StringSink err;

  @override
  String get name => 'verify-pack';

  @override
  String get description =>
      'Yayın paketini (klasör, apk, aab) özetleri yeniden hesaplayarak '
      'content/ onaylılarıyla karşılaştırır.';

  @override
  String get invocation => 'icerik_cli verify-pack [--deneme] <klasör|apk|aab>';

  @override
  Future<int> run() async {
    final rest = argResults!.rest;
    if (rest.length != 1) {
      usageException('Tek bir hedef verin: klasör, .apk ya da .aab.');
    }
    final trial = argResults!.flag('deneme');
    final result = await verifyPack(rest.single, check(), trial: trial);
    if (result.problems.isEmpty) {
      out.writeln(
        trial
            ? 'Deneme paketi doğrulandı: ${result.questionCount} yapay soru '
                  '(yayına giremez).'
            : 'Paket doğrulandı: ${result.questionCount} onaylı soru.',
      );
      return exitOk;
    }
    for (final problem in result.problems) {
      err.writeln('HATA: $problem');
    }
    err.writeln('Paket reddedildi.');
    return exitFailure;
  }
}

final class _StatsCommand extends _ContentCommand {
  _StatsCommand(super.out, this.err);

  final StringSink err;

  @override
  String get name => 'stats';

  @override
  String get description => 'Konu × seviye × zorluk dağılımını gösterir.';

  @override
  Future<int> run() async {
    final report = check();
    final tree = report.tree;
    if (tree == null || report.errorCount > 0) {
      writeDiagnostics(report, err);
      err.writeln('${report.errorCount} hata var; hatalı kayıtlar sayılmadı.');
    }
    if (tree != null) out.write(formatStats(tree.catalog, report.questions));
    return report.errorCount == 0 ? exitOk : exitFailure;
  }
}
