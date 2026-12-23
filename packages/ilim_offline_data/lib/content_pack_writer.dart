/// İçerik paketi yazıcısı (icerik_cli kullanır; uygulama kullanmaz).
///
/// Aynı girdi, girdi sırasından bağımsız olarak bayt bayt aynı dosyayı üretir:
/// satırlar kimliğe göre sıralı yazılır ve pakette zaman damgası yoktur.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';

import 'src/content/content_database.dart';

export 'src/content/content_database.dart'
    show ContentDatabase, ContentSchemaMismatch, PackMetaKeys, levelBit;
export 'src/content/content_hash.dart';

/// content.db dosyası yazar.
final class ContentPackWriter {
  /// Bir yazıcı oluşturur.
  const ContentPackWriter();

  /// [target] dosyasını [catalog] ve [questions] ile oluşturur.
  ///
  /// Önce geçici dosyaya yazar, başarılıysa [target] üzerine taşır; hata
  /// olursa [target] değişmez. Katalogda olmayan bir konu, yinelenen kimlik
  /// veya geri çekilmiş soru hata verir. [trial] deneme paketini işaretler.
  Future<void> write(
    File target, {
    required TopicCatalog catalog,
    required Iterable<Question> questions,
    required String packVersion,
    required bool dev,
    bool trial = false,
  }) async {
    final temporary = File('${target.path}.tmp');
    if (temporary.existsSync()) temporary.deleteSync();

    final sorted = questions.toList()..sort((a, b) => a.id.compareTo(b.id));
    final database = ContentDatabase(
      NativeDatabase(
        temporary,
        setup: (raw) => raw
          ..execute('PRAGMA journal_mode = DELETE')
          ..execute('PRAGMA foreign_keys = ON'),
      ),
    );
    var written = false;
    try {
      await database.transaction(() async {
        await _writeTopics(database, catalog);
        await _writeQuestions(database, catalog, sorted);
        await _writeMeta(database, {
          PackMetaKeys.dev: '$dev',
          PackMetaKeys.packVersion: packVersion,
          PackMetaKeys.questionCount: '${sorted.length}',
          PackMetaKeys.schemaVersion: '$contentSchemaVersion',
          // Yalnız deneme paketinde yazılır; yayın paketinin baytları değişmez.
          if (trial) PackMetaKeys.trial: 'true',
        });
      });
      await database.customStatement(
        "INSERT INTO questions_fts (questions_fts) VALUES ('optimize')",
      );
      await database.customStatement('VACUUM');
      written = true;
    } finally {
      await database.close();
      if (!written && temporary.existsSync()) temporary.deleteSync();
    }
    temporary.renameSync(target.path);
  }

  Future<void> _writeMeta(
    ContentDatabase database,
    Map<String, String> values,
  ) async {
    for (final key in values.keys.toList()..sort()) {
      await database
          .into(database.packMeta)
          .insert(PackMetaCompanion.insert(key: key, value: values[key]!));
    }
  }

  Future<void> _writeTopics(
    ContentDatabase database,
    TopicCatalog catalog,
  ) async {
    // Grup kimliği alt konu kimliğinin önekidir; sıralı yazımda üst satır
    // her zaman önce gelir.
    final rows = <String, TopicsCompanion>{
      for (final group in catalog.groups)
        group.id: TopicsCompanion.insert(
          id: group.id,
          groupId: group.id,
          name: group.name,
          sortOrder: group.order,
          icon: Value(group.icon),
        ),
      for (final topic in catalog.topics)
        topic.id: TopicsCompanion.insert(
          id: topic.id,
          groupId: topic.groupId,
          parentId: Value(topic.groupId),
          name: topic.name,
          sortOrder: topic.order,
          minLevel: Value(topic.minLevel.index),
          icon: Value(topic.icon),
        ),
    };
    final ids = rows.keys.toList()..sort();
    for (final id in ids) {
      await database.into(database.topics).insert(rows[id]!);
    }
    // Takma adlar konu içinde yazıldıkları sırayı korur.
    for (final id in ids) {
      for (final alias in catalog.aliasesOf(id).toSet()) {
        await database
            .into(database.topicAliases)
            .insert(
              TopicAliasesCompanion.insert(
                topicId: id,
                alias: alias,
                aliasNorm: normalizeForSearch(alias),
              ),
            );
      }
    }
  }

