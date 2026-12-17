/// Yarışma ekranı (A4 P6, G23): geri sayım, okuma evresi, soru, şıklar,
/// süre, geri bildirim, puan barı ve tur katmanları.
///
/// Geri sayımda puan barı çizilmez; yerinde turun ayarına göre değişen
/// bilgi alanı ([IyRoundInfo]: süre ve puan kuralı, okuma evresi, eksi puan
/// ya da seri bonusu) durur. Soru sırasında ipucu metni yoktur.
///
/// Ekran puan hesaplamaz; bütün sayılar denetleyicinin durumundan
/// ([RoundUiState.summary]) gelir. Motor tek bir `Ticker` ile sürülür; bu
/// `Ticker` yalnız motorun zamanlı bir geçişi beklenirken çalışır
/// ([RoundUiState.ticking]: ara verildi, çıkış onayı, donma ve süresiz cevap
/// evresinde durur). Süre barı [RoundController.timer], okuma hapı
/// [RoundController.readingRemaining] ile beslenir; ekranın geri kalanı
/// yalnız bir olay olunca yeniden kurulur.
library;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/scheduler.dart';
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
import '../routing/paths.dart';
import '../session/round_providers.dart';
import '../stats/stats_providers.dart';
import 'round_controller.dart';

/// Sol üstteki "Yarışmadan çık" düğmesi.
const Key roundExitKey = ValueKey('tur-cikis');

/// Çıkış onayındaki "Çık".
const Key roundExitConfirmKey = ValueKey('tur-cikis-onay');

/// Çıkış onayındaki "Vazgeç".
const Key roundExitCancelKey = ValueKey('tur-cikis-vazgec');

/// "Tur başlatılamadı" ekranındaki "Ana sayfaya dön".
const Key roundBackHomeKey = ValueKey('tur-ana-ekran');

/// Soru sırasında Cam zemininin hızı (dikkat dağıtmasın).
const double _questionBackgroundSpeed = 0.5;

/// Yarışma ekranı (`/tur`). Bekleyen tur ayarıyla açılır; ayrılırken
/// (çıkış onayı, "Sonucu gör", "Ana sayfaya dön") bekleyen ayarı siler.
class RoundScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const RoundScreen({super.key});

  @override
  ConsumerState<RoundScreen> createState() => _RoundScreenState();
}

