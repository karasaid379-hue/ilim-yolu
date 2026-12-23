/// Tur sonucu ve yanlış inceleme ekranlarının davranış testleri (A5, plan
/// görev 15–16). Sorular kukladır ("Kukla soru N"); dini içerik yazılmaz.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('tr'));

const _hadith = HadithRef(
  collection: 'Kukla derleme',
  number: '12',
  numbering: 'Kukla numaralama',
  grade: HadithGrade.sahih,
  grader: 'Kukla değerlendiren',
  translationSource: 'Kukla tercüme',
);

List<Question> _questions() => [
  kuklaQuestion(0, hadith: _hadith),
  kuklaQuestion(1),
  kuklaQuestion(2),
];

/// Bir doğru, bir yanlış, bir süre doldu.
List<RoundAnswerRecord> _mixedAnswers() => [
  kuklaAnswer(0),
  kuklaAnswer(1, correct: false),
  const RoundAnswerRecord(
    index: 2,
    questionId: 'kukla-0002',
    choice: null,
    correct: false,
    readingMs: 0,
    answerMs: 10000,
    points: 0,
    bonus: 0,
    topicId: 'ilmihal.namaz',
    difficulty: Difficulty.medium,
  ),
];

FakeRounds _rounds(Iterable<FinishedRound> rounds) =>
    FakeRounds()..seed(rounds);

Future<Harness> _open(
  WidgetTester tester, {
  required FakeRounds rounds,
  String runId = 'tur',
  IyPalette palette = IyPalette.camNight,
  String? location,
  FakeBadges? badges,
  double textScale = 1,
  Size size = const Size(390, 844),
}) => pumpApp(
  tester,
  palette: palette,
  textScale: textScale,
  size: size,
  profile: sampleProfile(age: ageForPalette(palette)),
  rounds: rounds,
  badges: badges,
  questions: FakeQuestions.fromList(_questions()),
  initialLocation: location ?? sonucLocation(runId, justFinished: true),
);

/// Ekrandaki bütün metinler.
List<String> _texts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    text.data ?? text.textSpan?.toPlainText() ?? '',
];

Finder _text(String value) => byLabel(value);

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(_text(label));
  await tester.pump();
  await tester.tap(_text(label));
  await settle(tester);
}