  Future<void> _writeQuestions(
    ContentDatabase database,
    TopicCatalog catalog,
    List<Question> questions,
  ) async {
    final sourceIds = await _writeSources(database, questions);
    for (final question in questions) {
      final topic = catalog.topicById(question.topicId);
      if (topic == null) {
        throw ArgumentError.value(
          question.topicId,
          'questions',
          '${question.id}: bilinmeyen konu',
        );
      }
      if (question.status == QuestionStatus.withdrawn) {
        throw ArgumentError.value(
          question.id,
          'questions',
          'geri çekilmiş soru paketlenemez',
        );
      }
      await database
          .into(database.questions)
          .insert(
            QuestionsCompanion.insert(
              id: question.id,
              topicId: question.topicId,
              levels: question.levels.fold(
                0,
                (mask, level) => mask | levelBit(level),
              ),
              difficulty: question.difficulty.contentId,
              text$: question.text,
              choicesJson: jsonEncode(question.choices),
              answerIndex: question.answerIndex,
              explanation: question.explanation,
              explanationSimple: Value(question.explanationSimple),
              tagsJson: jsonEncode(question.tags),
              status: question.status.contentId,
              version: question.version,
            ),
          );
      for (final (index, source) in question.sources.indexed) {
        await database
            .into(database.questionSources)
            .insert(
              QuestionSourcesCompanion.insert(
                questionId: question.id,
                sourceId: sourceIds[_sourceKey(source)]!,
                sortOrder: index,
                locator: Value(source.locator),
              ),
            );
      }
      if (question.hadith case final hadith?) {
        await database
            .into(database.hadithRefs)
            .insert(
              HadithRefsCompanion.insert(
                questionId: question.id,
                collection: hadith.collection,
                number: hadith.number,
                numbering: hadith.numbering,
                grade: hadith.grade.name,
                grader: hadith.grader,
                translationSource: hadith.translationSource,
              ),
            );
      }
      if (question.ayah case final ayah?) {
        await database
            .into(database.ayahRefs)
            .insert(
              AyahRefsCompanion.insert(
                questionId: question.id,
                surah: ayah.surah,
                ayah: ayah.ayah,
                translationSource: ayah.translationSource,
              ),
            );
      }
      // Grup adı da aranır: "Risale" gibi bir grup sözcüğü metinde geçmese de
      // o grubun soruları bulunur.
      final groupName = catalog.groupById(topic.groupId)!.name;
      await database.customInsert(
        'INSERT INTO questions_fts (question_id, text, topic_name) '
        'VALUES (?, ?, ?)',
        variables: [
          Variable<String>(question.id),
          Variable<String>(normalizeForSearch(question.text)),
          Variable<String>(normalizeForSearch('$groupName ${topic.name}')),
        ],
      );
    }
  }

  /// Aynı eser bir kez yazılır; kimlikler sıralı anahtarlardan verilir.
  Future<Map<String, int>> _writeSources(
    ContentDatabase database,
    List<Question> questions,
  ) async {
    final sources = <String, SourceRef>{
      for (final question in questions)
        for (final source in question.sources) _sourceKey(source): source,
    };
    final ids = <String, int>{};
    for (final (index, key) in (sources.keys.toList()..sort()).indexed) {
      final source = sources[key]!;
      ids[key] = index + 1;
      await database
          .into(database.sources)
          .insert(
            SourcesCompanion.insert(
              id: Value(index + 1),
              title: source.title,
              author: Value(source.author),
              publisher: Value(source.publisher),
              year: Value(source.year),
              url: Value(source.url),
              license: Value(source.license),
            ),
          );
    }
    return ids;
  }

  // Eser kimliği; eser içindeki yer (locator) soruya aittir.
  static String _sourceKey(SourceRef source) => jsonEncode([
    source.title,
    source.author,
    source.publisher,
    source.year,
    source.url,
    source.license,
  ]);
}
