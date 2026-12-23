/// A5 ekranlarının (sonuç, yanlış inceleme, sıralama, geçmiş, rozetler) ortak
/// test verisi: golden, erişilebilirlik yönergeleri ve matris testleri
/// aynı kukla turları kullanır. Sorular kukladır.
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'harness.dart';
import 'round_support.dart';
import 'text_contrast.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('tr'));

const statsHadith = HadithRef(
  collection: 'Kukla derleme',
  number: '12',
  numbering: 'Kukla numaralama',
  grade: HadithGrade.sahih,
  grader: 'Kukla değerlendiren',
  translationSource: 'Kukla tercüme',
);

FakeQuestions statsQuestions() => FakeQuestions.fromList([
  kuklaQuestion(0, hadith: statsHadith),
  for (var i = 1; i < 10; i++) kuklaQuestion(i),
]);

RoundAnswerRecord statsAnswer(
  int index, {
  required int points,
  int bonus = 0,
  bool correct = true,
  bool late = false,
  int ms = 2400,
  String topicId = 'ilmihal.namaz',
}) => RoundAnswerRecord(
  index: index,
  questionId: 'kukla-${index.toString().padLeft(4, '0')}',
  choice: late ? null : (correct ? index % 4 : (index + 1) % 4),
  correct: correct,
  readingMs: 0,
  answerMs: late ? 10000 : ms,
  points: points,
  bonus: bonus,
  topicId: topicId,
  difficulty: Difficulty.medium,
);

/// Yanlışı, süresi dolanı ve cezası olan tur.
FinishedRound statsPenalized() => kuklaRound(
  'ceza',
  penalty: true,
  penaltyPoints: 60,
  answers: [
    for (var i = 0; i < 10; i++)
      switch (i) {
        1 || 6 => statsAnswer(i, points: -30, correct: false, ms: 5200),
        8 => statsAnswer(i, points: 0, correct: false, late: true),
        _ => statsAnswer(
          i,
          points: 80,
          bonus: i > 2 ? 10 : 0,
          ms: 1500 + i * 500,
        ),
      },
  ],
);

/// Toplamı bar kapasitesini aşan tur.
FinishedRound statsOverflowing() => kuklaRound(
  'tasma',
  answers: [
    for (var i = 0; i < 10; i++)
      statsAnswer(i, points: 94, bonus: i * 4, ms: 900 + i * 150),
  ],
);

/// Profil başına bir tur; her biri farklı puan ve süre.
FakeRounds statsBoard() => FakeRounds()
  ..seed([
    for (var p = 1; p <= 5; p++)
      kuklaRound(
        'r$p',
        profileId: p,
        answers: [
          for (var i = 0; i < 10; i++)
            kuklaAnswer(i, correct: i < 11 - p, ms: 1600 + p * 400),
        ],
      ),
  ]);

FakeRounds statsHistory() => FakeRounds()
  ..seed([
    statsPenalized(),
    kuklaRound(
      'suresiz',
      mode: QuizMode.untimed,
      finishedAt: DateTime.utc(2026, 12, 14, 9),
      answers: [for (var i = 0; i < 10; i++) kuklaAnswer(i)],
    ),
    kuklaRound(
      'iman',
      finishedAt: DateTime.utc(2026, 12, 12, 12),
      answers: [
        for (var i = 0; i < 10; i++)
          kuklaAnswer(
            i,
            question: i + 10,
            correct: i < 7,
            topicId: 'iman.melekler',
          ),
      ],
    ),
  ]);

FakeBadges statsBadges() => FakeBadges()
  ..award([
    for (final (id, detail) in const [
      (BadgeId.firstStep, ''),
      (BadgeId.streakMaster, ''),
      (BadgeId.topicMaster, 'ilmihal'),
    ])
      (
        profileId: 1,
        id: id,
        detail: detail,
        runId: 'ceza',
        earnedAt: DateTime.utc(2026, 12, 14, 12),
      ),
  ]);

final List<Profile> statsOthers = [
  for (final (i, name) in const ['Nar', 'Ayva', 'İncir', 'Dut'].indexed)
    sampleProfile(id: i + 2, name: name),
];

Future<void> statsFastest(WidgetTester tester) async {
  await tester.tap(find.text(_l10n.boardTabFastest));
  await settle(tester);
}

