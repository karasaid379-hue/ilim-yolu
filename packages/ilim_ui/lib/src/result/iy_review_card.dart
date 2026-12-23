import 'package:material_ui/material_ui.dart';

import '../components/iy_button.dart';
import '../components/iy_surface.dart';
import '../foundation/iy_arabic.dart';
import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_result.dart';
import 'iy_result_layout.dart';
import 'iy_screen_title.dart';

/// Yanlış incelemede bir soru: sıra numarası, soru, verilen cevap (yanlış ya
/// da süre doldu), doğru cevap, açıklama ve kaynak satırları. Kutu değildir;
/// sorular [IyReviewLayout]'ta çizgiyle ayrılır.
///
/// Doğru ve yanlış renkle birlikte simge ve metinle verilir; hiçbir metin
/// kırpılmaz. Konu etiketi yalnız Oyun'da yazılır (tuval).
class IyReviewCard extends StatelessWidget {
  /// Soru. [timedOut] ise verilen cevap "süre doldu" görünümündedir.
  const IyReviewCard({
    required this.number,
    required this.tag,
    required this.question,
    required this.yourAnswer,
    required this.correctAnswer,
    required this.explanation,
    this.timedOut = false,
    this.sources = const [],
    super.key,
  });

  /// Listedeki sıra (1'den).
  final int number;

  /// "Konu · Zorluk".
  final String tag;

  /// Soru metni.
  final String question;

  /// "Senin cevabın: …" ya da "Cevap verilmedi".
  final String yourAnswer;

  /// "Doğru cevap: …".
  final String correctAnswer;

  /// "Neden?" metni.
  final String explanation;

  /// Süre mi doldu.
  final bool timedOut;

  /// Kaynak ve künye satırları.
  final List<String> sources;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final modern = palette == IyPalette.modern;
    final oyun = palette == IyPalette.oyun;
    final look = IyResultLook.of(palette);

    // Cevap şeridi: renk + simge + metin; dolgulu, çerçeveli, metin ≥4.5:1.
    Widget answer(
      IyReviewDot dot,
      IyReviewBand band,
      IyGlyph glyph,
      String text,
    ) => DecoratedBox(
      decoration: BoxDecoration(
        color: band.fill,
        border: Border.all(color: band.edge, width: 1.5),
        borderRadius: BorderRadius.circular(iy.radii.tile),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: IyDetail.reviewBandMinHeight,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: iy.spacing.m,
            vertical: iy.spacing.s,
          ),
          child: Row(
            spacing: iy.spacing.m,
            children: [
              Container(
                width: IyDetail.reviewDotSize,
                height: IyDetail.reviewDotSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dot.fill,
                  border: Border.all(color: dot.border),
                ),
                child: IyGlyphIcon(
                  glyph,
                  size: IyDetail.statIconSize + 2,
                  color: dot.ink,
                  strokeWidth: 3,
                ),
              ),
              Expanded(
                child: Text(
                  text,
                  textDirection: iyTextDirection(text),
                  style: iyWithArabic(
                    iy.type.body.copyWith(
                      fontSize: IyDetail.resultLineSize,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                      color: band.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final note = iy.type.caption.copyWith(color: c.textMuted, height: 1.4);
    final questionText = Semantics(
      header: true,
      child: Text(
        question,
        textDirection: iyTextDirection(question),
        style: iyWithArabic(
          (modern ? iy.type.body : iy.type.question).copyWith(
            fontSize: IyDetail.reviewQuestionSize + 1,
            fontWeight: FontWeight.w800,
            height: 1.35,
            color: c.text,
          ),
        ),
      ),
    );
    final tagText = Text(
      tag,
      semanticsLabel: tag.replaceAll(' · ', ', '),
      style: note.copyWith(fontWeight: FontWeight.w800),
    );
    final digit = Text(
      '$number',
      style: (modern ? iy.type.display : iy.type.title).copyWith(
        fontSize: modern
            ? IyDetail.reviewNumberSizeModern
            : IyDetail.reviewNumberSize + 3,
        height: 1,
        color: modern
            ? c.accent
            : oyun
            ? look.lateDot.ink
            : c.onAccent,
      ),
    );

    final explanationPanel = IySurface(
      kind: IySurfaceKind.soft,
      radius: BorderRadius.circular(iy.radii.tile),
      padding: EdgeInsets.all(iy.spacing.m),
      child: Text(
        explanation,
        textDirection: iyTextDirection(explanation),
        style: iyWithArabic(
          iy.type.body.copyWith(
            fontSize: IyDetail.resultLineSize,
            height: 1.55,
            color: c.text,
          ),
        ),
      ),
    );
    final sourceRows = sources.isEmpty
        ? null
        : Padding(
            padding: EdgeInsets.symmetric(horizontal: iy.spacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: iy.spacing.xs,
              children: [
                for (final source in sources)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: iy.spacing.s,
                    children: [
                      IyGlyphIcon(
                        IyGlyph.book,
                        size: IyDetail.resultIconSize,
                        color: c.textMuted,
                      ),
                      Expanded(
                        child: Text(
                          source,
                          semanticsLabel: source.replaceAll(' · ', ', '),
                          style: note,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );

    final body = [
      answer(
        timedOut ? look.lateDot : look.wrongDot,
        timedOut ? look.lateBand : look.wrongBand,
        timedOut ? IyGlyph.clockSimple : IyGlyph.close,
        yourAnswer,
      ),
      answer(look.correctDot, look.correctBand, IyGlyph.check, correctAnswer),
      explanationPanel,
      ?sourceRows,
    ];

    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.xxs,
      children: [tagText, questionText],
    );
    if (modern) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: iy.spacing.xl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: iy.spacing.s,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: IyDetail.reviewDotSize,
              ),
              child: digit,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: iy.spacing.s,
                children: [head, ...body],
              ),
            ),
          ],
        ),
      );
    }

    final badge = Container(
      constraints: const BoxConstraints(
        minWidth: IyDetail.reviewBadgeSize,
        minHeight: IyDetail.reviewBadgeSize,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: oyun ? look.lateDot.fill : c.accent,
        shape: BoxShape.circle,
      ),
      child: digit,
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: iy.spacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.s,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: iy.spacing.m,
            children: [
              badge,
              Expanded(child: head),
            ],
          ),
          ...body,
        ],
      ),
    );
  }
}

