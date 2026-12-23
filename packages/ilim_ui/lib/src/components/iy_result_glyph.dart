import 'package:material_ui/material_ui.dart';

import '../foundation/iy_glyph.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';

/// Sonuç simgesinin türü.
enum IyResultGlyphKind {
  /// Çıplak onay işareti.
  tick,

  /// Çıplak çarpı.
  cross,

  /// Saat ("Süre doldu"; boyut ve kalınlık Oyun ve Modern'de çarpıyla aynı).
  clock,
}

/// Şık kutusu ya da geri bildirim hapındaki sonuç simgesi: tuvaldeki çizgi
/// onay işareti, çıplak çarpı ve saat (dolu daire değil). Boyut ve kalınlık
/// palete göre IyDetail tokenlarından gelir.
Widget iyResultGlyph({
  required IyPalette palette,
  required IyResultGlyphKind kind,
  required Color color,
  required bool pill,
}) {
  final double size;
  final double stroke;
  switch (palette) {
    case IyPalette.oyun:
      stroke = IyDetail.answerIconStrokeOyun;
      size = switch (kind) {
        IyResultGlyphKind.tick =>
          pill ? IyDetail.feedbackTickSizeOyun : IyDetail.answerResultIconSize,
        _ =>
          pill ? IyDetail.feedbackCrossSizeOyun : IyDetail.answerCrossSizeOyun,
      };
    case IyPalette.camNight:
    case IyPalette.camDay:
      stroke = kind == IyResultGlyphKind.clock
          ? IyDetail.feedbackClockStrokeCam
          : IyDetail.answerIconStrokeCam;
      size = switch (kind) {
        IyResultGlyphKind.tick =>
          pill ? IyDetail.feedbackTickSizeCam : IyDetail.answerTickSizeCam,
        IyResultGlyphKind.cross =>
          pill ? IyDetail.feedbackCrossSizeCam : IyDetail.answerCrossSizeCam,
        IyResultGlyphKind.clock => IyDetail.feedbackClockSizeCam,
      };
    case IyPalette.modern:
      stroke = IyDetail.answerIconStrokeModern;
      size = switch (kind) {
        IyResultGlyphKind.tick =>
          pill
              ? IyDetail.feedbackTickSizeModern
              : IyDetail.answerTickSizeModern,
        _ =>
          pill
              ? IyDetail.feedbackCrossSizeModern
              : IyDetail.answerCrossSizeModern,
      };
  }
  return IyGlyphIcon(
    switch (kind) {
      IyResultGlyphKind.tick => IyGlyph.check,
      IyResultGlyphKind.cross => IyGlyph.close,
      IyResultGlyphKind.clock => IyGlyph.clock,
    },
    size: size,
    color: color,
    strokeWidth: stroke,
  );
}
