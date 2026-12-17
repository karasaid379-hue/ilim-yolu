/// Sonuç, yanlış inceleme, sıralama, geçmiş ve rozet ekranları (A5, plan
/// görev 20): dört palet × metin ölçeği 1.0 ve 1.6 golden; kontrast, 44 dp ve
/// etiket yönergeleri. Sorular kukladır.
library;

import 'dart:math';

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

FakeQuestions _questions() => FakeQuestions.fromList([
  kuklaQuestion(0, hadith: _hadith),
  for (var i = 1; i < 10; i++) kuklaQuestion(i),
]);

RoundAnswerRecord _answer(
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
FinishedRound _penalized() => kuklaRound(
  'ceza',
  penalty: true,
  penaltyPoints: 60,
  answers: [
    for (var i = 0; i < 10; i++)
      switch (i) {
        1 || 6 => _answer(i, points: -30, correct: false, ms: 5200),
        8 => _answer(i, points: 0, correct: false, late: true),
        _ => _answer(i, points: 80, bonus: i > 2 ? 10 : 0, ms: 1500 + i * 500),
      },
  ],
);

/// Toplamı bar kapasitesini aşan tur.
FinishedRound _overflowing() => kuklaRound(
  'tasma',
  answers: [
    for (var i = 0; i < 10; i++)
      _answer(i, points: 94, bonus: i * 4, ms: 900 + i * 150),
  ],
);

/// Profil başına bir tur; her biri farklı puan ve süre.
FakeRounds _board() => FakeRounds()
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

FakeRounds _history() => FakeRounds()
  ..seed([
    _penalized(),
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

FakeBadges _badges() => FakeBadges()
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

final List<Profile> _others = [
  for (final (i, name) in const ['Nar', 'Ayva', 'İncir', 'Dut'].indexed)
    sampleProfile(id: i + 2, name: name),
];

Future<void> _fastest(WidgetTester tester) async {
  await tester.tap(find.text(_l10n.boardTabFastest));
  await settle(tester);
}

/// Ekran adı, konumu, verisi ve görüntüden önceki adım.
typedef _Case = ({
  String name,
  String location,
  FakeRounds Function() rounds,
  Future<void> Function(WidgetTester tester)? before,
});

final List<_Case> _cases = [
  (
    name: 'sonuc_cezali',
    location: sonucLocation('ceza', justFinished: true),
    rounds: () => FakeRounds()..seed([_penalized()]),
    before: null,
  ),
  (
    name: 'sonuc_tasma',
    location: sonucLocation('tasma', justFinished: true),
    rounds: () => FakeRounds()..seed([_overflowing()]),
    before: null,
  ),
  (
    name: 'inceleme',
    location: reviewLocation('ceza'),
    rounds: () => FakeRounds()..seed([_penalized()]),
    before: null,
  ),
  (
    name: 'siralama_puan',
    location: leaderboardPath,
    rounds: _board,
    before: null,
  ),
  (
    name: 'siralama_hiz',
    location: leaderboardPath,
    rounds: _board,
    before: _fastest,
  ),
  (name: 'gecmis', location: historyPath, rounds: _history, before: null),
  (name: 'rozetler', location: badgesPath, rounds: _history, before: null),
];

/// WCAG kontrast oranı (opak renkler).
double _ratio(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// `textContrastGuideline`'ın piksel örneklemesinin yanıldığı yerler: en sık
/// iki rengi aldığı için "Bar taştı!" hapında kenarlıkla dolguyu, Modern
/// incelemede kısa metnin satırında filigranla zemini karşılaştırır. Buralarda
/// oran doğrudan tema renklerinden ölçülür.
final Map<String, void Function(IyTheme iy)> _sampledByToken = {
  'sonuc_tasma · camDay': (iy) {
    for (final fill in iy.score.tag.fill) {
      expect(_ratio(iy.score.tag.text, fill), greaterThanOrEqualTo(4.5));
    }
  },
  // Modern sonuçta süre grafiğinin süresiz çubuk düğümü, filigranlı zeminle
  // karşılaştırılır (başlık satırı kalkınca grafik filigranın üstüne düştü).
  'sonuc_tasma · modern': (iy) {
    final c = iy.colors;
    for (final ground in [c.bgTop, c.bgMid, c.bgBottom]) {
      for (final ink in [c.text, c.textMuted, c.accent]) {
        expect(_ratio(ink, ground), greaterThanOrEqualTo(4.5));
      }
    }
  },
  'inceleme · modern': (iy) {
    final c = iy.colors;
    for (final ground in [c.bgTop, c.bgMid, c.bgBottom]) {
      for (final ink in [c.text, c.textMuted, c.accent]) {
        expect(_ratio(ink, ground), greaterThanOrEqualTo(4.5));
      }
    }
  },
};

void main() {
  for (final item in _cases) {
    screenGoldens(
      item.name,
      location: item.location,
      otherProfiles: _others,
      rounds: item.rounds,
      badges: _badges,
      questions: _questions,
      beforeCapture: item.before,
    );
  }
  // Uzun ekranların tamamı (kaydırma altı): döküm, rozet, künye, grafik.
  for (final item in _cases.take(2)) {
    screenGoldens(
      '${item.name}_uzun',
      location: item.location,
      size: const Size(390, 1600),
      rounds: item.rounds,
      badges: _badges,
      questions: _questions,
    );
  }

  group('erişilebilirlik yönergeleri', () {
    for (final item in _cases) {
      for (final palette in IyPalette.values) {
        testWidgets('${item.name} · ${palette.name}', (tester) async {
          final semantics = tester.ensureSemantics();
          await pumpApp(
            tester,
            palette: palette,
            profile: sampleProfile(age: ageForPalette(palette)),
            profiles: FakeProfiles(
              profiles: [
                sampleProfile(age: ageForPalette(palette)),
                ..._others,
              ],
            ),
            rounds: item.rounds(),
            badges: _badges(),
            questions: _questions(),
            initialLocation: item.location,
          );
          await item.before?.call(tester);

          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          final sampled = _sampledByToken['${item.name} · ${palette.name}'];
          if (sampled == null) {
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          } else {
            sampled(IyTheme.of(tester.element(find.byType(IlimPage))));
          }
          semantics.dispose();
        });
      }
    }
  });
}