class _RoundScreenState extends ConsumerState<RoundScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_onTick);

  RoundController get _controller => ref.read(roundControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual<bool>(
      roundControllerProvider.select(
        (s) => s.stage == RoundStage.running && s.ticking,
      ),
      (_, run) => _syncTicker(run),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _controller.lifecycleChanged(state);

  /// Ticker'ın sürdüğü denetleyici. Ticker başlarken alınır: ekran
  /// kaldırılmadan kap atılırsa (ör. test sonu) son çerçeve kaba dokunmaz.
  RoundController? _ticking;

  void _onTick(Duration _) => _ticking?.tick();

  /// Ticker yalnız tur sürerken ve motorun zamanlı bir geçişi beklenirken
  /// çalışır (başlatılamadıysa hiç çalışmaz).
  void _syncTicker(bool run) {
    if (run && !_ticker.isActive) {
      _ticking = _controller;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  /// Ekrandan ayrılır: bekleyen tur ayarı silinir.
  void _leave(String location) {
    ref.read(pendingRoundProvider.notifier).clear();
    context.go(location);
  }

  void _confirmExit() {
    _controller.confirmExit();
    _leave(homePath);
  }

  void _viewResult() {
    final state = ref.read(roundControllerProvider);
    final runId = state.runId;
    if (state.saveStatus != RoundSaveStatus.saved || runId == null) return;
    _leave(sonucLocation(runId, justFinished: true));
  }

  bool _canPlayAgain(RoundUiState state) {
    final config = state.config;
    if (config == null || config.source != RoundSource.review) return true;
    final runId = state.runId;
    if (runId == null || state.saveStatus != RoundSaveStatus.saved) {
      return false;
    }
    final key = (runId: runId, onlyRound: config.onlyQuestionIds.isNotEmpty);
    return ref.watch(canPlayAgainProvider(key)).value ?? false;
  }

  /// Sistem geri düğmesi: tur sürerken çıkış onayı açılır.
  void _onBack() {
    final state = ref.read(roundControllerProvider);
    if (state.exitConfirmOpen) {
      _controller.cancelExit();
      return;
    }
    switch (state.stage) {
      case RoundStage.loading:
      case RoundStage.failed:
      case RoundStage.exited:
        _leave(homePath);
      case RoundStage.running:
        _controller.requestExit();
      case RoundStage.finished:
        switch (state.saveStatus) {
          case RoundSaveStatus.saved:
            _leave(homePath);
          case RoundSaveStatus.error:
            _controller.requestExit();
          case RoundSaveStatus.idle:
          case RoundSaveStatus.saving:
            // Kayıt sürerken ayrılınmaz; birazdan biter.
            break;
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(roundControllerProvider);
    final Widget body = switch (state.stage) {
      RoundStage.loading ||
      RoundStage.exited => const IlimPage(body: SizedBox.shrink()),
      RoundStage.failed => _FailedView(
        failure: state.failure ?? RoundStartFailure.error,
        onBackHome: () => _leave(homePath),
      ),
      RoundStage.running || RoundStage.finished => _RoundView(
        state: state,
        controller: _controller,
        onConfirmExit: _confirmExit,
        onViewResult: _viewResult,
        canPlayAgain: _canPlayAgain(state),
      ),
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: body,
    );
  }
}

/// "Tur başlatılamadı": soru yoksa ayar değiştirme önerisi, veri hatasında
/// genel açıklama. Modern'de "siz" dili.
class _FailedView extends StatelessWidget {
  const _FailedView({required this.failure, required this.onBackHome});

  final RoundStartFailure failure;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final gutter = pageGutter(context);
    final modern = iy.palette == IyPalette.modern;
    final body = switch (failure) {
      RoundStartFailure.noQuestions =>
        modern ? l10n.roundStartFailedBodyModern : l10n.roundStartFailedBody,
      RoundStartFailure.error =>
        modern ? l10n.roundStartErrorBodyModern : l10n.roundStartErrorBody,
    };
    return IlimPage(
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.xxl, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.l,
          children: [
            Semantics(
              header: true,
              child: PageText(l10n.roundStartFailedTitle, style: iy.type.title),
            ),
            PageText(body, style: iy.type.body),
            SizedBox(height: iy.spacing.s),
            IyButton(
              key: roundBackHomeKey,
              label: l10n.roundBackHome,
              onPressed: onBackHome,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tur sürerken ya da bittiğinde ekran.
class _RoundView extends StatelessWidget {
  const _RoundView({
    required this.state,
    required this.controller,
    required this.onConfirmExit,
    required this.onViewResult,
    required this.canPlayAgain,
  });

  final RoundUiState state;
  final RoundController controller;
  final VoidCallback onConfirmExit;
  final VoidCallback onViewResult;

  /// Aynı ayarla yeniden soru bulunabilir mi (tekrar turunda yanlış
  /// kalmayabilir).
  final bool canPlayAgain;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = state;
    final paused = s.phase == RoundPhase.paused;
    final inCountdown = s.countdownStep != null;
    // Ara verilmişken ve çıkış onayı açıkken soru ve şıklar çizilmez.
    final hideQuestion = paused || s.exitConfirmOpen;

    // Geri sayım, sayaç ve puan barıyla aynı yerleşimde ortada çizilir;
    // ara verilince ya da çıkış onayında yerinde durur (sayaç baştan
    // başlamasın).
    Widget? content;
    if (inCountdown) {
      content = _QuestionView(
        state: s,
        controller: controller,
        countdownRunning: !s.frozen && !hideQuestion,
      );
    } else if (s.question != null && !hideQuestion) {
      content = _QuestionView(state: s, controller: controller);
    }

    final result = s.result;
    final flash =
        s.phase == RoundPhase.feedback &&
            (result == AnswerResult.correct || result == AnswerResult.wrong)
        ? IyScreenFlash(
            key: ValueKey('parlama-${s.runId}-${s.questionIndex}'),
            kind: result == AnswerResult.correct
                ? IyFeedbackKind.correct
                : IyFeedbackKind.wrong,
          )
        : null;

    Widget? overlay;
    if (s.exitConfirmOpen) {
      overlay = _ExitConfirm(
        onConfirm: onConfirmExit,
        onCancel: controller.cancelExit,
      );
    } else if (s.stage == RoundStage.finished) {
      overlay = s.saveStatus == RoundSaveStatus.error
          ? IyRoundOverlay.saveError(
              onRetry: () => controller.retrySave(),
              onExit: controller.requestExit,
            )
          : IyRoundOverlay.roundEnd(
              correct: s.summary.correctCount,
              wrong: s.summary.wrongCount,
              empty: s.summary.timeoutCount,
              score: s.summary.totalScore,
              stars: s.summary.stars,
              saved: s.saveStatus == RoundSaveStatus.saved,
              saving:
                  s.saveStatus == RoundSaveStatus.saving ||
                  s.saveStatus == RoundSaveStatus.idle,
              onViewResult: onViewResult,
              onPlayAgain: canPlayAgain ? () => controller.playAgain() : null,
            );
    } else if (paused) {
      overlay = IyRoundOverlay.paused(
        onResume: controller.resume,
        onQuit: controller.requestExit,
      );
    }

    return IyGlassScope(
      child: Scaffold(
        backgroundColor: iy.colors.bgMid,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: IlimBackground(
                camSpeed: inCountdown ? 1 : _questionBackgroundSpeed,
              ),
            ),
            if (content != null)
              SafeArea(
                // Katman açıkken altındaki düğmeler odak almaz (klavye ve
                // anahtar erişimi katmanda kalır).
                child: ExcludeFocus(
                  excluding: overlay != null,
                  child: KeyedSubtree(
                    key: ValueKey('tur-${s.runId}'),
                    child: content,
                  ),
                ),
              ),
            ?flash,
            ?overlay,
          ],
        ),
      ),
    );
  }
}

/// "3, 2, 1, Hazır ol".
class _CountdownView extends ConsumerWidget {
  const _CountdownView({required this.state, required this.running});

  final RoundUiState state;
  final bool running;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final config = state.config;
    final catalog = ref.watch(topicCatalogProvider).value;
    // Süreler motorunkiyle aynıdır (denetleyicinin durumundan).
    final timings = state.timings;
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: iy.spacing.m),
          child: IyCountdown(
            key: ValueKey('geri-sayim-${state.runId}'),
            from: timings.countdownSteps,
            stepDuration: timings.countdownStep,
            running: running,
            subtitle: config == null
                ? null
                : l10n.homeSettingsSummary(
                    topicsSummary(l10n, config.topics, catalog),
                    difficultyLabel(l10n, config.difficulty),
                    state.questionCount,
                  ),
          ),
        ),
      ),
    );
  }
}

