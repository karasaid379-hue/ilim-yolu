import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_pressable.dart';
import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_shell.dart';
import 'iy_box.dart';
import 'shell_text.dart';

/// [IyQuizReadyCard] varyantı.
enum IyQuizReadyVariant {
  /// Açılış: komut yazılmadı.
  empty,

  /// "Yarışman Hazır!": ayarlar özeti ve [Başla].
  ready,

  /// "Tekrar turun hazır!": yanlışlardan tur (sıralamaya girmez).
  review,

  /// Anlaşılamadı: örnek istekler.
  unclear,

  /// Reddedildi: dinî hüküm sorusu (fetva verilmez).
  refusedRuling,

  /// Reddedildi: bilgi sorusu (cevap verilmez, konu önerilir).
  refusedKnowledge,

  /// Kapsam dışı: yalnızca soru bankasından yarışma kurulur.
  outOfScope,
}

/// Hazır kartındaki satırın türü (etiketi ARB'den gelir).
enum IyQuizReadyRowKind {
  /// Konular.
  topics,

  /// Soru sayısı.
  count,

  /// Zorluk.
  difficulty,

  /// Mod.
  mode,
}

/// Hazır kartının bir satırı.
@immutable
class IyQuizReadyRow {
  /// Satır.
  const IyQuizReadyRow({
    required this.kind,
    required this.value,
    this.fromSavedSetting = false,
  });

  /// Satırın türü.
  final IyQuizReadyRowKind kind;

  /// Görünen değer (ör. "Namaz").
  final String value;

  /// Değer kullanıcının kayıtlı ayarından geldi ("kayıtlı ayar" etiketi).
  final bool fromSavedSetting;
}

/// Oyun'da maskot Nur'un konuşma balonunda söyleyeceği satır.
String iyNurSays(AppLocalizations l10n, IyQuizReadyVariant variant) =>
    switch (variant) {
      IyQuizReadyVariant.empty => l10n.nurSaysEmpty,
      IyQuizReadyVariant.ready => l10n.nurSaysReady,
      IyQuizReadyVariant.review => l10n.nurSaysReview,
      IyQuizReadyVariant.unclear => l10n.nurSaysUnclear,
      IyQuizReadyVariant.outOfScope => l10n.nurSaysOff,
      IyQuizReadyVariant.refusedRuling => l10n.nurSaysRuling,
      IyQuizReadyVariant.refusedKnowledge => l10n.nurSaysKnowledge,
    };

/// Akıllı Rehber kartı: hazır yarışma özeti, tekrar turu, anlaşılamadı, dinî
/// hüküm ya da bilgi sorusu reddi ve kapsam dışı.
///
/// Bu bileşen yalnızca sunumdur; komutu anlamak ve satırları üretmek A3'ün
/// işidir. Dil üç sesle yazılır: Oyun çocuk sesi, Cam "sen", Modern "siz".
/// Dinî hüküm reddinde yalnızca sabit metin ve yönlendirme gösterilir.
class IyQuizReadyCard extends StatelessWidget {
  /// Kart kurar.
  const IyQuizReadyCard({
    required this.variant,
    this.command,
    this.rows = const [],
    this.notes = const [],
    this.startLabel,
    this.onStart,
    this.onChange,
    this.onReport,
    this.reported = false,
    this.examples = const [],
    this.onExample,
    this.onDismiss,
    this.suggestionLabel,
    this.onSuggest,
    super.key,
  });

  /// Hangi varyant.
  final IyQuizReadyVariant variant;

  /// Kullanıcının yazdığı komut (alıntı olarak gösterilir).
  final String? command;

  /// [IyQuizReadyVariant.ready] ve [IyQuizReadyVariant.review] satırları.
  final List<IyQuizReadyRow> rows;

  /// Uyarı satırları (az soru, seviye, sıralamaya girmez).
  final List<String> notes;

  /// Başlat düğmesinin etiketi; verilmezse "Başla".
  final String? startLabel;

  /// [Başla] düğmesi.
  final VoidCallback? onStart;

  /// [Değiştir] düğmesi.
  final VoidCallback? onChange;

