/// İçerik sorularının okunması ve `aciklama_sade` alanının yazılması
/// (B5 görev 49).
///
/// Yazma `yaml_edit` ile yapılır: yalnız ilgili sorunun `aciklama_sade`
/// alanı eklenir, değiştirilir ya da silinir; dosyanın geri kalanı
/// (yorumlar, biçim) korunur. Yazma geçici dosya + yeniden adlandırma ile
/// yapılır. Bu sınıf onay vermez; onay akışı `neden_cli.dart`'tadır.
library;

import 'dart:io';

import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

import 'approval_ledger.dart' show ContentExplanation;

/// Okunmuş soru.
final class ContentQuestion {
  /// Bir soru oluşturur.
  const ContentQuestion({
    required this.file,
    required this.index,
    required this.id,
    required this.topic,
    required this.status,
    required this.version,
    required this.text,
    required this.choices,
    required this.correct,
    required this.explanation,
    required this.simple,
    required this.sources,
    required this.hasHadith,
    required this.hasVerse,
  });

  /// Dosya.
  final File file;

  /// Dosyadaki liste sırası.
  final int index;

  /// Kimlik.
  final String id;

  /// Konu (`ilmihal.namaz`).
  final String topic;

  /// Durum (`taslak`, `inceleme`, `onayli`, `geri_cekildi`).
  final String status;

  /// Sürüm.
  final int version;

  /// Soru metni.
  final String text;

  /// Şıklar.
  final List<String> choices;

  /// Doğru şık sırası.
  final int correct;

  /// Onaylı açıklama.
  final String explanation;

  /// Sade açıklama.
  final String? simple;

  /// Kaynak satırları.
  final List<String> sources;

  /// `hadis` alanı var.
  final bool hasHadith;

  /// `ayet` alanı var.
  final bool hasVerse;

  /// Onaylı mı.
  bool get isApproved => status == 'onayli';

  /// Doğru şıkkın metni.
  String? get correctChoice =>
      correct >= 0 && correct < choices.length ? choices[correct] : null;

  /// Hassas mı: **her soru hassastır** (yönetici kararı 2026-12-19). İçeriğin
  /// tamamı dinîdir; model taslağı her soruda varsayılan kapalıdır
  /// (`--hassas-ac`) ve onayda farklı bir kişinin ikinci onayı gerekir.
  /// Konu grubu ya da `hadis`/`ayet` alanı sonucu değiştirmez.
  bool get isSensitive => true;

  /// Tutarlılık denetimi için.
  ContentExplanation toExplanation() => ContentExplanation(
    questionId: id,
    version: version,
    explanation: explanation,
    simple: simple,
  );
}

/// `content/sorular` klasöründeki sorular.
final class QuestionStore {
  QuestionStore._(this.questions);

  /// [directory] altındaki `.yaml`/`.yml` dosyalarını okur.
  factory QuestionStore.load(Directory directory) {
    final questions = <ContentQuestion>[];
    if (!directory.existsSync()) return QuestionStore._(questions);
    final files =
        directory
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) => f.path.endsWith('.yaml') || f.path.endsWith('.yml'),
            )
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      final root = loadYaml(file.readAsStringSync());
      if (root is! YamlList) continue;
      for (final (index, node) in root.indexed) {
        if (node is! YamlMap) continue;
        final question = _read(file, index, node);
        if (question != null) questions.add(question);
      }
    }
    return QuestionStore._(questions);
  }

  /// Sorular.
  final List<ContentQuestion> questions;

  /// Kimliği verilen soru; yoksa null.
  ContentQuestion? byId(String id) {
    for (final q in questions) {
      if (q.id == id) return q;
    }
    return null;
  }

  static ContentQuestion? _read(File file, int index, YamlMap map) {
    final id = map['id'];
    final explanation = map['aciklama'];
    if (id is! String || explanation is! String) return null;
    final sources = <String>[];
    if (map['kaynak'] case final YamlList list) {
      for (final item in list) {
        if (item is! YamlMap) continue;
        sources.add(
          [
            for (final key in ['eser', 'yayinevi', 'bolum', 'cilt', 'sayfa'])
              if (item[key] != null) '$key: ${item[key]}',
          ].join(', '),
        );
      }
    }
    return ContentQuestion(
      file: file,
      index: index,
      id: id,
      topic: map['konu'] as String? ?? '',
      status: map['durum'] as String? ?? '',
      version: map['surum'] as int? ?? 0,
      text: map['soru'] as String? ?? '',
      choices: [
        for (final c in (map['siklar'] as YamlList?) ?? YamlList()) '$c',
      ],
      correct: map['dogru'] as int? ?? -1,
      explanation: explanation,
      simple: map['aciklama_sade'] as String?,
      sources: sources,
      hasHadith: map['hadis'] != null,
      hasVerse: map['ayet'] != null,
    );
  }
}

/// [question] sorusunun `aciklama_sade` alanını [simple] yapar (null ise
/// alanı siler) ve dosyanın yeni metnini döndürür. Dosyaya yazmaz.
String editSimple(ContentQuestion question, String? simple) {
  final source = question.file.readAsStringSync();
  final editor = YamlEditor(source);
  final current = editor.parseAt([question.index]);
  if (current is! YamlMap || current['id'] != question.id) {
    throw StateError('soru dosyada yer değiştirmiş; yeniden okuyun');
  }
  if (simple == null) {
    if (current.containsKey('aciklama_sade')) {
      editor.remove([question.index, 'aciklama_sade']);
    }
  } else {
    editor.update([question.index, 'aciklama_sade'], simple);
  }
  final updated = editor.toString();
  // Sonuç yine aynı soruyu ve istenen değeri taşımalı.
  final check = loadYaml(updated);
  if (check is! YamlList ||
      (check[question.index] as YamlMap)['id'] != question.id ||
      (check[question.index] as YamlMap)['aciklama_sade'] != simple) {
    throw StateError('YAML düzenlemesi doğrulanamadı');
  }
  return updated;
}

/// Dosyayı geçici dosya + yeniden adlandırmayla yazar.
void writeAtomically(File file, String contents) {
  final temp = File('${file.path}.neden.tmp');
  temp.writeAsStringSync(contents, flush: true);
  temp.renameSync(file.path);
}