/// Soru, şıklar, süre ve puan. Geri sayımda soru yerine sayaç çizilir.
class _QuestionView extends ConsumerWidget {
  const _QuestionView({
    required this.state,
    required this.controller,
    this.countdownRunning = true,
  });

  final RoundUiState state;
  final RoundController controller;

  /// Geri sayım ilerlesin mi (ara verilmişken ve onay açıkken durur).
  final bool countdownRunning;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final l10n = AppLocalizations.of(context);
    final s = state;
    final gutter = pageGutter(context);
    final gap = palette == IyPalette.modern
        ? IyDetail.roundGapModern
        : iy.spacing.m;
    // Süre barı okuma evresinde de dolu durur (tuval Oyun-Soru): cevaba
    // geçince soru kartı ve şıklar yerinden oynamaz.
    final showTimer =
        s.timed &&
        (s.phase == RoundPhase.reading ||
            s.phase == RoundPhase.asking ||
            s.phase == RoundPhase.feedback ||
            s.phase == RoundPhase.finished);

    final question = s.question;
    final countdown = s.countdownStep != null || question == null;
    final Widget middle;
    if (countdown) {
      middle = _CountdownView(state: s, running: countdownRunning);
    } else {
      final catalog = ref.watch(topicCatalogProvider).value;
      final topic = catalog == null
          ? ''
          : topicName(catalog, question.topicId) ??
                topicName(
                  catalog,
                  catalog.topicById(question.topicId)?.groupId ?? '',
                ) ??
                '';
      middle = SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            IyQuestionCard(
              topic: topic,
              difficulty: difficultyLabel(l10n, question.difficulty),
              text: question.text,
              onReadAloud: s.readAloudAvailable
                  ? controller.speakQuestion
                  : null,
            ),
            _Slot(
              state: s,
              remaining: controller.readingRemaining,
              onReady: controller.ready,
            ),
            _Answers(state: s, onAnswer: controller.answer),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        iy.spacing.xxs,
        gutter,
        iy.spacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          _TopBar(state: s, onExit: controller.requestExit),
          if (showTimer)
            ValueListenableBuilder<RoundTimerReading>(
              valueListenable: controller.timer,
              builder: (context, reading, _) => IyTimerBar(
                fraction: reading.fraction,
                secondsLeft: reading.secondsLeft,
              ),
            ),
          Expanded(child: middle),
          // Geri sayımda puan barı yoktur; yerinde tur bilgisi durur.
          if (countdown)
            _RoundInfoCard(state: s)
          else
            _ScoreCard(state: s, controller: controller),
        ],
      ),
    );
  }
}

