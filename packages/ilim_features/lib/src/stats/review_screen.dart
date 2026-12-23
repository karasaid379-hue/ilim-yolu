/// Yanlışları incele (`/sonuc/:runId/yanlislar`): turun yanlış ve süresi dolan
/// soruları, doğru cevap, açıklama ve kaynak; altında yalnız bu turun
/// çözülmemiş yanlışlarıyla mini tekrar turu.
///
/// Soru, açıklama ve künye metinleri paketten olduğu gibi gelir.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../routing/paths.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import 'result_screen.dart';
import 'stats_providers.dart';

/// Yanlış inceleme ekranı.
class ReviewScreen extends ConsumerWidget {
  /// Ekran. [runId] incelenecek turun kimliğidir.
  const ReviewScreen({required this.runId, super.key});

  /// Turun kimliği.
  final String runId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(roundResultProvider(runId));
    final answers = ref.watch(roundAnswersProvider(runId));
    final view = result.value;
    final items = answers.value;
    if (view == null || items == null) {
      return result.isLoading || answers.isLoading
          ? const IlimPage(veil: true, body: SizedBox.shrink())
          : const ResultUnavailablePage();
    }

    final l10n = AppLocalizations.of(context);
    final formal = isFormal(context);
    final catalog = ref.watch(topicCatalogProvider).value;
    final level = ref.watch(ageRulesProvider)?.contentLevel;
    final replay = ref.watch(runReviewProvider(runId)).value;
    final wrong = [
      for (final item in items)
        if (!item.answer.correct) item,
    ];
    final (String?, VoidCallback?) action = wrong.isEmpty
        ? (l10n.roundBackHome, () => context.go(homePath))
        : replay == null
        ? (null, null)
        : (
            formal ? l10n.reviewSolveAgainFormal : l10n.reviewSolveAgain,
            () {
              ref.read(pendingRoundProvider.notifier).start(replay);
              context.go(roundPath);
            },
          );

    return IlimPage(
      veil: true,
      body: IyReviewLayout(
        title: l10n.reviewScreenTitle,
        setup: roundSetupSummary(l10n, view.round, catalog),
        leading: const IlimBackButton(),
        empty: IyEmptyState(
          message: formal ? l10n.reviewNoMistakesFormal : l10n.reviewNoMistakes,
        ),
        actionLabel: action.$1,
        onAction: action.$2,
        items: [
          for (final (i, item) in wrong.indexed)
            _card(
              l10n,
              item,
              number: i + 1,
              catalog: catalog,
              level: level,
              formal: formal,
            ),
        ],
      ),
    );
  }

  Widget _card(
    AppLocalizations l10n,
    ReviewItem item, {
    required int number,
    required TopicCatalog? catalog,
    required AgeLevel? level,
    required bool formal,
  }) {
    final question = item.question;
    if (question == null) {
      return IyNotice(
        glyph: IyGlyph.clockSimple,
        text: l10n.reviewQuestionUnavailable,
      );
    }
    final topicId = item.answer.topicId ?? question.topicId;
    final difficulty = difficultyLabel(
      l10n,
      item.answer.difficulty ?? question.difficulty,
    );
    final topic = catalog == null ? null : topicName(catalog, topicId);
    final choice = item.answer.choice;
    final yours = choice == null || choice >= question.choices.length
        ? null
        : question.choices[choice];
    return IyReviewCard(
      key: ValueKey(question.id),
      number: number,
      tag: topic == null ? difficulty : '$topic · $difficulty',
      question: question.text,
      yourAnswer: yours == null
          ? l10n.reviewNoAnswer
          : formal
          ? l10n.reviewYourAnswerFormal(yours)
          : l10n.reviewYourAnswer(yours),
      timedOut: yours == null,
      correctAnswer: l10n.reviewCorrectAnswer(
        question.choices[question.answerIndex],
      ),
      explanation: level == null
          ? question.explanation
          : question.explanationFor(level),
      sources: _sourceLines(l10n, question),
    );
  }

  /// Kaynak satırları; hadis sorusunda tam künye de yazılır.
  List<String> _sourceLines(AppLocalizations l10n, Question question) {
    final hadith = question.hadith;
    return [
      if (hadith != null) ...[
        l10n.hadithFullRef(hadith.collection, hadith.number, hadith.numbering),
        l10n.hadithGradeLine(
          hadithGradeLabel(l10n, hadith.grade),
          hadith.grader,
        ),
        l10n.hadithTranslationLine(hadith.translationSource),
      ],
      for (final source in question.sources)
        [
          source.title,
          source.author,
          source.publisher,
          source.locator,
        ].nonNulls.join(' · '),
    ];
  }
}
