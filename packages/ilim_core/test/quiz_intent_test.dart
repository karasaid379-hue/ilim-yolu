import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/catalog.dart';

void main() {
  group('QuizIntent', () {
    test('belirtilmeyen alanlar null; altı anahtar her zaman yazılır', () {
      final intent = QuizIntent(kind: QuizIntentKind.createRound);
      expect(intent.topics, isNull);
      expect(intent.questionCount, isNull);
      expect(intent.difficulty, isNull);
      expect(intent.timeMode, isNull);
      expect(intent.toJson(), {
        'intent': 'create_round',
        'topics': null,
        'question_count': null,
        'difficulty': null,
        'time_mode': null,
        'refusal_reason': null,
      });
      expect(intent.toJson().keys, IntentJsonKeys.all);
    });

    test('dolu niyet JSON\'u', () {
      final intent = QuizIntent(
        kind: QuizIntentKind.reviewMistakes,
        topics: SelectedTopics(const ['ilmihal.oruc', 'ilmihal.namaz']),
        questionCount: 20,
        difficulty: Difficulty.mixed,
        timeMode: QuizMode.untimed,
      );
      expect(intent.toJson(), {
        'intent': 'review_mistakes',
        'topics': ['ilmihal.namaz', 'ilmihal.oruc'],
        'question_count': 20,
        'difficulty': 'mixed',
        'time_mode': 'untimed',
        'refusal_reason': null,
      });
      expect(
        QuizIntent(
          kind: QuizIntentKind.createRound,
          topics: TopicSelection.mixed,
        ).toJson()['topics'],
        'mixed',
      );
    });

    test('geçersiz soru sayısı kurulamaz (yuvarlama ayrıştırıcıda)', () {
      for (final count in [0, 3, 12, 55, 100]) {
        expect(
          () => QuizIntent(
            kind: QuizIntentKind.createRound,
            questionCount: count,
          ),
          throwsArgumentError,
        );
      }
      for (var count = 10; count <= 50; count += 5) {
        expect(
          QuizIntent(
            kind: QuizIntentKind.createRound,
            questionCount: count,
          ).questionCount,
          count,
        );
      }
    });

    test('değer eşitliği', () {
      QuizIntent make() => QuizIntent(
        kind: QuizIntentKind.createRound,
        topics: SelectedTopics(const ['risale']),
        questionCount: 15,
        difficulty: Difficulty.hard,
        timeMode: QuizMode.classic,
      );
      expect(make(), make());
      expect(make().hashCode, make().hashCode);
      expect(make(), isNot(QuizIntent(kind: QuizIntentKind.createRound)));
      expect(make().toString(), contains('create_round'));
    });
  });

  group('JSON değerleri', () {
    test('niyet türü', () {
      expect(
        QuizIntentKind.fromJson('create_round'),
        QuizIntentKind.createRound,
      );
      expect(
        QuizIntentKind.fromJson('review_mistakes'),
        QuizIntentKind.reviewMistakes,
      );
      // unclear ve refuse kurulabilir niyet değildir.
      expect(QuizIntentKind.fromJson('unclear'), isNull);
      expect(QuizIntentKind.fromJson('refuse'), isNull);
      expect(QuizIntentKind.fromJson('start_quiz'), isNull);
    });

    test('reddetme nedeni', () {
      expect(RefusalReason.values.map((r) => r.jsonValue), [
        'fetva',
        'knowledge_question',
        'off_topic',
        'personal_data',
        'inappropriate',
      ]);
      for (final reason in RefusalReason.values) {
        expect(RefusalReason.fromJson(reason.jsonValue), reason);
      }
      expect(RefusalReason.fromJson('fatwa'), isNull);
      expect(RefusalReason.fromJson(null), isNull);
    });

    test('zorluk ve süre kipi', () {
      for (final difficulty in Difficulty.values) {
        expect(difficultyFromJson(difficultyToJson(difficulty)), difficulty);
      }
      expect(Difficulty.values.map(difficultyToJson), [
        'easy',
        'medium',
        'hard',
        'mixed',
      ]);
      expect(difficultyFromJson('karisik'), isNull);
      for (final mode in QuizMode.values) {
        expect(timeModeFromJson(timeModeToJson(mode)), mode);
      }
      expect(QuizMode.values.map(timeModeToJson), [
        'classic',
        'relaxed',
        'untimed',
      ]);
      expect(timeModeFromJson(10), isNull);
    });

    test('konu seçimi', () {
      expect(topicsToJson(null), isNull);
      expect(topicsToJson(TopicSelection.mixed), 'mixed');
      expect(topicsToJson(SelectedTopics(const ['b', 'a'])), ['a', 'b']);
    });
  });

  group('sonuç türleri', () {
    final namaz = QuizIntent(
      kind: QuizIntentKind.createRound,
      topics: SelectedTopics(const ['ilmihal.namaz']),
      questionCount: 10,
    );

    test('Parsed: kaynak, sayı düzeltmesi, eşitlik', () {
      final parsed = Parsed(
        intent: namaz,
        source: IntentSource.rules,
        requestedCount: 12,
      );
      expect(parsed.countAdjusted, isTrue);
      expect(
        Parsed(intent: namaz, source: IntentSource.rules).countAdjusted,
        isFalse,
      );
      expect(
        Parsed(
          intent: namaz,
          source: IntentSource.rules,
          requestedCount: 10,
        ).countAdjusted,
        isFalse,
      );
      // Çekilen sayı yoksa (ör. Dal 2 ayrıştırıcısının eksik sonucu)
      // düzeltme yok sayılır; çözümleyici sayı uydurmaz, çökmez.
      final noCount = Parsed(
        intent: QuizIntent(kind: QuizIntentKind.createRound),
        source: IntentSource.llm,
        requestedCount: 12,
      );
      expect(noCount.countAdjusted, isFalse);
      expect(parsed.reportMisunderstanding, isNull);
      expect(
        parsed,
        Parsed(intent: namaz, source: IntentSource.rules, requestedCount: 12),
      );
      expect(
        parsed.hashCode,
        Parsed(
          intent: namaz,
          source: IntentSource.rules,
          requestedCount: 12,
        ).hashCode,
      );
      expect(parsed, isNot(Parsed(intent: namaz, source: IntentSource.llm)));
      expect(parsed.toIntentJson(), namaz.toJson());
      expect(parsed.toString(), contains('rules'));
    });

    test('Unclear: bütün alanlar null; öneriler JSON\'a yazılmaz', () {
      final unclear = Unclear(suggestedTopicIds: const ['a', 'b']);
      expect(unclear.toIntentJson(), {
        'intent': 'unclear',
        'topics': null,
        'question_count': null,
        'difficulty': null,
        'time_mode': null,
        'refusal_reason': null,
      });
      expect(unclear, Unclear(suggestedTopicIds: const ['a', 'b']));
      expect(
        unclear.hashCode,
        Unclear(suggestedTopicIds: const ['a', 'b']).hashCode,
      );
      expect(unclear, isNot(Unclear()));
      expect(() => unclear.suggestedTopicIds.add('c'), throwsUnsupportedError);
      expect(unclear.toString(), 'Unclear(a, b)');
    });

    test('Refused: neden ve önerilen konular', () {
      final refused = Refused(
        reason: RefusalReason.knowledgeQuestion,
        suggestedTopicIds: const ['ilmihal.namaz'],
      );
      expect(refused.toIntentJson(), {
        'intent': 'refuse',
        'topics': ['ilmihal.namaz'],
        'question_count': null,
        'difficulty': null,
        'time_mode': null,
        'refusal_reason': 'knowledge_question',
      });
      expect(
        Refused(reason: RefusalReason.fetva).toIntentJson()['topics'],
        isNull,
      );
      expect(
        refused,
        Refused(
          reason: RefusalReason.knowledgeQuestion,
          suggestedTopicIds: const ['ilmihal.namaz'],
        ),
      );
      expect(
        refused.hashCode,
        Refused(
          reason: RefusalReason.knowledgeQuestion,
          suggestedTopicIds: const ['ilmihal.namaz'],
        ).hashCode,
      );
      expect(refused, isNot(Refused(reason: RefusalReason.knowledgeQuestion)));
      expect(refused.toString(), contains('knowledgeQuestion'));
    });

    test('JSON gidiş-dönüş: doğrulayıcı aynı sonucu kurar', () {
      final validator = IntentValidator(testCatalog());
      final results = <IntentParseResult>[
        Parsed(intent: namaz, source: IntentSource.rules),
        Parsed(
          intent: QuizIntent(kind: QuizIntentKind.createRound),
          source: IntentSource.rules,
        ),
        Parsed(
          intent: QuizIntent(
            kind: QuizIntentKind.reviewMistakes,
            topics: TopicSelection.mixed,
            questionCount: 50,
            difficulty: Difficulty.easy,
            timeMode: QuizMode.relaxed,
          ),
          source: IntentSource.llm,
        ),
        Unclear(),
        Refused(reason: RefusalReason.fetva),
        Refused(
          reason: RefusalReason.knowledgeQuestion,
          suggestedTopicIds: const ['ilmihal.namaz'],
        ),
      ];
      for (final result in results) {
        final source = result is Parsed ? result.source : IntentSource.rules;
        expect(
          validator.validate(result.toIntentJson(), source: source),
          IntentAccepted(result),
          reason: '$result',
        );
      }
    });
  });

  group('IntentContext', () {
    test('değer eşitliği; toString kişisel veri yazmaz', () {
      final catalog = testCatalog();
      final context = IntentContext(
        level: AgeLevel.filiz,
        savedSettings: ProfileSettings(),
        catalog: catalog,
      );
      expect(
        context,
        IntentContext(
          level: AgeLevel.filiz,
          savedSettings: ProfileSettings(),
          catalog: catalog,
        ),
      );
      expect(
        context.hashCode,
        IntentContext(
          level: AgeLevel.filiz,
          savedSettings: ProfileSettings(),
          catalog: catalog,
        ).hashCode,
      );
      expect(
        context,
        isNot(
          IntentContext(
            level: AgeLevel.genc,
            savedSettings: ProfileSettings(),
            catalog: catalog,
          ),
        ),
      );
      expect(context.toString(), 'IntentContext');
    });
  });
}