  /// "Yanlış anladı" bağlantısı; yalnızca çevrimiçi (yapay zekâ) anlamada
  /// verilir, `null` ise satır gizlidir.
  final VoidCallback? onReport;

  /// Bildirim alındı: bağlantı yerine teşekkür görünür.
  final bool reported;

  /// Anlaşılamadı kartındaki örnek istekler.
  final List<String> examples;

  /// Örnek isteğe dokunulunca.
  final ValueChanged<String>? onExample;

  /// Dinî hüküm reddindeki "Tamam" ("Anladım") düğmesi.
  final VoidCallback? onDismiss;

  /// Bilgi sorusu reddindeki konu önerisi düğmesinin etiketi.
  final String? suggestionLabel;

  /// Konu önerisi düğmesi.
  final VoidCallback? onSuggest;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final l10n = AppLocalizations.of(context);
    final voice = _Voice.of(iy.palette, l10n);
    final quote = command == null || command!.isEmpty
        ? null
        : Text(
            voice.quote(command!),
            style: iy.type.body.copyWith(
              color: iy.colors.textMuted,
              fontSize: s.quoteSize,
              fontWeight: FontWeight.values[s.quoteWeight.round() ~/ 100 - 1],
              height: 1.4,
            ),
          );
    final gap = SizedBox(height: s.panelGap);
    final body = switch (variant) {
      IyQuizReadyVariant.empty => _empty(context, voice),
      IyQuizReadyVariant.ready ||
      IyQuizReadyVariant.review => _quiz(context, voice),
      IyQuizReadyVariant.unclear ||
      IyQuizReadyVariant.outOfScope => _help(context, voice),
      IyQuizReadyVariant.refusedRuling => _ruling(context, voice),
      IyQuizReadyVariant.refusedKnowledge => _knowledge(context, voice),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (quote != null) ...[quote, gap],
        body,
      ],
    );
  }

  TextStyle _title(IyTheme iy, double size, double weight) =>
      iy.heading.copyWith(
        color: iy.colors.text,
        fontSize: size,
        fontWeight: FontWeight.values[weight.round() ~/ 100 - 1],
        height: 1.1,
        letterSpacing: iy.palette == IyPalette.modern ? -0.3 : null,
      );

  TextStyle _bodyStyle(IyTheme iy, {Color? color}) {
    final s = iy.shell;
    return iy.type.body.copyWith(
      color:
          color ??
          (iy.palette == IyPalette.oyun ? iy.colors.text : iy.colors.textMuted),
      fontSize: s.helpBodySize,
      fontWeight: FontWeight.values[s.helpBodyWeight.round() ~/ 100 - 1],
      height: s.helpBodyHeight,
    );
  }

  Widget _gap(IyTheme iy) => SizedBox(height: iy.shell.panelGap);

  /// Yardım kartlarında satırlar arası: Modern tuvalinde 10, diğerlerinde 8.
  Widget _stackGap(IyTheme iy) => SizedBox(
    height: iy.palette == IyPalette.modern
        ? IyDetail.readyStackGapModern
        : iy.spacing.s,
  );

  Widget _empty(BuildContext context, _Voice voice) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (voice.emptyTitle != null) ...[
          Text(
            voice.emptyTitle!,
            style: _title(iy, s.helpTitleSize, s.helpTitleWeight),
          ),
          SizedBox(height: iy.spacing.xs),
        ],
        Text(
          voice.emptyBody,
          style: _bodyStyle(iy)
              .copyWith(fontSize: iy.palette == IyPalette.oyun ? 15 : null),
        ),
      ],
    );
  }

  Widget _quiz(BuildContext context, _Voice voice) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final l10n = AppLocalizations.of(context);
    final review = variant == IyQuizReadyVariant.review;
    var title = review ? voice.reviewTitle : voice.readyTitle;
    if (iy.palette == IyPalette.oyun) title = trUpper(title);
    final titleRow = Row(
      children: [
        if (s.readyBadgeSize > 0) ...[
          IyBox(
            look: s.readyBadgeBox,
            minWidth: s.readyBadgeSize,
            minHeight: s.readyBadgeSize,
            alignment: Alignment.center,
            child: IyGlyphIcon(
              IyGlyph.check,
              size: s.readyBadgeSize / 2,
              color: s.readyBadgeIcon,
              strokeWidth: 2.6,
            ),
          ),
          SizedBox(width: s.sheetItemGap),
        ],
        Expanded(
          child: Text(
            title,
            style: _title(
              iy,
              review ? s.reviewTitleSize : s.readyTitleSize,
              s.readyTitleWeight,
            ),
          ),
        ),
      ],
    );

    // Metin büyüdükçe iki büyük düğme yan yana sığmaz: alt alta dizilir.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final startButton = _ReadyButton(
      label: startLabel ?? l10n.readyStart,
      look: s.readyStartBox,
      textColor: s.readyStartText,
      scrim: s.readyStartScrim,
      size: s.readyStartSize,
      weight: s.readyStartWeight,
      display: true,
      upper: iy.palette == IyPalette.oyun,
      onTap: onStart,
      leading: IyGlyphIcon(
        IyGlyph.play,
        size: iy.palette == IyPalette.modern
            ? IyDetail.readyPlaySizeModern
            : s.readyStartSize - 3,
        color: s.readyStartText,
      ),
      leadingGap: iy.palette == IyPalette.modern
          ? IyDetail.readyPlayGapModern
          : null,
    );
    final changeButton = _ReadyButton(
      label: l10n.readyChange,
      look: s.readyChangeBox,
      textColor: s.readyChangeText,
      size: s.readyChangeSize,
      weight: s.readyChangeWeight,
      onTap: onChange,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(header: true, child: titleRow),
        _gap(iy),
        _Rows(rows: rows, shell: s),
        for (final note in notes) ...[_gap(iy), _Note(text: note)],
        _gap(iy),
        if (stacked) ...[
          startButton,
          SizedBox(height: s.sheetItemGap),
          changeButton,
        ] else
          Row(
            children: [
              Expanded(flex: 16, child: startButton),
              SizedBox(width: s.sheetItemGap),
              Expanded(flex: 10, child: changeButton),
            ],
          ),
        if (reported) ...[
          SizedBox(height: iy.spacing.xs),
          Center(
            child: Semantics(
              liveRegion: true,
              child: Text(
                voice.thanks,
                textAlign: TextAlign.center,
                style: _small(iy, s.thanksText),
              ),
            ),
          ),
        ] else if (onReport != null) ...[
          SizedBox(height: iy.spacing.xs),
          _Report(onReport: onReport!, voice: voice),
        ],
      ],
    );
  }

  Widget _help(BuildContext context, _Voice voice) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final off = variant == IyQuizReadyVariant.outOfScope;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            off ? voice.offTitle : AppLocalizations.of(context).unclearTitle,
            style: _title(iy, s.helpTitleSize, s.helpTitleWeight),
          ),
        ),
        if (off) ...[_stackGap(iy), Text(voice.offBody, style: _bodyStyle(iy))],
        _stackGap(iy),
        Text(voice.tryHeader, style: _bodyStyle(iy)),
        for (final example in examples) ...[
          _stackGap(iy),
          _TryButton(
            text: example,
            onTap: onExample == null ? null : () => onExample!(example),
          ),
        ],
      ],
    );
  }

  Widget _ruling(BuildContext context, _Voice voice) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final titleStyle = _title(iy, s.helpTitleSize, s.helpTitleWeight);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Row(
            children: [
              if (s.rulingIconSize > 0) ...[
                IyBox(
                  look: s.rulingIconBox,
                  minWidth: s.rulingIconSize,
                  minHeight: s.rulingIconSize,
                  alignment: Alignment.center,
                  child: IyGlyphIcon(
                    iy.palette == IyPalette.modern
                        ? IyGlyph.infoMark
                        : IyGlyph.info,
                    size: iy.palette == IyPalette.modern
                        ? IyDetail.rulingGlyphSizeModern
                        : s.rulingIconSize / 2,
                    color: s.rulingIconColor,
                    strokeWidth: iy.palette == IyPalette.modern
                        ? IyDetail.rulingGlyphStrokeModern
                        : 2,
                  ),
                ),
                SizedBox(width: s.sheetItemGap),
              ],
              Expanded(child: Text(voice.rulingTitle, style: titleStyle)),
            ],
          ),
        ),
        _stackGap(iy),
        Text(voice.rulingBody, style: _bodyStyle(iy)),
        _stackGap(iy),
        _ReadyButton(
          label: voice.rulingOk,
          look: s.triesBox,
          textColor: iy.colors.text,
          size: s.readyChangeSize,
          weight: s.readyChangeWeight,
          onTap: onDismiss,
          height: iy.palette == IyPalette.modern
              ? IyDetail.readyOkHeightModern
              : null,
          radius: iy.palette == IyPalette.modern
              ? IyDetail.readyOkRadiusModern
              : null,
        ),
      ],
    );
  }

  Widget _knowledge(BuildContext context, _Voice voice) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            voice.knowledgeTitle,
            style: _title(iy, s.helpTitleSize, s.helpTitleWeight),
          ),
        ),
        _stackGap(iy),
        Text(voice.knowledgeBody, style: _bodyStyle(iy)),
        _stackGap(iy),
        _ReadyButton(
          label: suggestionLabel ?? '',
          look: s.readyStartBox,
          textColor: s.readyStartText,
          scrim: s.readyStartScrim,
          size: s.readyChangeSize,
          weight: s.readyChangeWeight,
          onTap: onSuggest,
          height: iy.palette == IyPalette.modern
              ? IyDetail.readySuggestHeightModern
              : null,
          radius: iy.palette == IyPalette.modern
              ? IyDetail.readyOkRadiusModern
              : null,
        ),
      ],
    );
  }
}

