/// Akıllı Rehber alt sayfası: metin alanı, örnek çipler, kart ve sabit
/// kapsam notu.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/labels.dart';
import '../module/assistant_note.dart';
import '../routing/paths.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import '../session/settings_providers.dart';
import 'assistant_controller.dart';
import 'speech_providers.dart';

/// Rehber alt sayfasını açar (ana ekrandaki komut çubuğu).
///
/// Sayfa Başla'ya basılmadan kapanırsa [Değiştir] ile yazılan "bu tur için"
/// ayarı geri alınır: açılıştaki değerine döner.
Future<void> showAssistantSheet(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final overrideBefore = container.read(roundOverrideProvider);
  final pendingBefore = container.read(pendingRoundProvider);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const AssistantSheet(),
  );
  final started = !identical(
    container.read(pendingRoundProvider),
    pendingBefore,
  );
  if (started) return;
  final override = container.read(roundOverrideProvider.notifier);
  if (overrideBefore == null) {
    override.clear();
  } else {
    override.set(overrideBefore);
  }
}

/// Kapsam notunun anahtarı (testler).
const Key assistantScopeNoteKey = ValueKey('rehber-kapsam');

/// "Cihazında anlaşıldı" notunun anahtarı (testler; çocuk işareti, ADR 0023).
const Key assistantChildSignalNoteKey = ValueKey('rehber-cocuk-isareti');

/// Yanlış tekrarı bilgisinin anahtarı (testler).
const Key assistantReviewInfoKey = ValueKey('rehber-tekrar-bilgi');

/// "Soru yok" bilgisinin anahtarı (testler).
const Key assistantNoQuestionsKey = ValueKey('rehber-soru-yok');

/// Hata bilgisinin anahtarı (testler).
const Key assistantFailedKey = ValueKey('rehber-hata');

/// Alt sayfa. Yüksekliği ekranın %90'ıdır; klavye açılınca yukarı kayar.
class AssistantSheet extends ConsumerStatefulWidget {
  /// Sayfa.
  const AssistantSheet({super.key});

