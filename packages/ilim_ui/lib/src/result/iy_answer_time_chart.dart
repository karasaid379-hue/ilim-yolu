import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_result_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_result.dart';

/// Bir sorunun sütunu.
@immutable
final class IyTimeBar {
  /// Sütun. [fraction] grafiğin tam boyuna oranıdır (0–1).
  const IyTimeBar({
    required this.fraction,
    required this.kind,
    required this.valueLabel,
    required this.semanticLabel,
  });

  /// Boy oranı.
  final double fraction;

  /// Sonuç: doğru, yanlış ya da süre doldu.
  final IyResultGlyphKind kind;

  /// Sütunun üstündeki saniye ("2,0").
  final String valueLabel;

  /// Ekran okuyucu etiketi ("3. soru: 2,0 sn, doğru").
  final String semanticLabel;
}

/// "Soru soru cevap süresi" (Modern sonuç ekranı): soru başına bir sap ve
/// nokta. Sonuç renkle birlikte alttaki şekille de verilir (onay, çarpı,
/// saat). Çok soruda sütunlar incelir; 20'den fazla soruda sayı ve şekil
/// yazılmaz.
class IyAnswerTimeChart extends StatelessWidget {
  /// Grafik.
  const IyAnswerTimeChart({required this.bars, super.key});

  /// Sütunlar, soru sırasıyla.
  final List<IyTimeBar> bars;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final look = IyResultLook.of(iy.palette);
    final labelled = bars.length <= IyDetail.chartLabelLimit;
    final small = iy.type.caption.copyWith(color: c.textMuted, height: 1.2);
    Color colorOf(IyResultGlyphKind kind) => switch (kind) {
      IyResultGlyphKind.tick => look.correctMark,
      IyResultGlyphKind.cross => look.wrongMark,
      IyResultGlyphKind.clock => look.lateMark,
    };
    Widget shape(IyResultGlyphKind kind) => FittedBox(
      fit: BoxFit.scaleDown,
      child: iyResultGlyph(
        palette: iy.palette,
        kind: kind,
        color: c.text,
        pill: false,
      ),
    );
    Widget dot(Color color) => SizedBox.square(
      dimension: IyDetail.resultDotSize,
      child: DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );

    Widget column(int number, IyTimeBar bar) => Semantics(
      container: true,
      label: bar.semanticLabel,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: iy.spacing.xxs,
          children: [
            if (labelled)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(bar.valueLabel, style: small),
              ),
            SizedBox(
              height: IyDetail.chartHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: bar.fraction.clamp(0.12, 1.0),
                  child: Column(
                    children: [
                      dot(colorOf(bar.kind)),
                      Expanded(
                        child: Container(width: 2, color: colorOf(bar.kind)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (labelled) ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('$number', style: small),
              ),
              shape(bar.kind),
            ],
          ],
        ),
      ),
    );

    Widget legend(IyResultGlyphKind kind, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: iy.spacing.xs,
      children: [
        ExcludeSemantics(child: dot(colorOf(kind))),
        ExcludeSemantics(child: shape(kind)),
        Text(text, style: small),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.s,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: iy.spacing.s,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.resultTimeChartTitle,
                style: iy.type.label.copyWith(color: c.text),
              ),
            ),
            Text(l10n.resultTimeChartUnit, style: small),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, bar) in bars.indexed)
              Expanded(child: column(i + 1, bar)),
          ],
        ),
        Wrap(
          spacing: iy.spacing.l,
          runSpacing: iy.spacing.xxs,
          children: [
            legend(IyResultGlyphKind.tick, l10n.resultStatCorrect),
            legend(IyResultGlyphKind.cross, l10n.resultStatWrong),
            if (bars.any((bar) => bar.kind == IyResultGlyphKind.clock))
              legend(IyResultGlyphKind.clock, l10n.resultStatLate),
          ],
        ),
      ],
    );
  }
}
