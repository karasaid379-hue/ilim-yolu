/// Ana ekran: profil, seri ve günlük hedef, ayar özeti, Başlat, Akıllı
/// Rehber komut çubuğu ve alt menü.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../content/content_problem.dart';
import '../profile/profile_screen.dart' show avatarSourceOf;
import '../session/hooks.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import '../session/settings_providers.dart';
import '../stats/stats_providers.dart';

/// Ana ekran. Modern'deki günün hadisi kartı (onaylı kaynak yok) gösterilmez;
/// profil düğmesinde puan yoktur.
class HomeScreen extends ConsumerWidget {
  /// Ekran.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final profile = ref.watch(activeProfileProvider);
    if (profile == null) return const IlimPage(body: SizedBox.shrink());
    final gutter = pageGutter(context);
    final modern = iy.palette == IyPalette.modern;

    return IlimPage(
      body: PageScroll(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.m, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.m,
          children: [
            _TopBar(profile: profile),
            const _Brand(),
            // Soru paketi yoksa ya da okunamıyorsa yarışma açılamaz; profil,
            // geçmiş ve sıralama alt menüden açık kalır.
            if (ref.watch(contentProblemProvider))
              const ContentProblemPanel()
            else ...[
              if (modern) const _ModernStats() else const _StatPills(),
              const _SettingsButton(),
              const _Start(),
              const _AssistantBar(),
            ],
          ],
        ),
      ),
      bottom: Padding(
        padding: EdgeInsets.fromLTRB(gutter, 0, gutter, iy.spacing.m),
        child: IyBottomNav(
          current: IyNavDestination.home,
          onSelected: (d) => switch (d) {
            IyNavDestination.home => null,
            IyNavDestination.leaderboard => context.push('/siralama'),
            IyNavDestination.profile => context.push('/profil'),
          },
        ),
      ),
    );
  }
}

/// Başlat düğmesinin anahtarı (testler).
const Key homeStartKey = ValueKey('ana-baslat');

/// Ayarlar düğmesinin anahtarı (testler).
const Key homeSettingsKey = ValueKey('ana-ayarlar');

/// Akıllı Rehber çubuğunun anahtarı (testler).
const Key homeAssistantKey = ValueKey('ana-rehber');

