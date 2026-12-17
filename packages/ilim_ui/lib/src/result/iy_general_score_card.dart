import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_surface.dart';
import '../foundation/iy_glyph.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_result.dart';

/// "Genel puana ekleniyor": turun puanı genel ve haftalık puana aktarılır.
///
/// Yalnız sıralamaya giren turda kurulur. Aktarım [delay] sonrasında başlar;
/// "hareketi azalt" açıkken değerler anında son hâlindedir. Ekran okuyucu son
/// değerleri okur.
class IyGeneralScoreCard extends StatefulWidget {
  /// Kart.
  const IyGeneralScoreCard({
    required this.added,
    required this.previousTotal,
    required this.total,
    required this.previousWeek,
    required this.week,
    this.delay = Duration.zero,
    super.key,
  });

  /// Turun eklediği puan.
  final int added;

  /// Genel puanın önceki ve yeni değeri.
  final int previousTotal, total;

  /// Haftalık puanın önceki ve yeni değeri.
  final int previousWeek, week;

  /// Aktarımın başlama gecikmesi.
  final Duration delay;

  @override
  State<IyGeneralScoreCard> createState() => _IyGeneralScoreCardState();
}

class _IyGeneralScoreCardState extends State<IyGeneralScoreCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  double _start = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (IyVisualSettings.of(context).reduceMotion) {
      _started = true;
      _controller.value = 1;
      return;
    }
    if (_started) return;
    _started = true;
    final total = widget.delay + IyTheme.of(context).motion.transfer;
    _start = widget.delay.inMicroseconds / total.inMicroseconds;
    _controller
      ..duration = total
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _between(int from, int to) {
    final t = _controller.value >= 1
        ? 1.0
        : ((_controller.value - _start) / (1 - _start)).clamp(0.0, 1.0);
    return from + ((to - from) * t).round();
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final added = l10n.resultPointsValue(widget.added);
    return Semantics(
      container: true,
      label:
          '${l10n.resultAddingToGeneral}: $added. '
          '${l10n.resultGeneralScore}: ${l10n.resultScoreFromTo(l10n.scoreValue(widget.previousTotal), l10n.scoreValue(widget.total))}. '
          '${l10n.resultWeeklyScore}: ${l10n.resultScoreFromTo(l10n.scoreValue(widget.previousWeek), l10n.scoreValue(widget.week))}',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final total = l10n.scoreValue(
              _between(widget.previousTotal, widget.total),
            );
            final week = l10n.scoreValue(
              _between(widget.previousWeek, widget.week),
            );
            final before = l10n.scoreValue(widget.previousTotal);
            return iy.palette.isCam
                ? _cam(context, added, before, total, week)
                : _split(context, added, before, total, week);
          },
        ),
      ),
    );
  }

  TextStyle _label(IyTheme iy, {Color? color}) => iy.type.caption.copyWith(
    fontSize: IyDetail.screenSubtitleSize,
    fontWeight: FontWeight.w800,
    height: 1.3,
    color: color ?? iy.colors.textMuted,
  );

  TextStyle _number(IyTheme iy, double size, {Color? color}) =>
      (iy.palette == IyPalette.modern ? iy.type.display : iy.type.title)
          .copyWith(
            fontSize: size,
            height: 1.2,
            color: color ?? iy.colors.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          );

  Widget _pill(IyTheme iy, String added) {
    final c = iy.colors;
    final fill = switch (iy.palette) {
      IyPalette.oyun => c.warning,
      IyPalette.modern => c.surfaceSoft,
      _ => c.bgMid,
    };
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shape: StadiumBorder(
          side: iy.palette.isCam
              ? BorderSide(color: c.accent)
              : BorderSide.none,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.m,
          vertical: iy.spacing.xxs,
        ),
        child: Text(
          added,
          style: _number(
            iy,
            IyDetail.resultLineSize,
            color: iy.palette == IyPalette.modern ? c.accentStrong : c.text,
          ),
        ),
      ),
    );
  }

  /// Haftalık puan: tur haftaya girdiyse önceki → yeni akışı; girmediyse
  /// yalnız değer.
  Widget _weekFlow(IyTheme iy, String week, CrossAxisAlignment alignment) {
    final l10n = AppLocalizations.of(context);
    final big = Text(week, style: _number(iy, IyDetail.scoreBigSize));
    if (widget.previousWeek == widget.week) return big;
    return Wrap(
      alignment: alignment == CrossAxisAlignment.end
          ? WrapAlignment.end
          : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: iy.spacing.xs,
      children: [
        Text(
          l10n.scoreValue(widget.previousWeek),
          style: _number(
            iy,
            IyDetail.resultLineSize,
            color: iy.colors.textMuted,
          ),
        ),
        IyGlyphIcon(
          IyGlyph.arrowRight,
          size: IyDetail.statIconSize,
          color: iy.colors.textMuted,
        ),
        big,
      ],
    );
  }

  /// Cam: tek cam kartta önceki, "+puan" akışı ve yeni genel puan.
  Widget _cam(
    BuildContext context,
    String added,
    String before,
    String total,
    String week,
  ) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    return IySurface(
      padding: EdgeInsets.symmetric(
        horizontal: iy.spacing.l,
        vertical: iy.spacing.m,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.xs,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: iy.spacing.s,
            children: [
              Text(
                l10n.resultAddingToGeneral,
                style: _label(iy, color: c.text),
              ),
              Text(
                widget.previousWeek == widget.week
                    ? '${l10n.resultWeeklyScore} $week'
                    : '${l10n.resultWeeklyScore} '
                          '${l10n.scoreValue(widget.previousWeek)} → $week',
                style: _label(iy),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: iy.spacing.s,
            children: [
              Text(
                before,
                style: _number(
                  iy,
                  IyDetail.breakdownValueSize,
                  color: c.textMuted,
                ),
              ),
              _pill(iy, added),
              Text(
                total,
                style: _number(
                  iy,
                  IyDetail.scoreBigSize,
                  color: IyResultLook.of(iy.palette).bonusInk,
                ),
              ),
            ],
          ),
          Text(
            l10n.resultGeneralScore,
            textAlign: TextAlign.end,
            style: _label(iy),
          ),
        ],
      ),
    );
  }

  /// Oyun ve Modern: solda genel puan, sağda haftalık puan.
  Widget _split(
    BuildContext context,
    String added,
    String before,
    String total,
    String week,
  ) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final modern = iy.palette == IyPalette.modern;
    final general = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: iy.spacing.xxs,
      children: [
        Text(
          modern ? l10n.resultGeneralScore : l10n.resultAddingToGeneral,
          style: _label(iy),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: iy.spacing.xs,
          children: [
            Text(
              before,
              style: _number(iy, IyDetail.resultLineSize, color: c.textMuted),
            ),
            IyGlyphIcon(
              IyGlyph.arrowRight,
              size: IyDetail.statIconSize,
              color: c.textMuted,
            ),
            Text(total, style: _number(iy, IyDetail.scoreBigSize)),
            _pill(iy, added),
          ],
        ),
        if (modern) Text(l10n.resultAddingToGeneral, style: _label(iy)),
      ],
    );
    Widget weekly(CrossAxisAlignment alignment) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      spacing: iy.spacing.xxs,
      children: [
        Text(l10n.resultWeeklyScore, style: _label(iy)),
        _weekFlow(iy, week, alignment),
      ],
    );
    final large =
        MediaQuery.textScalerOf(context).scale(1) >
        IyDetail.breakdownRowMaxScale;
    final body = LayoutBuilder(
      builder: (context, constraints) =>
          large || constraints.maxWidth < IyDetail.scoreSplitMinWidth
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: iy.spacing.s,
              children: [general, weekly(CrossAxisAlignment.start)],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: iy.spacing.m,
              children: [
                Expanded(child: general),
                weekly(CrossAxisAlignment.end),
              ],
            ),
    );
    if (!modern) return body;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: c.border)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: iy.spacing.s),
        child: body,
      ),
    );
  }
}
