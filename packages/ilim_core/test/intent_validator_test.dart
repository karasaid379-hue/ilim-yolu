import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/catalog.dart';
import 'support/repo.dart';

Map<String, Object?> _json({
  Object? intent = 'create_round',
  Object? topics,
  Object? questionCount,
  Object? difficulty,
  Object? timeMode,
  Object? refusalReason,
}) => {
  'intent': intent,
  'topics': topics,
  'question_count': questionCount,
  'difficulty': difficulty,
  'time_mode': timeMode,
  'refusal_reason': refusalReason,
};

Map<String, Object?> _sortedTopics(Map<String, Object?> json) => {
  ...json,
  if (json['topics'] case final List<Object?> topics)
    'topics': topics.cast<String>().toList()..sort(),
};

List<({String request, Map<String, Object?> expected})> _devSet() => [
  for (final line in const LineSplitter().convert(
    repoFile('content/yz-degerlendirme/ornek.jsonl'),
  ))
    if (line.trim().isNotEmpty)
      (
        request: (jsonDecode(line) as Map<String, Object?>)['istek']! as String,
        expected:
            (jsonDecode(line) as Map<String, Object?>)['beklenen']!
                as Map<String, Object?>,
      ),
];

void main() {
  final validator = IntentValidator(testCatalog());

  IntentValidation check(Object? json) => validator.validate(json);

  Matcher rejectedWith(List<IntentError> errors) => isA<IntentRejected>()
      .having((r) => r.errors, 'errors', unorderedEquals(errors));

  group('geçerli niyetler', () {
    test('create_round: alanlar sonuca taşınır', () {
      final result = check(
        _json(
          topics: ['ilmihal.namaz', 'ilmihal.oruc'],
          questionCount: 20,
          difficulty: 'medium',
          timeMode: 'relaxed',
        ),
      );
      expect(
        result,
        IntentAccepted(
          Parsed(
            intent: QuizIntent(
              kind: QuizIntentKind.createRound,
              topics: SelectedTopics(const ['ilmihal.namaz', 'ilmihal.oruc']),
              questionCount: 20,
              difficulty: Difficulty.medium,
              timeMode: QuizMode.relaxed,
            ),
            source: IntentSource.rules,
          ),
        ),
      );
    });

    test('kaynak işaretlenir', () {
      final result = validator.validate(_json(), source: IntentSource.llm);
      expect(
        ((result as IntentAccepted).result as Parsed).source,
        IntentSource.llm,
      );
    });

    test('null belirtilmedi, "mixed" açıkça karışık (K6, K7)', () {
      Parsed parsed(Object? topics) =>
          (check(_json(topics: topics)) as IntentAccepted).result as Parsed;
      expect(parsed(null).intent.topics, isNull);
      expect(parsed('mixed').intent.topics, TopicSelection.mixed);
      expect(
        parsed(['risale']).intent.topics,
        SelectedTopics(const ['risale']),
      );
    });

    test('review_mistakes, unclear ve refuse', () {
      expect(
        check(_json(intent: 'review_mistakes', topics: ['ilmihal.oruc'])),
        IntentAccepted(
          Parsed(
            intent: QuizIntent(
              kind: QuizIntentKind.reviewMistakes,
              topics: SelectedTopics(const ['ilmihal.oruc']),
            ),
            source: IntentSource.rules,
          ),
        ),
      );
      expect(check(_json(intent: 'unclear')), IntentAccepted(Unclear()));
      expect(
        check(_json(intent: 'refuse', refusalReason: 'fetva')),
        IntentAccepted(Refused(reason: RefusalReason.fetva)),
      );
      expect(
        check(
          _json(
            intent: 'refuse',
            topics: ['namaz'],
            refusalReason: 'knowledge_question',
          ),
        ),
        IntentAccepted(
          Refused(
            reason: RefusalReason.knowledgeQuestion,
            suggestedTopicIds: const ['ilmihal.namaz'],
          ),
        ),
      );
    });

    test('JSON Schema gibi 20.0 tam sayıdır', () {
      final result = check(_json(questionCount: 20.0)) as IntentAccepted;
      expect((result.result as Parsed).intent.questionCount, 20);
    });
  });

  group('kısa ad → tam kimlik', () {
    test('tek alt konuya uyan kısa ad çevrilir', () {
      expect(validator.resolveTopicId('namaz'), 'ilmihal.namaz');
      expect(
        validator.resolveTopicId('dini_gunler'),
        'siyer_ahlak.dini_gunler',
      );
      expect(validator.resolveTopicId('risale'), 'risale');
      expect(validator.resolveTopicId('ilmihal.namaz'), 'ilmihal.namaz');
    });

    test('birden çok konuya uyan ya da bilinmeyen ad tahmin edilmez', () {
      expect(validator.resolveTopicId('peygamberler'), isNull);
      expect(validator.resolveTopicId('yok'), isNull);
      expect(validator.resolveTopicId('ilmihal.yok'), isNull);
      expect(validator.resolveTopicId('yok.namaz'), isNull);
    });

    test('çevrilen kimlik sonuca yazılır; aynı konu bir kez sayılır', () {
      final result = check(_json(topics: ['namaz', 'ilmihal.namaz', 'oruc']));
      expect(
        ((result as IntentAccepted).result as Parsed).intent.topics,
        SelectedTopics(const ['ilmihal.namaz', 'ilmihal.oruc']),
      );
    });
  });

  group('hata kodları (K6)', () {
    test('eksik anahtar null değerden ayrıdır', () {
      final missing = _json()..remove('topics');
      expect(
        check(missing),
        rejectedWith(const [
          IntentError(IntentErrorCode.missingField, 'topics'),
        ]),
      );
      expect(check(_json()), isA<IntentAccepted>());
      expect(
        check(<String, Object?>{}),
        rejectedWith([
          for (final key in IntentJsonKeys.all)
            IntentError(IntentErrorCode.missingField, key),
        ]),
      );
    });

    test('tanımsız anahtar (v2 mode dahil)', () {
      expect(
        check({..._json(), 'mode': null}),
        rejectedWith(const [IntentError(IntentErrorCode.unknownField, 'mode')]),
      );
    });

    test('intent null olamaz, tür ve değer denetlenir', () {
      expect(
        check(_json(intent: null)),
        rejectedWith(const [
          IntentError(IntentErrorCode.nullNotAllowed, 'intent'),
        ]),
      );
      expect(
        check(_json(intent: 3)),
        rejectedWith(const [
          IntentError(IntentErrorCode.invalidType, 'intent'),
        ]),
      );
      expect(
        check(_json(intent: 'start_quiz')),
        rejectedWith(const [
          IntentError(IntentErrorCode.invalidEnum, 'intent'),
        ]),
      );
    });

    test('kök nesne değilse', () {
      for (final json in <Object?>[null, 'x', 3, <Object?>[]]) {
        expect(
          check(json),
          rejectedWith(const [IntentError(IntentErrorCode.invalidType, '')]),
        );
      }
    });

    test('konular', () {
      void expectTopics(Object? topics, IntentErrorCode code) => expect(
        check(_json(topics: topics)),
        rejectedWith([IntentError(code, 'topics')]),
        reason: '$topics',
      );
      expectTopics(<Object?>[], IntentErrorCode.outOfRange);
      expectTopics([
        for (var i = 0; i < 13; i++) 'risale',
      ], IntentErrorCode.outOfRange);
      expectTopics('karisik', IntentErrorCode.invalidEnum);
      expectTopics(5, IntentErrorCode.invalidType);
      expectTopics({'a': 1}, IntentErrorCode.invalidType);
      expectTopics([5], IntentErrorCode.invalidType);
      expectTopics(['risale', 'risale'], IntentErrorCode.inconsistent);
      expectTopics(['ilmihal.yok'], IntentErrorCode.unknownTopic);
      expectTopics(['peygamberler'], IntentErrorCode.unknownTopic);
      expectTopics(['Namaz'], IntentErrorCode.unknownTopic);
    });

    test('sınır dışı sayı reddedilir, yuvarlanmaz', () {
      for (final count in [0, 3, 12, 55, 100, -10]) {
        expect(
          check(_json(questionCount: count)),
          rejectedWith(const [
            IntentError(IntentErrorCode.outOfRange, 'question_count'),
          ]),
          reason: '$count',
        );
      }
      for (final count in <Object?>['20', 20.5, true]) {
        expect(
          check(_json(questionCount: count)),
          rejectedWith(const [
            IntentError(IntentErrorCode.invalidType, 'question_count'),
          ]),
          reason: '$count',
        );
      }
    });

    test('zorluk, süre ve neden değerleri', () {
      expect(
        check(_json(difficulty: 'karisik')),
        rejectedWith(const [
          IntentError(IntentErrorCode.invalidEnum, 'difficulty'),
        ]),
      );
      expect(
        check(_json(difficulty: 2)),
        rejectedWith(const [
          IntentError(IntentErrorCode.invalidType, 'difficulty'),
        ]),
      );
      expect(
        check(_json(timeMode: 'fast')),
        rejectedWith(const [
          IntentError(IntentErrorCode.invalidEnum, 'time_mode'),
        ]),
      );
      expect(
        check(_json(intent: 'refuse', refusalReason: 'fatwa')),
        rejectedWith(const [
          IntentError(IntentErrorCode.invalidEnum, 'refusal_reason'),
        ]),
      );
    });

    test('tutarlılık', () {
      expect(
        check(_json(intent: 'refuse')),
        rejectedWith(const [
          IntentError(IntentErrorCode.inconsistent, 'refusal_reason'),
        ]),
      );
      expect(
        check(_json(refusalReason: 'fetva')),
        rejectedWith(const [
          IntentError(IntentErrorCode.inconsistent, 'refusal_reason'),
        ]),
      );
      expect(
        check(
          _json(
            intent: 'unclear',
            topics: 'mixed',
            questionCount: 20,
            difficulty: 'easy',
            timeMode: 'classic',
          ),
        ),
        rejectedWith(const [
          IntentError(IntentErrorCode.inconsistent, 'question_count'),
          IntentError(IntentErrorCode.inconsistent, 'difficulty'),
          IntentError(IntentErrorCode.inconsistent, 'time_mode'),
          IntentError(IntentErrorCode.inconsistent, 'topics'),
        ]),
      );
      expect(
        check(_json(intent: 'unclear', topics: ['risale'])),
        rejectedWith(const [
          IntentError(IntentErrorCode.inconsistent, 'topics'),
        ]),
      );
      expect(
        check(_json(intent: 'refuse', topics: 'mixed', refusalReason: 'fetva')),
        rejectedWith(const [
          IntentError(IntentErrorCode.inconsistent, 'topics'),
        ]),
      );
      // Konu önerisi yalnızca bilgi sorusu reddinde.
      for (final reason in [
        'fetva',
        'off_topic',
        'personal_data',
        'inappropriate',
      ]) {
        expect(
          check(
            _json(
              intent: 'refuse',
              topics: ['ilmihal.namaz'],
              refusalReason: reason,
            ),
          ),
          rejectedWith(const [
            IntentError(IntentErrorCode.inconsistent, 'topics'),
          ]),
          reason: reason,
        );
      }
      expect(
        check(
          _json(
            intent: 'refuse',
            topics: ['ilmihal.namaz'],
            refusalReason: 'knowledge_question',
          ),
        ),
        isA<IntentAccepted>(),
      );
      expect(
        check(
          _json(
            intent: 'refuse',
            questionCount: 10,
            refusalReason: 'off_topic',
          ),
        ),
        rejectedWith(const [
          IntentError(IntentErrorCode.inconsistent, 'question_count'),
        ]),
      );
    });

    test('hata değer taşımaz; kodlar ayrı ayrı okunur', () {
      final rejected = check(
        _json(topics: ['gizli metin'], questionCount: 12),
      ) as IntentRejected;
      expect(rejected.codes, {
        IntentErrorCode.unknownTopic,
        IntentErrorCode.outOfRange,
      });
      expect(rejected.toString(), isNot(contains('gizli')));
      expect(
        const IntentError(IntentErrorCode.outOfRange, 'x').hashCode,
        const IntentError(IntentErrorCode.outOfRange, 'x').hashCode,
      );
    });
  });

  group('geliştirme seti (ornek.jsonl)', () {
    test('her beklenen satır kabul edilir ve aynı JSON\'a döner', () {
      final set = _devSet();
      expect(set, isNotEmpty);
      for (final (:request, :expected) in set) {
        final result = check(expected);
        expect(result, isA<IntentAccepted>(), reason: request);
        // Konu dizisi sıralı yazılır; satırdaki sıra anlam taşımaz.
        expect(
          (result as IntentAccepted).result.toIntentJson(),
          _sortedTopics(expected),
          reason: request,
        );
      }
    });
  });

  group('şema dosyasıyla eşdeğerlik', () {
    final jsonSchema = schema('niyet.schema.json');

    bool schemaAccepts(Object? json) => jsonSchema.validate(json).isEmpty;

    // Katalog denetimi şemada yoktur; yalnızca yapısal kararlar karşılaştırılır.
    bool validatorAccepts(Object? json) => switch (validator.validate(json)) {
      IntentAccepted() => true,
      IntentRejected(:final codes) => codes.every(
        (code) => code == IntentErrorCode.unknownTopic,
      ),
    };

    const pool = <Object?>[
      null,
      'mixed',
      'karisik',
      'create_round',
      'review_mistakes',
      'unclear',
      'refuse',
      'easy',
      'mixed',
      'classic',
      'untimed',
      'fetva',
      'knowledge_question',
      'off_topic',
      'personal_data',
      <Object?>[],
      ['ilmihal.namaz'],
      ['ilmihal.namaz', 'ilmihal.namaz'],
      [3],
      10,
      12,
      20,
      20.0,
      20.5,
      55,
      true,
      <String, Object?>{},
    ];

    test('şema dosyasında desteklenmeyen sözcük yok', () {
      expect(jsonSchema.unsupported, isEmpty);
    });

    test('her tek alan değişikliğinde aynı karar', () {
      final bases = [
        for (final (:request, :expected) in _devSet()) (request, expected),
        ('kukla', _json(intent: 'review_mistakes', topics: 'mixed')),
        (
          'bilgi',
          _json(
            intent: 'refuse',
            topics: ['ilmihal.namaz'],
            refusalReason: 'knowledge_question',
          ),
        ),
        ('konu dışı', _json(intent: 'refuse', refusalReason: 'off_topic')),
      ];
      var compared = 0;
      for (final (request, base) in bases) {
        final variants = <Map<String, Object?>>[
          base,
          {...base, 'fazla': null},
          for (final key in IntentJsonKeys.all) {...base}..remove(key),
          for (final key in IntentJsonKeys.all)
            for (final value in pool) {...base, key: value},
        ];
        for (final variant in variants) {
          compared++;
          expect(
            validatorAccepts(variant),
            schemaAccepts(variant),
            reason: '$request → $variant: ${jsonSchema.validate(variant)}',
          );
        }
      }
      expect(compared, greaterThan(1000));
    });

    test('kök nesne olmayan değerler', () {
      for (final json in <Object?>[null, 'x', 3, <Object?>[]]) {
        expect(validatorAccepts(json), schemaAccepts(json));
        expect(schemaAccepts(json), isFalse);
      }
    });
  });
}
