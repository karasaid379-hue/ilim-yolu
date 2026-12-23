/// Sıralama, geçmiş ve rozet ekranlarının davranış ve taşma testleri (A5,
/// plan görev 17–19).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_features/src/common/ilim_dialog.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('tr'));

List<Profile> _profiles(int count) => [
  for (var i = 1; i <= count; i++)
    sampleProfile(id: i, name: 'Kukla $i', age: 19),
];

/// [correct] doğrulu tur; her doğru 90 puan.
FinishedRound _round(
  String runId, {
  int profileId = 1,
  int correct = 10,
  int ms = 2000,
  QuizMode mode = QuizMode.classic,
  RoundSource source = RoundSource.standard,
  String topicId = 'ilmihal.namaz',
  DateTime? finishedAt,
}) => kuklaRound(
  runId,
  profileId: profileId,
  mode: mode,
  source: source,
  finishedAt: finishedAt,
  answers: [
    for (var i = 0; i < 10; i++)
      kuklaAnswer(i, correct: i < correct, ms: ms, topicId: topicId),
  ],
);

Future<Harness> _open(
  WidgetTester tester, {
  required String location,
  List<FinishedRound> rounds = const [],
  int profiles = 1,
  IyPalette palette = IyPalette.camNight,
  FakeBadges? badges,
  double textScale = 1,
  Size size = const Size(390, 844),
}) {
  final list = _profiles(profiles);
  return pumpApp(
    tester,
    palette: palette,
    textScale: textScale,
    size: size,
    profile: list.first,
    profiles: FakeProfiles(profiles: list),
    rounds: FakeRounds()..seed(rounds),
    badges: badges,
    initialLocation: location,
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

/// "Sen" satırı dışında, ekranda bir yerde [value] yazıyor mu.
Finder _inMe(String value) =>
    find.descendant(of: find.byKey(boardMeKey), matching: find.text(value));

FakeBadges _earned() => FakeBadges()
  ..award([
    (
      profileId: 1,
      id: BadgeId.firstStep,
      detail: '',
      runId: 'a',
      earnedAt: DateTime.utc(2026, 12, 14, 12),
    ),
  ]);

void main() {
  group('sıralama', () {
    testWidgets('süresiz ve tekrar turları puana girmez; "sen" satırı', (
      tester,
    ) async {
      await _open(
        tester,
        location: leaderboardPath,
        rounds: [
          _round('a'),
          _round('b', mode: QuizMode.untimed),
          _round('c', source: RoundSource.review),
        ],
      );

      expect(_inMe('900'), findsOneWidget);
      expect(_inMe('Kukla 1 ${_l10n.leaderMeSuffix}'), findsOneWidget);
      expect(_inMe(_l10n.boardThisWeek), findsOneWidget);
      expect(find.byType(IyPodium), findsOneWidget);
    });

    testWidgets('konu filtresi tabloyu süzer ve bilgi notu çıkar', (
      tester,
    ) async {
      await _open(
        tester,
        location: leaderboardPath,
        rounds: [
          _round('a'),
          _round('b', topicId: 'iman.allah', correct: 5),
        ],
      );
      expect(_inMe('1.350'), findsOneWidget);
      expect(find.text(_l10n.boardTopicSumNote), findsNothing);

      await _tap(tester, find.byKey(boardTopicKey));
      await _tap(tester, find.text(sampleCatalog().groups.first.name).last);
      await _tap(tester, find.text(_l10n.boardTopicApply));

      expect(_inMe('900'), findsOneWidget);
      expect(find.text(_l10n.boardTopicSumNote), findsOneWidget);
    });

    testWidgets('çoklu konu: iki grup toplanır, özet "+1", Temizle = Tümü', (
      tester,
    ) async {
      await _open(
        tester,
        location: leaderboardPath,
        rounds: [
          _round('a'),
          _round('b', topicId: 'iman.melekler', correct: 5),
        ],
      );
      final groups = sampleCatalog().groups;
      final first = groups.first.name;
      final second = groups[1].name;

      await _tap(tester, find.byKey(boardTopicKey));
      await _tap(tester, find.text(first).last);
      await _tap(tester, find.text(second).last);
      await _tap(tester, find.text(_l10n.boardTopicApply));

      // İlmihal 900 + İman 450.
      expect(_inMe('1.350'), findsOneWidget);
      expect(find.text(_l10n.boardTopicMore(first, 1)), findsOneWidget);

      await _tap(tester, find.byKey(boardTopicKey));
      await _tap(tester, find.text(_l10n.boardTopicClear));
      expect(find.text(_l10n.boardTopicMore(first, 1)), findsNothing);
      expect(_inMe('1.350'), findsOneWidget);
      expect(find.text(_l10n.boardTopicSumNote), findsNothing);
    });

    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: konu seçenekleri seçili olsun olmasın aynı '
          'boyut ve çerçeveyi taşır', (tester) async {
        await _open(
          tester,
          location: leaderboardPath,
          palette: palette,
          rounds: [_round('a')],
        );
        await _tap(tester, find.byKey(boardTopicKey));
        final groups = sampleCatalog().groups;
        await _tap(tester, find.text(groups[1].name).last);

        Size sizeOf(int i) => tester.getSize(find.byType(IlimChoiceRow).at(i));
        final rows = tester.widgetList<IlimChoiceRow>(
          find.byType(IlimChoiceRow),
        );
        expect(rows.where((r) => r.selected), hasLength(1));
        expect(rows.where((r) => !r.selected), isNotEmpty);
        for (var i = 1; i < groups.length; i++) {
          expect(sizeOf(i), sizeOf(0));
        }
        // Her satırda aynı kalınlıkta çerçeve var.
        for (var i = 0; i < groups.length; i++) {
          final borders = tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(IlimChoiceRow).at(i),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => box.decoration)
              .whereType<BoxDecoration>()
              .map((d) => d.border)
              .whereType<Border>()
              .where((b) => b.top.width == IlimChoiceRow.borderWidth);
          expect(borders, isNotEmpty, reason: 'satır $i');
        }
      });
    }

    testWidgets('Herkes: çevrimiçi sıralama yakında', (tester) async {
      await _open(tester, location: leaderboardPath, rounds: [_round('a')]);

      await _tap(tester, find.text(_l10n.boardEveryone));

      expect(find.text(_l10n.boardOnlineSoon), findsOneWidget);
      expect(find.byKey(boardMeKey), findsNothing);
      expect(find.byType(IyPodium), findsNothing);
    });

    testWidgets('En hızlı: açıklama, süre ve kaç cevaptan hesaplandığı', (
      tester,
    ) async {
      await _open(
        tester,
        location: leaderboardPath,
        profiles: 2,
        rounds: [
          _round('a', correct: 9, ms: 4200),
          _round('b', profileId: 2, ms: 3000),
          _round('c', mode: QuizMode.relaxed, ms: 100),
        ],
      );

      await _tap(tester, find.text(_l10n.boardTabFastest));

      expect(find.text(_l10n.boardFastestOrder), findsOneWidget);
      expect(_inMe(_l10n.boardMedianSeconds(4.2)), findsOneWidget);
      expect(_inMe(_l10n.boardBasedOnCorrect(9)), findsOneWidget);
    });

    testWidgets('Modern: kürsü yok, dördüncü sıra da satırda', (tester) async {
      await _open(
        tester,
        location: leaderboardPath,
        palette: IyPalette.modern,
        profiles: 4,
        rounds: [
          for (var i = 1; i <= 4; i++)
            _round('r$i', profileId: i, correct: 11 - i),
        ],
      );

      expect(find.byType(IyPodium), findsNothing);
      // Dört satır ve sabit "sen" satırı.
      expect(find.byType(IyLeaderRow), findsNWidgets(5));
    });
  });

  group('geçmiş ve rozetler', () {
    testWidgets('profil ekranından açılır', (tester) async {
      final harness = await _open(tester, location: profilePath);

      await _tap(tester, find.byKey(profileHistoryKey));

      expect(harness.router.state.uri.path, historyPath);
      expect(find.text(_l10n.historyEmpty), findsOneWidget);
    });

    testWidgets('sayfalama, "Sıralamaya girmez" ve konu başarısı', (
      tester,
    ) async {
      final container = await _open(
        tester,
        location: historyPath,
        rounds: [
          for (var i = 0; i < 31; i++)
            _round(
              'r${i.toString().padLeft(2, '0')}',
              finishedAt: DateTime.utc(2026, 12, 14, 12, i),
              mode: i == 30 ? QuizMode.untimed : QuizMode.classic,
            ),
        ],
      );

      expect(find.byType(IyHistoryRow), findsNWidgets(30));
      expect(find.text(_l10n.historyNotRanked), findsOneWidget);
      expect(find.text(_l10n.historyTopicStat(10, 10)), findsOneWidget);

      await _tap(tester, find.byKey(historyMoreKey));

      expect(find.byType(IyHistoryRow), findsNWidgets(31));
      expect(find.byKey(historyMoreKey), findsNothing);
      expect(container.router.state.uri.path, historyPath);
    });

    testWidgets('rozetler: girişte sayı, koleksiyonda tarih ve açıklama', (
      tester,
    ) async {
      await _open(tester, location: historyPath, badges: _earned());
      final total = BadgeId.values.length - 1 + sampleCatalog().groups.length;
      expect(find.text(_l10n.badgesEarnedCount(total, '1')), findsOneWidget);

      await _tap(tester, find.byKey(historyBadgesKey));

      expect(find.byType(IyBadgeCard), findsNWidgets(total));
      expect(
        find.text(
          _l10n.badgeEarnedOn(DateTime.utc(2026, 12, 14, 12).toLocal()),
        ),
        findsOneWidget,
      );
      expect(find.text(_l10n.badgeFirstStepDescription), findsOneWidget);
      expect(find.text(_l10n.badgeStreakMasterDescription), findsOneWidget);
      expect(find.text(_l10n.badgeLocked), findsNWidgets(total - 1));
    });
  });

  testWidgets('Modern ana ekran: bu haftaki puan ve cihazdaki sıra', (
    tester,
  ) async {
    await _open(
      tester,
      location: homePath,
      palette: IyPalette.modern,
      rounds: [_round('a')],
    );

    expect(
      find.bySemanticsLabel('900 ${_l10n.homeStatWeekUnit}'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('1 ${_l10n.homeStatRankUnit}'),
      findsOneWidget,
    );
  });

  group('taşma yok', () {
    for (final palette in IyPalette.values) {
      for (final (size, scale) in const [
        (Size(320, 568), 1.0),
        (Size(320, 568), 2.0),
        (Size(390, 844), 2.0),
      ]) {
        testWidgets('${palette.name} ${size.width.toInt()} ×$scale', (
          tester,
        ) async {
          final harness = await _open(
            tester,
            location: leaderboardPath,
            palette: palette,
            size: size,
            textScale: scale,
            profiles: 4,
            badges: _earned(),
            rounds: [
              for (var i = 1; i <= 4; i++)
                _round('r$i', profileId: i, correct: 11 - i),
            ],
          );
          expect(tester.takeException(), isNull);
          await _tap(tester, find.text(_l10n.boardTabFastest));
          expect(tester.takeException(), isNull);
          for (final location in [historyPath, badgesPath, homePath]) {
            harness.router.go(location);
            await settle(tester);
            expect(tester.takeException(), isNull, reason: location);
          }
        });
      }
    }
  });
}