/// Çıkış düğmesi ve soru sayacı.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.state, required this.onExit});

  final RoundUiState state;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final l10n = AppLocalizations.of(context);
    final number = state.questionIndex + 1;
    final total = state.questionCount;

    final Widget counter;
    switch (palette) {
      case IyPalette.oyun:
        counter = IySurface(
          radius: iy.radii.chipRadius,
          depth: IyDetail.roundCounterDepthOyun,
          padding: EdgeInsets.symmetric(
            horizontal: iy.spacing.l,
            vertical: iy.spacing.xs,
          ),
          child: Text(
            l10n.roundQuestionCounterOyun(number, total),
            style: iy.type.display.copyWith(
              fontSize: IyDetail.roundCounterSizeOyun,
              fontWeight: FontWeight.w800,
              color: c.text,
              height: 1.2,
              letterSpacing: 0,
            ),
          ),
        );
      case IyPalette.camNight:
      case IyPalette.camDay:
        counter = IySurface(
          kind: IySurfaceKind.soft,
          radius: iy.radii.chipRadius,
          padding: EdgeInsets.symmetric(
            horizontal: iy.spacing.l,
            vertical: IyDetail.roundCounterPadYCam,
          ),
          child: Text(
            l10n.roundQuestionCounter(number, total),
            style: iy.type.body.copyWith(
              fontSize: IyDetail.roundCounterSizeCam,
              fontWeight: FontWeight.w700,
              color: c.text,
              height: 1.2,
              letterSpacing: 0,
            ),
          ),
        );
      case IyPalette.modern:
        counter = Text(
          l10n.roundQuestionCounter(number, total),
          style: iy.type.body.copyWith(
            fontSize: IyDetail.roundCounterSizeModern,
            fontWeight: FontWeight.w700,
            color: onPage(context),
            height: 1.2,
            letterSpacing: 0,
          ),
        );
    }

    return Row(
      spacing: iy.spacing.s,
      children: [
        IlimIconButton(
          key: roundExitKey,
          glyph: IyGlyph.close,
          label: l10n.roundExitLabel,
          onPressed: onExit,
        ),
        // Yeni soru gelince sayaç ekran okuyucuya okunur ("Soru 4 / 10").
        Expanded(
          child: Center(
            child: Semantics(container: true, liveRegion: true, child: counter),
          ),
        ),
        // Sayacı ortalamak için çıkış düğmesi kadar boşluk.
        SizedBox.square(dimension: iy.spacing.minTarget),
      ],
    );
  }
}

