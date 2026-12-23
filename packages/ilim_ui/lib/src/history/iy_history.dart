/// Geçmiş ve rozet koleksiyonu parçaları (`A5-*-Gecmis/Rozetler.dc.html`).
library;

import 'package:material_ui/material_ui.dart';

import '../components/iy_pressable.dart';
import '../components/iy_surface.dart';
import '../foundation/iy_glyph.dart';
import '../result/iy_medal.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';

/// Gün başlığındaki tarih parçaları.
typedef IyHistoryDate = ({String full, String day, String month, String year});

bool _large(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > IyDetail.pinnedActionsMaxScale;

/// Puan vurgusunun yazı rengi: koyu zeminde açık, açık zeminde koyu aksan.
/// Oyun'da beyaz kart üstündeki aksan düşük karşıtlıkta kalacağından puan
/// aksan dolgulu hapta yazılır ([IyHistoryRow]).
Color _scoreInk(
  IyPalette palette,
  Color accent,
  Color accentStrong,
  Color text,
) => switch (palette) {
  IyPalette.camNight => accent,
  IyPalette.camDay || IyPalette.modern => accentStrong,
  IyPalette.oyun => text,
};

/// Zaman çizgisinde bir gün: Cam ve Oyun'da tarih üstte, satırlar çizginin
/// yanında; Modern'de büyük gün sayısı soldaki sütundadır.
class IyHistoryDay extends StatelessWidget {
  /// Gün.
  const IyHistoryDay({required this.date, required this.rows, super.key});

  /// Tarih.
  final IyHistoryDate date;

  /// Turlar ([IyHistoryRow]).
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final lined = DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: c.accentStrong,
            width: IyDetail.historyLineWidth,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: iy.spacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    );
    if (iy.palette == IyPalette.modern && !_large(context)) {
      return DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.text, width: 1.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: iy.spacing.s,
          children: [
            SizedBox(
              width: 2 * iy.spacing.xxl,
              child: Semantics(
                header: true,
                label: date.full,
                excludeSemantics: true,
                child: Padding(
                  padding: EdgeInsets.only(top: iy.spacing.s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        date.day,
                        style: iy.type.display.copyWith(color: c.text),
                      ),
                      Text(
                        date.month,
                        style: iy.type.caption.copyWith(color: c.text),
                      ),
                      Text(
                        date.year,
                        style: iy.type.caption.copyWith(color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: lined),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.xxs,
      children: [
        Semantics(
          header: true,
          child: Padding(
            padding: EdgeInsets.only(top: iy.spacing.m, bottom: iy.spacing.xs),
            child: Row(
              spacing: iy.spacing.s,
              children: [
                Text(
                  date.full,
                  style: iy.type.label.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Expanded(
                  child: Divider(height: 2, thickness: 2, color: c.border),
                ),
              ],
            ),
          ),
        ),
        lined,
      ],
    );
  }
}

/// Geçmişte bir tur: kurulum, sonuç, "Sıralamaya girmez" ve puan.
class IyHistoryRow extends StatelessWidget {
  /// Satır.
  const IyHistoryRow({
    required this.setup,
    required this.result,
    required this.score,
    required this.unit,
    required this.semanticLabel,
    required this.onPressed,
    this.tag,
    super.key,
  });

  /// "Karışık · Orta · 10 soru".
  final String setup;

  /// "10 sorudan 8 doğru".
  final String result;

  /// Puan.
  final String score;

  /// "puan".
  final String unit;

  /// Ekran okuyucu etiketi.
  final String semanticLabel;

  /// Dokununca.
  final VoidCallback onPressed;

  /// "Sıralamaya girmez".
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final muted = iy.type.caption.copyWith(color: c.textMuted);
    final tag = this.tag;
    final oyun = palette == IyPalette.oyun;
    final scoreStyle = iy.type.title.copyWith(
      color: oyun
          ? c.onAccent
          : _scoreInk(palette, c.accent, c.accentStrong, c.text),
      fontWeight: FontWeight.w900,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final scoreText = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: oyun
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.end,
      children: [
        Text(score, style: scoreStyle),
        Text(unit, style: oyun ? muted.copyWith(color: c.onAccent) : muted),
      ],
    );
    final content = Row(
      spacing: iy.spacing.s,
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: iy.spacing.xxs,
            children: [
              Text(
                setup,
                style: iy.type.label.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                result,
                style: iy.type.body.copyWith(color: c.text, height: 1.3),
              ),
              if (tag != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surfaceSoft,
                    border: Border.all(color: c.textMuted),
                    borderRadius: BorderRadius.circular(iy.radii.tile),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: iy.spacing.s,
                      vertical: iy.spacing.xxs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: iy.spacing.xxs,
                      children: [
                        IyGlyphIcon(
                          IyGlyph.infoMark,
                          size: IyDetail.profileSmallGlyphSize,
                          color: c.text,
                        ),
                        Flexible(
                          child: Text(
                            tag,
                            style: muted.copyWith(
                              color: c.text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (oyun)
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.accent,
              borderRadius: BorderRadius.circular(iy.radii.tile),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: iy.spacing.m,
                vertical: iy.spacing.xs,
              ),
              child: scoreText,
            ),
          )
        else
          scoreText,
      ],
    );
    return IyPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      focusRadius: BorderRadius.circular(iy.radii.tile),
      builder: (context, state) => Stack(
        clipBehavior: Clip.none,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
            child: palette.isCam
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: iy.spacing.xxs),
                    child: IySurface(
                      kind: IySurfaceKind.soft,
                      radius: BorderRadius.circular(iy.radii.tile),
                      padding: EdgeInsets.symmetric(
                        horizontal: iy.spacing.m,
                        vertical: iy.spacing.s,
                      ),
                      child: content,
                    ),
                  )
                : Padding(
                    padding: EdgeInsets.symmetric(vertical: iy.spacing.s),
                    child: content,
                  ),
          ),
          // Zaman çizgisindeki durak.
          PositionedDirectional(
            start:
                -(iy.spacing.m +
                    IyDetail.historyLineWidth / 2 +
                    IyDetail.historyDotSize / 2),
            top: 0,
            bottom: 0,
            child: Center(
              child: Container(
                width: IyDetail.historyDotSize,
                height: IyDetail.historyDotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accentStrong,
                  border: Border.all(color: c.text, width: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// İki sütunlu ızgara; büyük metinde tek sütun.
class IyTwoColumns extends StatelessWidget {
  /// Izgara.
  const IyTwoColumns({required this.children, super.key});

  /// Hücreler.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final single = _large(context);
    final step = single ? 1 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i += step)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i + step < children.length
                  ? Border(bottom: BorderSide(color: iy.colors.border))
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: iy.spacing.m,
              children: [
                Expanded(child: children[i]),
                if (!single)
                  Expanded(
                    child: i + 1 < children.length
                        ? children[i + 1]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Koleksiyonda bir rozet: madalya, ad, açıklama ve kazanılma tarihi ya da
/// "Kilitli".
class IyBadgeCard extends StatelessWidget {
  /// Hücre.
  const IyBadgeCard({
    required this.icon,
    required this.name,
    required this.description,
    required this.status,
    required this.earned,
    super.key,
  });

  /// Madalya simgesi.
  final IyMedalIcon icon;

  /// Ad.
  final String name;

  /// Koşul.
  final String description;

  /// "Kazanılma tarihi: ..." ya da "Kilitli".
  final String status;

  /// Kazanıldı mı.
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: iy.spacing.m),
        child: Column(
          spacing: iy.spacing.xxs,
          children: [
            IyMedal(icon: icon, size: 2 * iy.spacing.minTarget, earned: earned),
            Text(
              name,
              textAlign: TextAlign.center,
              style: iy.type.label.copyWith(color: c.text),
            ),
            Text(
              description,
              textAlign: TextAlign.center,
              style: iy.type.caption.copyWith(color: c.textMuted),
            ),
            Text(
              status,
              textAlign: TextAlign.center,
              style: iy.type.caption.copyWith(
                color: earned ? c.text : c.textMuted,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