/// İnceleme ekranının düzeni: başlık (kurulum yalnız Cam'da), çizgiyle
/// ayrılmış sorular ve altta eylem. Oyun'da sorular alta yaslı beyaz
/// yapraktadır. Sorular yoksa boş durum gösterilir, eylem altta durur.
class IyReviewLayout extends StatelessWidget {
  /// Düzen. [actionLabel] yoksa düğme gösterilmez.
  const IyReviewLayout({
    required this.title,
    required this.setup,
    required this.leading,
    required this.items,
    required this.empty,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// Başlık.
  final String title;

  /// "Karışık · Orta · 10 soru".
  final String setup;

  /// Geri düğmesi.
  final Widget leading;

  /// Sorular; boşsa [empty] gösterilir.
  final List<Widget> items;

  /// Boş durum.
  final Widget empty;

  /// Alttaki düğmenin etiketi.
  final String? actionLabel;

  /// Alttaki düğmenin eylemi.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final header = IyScreenTitle(
      title: title,
      subtitle: palette.isCam ? setup : null,
      leading: leading,
    );
    final label = actionLabel;
    final action = label == null
        ? null
        : IyButton(
            label: label,
            onPressed: onAction,
            size: IyButtonSize.medium,
            leading: items.isNotEmpty && palette.isCam
                ? IyGlyphIcon(
                    IyGlyph.refresh,
                    size: IyDetail.resultIconSize,
                    color: palette == IyPalette.modern ? c.onAccent : c.text,
                    strokeWidth: 2.2,
                  )
                : null,
            // Cam'da boş durumun "Ana sayfaya dön"ü soluk camdır.
            variant: items.isEmpty && palette.isCam
                ? IyButtonVariant.secondary
                : IyButtonVariant.primary,
          );
    if (items.isEmpty) {
      return IyPinnedActions(
        header: header,
        actions: action,
        children: [empty],
      );
    }
    final oyun = palette == IyPalette.oyun;
    // Cam'da her soru kendi camında durur; Oyun ve Modern'de kalın çizgi
    // sorular arasını net ayırır.
    final list = [
      for (final (i, item) in items.indexed)
        if (palette.isCam)
          IySurface(
            padding: EdgeInsets.symmetric(horizontal: iy.spacing.m),
            child: item,
          )
        else
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (i > 0)
                Divider(
                  height: oyun ? 6 : 2,
                  thickness: oyun ? 6 : 2,
                  color: oyun ? c.surfaceSoft : c.border,
                ),
              item,
            ],
          ),
    ];
    return IyPinnedActions(
      header: header,
      actions: action,
      sheet: oyun,
      topRule: palette == IyPalette.modern,
      // 50 soruluk turda 50 kart olabilir; yalnızca görünenler kurulur.
      lazySpacing: palette.isCam ? iy.spacing.m : 0,
      children: list,
    );
  }
}