TextStyle _small(IyTheme iy, Color color) => iy.type.body.copyWith(
  color: color,
  fontSize: iy.shell.reportSize,
  fontWeight: FontWeight.values[iy.shell.reportWeight.round() ~/ 100 - 1],
  height: 1.3,
);

/// Üç sesin (çocuk, "sen", "siz") sabit metinleri.
class _Voice {
  const _Voice({
    required this.quote,
    required this.emptyTitle,
    required this.emptyBody,
    required this.readyTitle,
    required this.reviewTitle,
    required this.thanks,
    required this.tryHeader,
    required this.offTitle,
    required this.offBody,
    required this.rulingTitle,
    required this.rulingBody,
    required this.rulingOk,
    required this.knowledgeTitle,
    required this.knowledgeBody,
  });

  factory _Voice.of(IyPalette palette, AppLocalizations l) => switch (palette) {
    IyPalette.oyun => _Voice(
      quote: (t) => l.commandQuote(t),
      emptyTitle: null,
      emptyBody: l.emptyBodyChild,
      readyTitle: l.readyTitle,
      reviewTitle: l.reviewTitle,
      thanks: l.reportThanks,
      tryHeader: l.tryHeader,
      offTitle: l.offTitle,
      offBody: l.offBodyChild,
      rulingTitle: l.rulingTitle,
      rulingBody: l.rulingBodyChild,
      rulingOk: l.rulingOkChild,
      knowledgeTitle: l.knowledgeTitleChild,
      knowledgeBody: l.knowledgeBodyChild,
    ),
    IyPalette.camNight || IyPalette.camDay => _Voice(
      quote: (t) => l.commandQuote(t),
      emptyTitle: l.emptyTitle,
      emptyBody: l.emptyBody,
      readyTitle: l.readyTitle,
      reviewTitle: l.reviewTitle,
      thanks: l.reportThanks,
      tryHeader: l.tryHeader,
      offTitle: l.offTitle,
      offBody: l.offBody,
      rulingTitle: l.rulingTitle,
      rulingBody: l.rulingBody,
      rulingOk: l.rulingOk,
      knowledgeTitle: l.knowledgeTitle,
      knowledgeBody: l.knowledgeBody,
    ),
    IyPalette.modern => _Voice(
      quote: (t) => l.commandQuoteFormal(t),
      emptyTitle: l.emptyTitleFormal,
      emptyBody: l.emptyBodyFormal,
      readyTitle: l.readyTitleFormal,
      reviewTitle: l.reviewTitleFormal,
      thanks: l.reportThanksFormal,
      tryHeader: l.tryHeaderFormal,
      offTitle: l.offTitleFormal,
      offBody: l.offBodyFormal,
      rulingTitle: l.rulingTitle,
      rulingBody: l.rulingBodyFormal,
      rulingOk: l.rulingOk,
      knowledgeTitle: l.knowledgeTitle,
      knowledgeBody: l.knowledgeBodyFormal,
    ),
  };

