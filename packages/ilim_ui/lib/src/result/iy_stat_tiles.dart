import 'package:material_ui/material_ui.dart';

import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_result.dart';

/// İstatistiğin türü: Cam'da simgeyi, Oyun'da nokta rengini seçer. Renk tek
/// başına bilgi taşımaz: etiket her zaman yazılıdır.
enum IyStatTone {
  /// Doğru.
  correct,

  /// Yanlış.
  wrong,

  /// Süre doldu.
  late,

  /// En uzun seri.
  streak,

  /// Ortalama süre.
  time,
}

/// Bir istatistik.
@immutable
final class IyStat {
  /// İstatistik.
  const IyStat({required this.value, required this.label, required this.tone});

  /// Değer.
  final String value;

  /// Etiket.
  final String label;

  /// Tür.
  final IyStatTone tone;
}

/// Kutusuz istatistik şeridi. Cam: simgeli, ince çizgiyle ayrılmış hücreler.
/// Oyun: renk noktalı sütunlar. Modern: serif sayılar; yanlış ve süre doldu
/// tek hücrede ("1 · 1"). Dar alanda ve büyük metinde alt satıra sarar.
class IyStatStrip extends StatelessWidget {
  /// Şerit.
  const IyStatStrip({required this.stats, super.key});

  /// İstatistikler, sırayla.
  final List<IyStat> stats;

  /// Modern'de yanlışın hemen ardından gelen süre dolması birleştirilir.
  static List<IyStat> _merged(List<IyStat> stats) {
    final result = <IyStat>[];
    for (final stat in stats) {
      final previous = result.isEmpty ? null : result.last;
      if (stat.tone == IyStatTone.late && previous?.tone == IyStatTone.wrong) {
        result.last = IyStat(
          value: '${previous!.value} · ${stat.value}',
          label: '${previous.label} · ${stat.label}',
          tone: IyStatTone.wrong,
        );
      } else {
        result.add(stat);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final modern = palette == IyPalette.modern;
    final look = IyResultLook.of(palette);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final shown = modern ? _merged(stats) : stats;

    (IyGlyph, Color) mark(IyStatTone tone) => switch (tone) {
      IyStatTone.correct => (IyGlyph.check, look.correctMark),
      IyStatTone.wrong => (IyGlyph.close, look.wrongMark),
      IyStatTone.late => (IyGlyph.clockSimple, look.lateMark),
      IyStatTone.streak => (IyGlyph.flame, look.streakMark),
      IyStatTone.time => (IyGlyph.clock, look.timeMark),
    };

    Widget cell(IyStat stat) {
      final (glyph, color) = mark(stat.tone);
      return Semantics(
        container: true,
        label: '${stat.label}: ${stat.value}'.replaceAll(' · ', ', '),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: iy.spacing.xs,
                  children: [
                    if (palette.isCam)
                      IyGlyphIcon(
                        glyph,
                        size: IyDetail.statIconSize,
                        color: color,
                        strokeWidth: 2.6,
                      ),
                    if (palette == IyPalette.oyun)
                      SizedBox.square(
                        dimension: IyDetail.resultDotSize,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color,
                          ),
                        ),
                      ),
                    Text(
                      stat.value,
                      style: (modern ? iy.type.display : iy.type.title)
                          .copyWith(
                            fontSize: modern
                                ? IyDetail.statValueSizeModern
                                : IyDetail.statValueSize,
                            height: 1.2,
                            color: c.text,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                stat.label,
                textAlign: TextAlign.center,
                style: iy.type.caption.copyWith(
                  fontSize: IyDetail.breakdownLabelSize,
                  color: c.textMuted,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Satıra sığan hücre sayısı metin ölçeğiyle azalır.
        final fit = (constraints.maxWidth / (IyDetail.statCellMinWidth * scale))
            .floor();
        final columns = fit.clamp(1, shown.length);
        Widget boxed(IyStat stat, {required bool line}) => DecoratedBox(
          decoration: BoxDecoration(
            border: line ? Border(left: BorderSide(color: c.border)) : null,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: iy.spacing.xxs),
            child: cell(stat),
          ),
        );
        final strip = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.s,
          children: [
            for (var start = 0; start < shown.length; start += columns)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = start; i < start + columns; i++)
                    Expanded(
                      child: i >= shown.length
                          ? const SizedBox.shrink()
                          : boxed(
                              shown[i],
                              line: i > start && palette != IyPalette.oyun,
                            ),
                    ),
                ],
              ),
          ],
        );
        if (!palette.isCam) return strip;
        return DecoratedBox(
          decoration: BoxDecoration(
            border: Border.symmetric(horizontal: BorderSide(color: c.border)),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: iy.spacing.s),
            child: strip,
          ),
        );
      },
    );
  }
}