void main() {
  group('sonuç ekranı', () {
    testWidgets(
      'geçmişten açılan tur: genel puana ekleme ve "Yeni rozet" yok',
      (tester) async {
        final badges = FakeBadges();
        await badges.award([
          (
            profileId: 1,
            id: BadgeId.firstStep,
            detail: '',
            runId: 'tur',
            earnedAt: DateTime.utc(2026, 12),
          ),
        ]);
        final app = await _open(
          tester,
          rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
          badges: badges,
          location: sonucLocation('tur'),
        );

        expect(find.byType(IyGeneralScoreCard), findsNothing);
        expect(_text(_l10n.resultNewBadge), findsNothing);
        expect(_text(_l10n.resultRoundBadge), findsOneWidget);
        expect(
          tester.widget<IyResultSummary>(find.byType(IyResultSummary)).animate,
          isFalse,
        );

        // İncelemeye gidip dönünce de eski tur olarak kalır.
        await _tap(tester, _l10n.resultReviewMistakes);
        app.router.pop();
        await settle(tester);
        expect(find.byType(IyGeneralScoreCard), findsNothing);
      },
    );

    testWidgets('az önce biten tur incelemeden dönünce yeni kalır', (
      tester,
    ) async {
      final app = await _open(
        tester,
        rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
      );
      expect(find.byType(IyGeneralScoreCard), findsOneWidget);

      await _tap(tester, _l10n.resultReviewMistakes);
      app.router.pop();
      await settle(tester);

      expect(app.location, sonucLocation('tur'));
      expect(find.byType(IyGeneralScoreCard), findsOneWidget);
    });

    testWidgets('başlık, özet ve istatistikler; yüzde ve "/" yok', (
      tester,
    ) async {
      await _open(
        tester,
        rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
      );

      expect(_text(_l10n.resultCheerNamed('KUKLA')), findsOneWidget);
      // Doğru sayısı ve "Toplam puan" etiketi ekranda yazılmaz; toplamın
      // anlamsal etiketinde kalır.
      expect(_text(_l10n.resultCorrectOfTotal(3, 1)), findsNothing);
      expect(
        find.bySemanticsLabel(
          RegExp(_l10n.resultCorrectOfTotal(3, 1).replaceAll('.', r'\.')),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('${_l10n.resultStatCorrect}: 1'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('${_l10n.resultStatWrong}: 1'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('${_l10n.resultStatLate}: 1'),
        findsOneWidget,
      );
      expectNoCapacityOrPercent(_texts(tester), capacity: 300);
    });

    test('uzun ad kısaltılır, taşmaz', () {
      expect(shortDisplayName('Said'), 'Said');
      expect(shortDisplayName('  Said  '), 'Said');
      expect(shortDisplayName('Abdurrahman Muhammed Said'), 'Abdurrahman M…');
      expect(shortDisplayName('Abdurrahman Muhammed Said').runes.length, 14);
    });

    testWidgets('Modern: "siz" diliyle başlık', (tester) async {
      await _open(
        tester,
        palette: IyPalette.modern,
        rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
      );

      expect(_text(_l10n.resultTitleNamedFormal('Kukla')), findsOneWidget);
      expect(_text(_l10n.resultCheer), findsNothing);
    });

    testWidgets('eksi puan açık, ceza 0: ceza satırı yazılmaz', (tester) async {
      await _open(
        tester,
        rounds: _rounds([
          kuklaRound('tur', answers: _mixedAnswers(), penalty: true),
        ]),
      );

      expect(_text(_l10n.resultPenalty), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp('^${_l10n.resultTotal}: ')),
        findsOneWidget,
      );
    });

    testWidgets('ceza varsa satırı görünür', (tester) async {
      await _open(
        tester,
        rounds: _rounds([
          kuklaRound(
            'tur',
            answers: _mixedAnswers(),
            penalty: true,
            penaltyPoints: 30,
          ),
        ]),
      );

      expect(_text(_l10n.resultPenalty), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          '${_l10n.resultPenalty}: ${_l10n.resultPenaltyValue(30)}',
        ),
        findsOneWidget,
      );
    });

    for (final (capacity, overflows) in [
      (50, true),
      (90, false),
      (300, false),
    ]) {
      testWidgets('"Bar taştı!" yalnız toplam > kapasite ($capacity)', (
        tester,
      ) async {
        await _open(
          tester,
          rounds: _rounds([
            kuklaRound('tur', answers: _mixedAnswers(), barCapacity: capacity),
          ]),
        );

        expect(
          _text(_l10n.resultOverflow),
          overflows ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('hareketi azalt: değerler ilk anda son halinde', (
      tester,
    ) async {
      final round = kuklaRound(
        'tur',
        answers: [kuklaAnswer(0), kuklaAnswer(1)],
      );
      await _open(tester, rounds: _rounds([round]));

      expect(tester.hasRunningAnimations, isFalse);
      expect(_text(_l10n.scoreValue(180)), findsWidgets);
    });

    testWidgets('hareket açık: puan sayılarak gelir', (tester) async {
      await pumpApp(
        tester,
        palette: IyPalette.modern,
        profile: sampleProfile(age: 38),
        rounds: _rounds([
          kuklaRound('tur', answers: [kuklaAnswer(0), kuklaAnswer(1)]),
        ]),
        initialLocation: sonucLocation('tur', justFinished: true),
        reduceMotion: false,
        settleFirst: false,
      );

      expect(_text(_l10n.scoreValue(180)), findsNothing);
      await tester.pumpAndSettle();
      expect(_text(_l10n.scoreValue(180)), findsWidgets);
    });

    testWidgets('uygun tur genel puana eklenir', (tester) async {
      await _open(
        tester,
        rounds: _rounds([
          kuklaRound('eski', answers: [kuklaAnswer(0)]),
          kuklaRound('tur', answers: [kuklaAnswer(0), kuklaAnswer(1)]),
        ]),
      );

      expect(
        find.bySemanticsLabel(
          RegExp(
            '${_l10n.resultGeneralScore}: '
            '${_l10n.resultScoreFromTo(_l10n.scoreValue(90), _l10n.scoreValue(270))}',
          ),
        ),
        findsOneWidget,
      );
      expect(_text(_l10n.historyNotRanked), findsNothing);
    });

    testWidgets('süresiz tur: "Sıralamaya girmez", genel puana aktarım yok', (
      tester,
    ) async {
      await _open(
        tester,
        rounds: _rounds([
          kuklaRound('tur', answers: _mixedAnswers(), mode: QuizMode.untimed),
        ]),
      );

      expect(_text(_l10n.historyNotRanked), findsOneWidget);
      expect(_text(_l10n.resultAddingToGeneral), findsNothing);
    });

    testWidgets('süresiz tur: "Süre doldu" 0 olarak gösterilir', (
      tester,
    ) async {
      await _open(
        tester,
        rounds: _rounds([
          kuklaRound('tur', answers: [kuklaAnswer(0)], mode: QuizMode.untimed),
        ]),
      );

      expect(
        find.bySemanticsLabel('${_l10n.resultStatLate}: 0'),
        findsOneWidget,
      );
    });

    testWidgets('yeni rozet kalıcı kayıttan gelir', (tester) async {
      final badges = FakeBadges();
      await badges.award([
        (
          profileId: 1,
          id: BadgeId.firstStep,
          detail: '',
          runId: 'tur',
          earnedAt: DateTime.utc(2026, 12, 14),
        ),
      ]);
      await _open(
        tester,
        badges: badges,
        rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
      );

      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(_l10n.badgeFirstStepName))),
        findsOneWidget,
      );
    });

    testWidgets('Tekrar oyna: aynı ayarla tur başlar', (tester) async {
      final app = await _open(
        tester,
        rounds: _rounds([
          kuklaRound(
            'tur',
            answers: _mixedAnswers(),
            mode: QuizMode.untimed,
            difficulty: Difficulty.medium,
          ),
        ]),
      );

      await tester.ensureVisible(_text(_l10n.roundPlayAgain));
      await tester.pump();
      await tester.tap(_text(_l10n.roundPlayAgain));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      final config = app.container.read(pendingRoundProvider)!;
      expect(config.source, RoundSource.standard);
      expect(config.timeMode, QuizMode.untimed);
      expect(config.difficulty, Difficulty.medium);
      expect(app.location, roundPath);
    });

    testWidgets('yanlışsız tekrar turunda "Tekrar oyna" ve "Yanlışları '
        'incele" yok', (tester) async {
      await _open(
        tester,
        rounds: _rounds([
          kuklaRound(
            'tur',
            answers: [kuklaAnswer(0), kuklaAnswer(1)],
            source: RoundSource.review,
          ),
        ]),
      );

      expect(_text(_l10n.roundPlayAgain), findsNothing);
      expect(_text(_l10n.resultReviewMistakes), findsNothing);
      expect(_text(_l10n.resultSeeLeaderboard), findsOneWidget);
    });

    testWidgets('"Sıralamaya bak" sıralamaya gider', (tester) async {
      final app = await _open(
        tester,
        rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
      );

      await _tap(tester, _l10n.resultSeeLeaderboard);

      expect(app.location, leaderboardPath);
    });

    testWidgets('hadis sorusunda kısa künye ve derece', (tester) async {
      await _open(
        tester,
        rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
      );

      expect(
        find.bySemanticsLabel(RegExp('Kukla derleme, 12')),
        findsOneWidget,
      );
      expect(_text('Kukla numaralama'), findsNothing);
    });

    testWidgets('kaydı olmayan tur: açıklama ve ana sayfa', (tester) async {
      final app = await _open(tester, rounds: FakeRounds(), runId: 'yok');

      expect(_text(_l10n.resultUnavailable), findsOneWidget);
      await _tap(tester, _l10n.roundBackHome);
      expect(app.location, homePath);
    });
  });

  group('yanlışları incele', () {
    testWidgets('sonuçtan açılır; yalnız yanlış ve süresi dolan sorular', (
      tester,
    ) async {
      final app = await _open(
        tester,
        rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
      );

      await _tap(tester, _l10n.resultReviewMistakes);

      expect(app.location, reviewLocation('tur'));
      expect(find.byType(IyReviewCard), findsNWidgets(2));
      expect(_text('Kukla soru 0'), findsNothing);
      expect(_text('Kukla soru 1'), findsOneWidget);
      expect(_text(_l10n.reviewNoAnswer), findsOneWidget);
      expect(_text('Kukla açıklama 1'), findsOneWidget);
    });

    testWidgets('hadis sorusunda tam künye', (tester) async {
      await _open(
        tester,
        location: reviewLocation('tur'),
        rounds: _rounds([
          kuklaRound('tur', answers: [kuklaAnswer(0, correct: false)]),
        ]),
      );

      expect(
        _text(_l10n.hadithFullRef('Kukla derleme', '12', 'Kukla numaralama')),
        findsOneWidget,
      );
      expect(
        _text(_l10n.hadithTranslationLine('Kukla tercüme')),
        findsOneWidget,
      );
    });

    testWidgets('mini tur yalnız bu turun çözülmemiş yanlışlarıyla', (
      tester,
    ) async {
      final app = await _open(
        tester,
        location: reviewLocation('tur'),
        rounds: _rounds([
          kuklaRound('tur', answers: _mixedAnswers()),
          // Sonraki turda 1. soru doğru çözüldü.
          kuklaRound(
            'sonraki',
            finishedAt: DateTime.utc(2026, 12, 15),
            answers: [kuklaAnswer(0, question: 1)],
          ),
        ]),
      );

      await tester.ensureVisible(_text(_l10n.reviewSolveAgain));
      await tester.pump();
      await tester.tap(_text(_l10n.reviewSolveAgain));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      final config = app.container.read(pendingRoundProvider)!;
      expect(config.source, RoundSource.review);
      expect(config.onlyQuestionIds, {'kukla-0002'});
      expect(app.location, roundPath);
    });

    testWidgets('yanlışların hepsi çözülmüşse tekrar düğmesi yok', (
      tester,
    ) async {
      await _open(
        tester,
        location: reviewLocation('tur'),
        rounds: _rounds([
          kuklaRound('tur', answers: [kuklaAnswer(1, correct: false)]),
          kuklaRound(
            'sonraki',
            finishedAt: DateTime.utc(2026, 12, 15),
            answers: [kuklaAnswer(0, question: 1)],
          ),
        ]),
      );

      expect(find.byType(IyReviewCard), findsOneWidget);
      expect(_text(_l10n.reviewSolveAgain), findsNothing);
    });

    testWidgets('yanlışsız tur: boş durum', (tester) async {
      await _open(
        tester,
        location: reviewLocation('tur'),
        rounds: _rounds([
          kuklaRound('tur', answers: [kuklaAnswer(0)]),
        ]),
      );

      expect(_text(_l10n.reviewNoMistakes), findsOneWidget);
      expect(_text(_l10n.roundBackHome), findsOneWidget);
    });

    testWidgets('geri: sonuca döner', (tester) async {
      final app = await _open(
        tester,
        location: reviewLocation('tur'),
        rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
      );

      await tester.tap(find.bySemanticsLabel(_l10n.settingsBack));
      await settle(tester);

      expect(app.location, sonucLocation('tur'));
    });
  });

  testWidgets('tekrar turu uçtan uca: yanlış kalmayınca "Tekrar oyna" yok, '
      'sonuç "Sıralamaya girmez"', (tester) async {
    final rig = await ScreenRig.open(
      tester,
      rounds: mistakeRounds(3, profileId: kuklaProfileId),
      questions: FakeQuestions.fromList(kuklaQuestions(3)),
      config: kuklaConfig(age: 19, count: 3, source: RoundSource.review),
    );
    await rig.playAll(const [
      PlayStep.correct(0),
      PlayStep.correct(0),
      PlayStep.correct(0),
    ]);

    expect(find.byType(IyRoundOverlay), findsOneWidget);
    expect(_text(_l10n.roundPlayAgain), findsNothing);

    await tester.tap(_text(_l10n.roundViewResult));
    await settle(tester);

    expect(rig.location, rig.resultLocation('run-1'));
    expect(_text(_l10n.historyNotRanked), findsOneWidget);
    expect(_text(_l10n.roundPlayAgain), findsNothing);
  });

  group('tema zemini ve perde', () {
    for (final (palette, ground) in const [
      (IyPalette.oyun, OyunDesen),
      (IyPalette.camNight, CamZemin),
      (IyPalette.camDay, CamZemin),
      (IyPalette.modern, ModernFiligran),
    ]) {
      testWidgets('${palette.name}: sonuç ve inceleme temanın zeminiyle', (
        tester,
      ) async {
        final app = await _open(
          tester,
          palette: palette,
          rounds: _rounds([kuklaRound('tur', answers: _mixedAnswers())]),
        );
        final veiled = palette.isCam ? findsOneWidget : findsNothing;
        final veil = find.descendant(
          of: find.byType(IyPageVeil),
          matching: find.byType(DecoratedBox),
        );

        expect(find.byType(ground), findsOneWidget);
        expect(veil, veiled);
        expect(
          find.bySemanticsLabel(RegExp('^${_l10n.resultTotal}: ')),
          findsOneWidget,
        );

        app.router.go(reviewLocation('tur'));
        await settle(tester);
        expect(find.byType(ground), findsWidgets);
        expect(find.byType(IyReviewCard), findsNWidgets(2));
      });
    }
  });

  group('soru soru puan', () {
    RoundAnswerRecord answer(
      int index, {
      required int points,
      int bonus = 0,
      bool correct = true,
      bool late = false,
    }) => RoundAnswerRecord(
      index: index,
      questionId: 'kukla-${index.toString().padLeft(4, '0')}',
      choice: late ? null : (correct ? 0 : 1),
      correct: correct,
      readingMs: 0,
      answerMs: late ? 10000 : 2300,
      points: points,
      bonus: bonus,
      topicId: 'ilmihal.namaz',
      difficulty: Difficulty.medium,
    );

    List<RoundAnswerRecord> mixed() => [
      answer(0, points: 100),
      answer(1, points: 100, bonus: 3),
      answer(2, points: -33, correct: false),
      answer(3, points: 0, correct: false, late: true),
    ];

    testWidgets('doğru, bonus, ceza ve süre doldu satırları ve etiketleri', (
      tester,
    ) async {
      for (final palette in IyPalette.values) {
        await _open(
          tester,
          palette: palette,
          rounds: _rounds([kuklaRound('tur', answers: mixed(), penalty: true)]),
        );
        final list = tester.widget<IyAnswerScoreList>(
          find.byType(IyAnswerScoreList),
        );
        expect(list.rows, hasLength(4));
        expect(
          find.bySemanticsLabel(
            _l10n.resultPointsRow(1, _l10n.resultStatCorrect, '100'),
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            _l10n.resultPointsRowBonus(2, _l10n.resultStatCorrect, '100', '+3'),
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            _l10n.resultPointsRow(3, _l10n.resultStatWrong, '−33'),
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            _l10n.resultPointsRow(4, _l10n.resultStatLate, '0'),
          ),
          findsOneWidget,
        );
        expect(find.text('−33'), findsOneWidget);
        expect(find.text('+3'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('satır payları toplamı tur puanıyla tutarlı', (tester) async {
      final round = kuklaRound('tur', answers: mixed(), penalty: true);
      await _open(tester, rounds: _rounds([round]));
      final rows = tester
          .widget<IyAnswerScoreList>(find.byType(IyAnswerScoreList))
          .rows;
      int parse(String text) => int.parse(text.replaceAll('−', '-'));
      final sum = rows.fold<int>(
        0,
        (total, row) =>
            total +
            parse(row.pointsLabel) +
            (row.bonusLabel == null ? 0 : parse(row.bonusLabel!)),
      );
      expect(sum, round.totalScore);
    });

    testWidgets('geçmişten açılan eski turda da görünür', (tester) async {
      await _open(
        tester,
        rounds: _rounds([kuklaRound('tur', answers: mixed())]),
        location: sonucLocation('tur'),
      );
      expect(find.byType(IyAnswerScoreList), findsOneWidget);
    });

    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: 50 soruda katlı başlar, açılınca taşmaz', (
        tester,
      ) async {
        final answers = [
          for (var i = 0; i < 50; i++) answer(i, points: 100, bonus: i % 7),
        ];
        await _open(
          tester,
          palette: palette,
          size: const Size(320, 568),
          textScale: 2,
          rounds: _rounds([kuklaRound('tur', answers: answers)]),
        );
        expect(find.text('Soru soru puan'), findsOneWidget);
        expect(find.byType(IyScoreRow), findsNothing);
        await tester.ensureVisible(find.text(_l10n.resultPointsTitle));
        await tester.tap(find.text(_l10n.resultPointsTitle));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.bySemanticsLabel(RegExp(r'^50\. soru: .*puan')),
          findsOneWidget,
        );
      });
    }
  });

  group('haftalık puan akışı', () {
    testWidgets('hafta içi tur: önceki → yeni değer okunur', (tester) async {
      await _open(
        tester,
        rounds: _rounds([
          kuklaRound('eski', answers: [kuklaAnswer(0)]),
          kuklaRound('tur', answers: [kuklaAnswer(0), kuklaAnswer(1)]),
        ]),
      );
      expect(
        find.bySemanticsLabel(
          RegExp(
            '${_l10n.resultWeeklyScore}: '
            '${_l10n.resultScoreFromTo(_l10n.scoreValue(90), _l10n.scoreValue(270))}',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('hafta sınırı: tur önceki haftadaysa haftalık katkısız', (
      tester,
    ) async {
      await _open(
        tester,
        rounds: _rounds([
          kuklaRound(
            'tur',
            answers: [kuklaAnswer(0)],
            finishedAt: DateTime.utc(2026, 12, 13, 12),
          ),
        ]),
      );
      final card = tester.widget<IyGeneralScoreCard>(
        find.byType(IyGeneralScoreCard),
      );
      expect(card.previousWeek, card.week);
    });

    testWidgets('uygun olmayan tur: band yok', (tester) async {
      await _open(
        tester,
        rounds: _rounds([
          kuklaRound(
            'tur',
            answers: [kuklaAnswer(0)],
            source: RoundSource.review,
          ),
        ]),
      );
      expect(find.byType(IyGeneralScoreCard), findsNothing);
    });

    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: hareket azalt açıkken anında son değer', (
        tester,
      ) async {
        await _open(
          tester,
          palette: palette,
          rounds: _rounds([
            kuklaRound('eski', answers: [kuklaAnswer(0)]),
            kuklaRound('tur', answers: [kuklaAnswer(0), kuklaAnswer(1)]),
          ]),
        );
        expect(tester.hasRunningAnimations, isFalse);
        expect(_text(_l10n.scoreValue(90)), findsWidgets);
        expect(_text(_l10n.scoreValue(270)), findsWidgets);
      });
    }
  });

  group('taşma yok', () {
    for (final palette in IyPalette.values) {
      for (final (size, scale) in const [
        (Size(320, 568), 1.0),
        (Size(320, 568), 2.0),
        (Size(390, 844), 1.6),
        (Size(390, 844), 2.0),
      ]) {
        testWidgets('${palette.name} · ${size.width.toInt()} · ×$scale', (
          tester,
        ) async {
          final rounds = _rounds([
            kuklaRound('tur', answers: _mixedAnswers(), barCapacity: 50),
          ]);
          final app = await _open(
            tester,
            palette: palette,
            size: size,
            textScale: scale,
            rounds: rounds,
          );
          expect(tester.takeException(), isNull);

          app.router.go(reviewLocation('tur'));
          await settle(tester);
          expect(find.byType(ReviewScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
