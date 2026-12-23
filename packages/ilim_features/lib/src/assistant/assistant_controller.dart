/// Akıllı Rehber denetleyicisi: komut → niyet → kart durumu.
///
/// Girilen metin yalnızca alt sayfa açıkken bellekte tutulur (kartta alıntı
/// olarak gösterilir); saklanmaz ve loglanmaz. Sayfa kapanınca durum silinir.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart'
    show StringCharacters, debugPrint, immutable;

import '../module/assistant_note.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import '../session/settings_providers.dart';

/// Rehber'in niyet ayrıştırıcısı. Dal 1'de cihazdaki kural tabanlı
/// ayrıştırıcı; Dal 2 bunu yapay zekâ ayrıştırıcısıyla geçersiz kılar.
final intentParserProvider = Provider<IntentParser>(
  (ref) => RuleBasedIntentParser(),
);

/// Rehber kartının durumu.
@immutable
sealed class AssistantView {
  const AssistantView(this.command, {this.notes = const {}});

  /// Kullanıcının yazdığı komut (kartta alıntı); yoksa `null`.
  final String? command;

  /// Ayrıştırıcının (Dal 2 modülü) bu komut için ilettiği notlar; kartın
  /// altında gösterilir. Modül yoksa hep boştur.
  final Set<AssistantNote> notes;
}

/// Açılış: henüz komut yok.
final class AssistantIdle extends AssistantView {
  /// Durum.
  const AssistantIdle() : super(null);
}

/// "Yarışman Hazır!": [plan] ile [Başla]'ya basılınca tur başlar.
final class AssistantReady extends AssistantView {
  /// Durum. [parsed] kartı üreten çözümlemedir; kart [Değiştir] ile
  /// yenilendiyse `null`.
  const AssistantReady(
    super.command,
    this.plan, {
    this.parsed,
    this.reported = false,
    super.notes,
  });

  /// Tur ayarı ve notlar.
  final RoundPlan plan;

  /// Kartı üreten çözümleme; yoksa `null`.
  final Parsed? parsed;

  /// "Yanlış anladı" bildirildi (kartta teşekkür görünür).
  final bool reported;

  /// Sonucun kaynağı: çözümleme yoksa cihazdaki kurallar.
  IntentSource get source => parsed?.source ?? IntentSource.rules;

  /// "Yanlış anladı" bağlantısı gösterilir mi: yalnız bildirimi olan
  /// (Dal 2, yapay zekâ kaynaklı) sonuçta ve henüz bildirilmediyse.
  bool get canReport => !reported && parsed?.reportMisunderstanding != null;
}

/// Seçimde hiç soru yok: Başla yok.
final class AssistantNoQuestions extends AssistantView {
  /// Durum.
  const AssistantNoQuestions(super.command, this.notices, {super.notes});

  /// Neden (ör. seviye süzgeci) ve öneriler.
  final List<RoundNotice> notices;
}

/// Anlaşılamadı: örnek istekler ve varsa konu önerileri (tahmin yok).
final class AssistantUnclear extends AssistantView {
  /// Durum.
  const AssistantUnclear(super.command, this.suggestedTopicIds, {super.notes});

  /// Önerilecek konular.
  final List<String> suggestedTopicIds;
}

/// Reddedildi: fetva, bilgi sorusu, konu dışı, kişisel veri, uygunsuz.
final class AssistantRefused extends AssistantView {
  /// Durum.
  const AssistantRefused(
    super.command,
    this.reason,
    this.suggestedTopicIds, {
    super.notes,
  });

  /// Neden.
  final RefusalReason reason;

  /// Bilgi sorusunda önerilecek konular.
  final List<String> suggestedTopicIds;
}

/// Yanlış tekrarı istendi ama tekrar edilecek yanlış yok: yalnızca bilgi;
/// kart, boş tur ya da sahte tur oluşmaz.
final class AssistantReviewInfo extends AssistantView {
  /// Durum.
  const AssistantReviewInfo(super.command, {super.notes});
}

/// Komut çözülürken beklenmeyen bir hata oldu (ör. veritabanı): sabit hata
/// iletisi gösterilir; hata ayrıntısı ve komut loglanmaz.
final class AssistantFailed extends AssistantView {
  /// Durum.
  const AssistantFailed(super.command);
}

/// Rehber komutunun en çok karakter (grafem) sayısı.
const int assistantMaxCommandLength = 200;

/// [text] komutunu kırpar ve en çok [assistantMaxCommandLength] karaktere
/// indirir; birleşik karakterler (emoji, şapkalı harf) bölünmez.
String limitAssistantCommand(String text) =>
    text.trim().characters.take(assistantMaxCommandLength).toString();

/// Rehber denetleyicisi.
final assistantControllerProvider =
    NotifierProvider.autoDispose<AssistantController, AssistantView>(
      AssistantController.new,
    );

/// Komutu çözer, kartı tutar; [Değiştir] dönüşünde kartı "bu tur için"
/// ayarıyla yeniler.
class AssistantController extends Notifier<AssistantView> {
  int _token = 0;