  final String Function(String) quote;
  final String? emptyTitle;
  final String emptyBody;
  final String readyTitle, reviewTitle;
  final String thanks;
  final String tryHeader;
  final String offTitle, offBody;
  final String rulingTitle, rulingBody, rulingOk;
  final String knowledgeTitle, knowledgeBody;
}

class _Rows extends StatelessWidget {
  const _Rows({required this.rows, required this.shell});

  final List<IyQuizReadyRow> rows;
  final IyShellLook shell;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    String label(IyQuizReadyRowKind k) => switch (k) {
      IyQuizReadyRowKind.topics => l10n.readyRowTopics,
      IyQuizReadyRowKind.count => l10n.readyRowCount,
      IyQuizReadyRowKind.difficulty => l10n.readyRowDifficulty,
      IyQuizReadyRowKind.mode => l10n.readyRowMode,
    };
    final labelStyle = iy.type.body.copyWith(
      color: shell.rowsLabelText,
      fontSize: shell.rowsLabelSize,
      fontWeight: FontWeight.values[shell.rowsLabelWeight.round() ~/ 100 - 1],
      height: 1.2,
    );
    final valueStyle = iy.type.body.copyWith(
      color: iy.colors.text,
      fontSize: shell.rowsValueSize,
      fontWeight: FontWeight.values[shell.rowsValueWeight.round() ~/ 100 - 1],
      height: 1.25,
    );
    return IyBox(
      look: shell.rowsBox,
      padding: EdgeInsets.symmetric(
        horizontal: shell.rowsPadH,
        vertical: shell.rowsPadV,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < rows.length; i++)
            MergeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: i < rows.length - 1
                      ? Border(
                          bottom: BorderSide(
                            color: shell.rowsDivider,
                            width: shell.rowsDividerWidth,
                          ),
                        )
                      : null,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: shell.rowsRowPadV),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: shell.rowsRowMinHeight,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(label(rows[i].kind), style: labelStyle),
                        SizedBox(width: shell.rowGap),
                        Expanded(
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: iy.spacing.xs,
                            runSpacing: iy.spacing.xxs,
                            children: [
                              if (rows[i].fromSavedSetting)
                                _SavedBadge(shell: shell),
                              Text(
                                rows[i].value,
                                style: valueStyle,
                                textAlign: TextAlign.end,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SavedBadge extends StatelessWidget {
  const _SavedBadge({required this.shell});

  final IyShellLook shell;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: shell.savedFill,
        borderRadius: BorderRadius.circular(iy.radii.chip),
        border: shell.savedBorder.a > 0
            ? Border.all(color: shell.savedBorder)
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: shell.savedPadH,
          vertical: shell.savedPadV,
        ),
        child: Text(
          l10n.savedSetting,
          style: iy.type.body.copyWith(
            color: shell.savedText,
            fontSize: shell.savedSize,
            fontWeight: FontWeight.values[shell.savedWeight.round() ~/ 100 - 1],
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: s.noteFill,
        borderRadius: BorderRadius.circular(s.noteRadius),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: s.notePadH,
          vertical: s.notePadV,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: s.noteIconTop),
              child: IyGlyphIcon(
                IyGlyph.alert,
                size: s.noteIconSize,
                color: s.noteIcon,
                strokeWidth: iy.palette == IyPalette.oyun
                    ? IyDetail.noteIconStrokeOyun
                    : IyDetail.noteIconStroke,
              ),
            ),
            SizedBox(width: s.noteGap),
            Expanded(
              child: Text(
                text,
                style: iy.type.body.copyWith(
                  color: s.noteText,
                  fontSize: s.noteSize,
                  fontWeight:
                      FontWeight.values[s.noteWeight.round() ~/ 100 - 1],
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.onReport, required this.voice});

  final VoidCallback onReport;
  final _Voice voice;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final l10n = AppLocalizations.of(context);
    // Tek ARB metni, bağlantının yerini tutan işaretçiden ikiye bölünür;
    // sözcük sırası dile göre kalır, "·" ayracı koda girmez.
    const marker = '\uFFFC';
    final parts = l10n.aiUnderstoodLine(marker).split(marker);
    final before = parts.first.trim();
    final after = parts.length > 1 ? parts.last.trim() : '';
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: iy.spacing.xxs,
      children: [
        if (before.isNotEmpty)
          Text(before, style: _small(iy, iy.colors.textMuted)),
        IyPressable(
          onPressed: onReport,
          semanticLabel: l10n.aiMisunderstood,
          builder: (context, state) => ConstrainedBox(
            constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
            child: Center(
              widthFactor: 1,
              child: Text(
                l10n.aiMisunderstood,
                style: _small(iy, s.reportLink).copyWith(
                  decoration: TextDecoration.underline,
                  decorationColor: s.reportLink,
                  fontWeight: iy.palette == IyPalette.oyun
                      ? FontWeight.w900
                      : FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        if (after.isNotEmpty)
          Text(after, style: _small(iy, iy.colors.textMuted)),
      ],
    );
  }
}

class _TryButton extends StatelessWidget {
  const _TryButton({required this.text, required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final l10n = AppLocalizations.of(context);
    final shown = l10n.tryExample(text);
    return IyPressable(
      onPressed: onTap,
      semanticLabel: shown,
      focusRadius: s.triesBox.borderRadius,
      builder: (context, state) => IyBox(
        look: s.triesBox,
        pressed: state.pressed,
        minHeight: s.triesMinHeight,
        padding: EdgeInsets.symmetric(horizontal: s.chipPadH),
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          shown,
          style: iy.type.body.copyWith(
            color: iy.colors.text,
            fontSize: s.triesSize,
            fontWeight: FontWeight.values[s.triesWeight.round() ~/ 100 - 1],
            height: 1.25,
          ),
        ),
      ),
    );
  }
}

/// Kartın büyük düğmesi: Oyun'da 3B, Cam'da cam, Modern'de dolu ya da çizgili.
class _ReadyButton extends StatelessWidget {
  const _ReadyButton({
    required this.label,
    required this.look,
    required this.textColor,
    required this.size,
    required this.weight,
    required this.onTap,
    this.leading,
    this.scrim = Colors.transparent,
    this.display = false,
    this.upper = false,
    this.height,
    this.radius,
    this.leadingGap,
  });

  final String label;
  final IyBoxLook look;
  final Color textColor;
  final double size;
  final double weight;
  final VoidCallback? onTap;
  final Widget? leading;
  final Color scrim;
  final bool display;
  final bool upper;

  /// Verilirse `readyButtonHeight` yerine kullanılan yükseklik.
  final double? height;

  /// Verilirse görünümün köşe yarıçapı yerine kullanılan değer.
  final double? radius;

  /// Önde simge varsa simge ile etiket arası.
  final double? leadingGap;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final style = (display ? iy.heading : iy.type.body).copyWith(
      color: textColor,
      fontSize: size,
      fontWeight: FontWeight.values[weight.round() ~/ 100 - 1],
      height: 1.15,
    );
    final enabled = onTap != null;
    final shape = radius == null ? look : look.withRadius(radius!);
    return IyPressable(
      onPressed: onTap,
      semanticLabel: label,
      focusRadius: shape.borderRadius,
      builder: (context, state) => Opacity(
        opacity: enabled ? 1 : iy.components.dimOpacity,
        child: IyBox(
          look: shape,
          pressed: state.pressed,
          minHeight: height ?? s.readyButtonHeight,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              if (scrim.a > 0)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scrim,
                      borderRadius: shape.borderRadius,
                    ),
                  ),
                ),
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: s.chipPadH),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (leading != null) ...[
                        leading!,
                        SizedBox(width: leadingGap ?? iy.spacing.xs),
                      ],
                      Flexible(
                        child: Text(
                          upper ? trUpper(label) : label,
                          style: style,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