/// Ekran adı, konumu, verisi ve görüntüden önceki adım.
typedef StatsCase = ({
  String name,
  String location,
  FakeRounds Function() rounds,
  Future<void> Function(WidgetTester tester)? before,
});

final List<StatsCase> statsCases = [
  (
    name: 'sonuc_cezali',
    location: sonucLocation('ceza', justFinished: true),
    rounds: () => FakeRounds()..seed([statsPenalized()]),
    before: null,
  ),
  (
    name: 'sonuc_tasma',
    location: sonucLocation('tasma', justFinished: true),
    rounds: () => FakeRounds()..seed([statsOverflowing()]),
    before: null,
  ),
  (
    name: 'inceleme',
    location: reviewLocation('ceza'),
    rounds: () => FakeRounds()..seed([statsPenalized()]),
    before: null,
  ),
  (
    name: 'siralama_puan',
    location: leaderboardPath,
    rounds: statsBoard,
    before: null,
  ),
  (
    name: 'siralama_hiz',
    location: leaderboardPath,
    rounds: statsBoard,
    before: statsFastest,
  ),
  (name: 'gecmis', location: historyPath, rounds: statsHistory, before: null),
  (name: 'rozetler', location: badgesPath, rounds: statsHistory, before: null),
];

/// WCAG kontrast oranı (opak renkler).
double statsRatio(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// `textContrastGuideline`'ın piksel örneklemesinin yanıldığı yerler: en sık
/// iki rengi aldığı için "Bar taştı!" hapında kenarlıkla dolguyu, Modern
/// incelemede kısa metnin satırında filigranla zemini karşılaştırır. Buralarda
/// oran doğrudan tema renklerinden ölçülür.
final Map<String, void Function(IyTheme iy)> statsSampledByToken = {
  'sonuc_tasma · camDay': (iy) {
    for (final fill in iy.score.tag.fill) {
      expect(statsRatio(iy.score.tag.text, fill), greaterThanOrEqualTo(4.5));
    }
  },
  // Modern sonuçta süre grafiğinin süresiz çubuk düğümü, filigranlı zeminle
  // karşılaştırılır (başlık satırı kalkınca grafik filigranın üstüne düştü).
  'sonuc_tasma · modern': (iy) {
    final c = iy.colors;
    for (final ground in [c.bgTop, c.bgMid, c.bgBottom]) {
      for (final ink in [c.text, c.textMuted, c.accent]) {
        expect(statsRatio(ink, ground), greaterThanOrEqualTo(4.5));
      }
    }
  },
  'inceleme · modern': (iy) {
    final c = iy.colors;
    for (final ground in [c.bgTop, c.bgMid, c.bgBottom]) {
      for (final ink in [c.text, c.textMuted, c.accent]) {
        expect(statsRatio(ink, ground), greaterThanOrEqualTo(4.5));
      }
    }
  },
};

/// [item] ekranını [palette]te açar (profil ve sahte depolar). [highContrast]
/// platformun yüksek kontrast ayarıdır; [size] ve [textScale] küçük ekran ve
/// büyük metin sınaması içindir.
Future<void> pumpStatsCase(
  WidgetTester tester,
  StatsCase item,
  IyPalette palette, {
  bool highContrast = false,
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  await pumpApp(
    tester,
    palette: palette,
    size: size,
    textScale: textScale,
    profile: sampleProfile(age: ageForPalette(palette)),
    profiles: FakeProfiles(
      profiles: [
        sampleProfile(age: ageForPalette(palette)),
        ...statsOthers,
      ],
    ),
    rounds: item.rounds(),
    badges: statsBadges(),
    questions: statsQuestions(),
    initialLocation: item.location,
    highContrast: highContrast,
  );
  await item.before?.call(tester);
}

/// Açık ekran için dört yönerge: 48 dp (Android), iOS hedefi, etiketli hedef
/// ve metin kontrastı. Yönergenin örneklemesinin yanıldığı yerlerde
/// ([statsSampledByToken]) oran doğrudan tema renklerinden ölçülür.
Future<void> expectStatsGuidelines(
  WidgetTester tester,
  StatsCase item,
  IyPalette palette,
) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  final sampled = statsSampledByToken['${item.name} · ${palette.name}'];
  if (sampled == null) {
    await expectTextContrast(tester, meetsGuideline(textContrastGuideline));
  } else {
    sampled(IyTheme.of(tester.element(find.byType(IlimPage))));
  }
}