  /// [beginChange]'in yazdığı taslak: değişmeden dönülürse kart aynı kalır.
  ProfileSettings? _draft;

  @override
  AssistantView build() {
    ref.listen(roundOverrideProvider, (previous, next) {
      if (next != null && next != previous && next != _draft) {
        _applyOverride(next);
      }
    });
    return const AssistantIdle();
  }

  /// Ayrıştırıcının cihazda mı çalıştığı (kaynak etiketi).
  bool get onDevice =>
      ref.read(intentParserProvider).id == RuleBasedIntentParser.parserId;

  /// [text] komutunu çözer. En çok 200 karakter kullanılır.
  Future<void> submit(String text) async {
    final command = limitAssistantCommand(text);
    if (command.isEmpty) return;
    final token = ++_token;
    await _guard(command, token, () async {
      final env = await _environment();
      if (!_current(token) || env == null) return;
      final (rules, saved, catalog) = env;
      final parser = ref.read(intentParserProvider);
      final intentContext = IntentContext(
        level: rules.contentLevel,
        savedSettings: saved,
        catalog: catalog,
      );
      IntentParseResult result;
      var notes = const <AssistantNote>{};
      try {
        // Not kanalı isteğe bağlıdır (Dal 2 modülü); sonuç aynı yoldan
        // doğrulanır.
        if (parser is NoteAwareIntentParser) {
          final noted = await parser.parseWithNotes(command, intentContext);
          result = noted.result;
          notes = Set.unmodifiable(noted.notes);
        } else {
          result = await parser.parse(command, intentContext);
        }
      } on Object catch (error) {
        // Komut metni loglanmaz; yalnızca hata türü.
        debugPrint('Rehber: komut çözülemedi (${error.runtimeType})');
        result = Unclear();
      }
      if (!_current(token)) return;
      switch (checkParseResult(result, parserId: parser.id, catalog: catalog)) {
        case final Parsed parsed:
          await _resolve(command, parsed, token, notes: notes);
        case Unclear(:final suggestedTopicIds):
          state = AssistantUnclear(command, suggestedTopicIds, notes: notes);
        case Refused(:final reason, :final suggestedTopicIds):
          state = AssistantRefused(
            command,
            reason,
            suggestedTopicIds,
            notes: notes,
          );
      }
    });
  }

  /// Önerilen konularla (boşsa karışık) tur hazırlar; kayıtlı ayarın öteki
  /// alanları kullanılır.
  Future<void> suggest(List<String> topicIds) async {
    final token = ++_token;
    final command = state.command;
    final notes = state.notes;
    await _guard(
      command,
      token,
      () => _resolve(
        command,
        Parsed(
          intent: QuizIntent(
            kind: QuizIntentKind.createRound,
            topics: topicIds.isEmpty
                ? TopicSelection.mixed
                : SelectedTopics(topicIds),
          ),
          source: IntentSource.rules,
        ),
        token,
        notes: notes,
      ),
    );
  }

  /// [Değiştir]: kartın ayarını "bu tur için" taslağı yapar. Kayıtlı ayar
  /// değişmez.
  Future<void> beginChange() async {
    final view = state;
    if (view is! AssistantReady) return;
    final ProfileSettings saved;
    try {
      saved = await ref.read(sessionSettingsProvider.future);
    } on Object catch (error) {
      debugPrint('Rehber: ayar okunamadı (${error.runtimeType})');
      if (ref.mounted) state = AssistantFailed(view.command);
      return;
    }
    if (!ref.mounted || state != view) return;
    final config = view.plan.config;
    final draft = _draft = saved.copyWith(
      topics: config.topics,
      difficulty: config.difficulty,
      count: config.requestedCount,
      mode: config.timeMode,
      penalty: config.penalty,
    );
    ref.read(roundOverrideProvider.notifier).set(draft);
  }

  /// [Başla]: turu başlatır ve "bu tur için" ayarını temizler. Onaysız tur
  /// başlamaz: bu yöntem yalnızca Başla düğmesinden çağrılır.
  RoundConfig? start() {
    final view = state;
    if (view is! AssistantReady) return null;
    ref.read(pendingRoundProvider.notifier).start(view.plan.config);
    ref.read(roundOverrideProvider.notifier).clear();
    return view.plan.config;
  }

  /// "Yanlış anladı": bildirimi bir kez gönderir ve kartta teşekkür
  /// gösterir. Bildirimde komut metni yoktur (Dal 2 kuralı); gönderim
  /// sonucu kullanıcıya yansıtılmaz, hata yalnızca türüyle yazılır.
  void report() {
    final view = state;
    if (view is! AssistantReady || !view.canReport) return;
    final send = view.parsed!.reportMisunderstanding!;
    state = AssistantReady(
      view.command,
      view.plan,
      parsed: view.parsed,
      reported: true,
      notes: view.notes,
    );
    unawaited(_sendReport(send));
  }

  Future<void> _sendReport(Future<void> Function() send) async {
    try {
      await send();
    } on Object catch (error) {
      debugPrint('Rehber: bildirim gönderilemedi (${error.runtimeType})');
    }
  }