  @override
  ConsumerState<AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends ConsumerState<AssistantSheet> {
  final _text = TextEditingController();
  bool _listening = false;

  /// Sayfa açıkken kullanılan tanıyıcı; kapanırken durdurulabilsin diye
  /// açılışta alınır.
  late final SpeechRecognizer _recognizer;

  @override
  void initState() {
    super.initState();
    _recognizer = ref.read(speechRecognizerProvider);
  }

  @override
  void dispose() {
    // Dinlerken sayfa kapanırsa mikrofon hemen bırakılır.
    if (_listening) unawaited(_recognizer.stop());
    _text.dispose();
    super.dispose();
  }

  /// Mikrofon: yetenek, izin ve ses kuralı yeniden denetlenir; izin
  /// gerekiyorsa sorulur, en çok 10 sn dinlenir; tanınan metin alana yazılır,
  /// kendiliğinden gönderilmez. Dinlerken dokunulursa durur.
  Future<void> _mic() async {
    final recognizer = _recognizer;
    if (_listening) {
      await recognizer.stop();
      return;
    }
    final capabilities = await recognizer.capabilities();
    if (!mounted) return;
    var permission = await recognizer.permission();
    if (!mounted) return;
    if (permission == SpeechPermission.notDetermined) {
      permission = await recognizer.requestPermission();
      if (!mounted) return;
    }
    final allowed = const VoicePolicy().micVisible(
      capabilities: capabilities,
      permission: permission,
    );
    if (!allowed) {
      ref.invalidate(micVisibleProvider);
      return;
    }
    setState(() => _listening = true);
    try {
      final heard = await recognizer.listen(locale: speechLocaleTr);
      if (!mounted) return;
      final text = limitAssistantCommand(heard);
      if (text.isEmpty) return;
      _text.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    } on Object catch (error) {
      // Tanınan metin loglanmaz; yalnızca hata türü.
      debugPrint('Rehber: dinleme başarısız (${error.runtimeType})');
    } finally {
      if (mounted) setState(() => _listening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final iy = IyTheme.of(context);
    final view = ref.watch(assistantControllerProvider);
    final controller = ref.read(assistantControllerProvider.notifier);
    final mic = ref.watch(micVisibleProvider).value ?? false;
    final insets = MediaQuery.viewInsetsOf(context).bottom;

    final examples = [
      IyAssistantExample(
        label: l10n.assistantChipNamaz,
        command: l10n.assistantChipNamazCommand,
      ),
      IyAssistantExample(
        label: l10n.assistantChipKuranHadis,
        command: l10n.assistantChipKuranHadisCommand,
      ),
      IyAssistantExample(
        label: l10n.assistantChipHard,
        command: l10n.assistantChipHardCommand,
      ),
      IyAssistantExample(
        label: l10n.assistantChipOruc,
        command: l10n.assistantChipOrucCommand,
      ),
    ];

    // Kapsam: Yüksek kalitede alt sayfa tuvaldeki gibi gerçek bulanıklıkla
    // çizilir; öteki kalitelerde opaktır (değişmedi).
    final sheet = IyGlassScope(
      child: IyAssistantSheet(
        onClose: () => Navigator.of(context).pop(),
        onSubmit: controller.submit,
        controller: _text,
        source: assistantSourceOf(view),
        nurSays: iyNurSays(l10n, _variantFor(view)),
        examples: examples,
        onMic: mic ? _mic : null,
        listening: _listening,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AssistantCard(view: view),
            // Modülün (Dal 2) ilettiği not; modül yokken hiç görünmez.
            if (view.notes.contains(AssistantNote.childSignal)) ...[
              SizedBox(height: iy.spacing.l),
              Semantics(
                liveRegion: true,
                child: Text(
                  isFormal(context)
                      ? l10n.assistantChildSignalNoteFormal
                      : l10n.assistantChildSignalNote,
                  key: assistantChildSignalNoteKey,
                  style: iy.type.caption.copyWith(color: iy.colors.text),
                ),
              ),
            ],
            // Fetva reddi kartı aynı yönlendirmeyi zaten içerir; not
            // tekrarlanmaz.
            if (!_isRulingRefusal(view)) ...[
              SizedBox(height: iy.spacing.l),
              Text(
                isFormal(context)
                    ? l10n.assistantScopeNoteFormal
                    : l10n.assistantScopeNote,
                key: assistantScopeNoteKey,
                style: iy.type.caption.copyWith(color: iy.colors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Ekranın %90'ı; büyük metin ölçeğinde küçük ekranda sabit
          // kısımlar (başlık, Nur, alan, çipler) sığmazsa sayfa bütünüyle
          // kayar.
          final available = constraints.maxHeight;
          final height = math.max(available * 0.9, _minHeight * scale);
          final sized = SizedBox(height: height, child: sheet);
          if (height <= available) {
            return Align(alignment: Alignment.bottomCenter, child: sized);
          }
          // Alttan hizalı: açılışta alan ve çipler görünür, başlık yukarı
          // kaydırılarak görülür.
          return SingleChildScrollView(reverse: true, child: sized);
        },
      ),
    );
  }

  /// Sayfanın metin ölçeğiyle büyüyen en küçük yüksekliği. Oyun'da 2.0
  /// ölçekte başlık, Nur, alan ve çipler ~570 dp tutar; kartın paneli en az
  /// birkaç satır gösterebilsin diye sabit kısımların üstüne pay bırakır.
  static const double _minHeight = 420;
}

/// Sayfadaki kaynak etiketi: sonucu yapay zekâ anladıysa "çevrimiçi",
/// öteki her durumda (kural sonucu, açılış, bilgi) "cihazda".
IyAssistantSource assistantSourceOf(AssistantView view) =>
    view is AssistantReady && view.source == IntentSource.llm
    ? IyAssistantSource.online
    : IyAssistantSource.onDevice;

bool _isRulingRefusal(AssistantView view) =>
    view is AssistantRefused && view.reason == RefusalReason.fetva;

IyQuizReadyVariant _variantFor(AssistantView view) => switch (view) {
  AssistantIdle() ||
  AssistantNoQuestions() ||
  AssistantReviewInfo() ||
  AssistantFailed() => IyQuizReadyVariant.empty,
  AssistantReady(:final plan) =>
    plan.config.source == RoundSource.review
        ? IyQuizReadyVariant.review
        : IyQuizReadyVariant.ready,
  AssistantUnclear() => IyQuizReadyVariant.unclear,
  AssistantRefused(:final reason) => switch (reason) {
    RefusalReason.fetva => IyQuizReadyVariant.refusedRuling,
    RefusalReason.knowledgeQuestion => IyQuizReadyVariant.refusedKnowledge,
    _ => IyQuizReadyVariant.outOfScope,
  },
};

/// Rehber'in kartı: durumlara göre "Yarışman Hazır!", anlaşılamadı, ret,
/// soru yok ya da yanlış tekrarı bilgisi.
class AssistantCard extends ConsumerWidget {
  /// Kart.
  const AssistantCard({required this.view, super.key});

  /// Durum.
  final AssistantView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(assistantControllerProvider.notifier);
    final catalog = ref.watch(topicCatalogProvider).value;
    final rules = ref.watch(ageRulesProvider);
    final savedCount = ref.watch(sessionSettingsProvider).value?.count ?? 10;
    final command = view.command;
    final formal = isFormal(context);
    final tries = [
      l10n.assistantTryNamaz,
      l10n.assistantTryHard,
      l10n.assistantTryMixed,
    ];

    // Ham kimlik gösterilmez: adı bilinmeyen konu önerilmez.
    String? name(String id) => catalog == null ? null : topicName(catalog, id);
    final suggestions = switch (view) {
      AssistantUnclear(:final suggestedTopicIds) ||
      AssistantRefused(:final suggestedTopicIds) => [
        for (final id in suggestedTopicIds)
          if (name(id) case final topic?) (id, topic),
      ],
      AssistantNoQuestions(:final notices) => [
        for (final id
            in notices
                    .whereType<LevelFiltered>()
                    .firstOrNull
                    ?.suggestedTopicIds ??
                const <String>[])
          if (name(id) case final topic?) (id, topic),
      ],
      _ => const <(String, String)>[],
    };

    switch (view) {
      case AssistantIdle():
        return const IyQuizReadyCard(variant: IyQuizReadyVariant.empty);
      case AssistantReady(:final plan, :final reported, :final canReport):
        return _ReadyCard(
          command: command,
          plan: plan,
          reported: reported,
          onReport: canReport ? controller.report : null,
          catalog: catalog,
          level: rules?.contentLevel,
        );
      case AssistantNoQuestions(:final notices):
        final first = suggestions.firstOrNull;
        return _InfoPanel(
          key: assistantNoQuestionsKey,
          command: command,
          title: l10n.noQuestionsTitle,
          body: [
            for (final notice in notices)
              ?noticeText(l10n, notice, catalog, formal),
            formal ? l10n.homeNoQuestionsFormal : l10n.homeNoQuestions,
          ].join(' '),
          actionLabel: first == null
              ? null
              : l10n.assistantSuggestTopic(first.$2, savedCount),
          onAction: first == null ? null : () => controller.suggest([first.$1]),
        );
      case AssistantUnclear():
        return IyQuizReadyCard(
          variant: IyQuizReadyVariant.unclear,
          command: command,
          examples: [
            // Eşit uyan konular yalnızca öneri olarak sunulur; seçilmez.
            for (final (_, topic) in suggestions.take(2))
              l10n.assistantTopicCommand(topic, savedCount),
            ...tries,
          ],
          onExample: controller.submit,
        );
      case AssistantRefused(:final reason):
        switch (reason) {
          case RefusalReason.fetva:
            return IyQuizReadyCard(
              variant: IyQuizReadyVariant.refusedRuling,
              command: command,
              onDismiss: controller.reset,
            );
          case RefusalReason.knowledgeQuestion:
            final first = suggestions.firstOrNull;
            return IyQuizReadyCard(
              variant: IyQuizReadyVariant.refusedKnowledge,
              command: command,
              suggestionLabel: first == null
                  ? l10n.assistantSuggestMixed(savedCount)
                  : l10n.assistantSuggestTopic(first.$2, savedCount),
              onSuggest: () => controller.suggest([?first?.$1]),
            );
          case RefusalReason.offTopic ||
              RefusalReason.personalData ||
              RefusalReason.inappropriate:
            // Konu dışı, kişisel veri veya uygunsuz metin alıntılanmaz.
            return IyQuizReadyCard(
              variant: IyQuizReadyVariant.outOfScope,
              examples: tries,
              onExample: controller.submit,
            );
        }
      case AssistantReviewInfo():
        return _InfoPanel(
          key: assistantReviewInfoKey,
          command: command,
          title: formal
              ? l10n.assistantReviewTitleFormal
              : l10n.assistantReviewTitle,
          body: formal ? l10n.reviewEmptyFormal : l10n.reviewEmpty,
        );
      case AssistantFailed():
        return _InfoPanel(
          key: assistantFailedKey,
          command: command,
          title: l10n.assistantErrorTitle,
          body: formal
              ? l10n.assistantErrorBodyFormal
              : l10n.assistantErrorBody,
          actionLabel: l10n.assistantErrorRetry,
          onAction: command == null
              ? controller.reset
              : () => controller.submit(command),
        );
    }
  }
}

/// Bir notun kart metni; kartta satır etiketiyle gösterilenler için `null`.
String? noticeText(
  AppLocalizations l10n,
  RoundNotice notice,
  TopicCatalog? catalog,
  bool formal,
) {
  // Adı bilinmeyen kimlik yazılmaz.
  String names(List<String> ids) => [
    for (final id in ids)
      if (catalog != null) ?topicName(catalog, id),
  ].join(', ');
  switch (notice) {
    case FewQuestions(:final requested, :final available):
      return formal
          ? l10n.fewQuestionsNoteFormal(requested, available)
          : l10n.fewQuestionsNote(requested, available);
    case CountAdjusted(:final requested, :final adjusted):
      return l10n.countAdjustedNote(requested, adjusted);
    case LevelFiltered(:final removedTopicIds, :final suggestedTopicIds):
      var minLevel = AgeLevel.fidan;
      for (final id in removedTopicIds) {
        final level = catalog?.topicById(id)?.minLevel;
        if (level != null && level.index > minLevel.index) minLevel = level;
      }
      final text = l10n.levelFilteredNote(
        names(removedTopicIds),
        minAgeOf(minLevel),
      );
      return suggestedTopicIds.isEmpty
          ? text
          : '$text ${l10n.levelSuggestion(names(suggestedTopicIds))}';
    case FromSavedSetting():
      return null;
  }
}

/// Seviyenin başladığı yaş (yalnızca gösterim): Fidan 4, Filiz 7, Genç 11,
/// Yetişkin 15.
int minAgeOf(AgeLevel level) => switch (level) {
  AgeLevel.fidan => 4,
  AgeLevel.filiz => 7,
  AgeLevel.genc => 11,
  AgeLevel.yetiskin => 15,
};

/// Kartta konu satırı: karışık, tamamı seçili gruplar grup adıyla, diğerleri
/// alt konu adıyla.
String readyTopicsValue(
  AppLocalizations l10n,
  TopicSelection topics,
  TopicCatalog? catalog,
  AgeLevel? level,
) {
  switch (topics) {
    case MixedTopics():
      return l10n.readyTopicsMixed;
    case SelectedTopics(:final ids):
      if (catalog == null) return l10n.topicsCount(ids.length);
      final rest = {...ids};
      final names = <String>[];
      for (final group in catalog.groups) {
        final inGroup = catalog
            .topicsInGroup(group.id)
            .where((t) => level == null || t.minLevel.index <= level.index)
            .map((t) => t.id)
            .toSet();
        if (ids.contains(group.id) ||
            (inGroup.length > 1 && rest.containsAll(inGroup))) {
          names.add(group.name);
          rest
            ..removeAll(inGroup)
            ..remove(group.id);
        }
      }
      for (final topic in catalog.topics) {
        if (rest.remove(topic.id)) names.add(topic.name);
      }
      // Katalogda olmayan kimlik (ham kimlik) gösterilmez.
      return names.isEmpty ? l10n.topicsCount(ids.length) : names.join(', ');
  }
}

/// Kart satırındaki mod değeri ("Klasik · 10 sn").
String readyModeValue(AppLocalizations l10n, QuizMode mode) => switch (mode) {
  QuizMode.classic => l10n.readyModeClassic,
  QuizMode.relaxed => l10n.readyModeRelaxed,
  QuizMode.untimed => l10n.readyModeUntimed,
};

class _ReadyCard extends ConsumerWidget {
  const _ReadyCard({
    required this.command,
    required this.plan,
    required this.reported,
    required this.onReport,
    required this.catalog,
    required this.level,
  });

  final String? command;
  final RoundPlan plan;
  final bool reported;
  final VoidCallback? onReport;
  final TopicCatalog? catalog;
  final AgeLevel? level;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(assistantControllerProvider.notifier);
    final config = plan.config;
    final saved =
        plan.notices.whereType<FromSavedSetting>().firstOrNull?.fields ??
        const <SettingField>{};
    final few = plan.notices.whereType<FewQuestions>().isNotEmpty;
    final formal = isFormal(context);
    final review = config.source == RoundSource.review;
    final notes = [
      if (review) l10n.historyNotRanked,
      for (final notice in plan.notices)
        ?noticeText(l10n, notice, catalog, formal),
      if (config.timeMode == QuizMode.untimed) l10n.readyUntimedNote,
    ];
    return IyQuizReadyCard(
      variant: review ? IyQuizReadyVariant.review : IyQuizReadyVariant.ready,
      command: command,
      rows: [
        IyQuizReadyRow(
          kind: IyQuizReadyRowKind.topics,
          value: readyTopicsValue(l10n, config.topics, catalog, level),
          fromSavedSetting: saved.contains(SettingField.topics),
        ),
        IyQuizReadyRow(
          kind: IyQuizReadyRowKind.count,
          value: '${config.questionCount}',
          fromSavedSetting: saved.contains(SettingField.questionCount),
        ),
        IyQuizReadyRow(
          kind: IyQuizReadyRowKind.difficulty,
          value: difficultyLabel(l10n, config.difficulty),
          fromSavedSetting: saved.contains(SettingField.difficulty),
        ),
        IyQuizReadyRow(
          kind: IyQuizReadyRowKind.mode,
          value: readyModeValue(l10n, config.timeMode),
          fromSavedSetting: saved.contains(SettingField.timeMode),
        ),
      ],
      notes: notes,
      startLabel: few ? l10n.fewQuestionsStart(config.questionCount) : null,
      onStart: () {
        if (controller.start() == null) return;
        final router = GoRouter.of(context);
        Navigator.of(context).pop();
        router.push(roundPath);
      },
      onChange: () async {
        final router = GoRouter.of(context);
        await controller.beginChange();
        await router.push(settingsThisRoundLocation);
      },
      onReport: onReport,
      reported: reported,
    );
  }
}

/// Kart dışı bilgi (soru yok, yanlış tekrarı): başlık, metin ve isteğe bağlı
/// öneri düğmesi. Başla yoktur.
class _InfoPanel extends StatelessWidget {
  const _InfoPanel({
    required this.command,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String? command;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final command = this.command;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: iy.spacing.s,
        children: [
          if (command != null)
            Text(
              isFormal(context)
                  ? l10n.commandQuoteFormal(command)
                  : l10n.commandQuote(command),
              style: iy.type.body.copyWith(color: c.textMuted),
            ),
          Semantics(
            header: true,
            child: Text(title, style: iy.type.question.copyWith(color: c.text)),
          ),
          Text(body, style: iy.type.body.copyWith(color: c.text)),
          if (actionLabel != null)
            IyButton(
              label: actionLabel!,
              variant: IyButtonVariant.secondary,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}