/// Geri sayımdaki tur bilgisi: turun ayarına göre en çok üç satır, öncelik
/// sırasıyla (a) süre ve puan kuralı, (b) okuma evresi varsa "önce soruyu
/// oku", (c) eksi puan açıksa ceza, değilse seri bonusu. Süre motorun cevap
/// süresinden ([QuizMode.answerSeconds]), süresizdeki puan puanlama
/// politikasının taban puanından ([ScoringPolicy.basePoints]) gelir; ekran
/// puan hesaplamaz.
class _RoundInfoCard extends StatelessWidget {
  const _RoundInfoCard({required this.state});

  final RoundUiState state;

  @override
  Widget build(BuildContext context) {
    final palette = IyTheme.of(context).palette;
    final l10n = AppLocalizations.of(context);
    final config = state.config;
    final oyun = palette == IyPalette.oyun;
    final modern = palette == IyPalette.modern;
    final mode = config?.timeMode;
    final seconds = mode?.answerSeconds;

    final String time;
    if (mode == null || seconds == null) {
      const points = ScoringPolicy.basePoints;
      time = oyun
          ? l10n.roundInfoUntimedOyun(points)
          : l10n.roundInfoUntimed(points);
    } else if (mode == QuizMode.classic) {
      time = oyun
          ? l10n.roundInfoClassicOyun(seconds)
          : modern
          ? l10n.roundInfoClassicModern(seconds)
          : l10n.roundInfoClassic(seconds);
    } else {
      time = oyun
          ? l10n.roundInfoRelaxedOyun(seconds)
          : modern
          ? l10n.roundInfoRelaxedModern(seconds)
          : l10n.roundInfoRelaxed(seconds);
    }

    return IyRoundInfo(
      lines: [
        IyRoundInfoLine(glyph: IyGlyph.clockSimple, text: time),
        if (state.hasReadingPhase)
          IyRoundInfoLine(
            glyph: IyGlyph.book,
            text: oyun
                ? l10n.roundInfoReadingOyun
                : modern
                ? l10n.roundInfoReadingModern
                : l10n.roundInfoReading,
          ),
        if (config?.penalty ?? false)
          IyRoundInfoLine(glyph: IyGlyph.alert, text: l10n.roundInfoPenalty)
        else
          IyRoundInfoLine(
            glyph: IyGlyph.flame,
            text: oyun ? l10n.roundInfoStreakOyun : l10n.roundInfoStreak,
          ),
      ],
    );
  }
}

/// Soru kartıyla şıklar arasındaki yuva: okuma hapı ya da geri bildirim
/// (cevap beklenirken boştur).
///
/// Turda okuma evresi varsa yuvanın yüksekliği her evrede okuma hapı ile
/// geri bildirimin büyüğüdür (`IndexedStack`; gizli hap yer tutar,
/// çizilmez, okunmaz ve odak almaz). Böylece okumadan cevaba geçerken şıklar
/// yerinden oynamaz.
class _Slot extends StatelessWidget {
  const _Slot({
    required this.state,
    required this.remaining,
    required this.onReady,
  });

  final RoundUiState state;
  final ValueListenable<double> remaining;
  final VoidCallback onReady;

  /// Yer tutucu hapın dolu çubuğu.
  static const Animation<double> _full = AlwaysStoppedAnimation<double>(1);

  static void _noop() {}

