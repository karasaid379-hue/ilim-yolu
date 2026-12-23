/// Başka bir sayfaya giden satır: simge, başlık, açıklama ve ok.
library;

import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'controls.dart';

/// Kart biçiminde bağlantı satırı. En az 48 dp.
class IlimLinkRow extends StatelessWidget {
  /// Satır.
  const IlimLinkRow({
    required this.glyph,
    required this.title,
    required this.note,
    required this.onPressed,
    super.key,
  });

  /// Baştaki simge.
  final IyGlyph glyph;

  /// Başlık.
  final String title;

  /// Açıklama.
  final String note;

  /// Dokununca.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final radius = BorderRadius.circular(iy.radii.tile);
    return IyPressable(
      onPressed: onPressed,
      semanticLabel: '$title. $note',
      focusRadius: radius,
      builder: (context, state) => IySurface(
        radius: radius,
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.l,
          vertical: iy.spacing.m,
        ),
        child: Row(
          spacing: iy.spacing.m,
          children: [
            IyGlyphIcon(
              glyph,
              size: IyDetail.profileRowGlyphSize,
              color: c.text,
            ),
            Expanded(
              child: IlimRowLabel(title: title, note: note),
            ),
            IyGlyphIcon(
              IyGlyph.chevronRight,
              size: IyDetail.profileSmallGlyphSize,
              color: c.text,
            ),
          ],
        ),
      ),
    );
  }
}
