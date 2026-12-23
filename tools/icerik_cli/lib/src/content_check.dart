/// Depodaki `content/` klasörünün bütününü doğrular.
library;

import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/json_schema_lite.dart';
import 'package:path/path.dart' as p;

import 'diagnostic.dart';
import 'kaynak_kaydi.dart';
import 'konu_agaci.dart';
import 'validate/niyet_jsonl.dart';
import 'validate/soru_kurallari.dart';

/// Doğrulama sonucu.
final class ContentReport {
  /// Bir rapor oluşturur.
  const ContentReport({
    required this.root,
    required this.diagnostics,
    required this.questions,
    required this.tree,
    required this.questionFileCount,
    required this.intentLineCount,
    required this.sources,
  });

  /// Doğrulanan depo kökü.
  final Directory root;

  /// Dosya ve satıra göre sıralı bulgular.
  final List<Diagnostic> diagnostics;

  /// Hatasız soru kayıtları.
  final List<ParsedQuestion> questions;

  /// Konu ağacı; okunamadıysa null.
  final TopicTree? tree;

  /// Soru dosyası sayısı.
  final int questionFileCount;

  /// Değerlendirme seti satır sayısı.
  final int intentLineCount;

  /// Kaynak kaydı (`content/kaynaklar.yaml`); dosya yoksa boş.
  final SourceRegistry sources;

  /// Hata sayısı.
  int get errorCount => diagnostics.where((d) => d.isError).length;

  /// Uyarı sayısı.
  int get warningCount => diagnostics.length - errorCount;
}

/// Kaynak kaydının `content/` içindeki adı.
const String sourceRegistryFile = 'kaynaklar.yaml';

/// [root] depo kökündeki içerik klasörünü doğrular. [today] onay tarihleri
/// içindir (varsayılan: bugün).
ContentReport checkContent(Directory root, {DateTime? today}) {
  final diagnostics = <Diagnostic>[];
  final content = p.join(root.path, 'content');

  String relative(String path) =>
      p.posix.joinAll(p.split(p.relative(path, from: root.path)));

  String? read(String path) {
    try {
      return File(path).readAsStringSync();
    } on FileSystemException {
      diagnostics.add(
        Diagnostic(
          file: relative(path),
          severity: Severity.error,
          code: 'dosya',
          message: 'dosya okunamadı (yok ya da UTF-8 değil)',
        ),
      );
      return null;
    }
  }

  JsonSchema? readSchema(String name) {
    final path = p.join(content, 'schema', name);
    final source = read(path);
    if (source == null) return null;
    String? problem;
    try {
      final json = jsonDecode(source);
      if (json is Map<String, Object?>) {
        final schema = JsonSchema(json);
        if (schema.unsupported.isEmpty) return schema;
        problem =
            'desteklenmeyen şema sözcükleri: ${schema.unsupported.join(', ')}';
      } else {
        problem = 'şema bir JSON nesnesi olmalı';
      }
    } on FormatException catch (e) {
      problem = 'geçerli JSON değil (${e.message})';
    }
    diagnostics.add(
      Diagnostic(
        file: relative(path),
        severity: Severity.error,
        code: 'sema-dosyasi',
        message: problem,
      ),
    );
    return null;
  }

  // Uzantı büyük/küçük harfe bakılmadan eşleşir. [reportUnknown] ise belge
  // (.md) ve gizli dosyalar dışındaki tanınmayan dosyalar uyarılır: yanlış
  // uzantıyla kaydedilen dosya sessizce paket dışında kalmamalı.
  List<String> list(
    String folder,
    Set<String> extensions, {
    bool reportUnknown = false,
  }) {
    final directory = Directory(p.join(content, folder));
    if (!directory.existsSync()) return const [];
    final found = <String>[];
    for (final entry in directory.listSync(recursive: true)) {
      if (entry is! File) continue;
      final extension = p.extension(entry.path).toLowerCase();
      if (extensions.contains(extension)) {
        found.add(entry.path);
      } else if (reportUnknown &&
          extension != '.md' &&
          !p.basename(entry.path).startsWith('.')) {
        diagnostics.add(
          Diagnostic(
            file: relative(entry.path),
            severity: Severity.warning,
            code: 'taninmayan-dosya',
            message:
                'uzantı tanınmıyor, dosya okunmadı '
                '(beklenen: ${extensions.join(', ')})',
          ),
        );
      }
    }
    return found..sort();
  }

  final treePath = p.join(content, 'schema', 'konu-agaci.yaml');
  final treeSource = read(treePath);
  TopicTree? tree;
  if (treeSource != null) {
    final result = parseTopicTree(treeSource, relative(treePath));
    tree = result.tree;
    diagnostics.addAll(result.diagnostics);
  }
  final questionSchema = readSchema('soru.schema.json');
  final intentSchema = readSchema('niyet.schema.json');

  final questionFiles = list('sorular', {'.yaml', '.yml'}, reportUnknown: true);
  if (questionFiles.isEmpty) {
    diagnostics.add(
      Diagnostic(
        file: relative(p.join(content, 'sorular')),
        severity: Severity.error,
        code: 'soru-dosyasi-yok',
        message: 'soru dosyası (.yaml, .yml) bulunamadı',
      ),
    );
  }
  var sources = SourceRegistry();
  final registryPath = p.join(content, sourceRegistryFile);
  if (File(registryPath).existsSync()) {
    if (read(registryPath) case final source?) {
      final result = parseSourceRegistry(source, relative(registryPath));
      sources = result.registry;
      diagnostics.addAll(result.diagnostics);
    }
  }
  var intentLines = 0;
  var questions = <ParsedQuestion>[];
  if (tree != null && questionSchema != null) {
    final validator = QuestionValidator(
      schema: questionSchema,
      tree: tree,
      today: today,
    );
    for (final path in questionFiles) {
      final source = read(path);
      if (source != null) validator.addFile(source, relative(path));
    }
    validator.finish();
    diagnostics.addAll(validator.diagnostics);
    questions = validator.questions;
    diagnostics.addAll(checkApprovedSources(questions, sources));
  }
  if (tree != null && intentSchema != null) {
    for (final path in list('yz-degerlendirme', {'.jsonl'})) {
      final source = read(path);
      if (source == null) continue;
      final result = validateIntentJsonl(
        source,
        relative(path),
        schema: intentSchema,
        catalog: tree.catalog,
      );
      intentLines += result.lines;
      diagnostics.addAll(result.diagnostics);
    }
  }

  diagnostics.sort();
  return ContentReport(
    root: root,
    diagnostics: diagnostics,
    questions: questions,
    tree: tree,
    questionFileCount: questionFiles.length,
    intentLineCount: intentLines,
    sources: sources,
  );
}