  @override
  Widget build(BuildContext context) {
    final palette = IyTheme.of(context).palette;
    final s = state;
    final outcome = s.outcome;
    final reading = s.phase == RoundPhase.reading;

    Widget? child;
    switch (s.phase) {
      case RoundPhase.reading:
        child = IyReadingPill(
          key: ValueKey('okuma-${s.runId}-${s.questionIndex}'),
          remaining: remaining,
          onReady: onReady,
        );
      case RoundPhase.feedback:
        if (outcome != null) {
          child = IyFeedbackPill(
            key: ValueKey('geri-bildirim-${s.runId}-${s.questionIndex}'),
            kind: switch (outcome.result) {
              AnswerResult.correct => IyFeedbackKind.correct,
              AnswerResult.wrong => IyFeedbackKind.wrong,
              AnswerResult.timeout => IyFeedbackKind.late,
            },
            points: outcome.result == AnswerResult.correct
                ? outcome.points
                : null,
          );
        }
      case RoundPhase.notStarted:
      case RoundPhase.countdown:
      case RoundPhase.asking:
      case RoundPhase.paused:
      case RoundPhase.finished:
        break;
    }

    final height = switch (palette) {
      IyPalette.oyun => IyDetail.roundSlotHeightOyun,
      IyPalette.modern => IyDetail.roundSlotHeightModern,
      IyPalette.camNight || IyPalette.camDay => IyDetail.roundSlotHeightCam,
    };
    // Her temada ortalı (Modern'de de: kullanıcı kararı 2026-12-16; okuma
    // hapı Modern'de yuvanın genişliğini doldurur).
    const alignment = AlignmentDirectional.center;
    final Widget slot;
    if (!s.hasReadingPhase) {
      slot = Align(
        alignment: alignment,
        child: child ?? const SizedBox.shrink(),
      );
    } else {
      slot = IndexedStack(
        alignment: alignment,
        index: reading ? 0 : 1,
        children: [
          if (reading)
            child!
          else
            const IyReadingPill(
              key: ValueKey('okuma-yer-tutucu'),
              remaining: _full,
              onReady: _noop,
            ),
          if (!reading) child ?? const SizedBox.shrink(),
        ],
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: slot,
    );
  }
}

/// Şıklar (A, B, C, D).
class _Answers extends StatelessWidget {
  const _Answers({required this.state, required this.onAnswer});

  final RoundUiState state;
  final ValueChanged<int> onAnswer;

  static String _letter(int index) =>
      String.fromCharCode('A'.codeUnitAt(0) + index);

  IyAnswerState _stateOf(int index, Question question) {
    final outcome = state.outcome;
    if (outcome == null) return IyAnswerState.idle;
    if (index == outcome.chosenIndex) {
      return outcome.result == AnswerResult.correct
          ? IyAnswerState.correct
          : IyAnswerState.wrong;
    }
    if (index == question.answerIndex) return IyAnswerState.reveal;
    return IyAnswerState.dim;
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final question = state.question!;
    final asking = state.phase == RoundPhase.asking && !state.frozen;
    final reading = state.phase == RoundPhase.reading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: palette == IyPalette.oyun
          ? iy.spacing.m
          : IyDetail.roundAnswerGap,
      children: [
        for (var i = 0; i < question.choices.length; i++)
          IyAnswerTile(
            key: ValueKey('sik-${state.runId}-${state.questionIndex}-$i'),
            letter: _letter(i),
            label: question.choices[i],
            index: i,
            state: _stateOf(i, question),
            reading: reading,
            onPressed: asking ? () => onAnswer(i) : null,
          ),
      ],
    );
  }
}