  /// Kartı açılış durumuna döndürür.
  void reset() {
    _token++;
    state = const AssistantIdle();
  }

  /// Sonuç hâlâ geçerli mi: sağlayıcı atılmadı ve daha yeni bir istek yok.
  bool _current(int token) => ref.mounted && token == _token;

  /// [body]'yi çalıştırır; beklenmeyen hata sabit hata durumuna döner.
  Future<void> _guard(
    String? command,
    int token,
    Future<void> Function() body,
  ) async {
    try {
      await body();
    } on Object catch (error) {
      // Ayrıntı kişisel veri taşıyabilir; yalnızca tür yazılır.
      debugPrint('Rehber: tur hazırlanamadı (${error.runtimeType})');
      if (_current(token)) state = AssistantFailed(command);
    }
  }

  Future<(AgeRules, ProfileSettings, TopicCatalog)?> _environment() async {
    final rules = ref.read(ageRulesProvider);
    if (rules == null) return null;
    final saved = await ref.read(sessionSettingsProvider.future);
    if (!ref.mounted) return null;
    final catalog = await ref.read(topicCatalogProvider.future);
    if (!ref.mounted) return null;
    return (rules, saved, catalog);
  }

  Future<void> _resolve(
    String? command,
    Parsed parsed,
    int token, {
    Set<AssistantNote> notes = const {},
  }) async {
    final env = await _environment();
    if (!_current(token) || env == null) return;
    final (rules, saved, catalog) = env;
    final resolution = await ref
        .read(intentResolverProvider)
        .resolve(
          parsed,
          saved: saved,
          rules: rules,
          catalog: catalog,
          profileId: ref.read(activeProfileProvider)?.id,
        );
    if (!_current(token)) return;
    _show(command, resolution, parsed: parsed, notes: notes);
  }

  Future<void> _applyOverride(ProfileSettings settings) async {
    final view = state;
    if (view is! AssistantReady && view is! AssistantNoQuestions) return;
    final token = ++_token;
    await _guard(view.command, token, () async {
      final env = await _environment();
      if (!_current(token) || env == null) return;
      final (rules, _, catalog) = env;
      final resolver = ref.read(intentResolverProvider);
      // Tekrar kartında [Değiştir] turu olağan tura çevirmez: sayı, süre,
      // eksi puan ve konu yeni ayardan alınır.
      final review =
          view is AssistantReady &&
          view.plan.config.source == RoundSource.review;
      final resolution = review
          ? await resolver.resolve(
              Parsed(
                intent: QuizIntent(
                  kind: QuizIntentKind.reviewMistakes,
                  topics: settings.topics,
                  questionCount: settings.count,
                  timeMode: settings.mode,
                ),
                source: IntentSource.rules,
              ),
              saved: settings,
              rules: rules,
              catalog: catalog,
              profileId: ref.read(activeProfileProvider)?.id,
            )
          : await resolver.resolveSettings(
              settings,
              rules: rules,
              catalog: catalog,
            );
      if (!_current(token)) return;
      _show(view.command, resolution, notes: view.notes);
    });
  }

  void _show(
    String? command,
    IntentResolution resolution, {
    Parsed? parsed,
    Set<AssistantNote> notes = const {},
  }) {
    state = switch (resolution) {
      RoundPlan() => AssistantReady(
        command,
        resolution,
        parsed: parsed,
        notes: notes,
      ),
      NoQuestions(:final notices) => AssistantNoQuestions(
        command,
        notices,
        notes: notes,
      ),
      ReviewEmpty() => AssistantReviewInfo(command, notes: notes),
    };
  }
}

/// Ayrıştırıcı sonucunu kullanıma hazırlar.
///
/// - Kural tabanlı olmayan ayrıştırıcının (Dal 2: yapay zekâ) ya da kaynağı
///   `rules` olmayan sonuç şema v3 ve [catalog] ile yeniden doğrulanır;
///   geçersizse [Unclear] döner (tahmin yok).
/// - Önerilen konu kimliklerinden katalogda olmayanlar süzülür; ham kimlik
///   kullanıcıya hiçbir zaman gösterilmez.
IntentParseResult checkParseResult(
  IntentParseResult result, {
  required String parserId,
  required TopicCatalog catalog,
}) {
  final trusted =
      parserId == RuleBasedIntentParser.parserId &&
      (result is! Parsed || result.source == IntentSource.rules);
  if (!trusted) {
    final validation = IntentValidator(catalog).validate(result.toIntentJson());
    if (validation is IntentRejected) return Unclear();
  }
  List<String> known(List<String> ids) => [
    for (final id in ids)
      if (catalog.topicById(id) != null || catalog.groupById(id) != null) id,
  ];
  return switch (result) {
    Parsed() => result,
    Unclear(:final suggestedTopicIds) => Unclear(
      suggestedTopicIds: known(suggestedTopicIds),
    ),
    Refused(:final reason, :final suggestedTopicIds) => Refused(
      reason: reason,
      suggestedTopicIds: known(suggestedTopicIds),
    ),
  };
}
