/// Soru deposu (content.db).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart';

import 'content_database.dart';

/// [QuestionRepository] uygulaması: adaylar SQL ile süzülür, seçimi
/// [QuestionSampler] yapar.
final class DriftQuestionRepository implements QuestionRepository {
  /// Bir depo oluşturur.
  DriftQuestionRepository(this._database, {QuestionSampler? sampler})
    : _sampler = sampler ?? QuestionSampler();

  final ContentDatabase _database;
  final QuestionSampler _sampler;

  @override
  Future<List<Question>> pick(QuestionCriteria criteria) async {
    final filter = _filter(criteria);
    final rows = await _database
        .customSelect(
          'SELECT q.id, q.topic_id, t.group_id, q.difficulty '
          '${filter.from} ORDER BY q.id',
          variables: filter.variables,
        )
        .get();
    final candidates = [
      for (final row in rows)
        QuestionCandidate(
          id: row.read<String>('id'),
          topicId: row.read<String>('topic_id'),
          groupId: row.read<String>('group_id'),
          difficulty: Difficulty.fromContentId(row.read<String>('difficulty'))!,
        ),
    ];
    return byIds(_sampler.sample(candidates, criteria));
  }

  @override
  Future<int> count(QuestionCriteria criteria) async {
    final filter = _filter(criteria);
    final row = await _database
        .customSelect(
          'SELECT count(*) AS n ${filter.from}',
          variables: filter.variables,
        )
        .getSingle();
    return row.read<int>('n');
  }

  @override
  Future<List<Question>> byIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final unique = ids.toSet().toList();

    final questionQuery = _database.select(_database.questions)
      ..where((q) => q.id.isIn(unique));
    final rows = await questionQuery.get();

    final sourceQuery =
        _database.select(_database.questionSources).join([
            innerJoin(
              _database.sources,
              _database.sources.id.equalsExp(
                _database.questionSources.sourceId,
              ),
            ),
          ])
          ..where(_database.questionSources.questionId.isIn(unique))
          ..orderBy([
            OrderingTerm(expression: _database.questionSources.sortOrder),
          ]);
    final sources = <String, List<SourceRef>>{};
    for (final row in await sourceQuery.get()) {
      final link = row.readTable(_database.questionSources);
      final source = row.readTable(_database.sources);
      sources
          .putIfAbsent(link.questionId, () => [])
          .add(
            SourceRef(
              title: source.title,
              author: source.author,
              publisher: source.publisher,
              year: source.year,
              url: source.url,
              license: source.license,
              locator: link.locator,
            ),
          );
    }

    final hadithQuery = _database.select(_database.hadithRefs)
      ..where((h) => h.questionId.isIn(unique));
    final hadiths = {
      for (final row in await hadithQuery.get())
        row.questionId: HadithRef(
          collection: row.collection,
          number: row.number,
          numbering: row.numbering,
          grade: HadithGrade.values.byName(row.grade),
          grader: row.grader,
          translationSource: row.translationSource,
        ),
    };

    final ayahQuery = _database.select(_database.ayahRefs)
      ..where((a) => a.questionId.isIn(unique));
    final ayahs = {
      for (final row in await ayahQuery.get())
        row.questionId: AyahRef(
          surah: row.surah,
          ayah: row.ayah,
          translationSource: row.translationSource,
        ),
    };

    final questions = {
      for (final row in rows)
        row.id: Question(
          id: row.id,
          topicId: row.topicId,
          levels: [
            for (final level in AgeLevel.values)
              if (row.levels & levelBit(level) != 0) level,
          ],
          difficulty: Difficulty.fromContentId(row.difficulty)!,
          text: row.text$,
          choices: (jsonDecode(row.choicesJson) as List<Object?>)
              .cast<String>(),
          answerIndex: row.answerIndex,
          explanation: row.explanation,
          explanationSimple: row.explanationSimple,
          sources: sources[row.id] ?? const [],
          hadith: hadiths[row.id],
          ayah: ayahs[row.id],
          tags: (jsonDecode(row.tagsJson) as List<Object?>).cast<String>(),
          status: QuestionStatus.fromContentId(row.status)!,
          version: row.version,
        ),
    };
    return [for (final id in ids) ?questions[id]];
  }

  @override
  Future<List<Question>> search(String query, {int limit = 20}) async {
    RangeError.checkNotNegative(limit, 'limit');
    final match = buildFtsQuery(query);
    if (match == null) return const [];
    final rows = await _database
        .customSelect(
          'SELECT question_id FROM questions_fts WHERE questions_fts MATCH ? '
          'ORDER BY rank, question_id LIMIT ?',
          variables: [Variable<String>(match), Variable<int>(limit)],
        )
        .get();
    return byIds([for (final row in rows) row.read<String>('question_id')]);
  }

  /// Seviye, zorluk ve konu süzgeci: `FROM … JOIN … WHERE …` parçası.
  ///
  /// [pick] ve [count] aynı parçayı kullanır; böylece sayılan soru ile
  /// seçime aday olan soru aynıdır (`pick(c).length == min(c.count,
  /// count(c))`).
  ({String from, List<Variable<Object>> variables}) _filter(
    QuestionCriteria criteria,
  ) {
    final clauses = ['(q.levels & ?) != 0'];
    final variables = <Variable<Object>>[
      Variable<int>(levelBit(criteria.level)),
    ];
    if (criteria.difficulty != Difficulty.mixed) {
      clauses.add('q.difficulty = ?');
      variables.add(Variable<String>(criteria.difficulty.contentId));
    }
    if (criteria.topicIds.isNotEmpty) {
      final marks = List.filled(criteria.topicIds.length, '?').join(', ');
      clauses.add('q.topic_id IN ($marks)');
      variables.addAll(criteria.topicIds.map(Variable<String>.new));
    }
    return (
      from:
          'FROM questions q JOIN topics t ON t.id = q.topic_id '
          'WHERE ${clauses.join(' AND ')}',
      variables: variables,
    );
  }
}
