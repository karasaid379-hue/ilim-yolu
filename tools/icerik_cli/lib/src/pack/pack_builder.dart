/// Doğrulanmış soru kayıtlarından `content.db` ve `manifest.json` üretimi.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/content_pack_writer.dart';
import 'package:path/path.dart' as p;

import '../kaynak_kaydi.dart';
import '../validate/soru_kurallari.dart';

/// `--pack-version` verilmezse kullanılan sürüm.
///
/// Sabittir: paket içeriğine yazıldığı için değişken olsaydı aynı girdi farklı
/// özet üretirdi.
const String defaultPackVersion = '0.1.0';

/// Pakete girecek kayıtlar.
///
/// Yayın paketinde yalnızca onaylılar; [includeDrafts] ile taslak ve inceleme
/// de girer. Geri çekilen soru hiçbir pakete girmez.
List<ParsedQuestion> selectForPack(
  List<ParsedQuestion> questions, {
  required bool includeDrafts,
}) => [
  for (final question in questions)
    if (switch (question.status) {
      QuestionStatus.approved => true,
      QuestionStatus.draft || QuestionStatus.inReview => includeDrafts,
      QuestionStatus.withdrawn => false,
    })
      question,
];

/// Şemadan ve kurallardan geçmiş bir kaydı modele çevirir.
///
/// Editör notları (`yazar`, `onaylayan`, `inceleme_notu`, kaynak `not`) ve
/// hadisin `diger_kaynaklar` alanı pakete girmez.
Question toQuestion(ParsedQuestion parsed) {
  final data = parsed.data;
  final hadith = data['hadis'] as Map<String, Object?>?;
  final ayah = data['ayet'] as Map<String, Object?>?;
  return Question(
    id: parsed.id,
    topicId: parsed.topicId,
    levels: parsed.levels,
    difficulty: parsed.difficulty,
    text: data['soru']! as String,
    choices: (data['siklar']! as List<Object?>).cast<String>(),
    answerIndex: (data['dogru']! as num).toInt(),
    explanation: data['aciklama']! as String,
    explanationSimple: data['aciklama_sade'] as String?,
    sources: [
      for (final source in data['kaynak']! as List<Object?>)
        _toSource(source! as Map<String, Object?>),
    ],
    hadith: hadith == null
        ? null
        : HadithRef(
            collection: hadith['eser']! as String,
            number: hadith['numara']! as String,
            numbering: hadith['numaralandirma']! as String,
            grade: HadithGrade.values.byName(hadith['derece']! as String),
            grader: hadith['degerlendiren']! as String,
            translationSource: hadith['tercume_kaynagi']! as String,
          ),
    ayah: ayah == null
        ? null
        : AyahRef(
            surah: ayah['sure']! as String,
            ayah: ayah['ayet']! as String,
            translationSource: ayah['meal_kaynagi']! as String,
          ),
    tags: (data['etiketler'] as List<Object?>? ?? const []).cast<String>(),
    status: parsed.status,
    version: (data['surum']! as num).toInt(),
  );
}

SourceRef _toSource(Map<String, Object?> source) {
  String? text(String key) {
    final value = source[key];
    if (value == null) return null;
    // YAML'da 3.0 yazılan sayfa veya cilt "3" görünmeli.
    final result = value is double && value == value.truncateToDouble()
        ? '${value.toInt()}'
        : '$value'.trim();
    return result.isEmpty ? null : result;
  }

  final locator = [
    if (text('baski') case final edition?) 'Baskı: $edition',
    if (text('cilt') case final volume?) 'Cilt $volume',
    if (text('sayfa') case final page?) 's. $page',
    ?text('bolum'),
  ];
  return SourceRef(
    title: source['eser']! as String,
    publisher: text('yayinevi'),
    url: text('url'),
    locator: locator.isEmpty ? null : locator.join(', '),
  );
}

/// [out] klasörüne paketi ve bildirimi yazar.
///
/// [questions] önceden [selectForPack] ile süzülmüş olmalıdır. [includeDrafts]
/// paketi geliştirme paketi (`dev`), [trial] deneme paketi olarak işaretler.
/// [sources] bildirime yazılan künye ve lisanslar içindir. [createdAt] yalnızca
/// bildirime yazılır.
Future<ContentPackManifest> buildPack({
  required TopicCatalog catalog,
  required List<ParsedQuestion> questions,
  required Directory out,
  required bool includeDrafts,
  required String packVersion,
  required DateTime createdAt,
  SourceRegistry? sources,
  bool trial = false,
}) async {
  await out.create(recursive: true);
  final database = File(p.join(out.path, contentDbFileName));
  await const ContentPackWriter().write(
    database,
    catalog: catalog,
    questions: questions.map(toQuestion),
    packVersion: packVersion,
    dev: includeDrafts,
    trial: trial,
  );

  final sorted = [...questions]..sort((a, b) => a.id.compareTo(b.id));
  Map<String, int> countBy(String Function(ParsedQuestion) key) {
    final counts = <String, int>{};
    for (final question in sorted) {
      counts.update(key(question), (n) => n + 1, ifAbsent: () => 1);
    }
    return {for (final k in counts.keys.toList()..sort()) k: counts[k]!};
  }

  final ContentDatabase packed = ContentDatabase.openReadOnly(database);
  final String contentHash;
  try {
    contentHash = await contentHashOf(packed);
  } finally {
    await packed.close();
  }

  final manifest = ContentPackManifest(
    packVersion: packVersion,
    schemaVersion: contentSchemaVersion,
    questionCount: questions.length,
    sha256: '${sha256.convert(await database.readAsBytes())}',
    createdAt: createdAt.toUtc(),
    dev: includeDrafts,
    trial: trial,
    topicCounts: countBy((q) => q.topicId),
    difficultyCounts: countBy((q) => q.difficulty.contentId),
    approvedQuestionIds: [
      for (final question in sorted)
        if (question.status == QuestionStatus.approved) question.id,
    ],
    contentHash: contentHash,
    sources: (sources ?? SourceRegistry()).creditsFor(sorted),
  );
  final temporary = File(p.join(out.path, '$manifestFileName.tmp'));
  await temporary.writeAsString(
    '${const JsonEncoder.withIndent('  ').convert(manifest.toJson())}\n',
  );
  await temporary.rename(p.join(out.path, manifestFileName));
  return manifest;
}
