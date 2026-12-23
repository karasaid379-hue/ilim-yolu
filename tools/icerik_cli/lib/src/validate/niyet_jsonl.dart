/// Akıllı Rehber değerlendirme setinin (`*.jsonl`) doğrulanması.
library;

import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/json_schema_lite.dart';

import '../diagnostic.dart';

const Set<String> _lineKeys = {'istek', 'beklenen', 'etiket'};

/// [source] içindeki her satırı `niyet.schema.json` ([schema]) ve konu
/// kimlikleriyle doğrular. Boş satırlar atlanır.
({int lines, List<Diagnostic> diagnostics}) validateIntentJsonl(
  String source,
  String file, {
  required JsonSchema schema,
  required TopicCatalog catalog,
}) {
  final diagnostics = <Diagnostic>[];
  var count = 0;
  for (final (index, line) in const LineSplitter().convert(source).indexed) {
    if (line.trim().isEmpty) continue;
    count++;

    void report(String code, String message, {int column = 1}) =>
        diagnostics.add(
          Diagnostic(
            file: file,
            line: index + 1,
            column: column,
            severity: Severity.error,
            code: code,
            message: message,
          ),
        );

    final Object? json;
    try {
      json = jsonDecode(line);
    } on FormatException catch (e) {
      report(
        'json-sozdizimi',
        'satır geçerli JSON değil (${e.message})',
        column: (e.offset ?? 0) + 1,
      );
      continue;
    }
    if (json is! Map<String, Object?>) {
      report('tur', 'her satır bir JSON nesnesi olmalı');
      continue;
    }

    for (final key in json.keys) {
      if (!_lineKeys.contains(key)) {
        report('fazla-alan', "'$key': tanımlanmayan alan");
      }
    }
    final request = json['istek'];
    if (request is! String || request.trim().isEmpty) {
      report('zorunlu-alan', "'istek': boş olmayan metin olmalı");
    }
    final tags = json['etiket'];
    if (tags != null &&
        (tags is! List<Object?> || tags.any((tag) => tag is! String))) {
      report('tur', "'etiket': metin listesi olmalı");
    }
    final expected = json['beklenen'];
    if (expected is! Map<String, Object?>) {
      report('zorunlu-alan', "'beklenen': nesne olmalı");
      continue;
    }

    final refused = expected['intent'] == 'refuse';
    for (final error in schema.validate(expected)) {
      final field = error.field;
      if (refused && field == 'refusal_reason' && error.value == null) {
        report(
          'red-nedeni',
          "intent 'refuse' iken 'beklenen.refusal_reason' dolu olmalı",
        );
        continue;
      }
      report(
        error.keyword == 'required' ? 'zorunlu-alan' : 'gecersiz-deger',
        "'beklenen${field.isEmpty ? '' : '.$field'}': ${error.message}",
      );
    }

    if (expected['topics'] case final List<Object?> topics) {
      for (final topic in topics.whereType<String>()) {
        if (catalog.topicById(topic) == null &&
            catalog.groupById(topic) == null) {
          report('bilinmeyen-konu', "'$topic' konu ağacında yok");
        }
      }
    }
  }
  return (lines: count, diagnostics: diagnostics);
}
