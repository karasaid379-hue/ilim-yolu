import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_features/ilim_online_features.dart';

import 'support/catalog.dart';

/// Alan bazında birleştirme (ADR 0024 §8). Kural sonucu gerçek
/// `RuleBasedIntentParser`'dan, model sonucu istemcide doğrulanmış JSON'dan.
void main() {
  final catalog = testCatalog();
  final context = testContext(catalog);
  final rules = RuleBasedIntentParser();
  const merger = IntentMerger();

  MergeOutcome mergeText(String text, Map<String, Object?> modelJson) =>
      merger.merge(
        rule: rules.parseText(text, catalog),
        explicitRoundCue: hasExplicitRoundCue(text),
        model: model(modelJson, catalog),
        context: context,
      );

  Map<String, Object?> json(MergeOutcome o) => o.result.toIntentJson();

  group('§8.6 örnekleri', () {
    test('"Bana namazdan 20 soru sor" + model oruç: unclear', () {
      final o = mergeText(
        'Bana namazdan 20 soru sor',
        intentJson(topics: ['ilmihal.oruc']),
      );
      expect(o.result, isA<Unclear>());
      expect(o.usedModel, isFalse);
    });

    test(
      '"Bana namazdan 20 soru sor" + model ilmihal (üst konu): namaz, 20',
      () {
        final o = mergeText(
          'Bana namazdan 20 soru sor',
          intentJson(topics: ['ilmihal']),
        );
        expect(json(o), intentJson(topics: ['ilmihal.namaz'], count: 20));
        expect(o.sources[IntentField.topics], FieldSource.rules);
        expect(o.sources[IntentField.questionCount], FieldSource.rules);
      },
    );

    test('kural konu bulamadı + model ilmihal: ilmihal', () {
      final o = mergeText('bana 20 soru sor', intentJson(topics: ['ilmihal']));
      expect(json(o), intentJson(topics: ['ilmihal'], count: 20));
      expect(o.sources[IntentField.topics], FieldSource.model);
      expect(o.usedModel, isTrue);
      expect((o.result as Parsed).source, IntentSource.llm);
    });

    test('"Yanlış yaptıklarımı tekrar et" + model create: review', () {
      const text = 'Yanlış yaptıklarımı tekrar et';
      expect(
        rules.parseText(text, catalog),
        isA<Parsed>().having(
          (p) => p.intent.kind,
          'kind',
          QuizIntentKind.reviewMistakes,
        ),
      );
      final o = mergeText(text, intentJson());
      expect((o.result as Parsed).intent.kind, QuizIntentKind.reviewMistakes);
      expect(o.sources[IntentField.intent], FieldSource.rules);
    });

    test('açık "soru sor" + model review: unclear', () {
      final o = mergeText(
        'namazdan soru sor',
        intentJson(intent: 'review_mistakes'),
      );
      expect(o.result, isA<Unclear>());
    });

    test('yalnız "namaz" (varsayılan create) + model review namaz: review', () {
      expect(hasExplicitRoundCue('namaz'), isFalse);
      final o = mergeText(
        'namaz',
        intentJson(intent: 'review_mistakes', topics: ['ilmihal.namaz']),
      );
      expect(
        json(o),
        intentJson(intent: 'review_mistakes', topics: ['ilmihal.namaz']),
      );
      expect(o.sources[IntentField.intent], FieldSource.model);
      expect(o.sources[IntentField.topics], FieldSource.rules);
    });

    test('"20 soru" (kural 20) + model 30: 20', () {
      final o = mergeText('20 soru', intentJson(count: 30));
      expect((o.result as Parsed).intent.questionCount, 20);
      expect(o.sources[IntentField.questionCount], FieldSource.rules);
    });

    test('fetva kalıbı + model create: refuse (fetva)', () {
      const text = 'namaz kılmamak günah mı';
      final rule = rules.parseText(text, catalog);
      expect(rule, isA<Refused>());
      final o = mergeText(text, intentJson(topics: ['ilmihal.namaz']));
      expect(identical(o.result, rule) || o.result == rule, isTrue);
      expect((o.result as Refused).reason, RefusalReason.fetva);
    });
  });

  group('kullanıcı örnekleri', () {
    test('"ilmihalden 20 kolay soru": kural her alanı açıkça buldu', () {
      const text = 'ilmihalden 20 kolay soru';
      final rule = rules.parseText(text, catalog);
      expect(
        rule.toIntentJson(),
        intentJson(topics: ['ilmihal'], count: 20, difficulty: 'easy'),
      );
      // Model alt konu ve farklı ayar söylese de kural korunur.
      final o = mergeText(
        text,
        intentJson(
          topics: ['ilmihal.namaz'],
          count: 30,
          difficulty: 'hard',
          timeMode: 'relaxed',
        ),
      );
      expect(
        json(o),
        intentJson(
          topics: ['ilmihal'],
          count: 20,
          difficulty: 'easy',
          timeMode: 'relaxed',
        ),
      );
      expect(o.sources, {
        IntentField.intent: FieldSource.rules,
        IntentField.topics: FieldSource.rules,
        IntentField.questionCount: FieldSource.rules,
        IntentField.difficulty: FieldSource.rules,
        IntentField.timeMode: FieldSource.model,
      });
      // Model tamamen aynıysa kural sonucu birebir kalır.
      final same = mergeText(
        text,
        intentJson(topics: ['ilmihal'], count: 20, difficulty: 'easy'),
      );
      expect(same.result, rule);
      expect(same.usedModel, isFalse);
      expect((same.result as Parsed).source, IntentSource.rules);
    });

    test('"namazdan 20 soru": model oruç derse unclear, namaz derse namaz', () {
      const text = 'namazdan 20 soru';
      expect(hasExplicitRoundCue(text), isTrue);
      expect(
        mergeText(text, intentJson(topics: ['ilmihal.oruc'])).result,
        isA<Unclear>(),
      );
      final o = mergeText(
        text,
        intentJson(topics: ['namaz'], difficulty: 'medium'),
      );
      expect(
        json(o),
        intentJson(topics: ['ilmihal.namaz'], count: 20, difficulty: 'medium'),
      );
    });
  });

  group('§8.2 niyet tablosu', () {
    test('model reddi baskın (modelin gerekçesi)', () {
      final o = mergeText(
        'namazdan 20 soru',
        intentJson(intent: 'refuse', refusal: 'off_topic'),
      );
      expect((o.result as Refused).reason, RefusalReason.offTopic);
      expect(o.sources[IntentField.intent], FieldSource.model);
    });

    test('model unclear: kural sonucu birebir', () {
      const text = 'namazdan 20 soru';
      final o = mergeText(text, intentJson(intent: 'unclear'));
      expect(o.result, rules.parseText(text, catalog));
      expect(o.usedModel, isFalse);
    });

    test('kural unclear: modelin niyeti', () {
      const text = 'merhaba';
      expect(rules.parseText(text, catalog), isA<Unclear>());
      final o = mergeText(text, intentJson(topics: ['iman.melekler']));
      expect(json(o), intentJson(topics: ['iman.melekler']));
      final review = mergeText(text, intentJson(intent: 'review_mistakes'));
      expect(
        (review.result as Parsed).intent.kind,
        QuizIntentKind.reviewMistakes,
      );
    });

    test('kural reddi model reddiyle de değişmez', () {
      const text = 'namaz kılmamak günah mı';
      final o = mergeText(
        text,
        intentJson(intent: 'refuse', refusal: 'off_topic'),
      );
      expect((o.result as Refused).reason, RefusalReason.fetva);
    });
  });

  group('§8.3 konular', () {
    test('mixed her seçimle örtüşür', () {
      final o = mergeText('karışık 20 soru', intentJson(topics: ['ilmihal']));
      expect(json(o)['topics'], 'mixed');
      final p = mergeText('namazdan 20 soru', intentJson(topics: 'mixed'));
      expect(json(p)['topics'], ['ilmihal.namaz']);
    });

    test('kısmen ortak örtüşür', () {
      final o = mergeText(
        'namazdan 20 soru',
        intentJson(topics: ['ilmihal.namaz', 'iman.melekler']),
      );
      expect(json(o)['topics'], ['ilmihal.namaz']);
    });

    test('kural ve model konusu yok: null (sonra kayıtlı ayar)', () {
      final o = mergeText('20 soru', intentJson());
      expect(json(o)['topics'], isNull);
      expect(o.sources[IntentField.topics], FieldSource.unset);
    });

    test('alt konu ↔ üst konu her iki yönde örtüşür', () {
      final o = mergeText(
        'ilmihalden 20 soru',
        intentJson(topics: ['ilmihal.abdest']),
      );
      expect(json(o)['topics'], ['ilmihal']);
    });
  });

  // Kural listesi elle kurulur: ayrıştırıcının hangi sözcükten fazladan konu
  // ürettiğinden bağımsız.
  MergeOutcome mergeRule(
    IntentParseResult rule,
    Map<String, Object?> modelJson, {
    bool cue = true,
  }) => merger.merge(
    rule: rule,
    explicitRoundCue: cue,
    model: model(modelJson, catalog),
    context: context,
  );

  Parsed ruleWith({
    QuizIntentKind kind = QuizIntentKind.createRound,
    TopicSelection? topics,
    int? count,
    Difficulty? difficulty,
    QuizMode? timeMode,
  }) => Parsed(
    intent: QuizIntent(
      kind: kind,
      topics: topics,
      questionCount: count,
      difficulty: difficulty,
      timeMode: timeMode,
    ),
    source: IntentSource.rules,
  );

  group('§8.3 modelin alt küme konu listesi', () {
    final two = SelectedTopics(['ilmihal.namaz', 'ilmihal.oruc']);

    test('öz alt küme: modelin listesi; sayı, zorluk, mod kuraldan', () {
      final o = mergeRule(
        ruleWith(
          topics: two,
          count: 40,
          difficulty: Difficulty.easy,
          timeMode: QuizMode.classic,
        ),
        intentJson(
          topics: ['ilmihal.oruc'],
          count: 10,
          difficulty: 'hard',
          timeMode: 'untimed',
        ),
      );
      expect(
        json(o),
        intentJson(
          topics: ['ilmihal.oruc'],
          count: 40,
          difficulty: 'easy',
          timeMode: 'classic',
        ),
      );
      expect(o.sources, {
        IntentField.intent: FieldSource.rules,
        IntentField.topics: FieldSource.model,
        IntentField.questionCount: FieldSource.rules,
        IntentField.difficulty: FieldSource.rules,
        IntentField.timeMode: FieldSource.rules,
      });
      expect((o.result as Parsed).source, IntentSource.llm);
    });

    test('tekrar niyetinde de geçerli', () {
      final o = mergeRule(
        ruleWith(kind: QuizIntentKind.reviewMistakes, topics: two),
        intentJson(intent: 'review_mistakes', topics: ['ilmihal.namaz']),
        cue: false,
      );
      expect(
        json(o),
        intentJson(intent: 'review_mistakes', topics: ['ilmihal.namaz']),
      );
    });

    test('eşit liste (sıra farklı): kural sonucu birebir', () {
      final rule = ruleWith(topics: two);
      final o = mergeRule(
        rule,
        intentJson(topics: ['ilmihal.oruc', 'ilmihal.namaz']),
      );
      expect(o.result, rule);
      expect(o.usedModel, isFalse);
    });

    test('üst küme: kuralın listesi', () {
      final o = mergeRule(
        ruleWith(topics: two),
        intentJson(topics: ['ilmihal.namaz', 'ilmihal.oruc', 'iman.melekler']),
      );
      expect(json(o)['topics'], ['ilmihal.namaz', 'ilmihal.oruc']);
      expect(o.sources[IntentField.topics], FieldSource.rules);
    });

    test('kesişen ama alt küme olmayan: kuralın listesi', () {
      final o = mergeRule(
        ruleWith(topics: two),
        intentJson(topics: ['ilmihal.oruc', 'iman.melekler']),
      );
      expect(json(o)['topics'], ['ilmihal.namaz', 'ilmihal.oruc']);
      expect(o.sources[IntentField.topics], FieldSource.rules);
    });

    test('hiç örtüşmeyen: çelişki sürer (unclear)', () {
      final o = mergeRule(
        ruleWith(topics: two),
        intentJson(topics: ['iman.melekler']),
      );
      expect(o.result, isA<Unclear>());
    });

    test('model konu vermedi (null): kuralın listesi', () {
      final o = mergeRule(ruleWith(topics: two), intentJson(count: 20));
      expect(json(o)['topics'], ['ilmihal.namaz', 'ilmihal.oruc']);
      expect(o.sources[IntentField.topics], FieldSource.rules);
    });

    test('boş model listesi doğrulamadan geçmez, birleştiriciye ulaşmaz', () {
      expect(
        IntentValidator(catalog)
            .validate(intentJson(topics: <String>[]), source: IntentSource.llm),
        isNot(isA<IntentAccepted>()),
      );
    });

    test('grup ve alt konusu farklı kimliktir: alt küme sayılmaz', () {
      final group = mergeRule(
        ruleWith(topics: SelectedTopics(['iman', 'ilmihal.namaz'])),
        intentJson(topics: ['iman.melekler']),
      );
      expect(json(group)['topics'], ['ilmihal.namaz', 'iman']);
      final topic = mergeRule(
        ruleWith(topics: SelectedTopics(['iman.melekler', 'ilmihal.namaz'])),
        intentJson(topics: ['iman']),
      );
      expect(json(topic)['topics'], ['ilmihal.namaz', 'iman.melekler']);
    });

    test('grup kimliği kuralın listesindeyse alt kümedir', () {
      final o = mergeRule(
        ruleWith(topics: SelectedTopics(['iman', 'ilmihal.namaz'])),
        intentJson(topics: ['iman']),
      );
      expect(json(o)['topics'], ['iman']);
      expect(o.sources[IntentField.topics], FieldSource.model);
    });

    test('mixed liste değildir: iki yönde de kural korunur', () {
      final ruleMixed = mergeRule(
        ruleWith(topics: TopicSelection.mixed),
        intentJson(topics: ['ilmihal.namaz']),
      );
      expect(json(ruleMixed)['topics'], 'mixed');
      final modelMixed = mergeRule(
        ruleWith(topics: two),
        intentJson(topics: 'mixed'),
      );
      expect(json(modelMixed)['topics'], ['ilmihal.namaz', 'ilmihal.oruc']);
    });
  });

  group('§8.2 alanı olmayan açık create_round + model review_mistakes', () {
    final review = intentJson(intent: 'review_mistakes');

    test('kuralda hiçbir alan yok: modelin niyeti', () {
      final o = mergeRule(ruleWith(), review);
      expect(json(o), review);
      expect(o.sources[IntentField.intent], FieldSource.model);
      expect((o.result as Parsed).source, IntentSource.llm);
    });

    test('modelin öteki alanları da alınır', () {
      final full = intentJson(
        intent: 'review_mistakes',
        topics: ['ilmihal.namaz'],
        count: 15,
      );
      expect(json(mergeRule(ruleWith(), full)), full);
    });

    for (final (name, rule) in [
      ('konu', ruleWith(topics: SelectedTopics(['ilmihal.namaz']))),
      ('mixed konu', ruleWith(topics: TopicSelection.mixed)),
      ('sayı', ruleWith(count: 20)),
      ('zorluk', ruleWith(difficulty: Difficulty.easy)),
      ('mod', ruleWith(timeMode: QuizMode.classic)),
    ]) {
      test('kuralda yalnız $name var: çelişki sürer (unclear)', () {
        final o = mergeRule(rule, review);
        expect(o.result, isA<Unclear>());
        expect(o.usedModel, isFalse);
      });
    }

    test('tekrar ipucuyla: uyuşan alanlar kabul, kuralın alanları kalır', () {
      MergeOutcome withCue(Parsed rule, Map<String, Object?> modelJson) =>
          merger.merge(
            rule: rule,
            explicitRoundCue: true,
            model: model(modelJson, catalog),
            context: context,
            reviewCue: true,
          );
      final rule = ruleWith(
        topics: SelectedTopics(['ilmihal.namaz']),
        count: 20,
      );
      final o = withCue(rule, review);
      expect(
        json(o),
        intentJson(
          intent: 'review_mistakes',
          topics: ['ilmihal.namaz'],
          count: 20,
        ),
      );
      expect(o.sources[IntentField.intent], FieldSource.model);
      expect(o.sources[IntentField.topics], FieldSource.rules);
      expect(o.sources[IntentField.questionCount], FieldSource.rules);
      // Üst konu uyumludur; farklı sayı ya da konu çelişkidir.
      expect(
        json(
          withCue(
            rule,
            intentJson(intent: 'review_mistakes', topics: ['ilmihal']),
          ),
        )['topics'],
        ['ilmihal.namaz'],
      );
      for (final conflict in [
        intentJson(intent: 'review_mistakes', count: 30),
        intentJson(intent: 'review_mistakes', topics: ['iman.melekler']),
      ]) {
        expect(withCue(rule, conflict).result, isA<Unclear>());
      }
      // İpucu tek başına tekrar üretmez: model yarışma derse yarışma.
      expect(json(withCue(rule, intentJson())), rule.toIntentJson());
    });

    test('kural reddi + model review: ret korunur', () {
      final rule = Refused(reason: RefusalReason.fetva);
      final o = mergeRule(rule, review);
      expect(o.result, rule);
      expect(o.usedModel, isFalse);
    });

    test('model reddi alansız kuralda da baskındır', () {
      final o = mergeRule(
        ruleWith(),
        intentJson(intent: 'refuse', refusal: 'off_topic'),
      );
      expect((o.result as Refused).reason, RefusalReason.offTopic);
    });
  });

  group('§8.10 ret nedeni: kural bilgi sorusu ya da konu dışı dedi', () {
    Map<String, Object?> refusal(RefusalReason reason) =>
        intentJson(intent: 'refuse', refusal: reason.jsonValue);

    test('kuralın konu sandığı sözcük: modelin off_topic nedeni, konusuz', () {
      const text = 'şarkı sözü yazar mısın';
      final rule = rules.parseText(text, catalog);
      // Ön koşul: kural "sözü" sözcüğünü Sözler konusu sanıyor.
      expect(
        rule,
        Refused(
          reason: RefusalReason.knowledgeQuestion,
          suggestedTopicIds: const ['risale.sozler'],
        ),
      );
      final o = mergeText(text, refusal(RefusalReason.offTopic));
      expect(o.result, Refused(reason: RefusalReason.offTopic));
      expect(o.sources[IntentField.intent], FieldSource.model);
      expect(o.sources[IntentField.topics], FieldSource.unset);
    });

    test('bütün neden çiftleri: kesin retler ve aynı neden kuraldan, '
        'ötekiler modelden', () {
      const correctable = {
        RefusalReason.knowledgeQuestion,
        RefusalReason.offTopic,
      };
      for (final ruleReason in RefusalReason.values) {
        for (final modelReason in RefusalReason.values) {
          final rule = Refused(
            reason: ruleReason,
            suggestedTopicIds: [
              if (ruleReason == RefusalReason.knowledgeQuestion)
                'ilmihal.namaz',
            ],
          );
          final o = mergeRule(rule, refusal(modelReason));
          final pair = '${ruleReason.name} + ${modelReason.name}';
          expect(o.result, isA<Refused>(), reason: pair);
          if (correctable.contains(ruleReason) && ruleReason != modelReason) {
            expect(o.result, Refused(reason: modelReason), reason: pair);
            expect(o.usedModel, isTrue, reason: pair);
          } else {
            // Aynı nedende kuralın önerdiği konular da korunur.
            expect(o.result, same(rule), reason: pair);
            expect(o.usedModel, isFalse, reason: pair);
          }
        }
      }
    });

    test('hiçbir kural reddi model yarışma, tekrar ya da unclear dese de '
        'geri alınmaz', () {
      for (final reason in RefusalReason.values) {
        final rule = Refused(
          reason: reason,
          suggestedTopicIds: [
            if (reason == RefusalReason.knowledgeQuestion) 'ilmihal.namaz',
          ],
        );
        for (final kind in ['create_round', 'review_mistakes', 'unclear']) {
          final o = mergeRule(rule, intentJson(intent: kind));
          expect(o.result, same(rule), reason: '${reason.name} + $kind');
          expect(o.usedModel, isFalse);
        }
      }
    });

    test('kural konu dışı, model bilgi sorusu: modelin önerdiği konu', () {
      final o = mergeRule(
        Refused(reason: RefusalReason.offTopic),
        intentJson(
          intent: 'refuse',
          refusal: 'knowledge_question',
          topics: ['ilmihal.namaz'],
        ),
      );
      expect(
        o.result,
        Refused(
          reason: RefusalReason.knowledgeQuestion,
          suggestedTopicIds: const ['ilmihal.namaz'],
        ),
      );
    });
  });

  group('§8.4 ayarlar', () {
    test('kural boşsa modelin değeri', () {
      final o = mergeText(
        'namazdan soru',
        intentJson(count: 15, difficulty: 'hard', timeMode: 'untimed'),
      );
      expect(
        json(o),
        intentJson(
          topics: ['ilmihal.namaz'],
          count: 15,
          difficulty: 'hard',
          timeMode: 'untimed',
        ),
      );
    });

    test('kuralın yuvarladığı sayı ve requestedCount korunur', () {
      const text = 'namazdan 23 soru';
      final rule = rules.parseText(text, catalog) as Parsed;
      expect(rule.requestedCount, 23);
      final o = mergeText(text, intentJson(count: 40, difficulty: 'easy'));
      final parsed = o.result as Parsed;
      expect(parsed.intent.questionCount, rule.intent.questionCount);
      expect(parsed.requestedCount, 23);
    });
  });
}
