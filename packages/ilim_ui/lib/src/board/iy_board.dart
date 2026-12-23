/// Sıralama ekranının parçaları (`A5-*-Siralama.dc.html`).
library;

import 'package:material_ui/material_ui.dart';

import '../components/iy_pressable.dart';
import '../components/iy_surface.dart';
import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';

/// İki satırlı açılır filtre düğmesi: küçük ad, altında seçili değer.
class IyFilterButton extends StatelessWidget {
  /// Düğme; [semanticLabel] "Konu: Tümü" biçimindedir.
  const IyFilterButton({
    required this.label,
    required this.value,
    required this.semanticLabel,
    required this.onPressed,
    this.dense = false,
    this.hug = false,
    super.key,
  });

  /// Tek satırlık filtre çubuğu için küçük, kırpılan metin.
  final bool dense;

  /// İçeriği kadar yer kaplar (satırda genişlemeyen düğme).
  final bool hug;

  /// Filtrenin adı.
  final String label;

  /// Seçili değer.
  final String value;

  /// Ekran okuyucu etiketi.
  final String semanticLabel;

  /// Dokununca.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final radius = BorderRadius.circular(iy.radii.tile);
    Text line(String text, TextStyle style, double size) => Text(
      text,
      style: dense ? style.copyWith(fontSize: size) : style,
      maxLines: dense ? 1 : null,
      overflow: dense ? TextOverflow.ellipsis : null,
    );
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        line(
          label,
          iy.type.caption.copyWith(color: c.textMuted),
          IyDetail.boardFilterLabelSize,
        ),
        line(
          value,
          iy.type.label.copyWith(color: c.text),
          IyDetail.boardFilterValueSize,
        ),
      ],
    );
    return IyPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      focusRadius: radius,
      builder: (context, state) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
        child: IySurface(
          radius: radius,
          padding: EdgeInsets.symmetric(
            horizontal: iy.spacing.s,
            vertical: iy.spacing.xs,
          ),
          child: Row(
            mainAxisSize: hug ? MainAxisSize.min : MainAxisSize.max,
            spacing: iy.spacing.xxs,
            children: [
              if (hug) texts else Expanded(child: texts),
              IyGlyphIcon(
                IyGlyph.chevronDown,
                size: IyDetail.profileSmallGlyphSize,
                color: c.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