class _TopBar extends StatelessWidget {
  const _TopBar({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final modern = iy.palette == IyPalette.modern;
    final avatar = IyAvatar(
      source: avatarSourceOf(profile),
      size: modern ? 44 : 40,
    );

    final Widget who;
    if (modern) {
      who = Row(
        spacing: iy.spacing.m,
        children: [
          avatar,
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Consumer(
                  builder: (context, ref, _) => Text(
                    _greeting(l10n, ref.read(clockProvider)()),
                    style: iy.type.caption.copyWith(color: c.textMuted),
                  ),
                ),
                Text(
                  profile.name,
                  style: iy.type.body.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      who = IySurface(
        radius: BorderRadius.circular(999),
        padding: EdgeInsets.fromLTRB(
          iy.spacing.xxs,
          iy.spacing.xxs,
          iy.spacing.l,
          iy.spacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: iy.spacing.s,
          children: [
            avatar,
            Flexible(
              child: Text(
                profile.name,
                overflow: TextOverflow.ellipsis,
                style: iy.type.body.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      spacing: iy.spacing.m,
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: IyPressable(
              onPressed: () => context.push('/profil'),
              semanticLabel: l10n.homeProfileLabel(profile.name),
              builder: (context, state) => who,
            ),
          ),
        ),
        IlimIconButton(
          glyph: IyGlyph.trophy,
          label: l10n.homeLeaderboardLabel,
          onPressed: () => context.push('/siralama'),
        ),
      ],
    );
  }

  static String _greeting(AppLocalizations l10n, DateTime now) {
    final hour = now.hour;
    if (hour >= 5 && hour < 11) return l10n.greetingMorning;
    if (hour >= 11 && hour < 17) return l10n.greetingDay;
    return l10n.greetingEvening;
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final palette = iy.palette;
    // Büyük harfli yazı ekran okuyucuya asıl metinle verilir.
    final tagline = Semantics(
      label: l10n.homeTagline,
      excludeSemantics: true,
      child: Text(
        trUpper(l10n.homeTagline),
        textAlign: TextAlign.center,
        style: iy.type.caption.copyWith(
          color: palette == IyPalette.modern
              ? iy.colors.accentStrong
              : onPage(context),
          letterSpacing: IyDetail.homeTaglineTracking,
        ),
      ),
    );
    final title = Semantics(
      header: true,
      child: Text(
        l10n.appTitle,
        textAlign: TextAlign.center,
        style: iy.type.display.copyWith(color: onPage(context)),
      ),
    );
    if (palette == IyPalette.modern) {
      return Column(spacing: iy.spacing.s, children: [tagline, title]);
    }
    return Column(
      spacing: iy.spacing.xxs,
      children: [
        IyAvatar(
          source: const BuiltInAvatar(AvatarId.amblemKitap),
          size: palette == IyPalette.oyun ? 80 : 76,
        ),
        title,
        if (palette.isCam)
          ExcludeSemantics(
            child: Text(
              l10n.homeArabicTitle,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: iy.type.arabic.copyWith(color: onPage(context)),
            ),
          ),
        CamZeminTextScrim(child: tagline),
      ],
    );
  }
}

class _StatPills extends ConsumerWidget {
  const _StatPills();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final progress =
        ref.watch(dailyProgressProvider).value ?? DailyProgress.empty;
    Widget pill(IyGlyph glyph, String text) => IySurface(
      kind: IySurfaceKind.card,
      radius: BorderRadius.circular(999),
      padding: EdgeInsets.symmetric(
        horizontal: iy.spacing.m,
        vertical: iy.spacing.s,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: iy.spacing.xs,
        children: [
          IyGlyphIcon(glyph, size: 16, color: iy.colors.text),
          Flexible(
            child: Text(
              text,
              style: iy.type.label.copyWith(color: iy.colors.text),
            ),
          ),
        ],
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: iy.spacing.s,
      runSpacing: iy.spacing.s,
      children: [
        pill(IyGlyph.flame, l10n.homeStreak(progress.streakDays)),
        pill(
          IyGlyph.clockSimple,
          iy.palette == IyPalette.oyun
              ? l10n.homeDailyGoalOyun(
                  progress.roundsToday,
                  DailyProgress.dailyGoal,
                )
              : l10n.homeDailyGoal(
                  progress.roundsToday,
                  DailyProgress.dailyGoal,
                ),
        ),
      ],
    );
  }
}

class _ModernStats extends ConsumerWidget {
  const _ModernStats();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final progress =
        ref.watch(dailyProgressProvider).value ?? DailyProgress.empty;
    Widget stat(String value, String unit, String label) => Expanded(
      child: Semantics(
        label: label,
        excludeSemantics: true,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: iy.spacing.m),
          child: Column(
            children: [
              Text(
                value,
                style: iy.type.display.copyWith(
                  fontSize: IyDetail.homeStatValueSizeModern,
                  color: c.text,
                ),
              ),
              Text(unit, style: iy.type.caption.copyWith(color: c.textMuted)),
            ],
          ),
        ),
      ),
    );
    final week = ref.watch(profileScoreProvider).value?.week ?? 0;
    final rank = ref
        .watch(scoreBoardProvider(const BoardFilter(period: BoardPeriod.week)))
        .value
        ?.me
        ?.entry
        .rank;
    final weekText = l10n.scoreValue(week);
    final rankText = rank == null ? l10n.homeStatNoRank : '$rank';
    final daily = DecoratedBox(
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: c.border)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            stat(
              '${progress.streakDays}',
              l10n.homeStatStreakUnit,
              l10n.homeStreak(progress.streakDays),
            ),
            VerticalDivider(width: 1, thickness: 1, color: c.border),
            stat(
              l10n.homeStatToday(progress.roundsToday, DailyProgress.dailyGoal),
              l10n.homeStatTodayUnit,
              l10n.homeDailyGoal(progress.roundsToday, DailyProgress.dailyGoal),
            ),
          ],
        ),
      ),
    );
    // Haftalık puan ve bu cihazdaki sıra.
    return Column(
      children: [
        daily,
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                stat(
                  weekText,
                  l10n.homeStatWeekUnit,
                  '$weekText ${l10n.homeStatWeekUnit}',
                ),
                VerticalDivider(width: 1, thickness: 1, color: c.border),
                stat(
                  rankText,
                  l10n.homeStatRankUnit,
                  '$rankText ${l10n.homeStatRankUnit}',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsButton extends ConsumerWidget {
  const _SettingsButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final settings = ref.watch(sessionSettingsProvider).value;
    final catalog = ref.watch(topicCatalogProvider).value;
    final summary = settings == null
        ? ''
        : settingsSummary(l10n, settings, catalog);
    final modern = iy.palette == IyPalette.modern;

    return IyPressable(
      key: homeSettingsKey,
      onPressed: () => context.push('/ayarlar'),
      semanticLabel: l10n.homeSettingsLabel(spokenText(l10n, summary)),
      builder: (context, state) => IySurface(
        radius: modern ? BorderRadius.circular(999) : null,
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.l,
          vertical: iy.spacing.m,
        ),
        child: Row(
          spacing: iy.spacing.m,
          children: [
            if (modern)
              IyGlyphIcon(IyGlyph.sliders, size: 20, color: c.text)
            else
              SizedBox.square(
                dimension: 44,
                child: IySurface(
                  kind: IySurfaceKind.tinted,
                  radius: BorderRadius.circular(iy.radii.tile),
                  child: Center(
                    child: IyGlyphIcon(
                      IyGlyph.sliders,
                      size: 20,
                      color: c.text,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!modern)
                    Text(
                      l10n.homeSettingsTitle,
                      style: iy.type.caption.copyWith(color: c.textMuted),
                    ),
                  Text(
                    summary,
                    style: iy.type.body.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (modern)
              Text(
                l10n.homeSettingsChange,
                style: iy.type.label.copyWith(color: c.accentStrong),
              )
            else
              IyGlyphIcon(IyGlyph.chevronRight, size: 18, color: c.text),
          ],
        ),
      ),
    );
  }
}

/// Başlat düğmesinin alt satırı için kaba süre tahmini (dakika). Yalnızca
/// gösterimdir: soru süresi + yaklaşık 2 sn geri bildirim.
int _estimatedMinutes(int count, QuizMode mode) {
  final perQuestion = switch (mode) {
    QuizMode.classic => 12,
    QuizMode.relaxed => 22,
    QuizMode.untimed => 0,
  };
  return (count * perQuestion / 60).ceil();
}

class _Start extends ConsumerWidget {
  const _Start();

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    RoundPlan plan,
  ) async {
    final config = plan.config;
    if (config.hasFewQuestions) {
      final ok = await showFewQuestionsDialog(context, config);
      if (!ok || !context.mounted) return;
    }
    ref.read(pendingRoundProvider.notifier).start(config);
    await context.push('/tur');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final planState = ref.watch(homeRoundPlanProvider);
    final plan = planState.value;
    // Ayar değişince plan yeniden hesaplanırken eski planla tur başlamaz.
    final reloading = planState.isLoading;
    final progress =
        ref.watch(dailyProgressProvider).value ?? DailyProgress.empty;
    final palette = iy.palette;
    // Düğme etiketi büyük harfe kendisi çevirir; buraya asıl metin verilir
    // (ekran okuyucu da onu okur).
    final label = l10n.homeStart;

    String? subtitle;
    if (palette == IyPalette.modern) {
      subtitle = l10n.homeDailyGoal(
        progress.roundsToday,
        DailyProgress.dailyGoal,
      );
    } else if (palette.isCam && plan is RoundPlan) {
      final config = plan.config;
      subtitle = config.timeMode == QuizMode.untimed
          ? l10n.homeStartSubtitleUntimed(config.questionCount)
          : l10n.homeStartSubtitle(
              config.questionCount,
              _estimatedMinutes(config.questionCount, config.timeMode),
            );
    }

    return Column(
      spacing: iy.spacing.m,
      children: [
        IyStartButton(
          key: homeStartKey,
          label: label,
          subtitle: subtitle,
          semanticLabel: subtitle == null
              ? label
              : '$label, ${spokenText(l10n, subtitle)}',
          progress: palette == IyPalette.modern
              ? progress.roundsToday / DailyProgress.dailyGoal
              : null,
          onPressed: plan is RoundPlan && !reloading
              ? () => _start(context, ref, plan)
              : null,
        ),
        if (plan is NoQuestions)
          Semantics(
            liveRegion: true,
            child: PageText(
              isFormal(context)
                  ? l10n.homeNoQuestionsFormal
                  : l10n.homeNoQuestions,
              align: TextAlign.center,
              style: iy.type.label,
            ),
          ),
      ],
    );
  }
}

/// İstenenden az soru varken onay ister ("20 soru istedin; bu seçimde 12
/// soru var" → "12 soruyla başla"). Onaylanırsa `true`.
Future<bool> showFewQuestionsDialog(
  BuildContext context,
  RoundConfig config,
) async {
  final l10n = AppLocalizations.of(context);
  final formal = isFormal(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final iy = IyTheme.of(context);
      return IlimDialog(
        title: l10n.fewQuestionsTitle,
        children: [
          Text(
            formal
                ? l10n.fewQuestionsNoteFormal(
                    config.requestedCount,
                    config.availableCount,
                  )
                : l10n.fewQuestionsNote(
                    config.requestedCount,
                    config.availableCount,
                  ),
            style: iy.type.body.copyWith(color: iy.colors.text),
          ),
          IyButton(
            key: fewQuestionsStartKey,
            label: l10n.fewQuestionsStart(config.questionCount),
            onPressed: () => Navigator.of(context).pop(true),
          ),
          IlimTextLink(
            label: l10n.cancel,
            onSurface: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Az soru onayındaki başlat düğmesinin anahtarı (testler).
const Key fewQuestionsStartKey = ValueKey('az-soru-basla');

class _AssistantBar extends ConsumerWidget {
  const _AssistantBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final launcher = ref.watch(assistantLauncherProvider);
    final title = palette == IyPalette.oyun
        ? l10n.assistantTitleNur
        : l10n.assistantTitle;
    final hint = switch (palette) {
      IyPalette.oyun => l10n.homeAssistantHintOyun,
      IyPalette.modern => l10n.homeAssistantHintFormal,
      _ => l10n.homeAssistantHint,
    };
    return IyPressable(
      key: homeAssistantKey,
      onPressed: launcher == null ? null : () => launcher(context),
      semanticLabel: '${l10n.homeAssistantLabel}. $hint',
      builder: (context, state) => IySurface(
        radius: palette == IyPalette.modern ? BorderRadius.circular(999) : null,
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.l,
          vertical: iy.spacing.m,
        ),
        child: Row(
          spacing: iy.spacing.m,
          children: [
            if (palette == IyPalette.oyun)
              const SizedBox.square(dimension: 44, child: IyNurMascot())
            else
              IyGlyphIcon(IyGlyph.sparkle, size: 22, color: c.text),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: iy.type.body.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    hint,
                    style: iy.type.caption.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ),
            SizedBox.square(
              dimension: 40,
              child: IySurface(
                kind: IySurfaceKind.tinted,
                radius: BorderRadius.circular(40),
                child: Center(
                  child: IyGlyphIcon(
                    IyGlyph.arrowRight,
                    size: 18,
                    color: c.text,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