/// Puan kartı: toplam, seri rozeti, bonus damlası ve "+puan" yükselmesi;
/// Modern'de altında "Soru sonuçları" satırı.
class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.state, required this.controller});

  final RoundUiState state;
  final RoundController controller;

  /// Soru başına şerit: sonuçlananlar sonucuyla, şu anki soru vurguyla
  /// (geri bildirim ve tur sonu dışında), kalanlar soluk.
  static List<IyResultDot> _dots(RoundUiState s) => [
    for (var i = 0; i < s.questionCount; i++)
      if (i < s.results.length)
        switch (s.results[i]) {
          AnswerResult.correct => IyResultDot.correct,
          AnswerResult.wrong => IyResultDot.wrong,
          AnswerResult.timeout => IyResultDot.empty,
        }
      else if (i == s.questionIndex && s.stage == RoundStage.running)
        IyResultDot.current
      else
        IyResultDot.upcoming,
  ];

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final s = state;
    final outcome = s.outcome;
    // "+puan" sayının hemen sağından yükselir (IyScoreBar.numberAccessory):
    // metin ölçeği ve basamak sayısı ne olursa olsun sayıyı örtmez.
    final rise =
        s.phase == RoundPhase.feedback &&
            outcome != null &&
            outcome.result == AnswerResult.correct
        ? IyPointsRise(
            key: ValueKey('yukselme-${s.runId}-${s.questionIndex}'),
            points: outcome.points,
          )
        : null;
    final bar = IyScoreBar(
      rawScore: s.summary.rawScore,
      streakBonus: s.shownBonus,
      capacity: s.summary.barCapacity,
      pendingDrop: s.pendingDrop,
      badge: IyStreakBadge(streak: s.streak),
      numberAccessory: rise,
      onDropLanded: controller.onBonusDropLanded,
      onFilled: controller.onBarFilled,
      onStarLit: controller.onStarLit,
    );

    final Widget card;
    switch (palette) {
      case IyPalette.oyun:
        card = IySurface(
          radius: BorderRadius.circular(IyDetail.roundScoreRadiusOyun),
          depth: IyDetail.roundScoreDepthOyun,
          padding: EdgeInsets.fromLTRB(
            iy.spacing.l,
            iy.spacing.m,
            iy.spacing.l,
            IyDetail.roundScorePadBottom,
          ),
          child: bar,
        );
      case IyPalette.camNight:
      case IyPalette.camDay:
        card = IySurface(
          radius: BorderRadius.circular(IyDetail.roundScoreRadiusCam),
          backdrop: IyGlassBackdrop.questionCard,
          padding: EdgeInsets.fromLTRB(
            iy.spacing.l,
            IyDetail.roundScorePadTopCam,
            iy.spacing.l,
            IyDetail.roundScorePadBottom,
          ),
          child: bar,
        );
      case IyPalette.modern:
        card = DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: iy.colors.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              top: IyDetail.roundScorePadTopModern,
            ),
            // Tuval Modern-Soru: barın altında soru başına bir şerit.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                bar,
                const SizedBox(height: IyDetail.roundDotsGapModern),
                IyResultDots(
                  dots: _dots(s),
                  semanticLabel: AppLocalizations.of(context)
                      .roundResultDotsLabel(
                        s.summary.correctCount,
                        s.summary.wrongCount,
                        s.summary.timeoutCount,
                      ),
                ),
              ],
            ),
          ),
        );
    }

    return card;
  }
}

/// Çıkış onayı. Tur durur; soru ve şıklar bu sırada çizilmez.
class _ExitConfirm extends StatelessWidget {
  const _ExitConfirm({required this.onConfirm, required this.onCancel});

  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    // Altındaki soru zaten çizilmez; zemin ekranın kendi zeminidir.
    return BlockSemantics(
      child: IlimDialog(
        title: l10n.roundExitConfirmTitle,
        children: [
          Text(
            l10n.roundExitConfirmBody,
            style: iy.type.body.copyWith(color: iy.colors.text),
          ),
          SizedBox(height: iy.spacing.xs),
          IyButton(
            key: roundExitConfirmKey,
            label: l10n.roundExit,
            onPressed: onConfirm,
          ),
          IyButton(
            key: roundExitCancelKey,
            label: l10n.cancel,
            variant: IyButtonVariant.secondary,
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}
