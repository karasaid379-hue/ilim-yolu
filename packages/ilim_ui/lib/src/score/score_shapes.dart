import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/widgets.dart';

import '../motifs/motif_geometry.dart';
import '../tokens/iy_motifs.dart';
import '../tokens/iy_score.dart';

/// Puan barı, seri rozeti ve bonus damlasının ortak çizimleri. Şekiller
/// `design/canvas-kaynak/*-Soru.dc.html` içindeki SVG yollarından alınmıştır.

/// Bulanıklık yarıçapını (CSS `blur`) Gauss sigma değerine çevirir.
double blurSigma(double radius) => radius <= 0 ? 0 : radius * 0.57735 + 0.5;

/// Işıma çizimi için bulanık boya.
Paint glowPaint(Color color, double blur) {
  final paint = Paint()..color = color;
  if (blur > 0) {
    paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma(blur));
  }
  return paint;
}

/// Saydamlığı [opacity] ile çarpar.
Color fade(Color color, double opacity) =>
    color.withValues(alpha: (color.a * opacity).clamp(0.0, 1.0));

/// Dikey degrade (üstten alta).
Shader verticalShader(Rect rect, List<Color> colors, List<double> stops) =>
    LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
      stops: stops.length == colors.length ? stops : null,
    ).createShader(rect);

/// Puan satırındaki beş köşeli yıldız (24 × 24 çizim alanı).
Path scoreStarIconPath() => Path()
  ..moveTo(12, 2.5)
  ..lineTo(14.6, 8.6)
  ..lineTo(21.2, 9.2)
  ..lineTo(16.2, 13.6)
  ..lineTo(17.7, 20.1)
  ..lineTo(12, 16.7)
  ..lineTo(6.3, 20.1)
  ..lineTo(7.8, 13.6)
  ..lineTo(2.8, 9.2)
  ..lineTo(9.4, 8.6)
  ..close();

/// Oyun seri rozetindeki alev (24 × 24 çizim alanı).
Path flamePath() => Path()
  ..moveTo(12, 2.5)
  ..cubicTo(13.2, 5.9, 17, 7.5, 17, 12.1)
  ..arcToPoint(const Offset(7, 12.1), radius: const Radius.circular(5))
  ..cubicTo(7, 10.2, 7.8, 8.9, 8.9, 7.9)
  ..cubicTo(9.3, 9.5, 10.1, 10.3, 11.1, 10.3)
  ..cubicTo(11.1, 6.9, 12, 4.7, 12, 2.5)
  ..close();

final Map<double, Path> _octagons = <double, Path>{};

/// Düz üstlü düzgün sekizgen: merkez (0, 0), dış yarıçap [radius]
/// (köşeler 22,5° + k·45°). Puan barı eşik işaretinin iç
/// kristal yüzeyi. Yol yarıçap başına bir kez
/// kurulur ve önbellekte tutulur; animasyonda ölçek tuvalle verilir.
Path octagonPath(double radius) => _octagons.putIfAbsent(radius, () {
  final path = Path();
  for (var k = 0; k < 8; k++) {
    final a = math.pi / 8 + k * math.pi / 4;
    final p = Offset(radius * math.cos(a), radius * math.sin(a));
    if (k == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  return path..close();
});

/// Dört köşeli parıltı yıldızı (✦): merkez (0, 0), dış yarıçap 1; kenarlar
/// merkeze doğru içbükey. Puan barının taşma parıltısında kullanılır; boyut
/// tuval ölçeğiyle verilir (yol bir kez kurulur).
final Path sparklePath = () {
  const tips = [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)];
  const pull = 0.18;
  final path = Path()..moveTo(tips[0].dx, tips[0].dy);
  for (var k = 0; k < 4; k++) {
    final next = tips[(k + 1) % 4];
    final mid = (tips[k] + next) * (pull / 2);
    path.quadraticBezierTo(mid.dx, mid.dy, next.dx, next.dy);
  }
  return path..close();
}();

/// Önbellekteki sekizgen sayısı (test için).
@visibleForTesting
int get octagonCacheSize => _octagons.length;

final Map<double, Path> _hatems = <double, Path>{};

/// Sekiz kollu yıldız (hatem; iki karenin birleşimi, tasarımdaki motiflerle
/// aynı geometri): merkez (0, 0), dış yarıçap [radius], bir kol yukarıda.
/// Puan barının eşik işareti (kullanıcı kararı 2026-12-14, tokens.json
/// `shared.score.thresholdIcon`). Yol yarıçap başına bir kez kurulur.
Path hatemMarkerPath(double radius) => _hatems.putIfAbsent(
  radius,
  () => Path()..addPolygon(hatem8Points(Offset.zero, radius), true),
);

/// Önbellekteki işaret yolu sayısı (sekizgen + hatem; test için).
@visibleForTesting
int get markerPathCacheSize => _octagons.length + _hatems.length;

final List<MotifFacet> _nurFacets = nurStar16Facets();
Path? _nurOutline;

/// Nur yıldızının dış çizgisi (104 birimlik merkezli çizim alanında).
Path _nurStarOutline() => _nurOutline ??= () {
  final path = Path();
  final tips = IyNurStar16Tokens.tipRadii;
  const rays = 16;
  for (var k = 0; k < rays; k++) {
    final tipAngle = -math.pi / 2 + k * 2 * math.pi / rays;
    final valleyAngle = tipAngle + math.pi / rays;
    final tip = tips[k % tips.length];
    final t = Offset(tip * math.cos(tipAngle), tip * math.sin(tipAngle));
    final v = Offset(
      IyNurStar16Tokens.innerRadius * math.cos(valleyAngle),
      IyNurStar16Tokens.innerRadius * math.sin(valleyAngle),
    );
    if (k == 0) {
      path.moveTo(t.dx, t.dy);
    } else {
      path.lineTo(t.dx, t.dy);
    }
    path.lineTo(v.dx, v.dy);
  }
  return path..close();
}();

/// 16 köşeli Nur yıldızını [center] merkezli, [diameter] çaplı çizer.
///
/// [flat] verilirse yıldız tek renk silüettir (yanmamış eşik); verilmezse
/// faset renkleriyle. [outline] kalınlığı ekran dp'sidir.
void paintNurStar(
  Canvas canvas,
  Offset center,
  double diameter, {
  Color? flat,
  double opacity = 1,
  Color? outline,
  double outlineWidth = 0,
  double rotation = 0,
}) {
  if (diameter <= 0 || opacity <= 0) return;
  final scale = diameter / (IyNurStar16Tokens.viewBox * 2);
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..rotate(rotation)
    ..scale(scale);
  final outlinePath = _nurStarOutline();
  if (flat != null) {
    canvas.drawPath(outlinePath, Paint()..color = fade(flat, opacity));
  } else {
    final paint = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = IyNurStar16Tokens.strokeWidth
      ..strokeJoin = StrokeJoin.round;
    for (final facet in _nurFacets) {
      final p = Path()..addPolygon(facet.points, true);
      final c = fade(facet.color, opacity);
      canvas
        ..drawPath(p, paint..color = c)
        ..drawPath(p, stroke..color = c);
    }
  }
  if (outline != null && outlineWidth > 0 && outline.a > 0) {
    canvas.drawPath(
      outlinePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = outlineWidth / scale
        ..color = fade(outline, opacity),
    );
  }
  canvas.restore();
}

/// Seri bonusunun düşen yıldızının bir anını çizer (kullanıcı kararı
/// 2026-12-14: damla yerine yıldız).
///
/// [elapsed] başlangıçtan beri geçen süre. [fall] boyunca yıldız [from]'dan
/// [to]'ya iner: x doğrusal, y [dropCurve] ile hızlanarak. Bu sırada döner,
/// arkasında sönen parıltılardan bir iz bırakır. Ardından [splash] boyunca
/// [to] noktasında yıldız patlaması çizilir: kısa bir parlama, yukarı doğru
/// saçılan parıltılar ve ince bir halka. [barTop] patlamanın dikey konumu
/// içindir. Süre dolunca hiçbir şey çizmez.
///
/// Biçim temaya göre: `look.round` false ise sekiz kollu yıldız (hatem),
/// true ise (Modern) sade dört köşeli parıltı yıldızı.
void paintBonusDrop(
  Canvas canvas,
  IyBonusDropLook look, {
  required Offset from,
  required Offset to,
  required double barTop,
  required Duration elapsed,
  required Duration fall,
  required Duration splash,
  required Curve dropCurve,
}) {
  final ms = elapsed.inMicroseconds / 1000;
  final fallMs = fall.inMicroseconds / 1000;
  final splashMs = splash.inMicroseconds / 1000;
  if (ms < 0) return;
  Offset at(double t) => Offset(
    from.dx + (to.dx - from.dx) * t,
    from.dy + (to.dy - from.dy) * dropCurve.transform(t),
  );
  final radius = math.max(look.width, look.height) / 2;
  if (ms < fallMs) {
    final t = fallMs <= 0 ? 1.0 : ms / fallMs;
    // Parıltı izi: yıldızın geçtiği yerde sönen küçük parıltılar.
    for (var k = _trail; k >= 1; k--) {
      final tk = t - k * _trailStep;
      if (tk <= 0) continue;
      final fadeK = 1 - k / (_trail + 1);
      _sparkle(
        canvas,
        at(tk) + Offset(0, -radius * 0.6),
        radius * 0.45 * fadeK,
        look.glow.a > 0 ? look.glow : look.fill.last,
        0.8 * fadeK,
      );
    }
    // Başta küçükten açılır, inerken hafifçe toplanır; düşerken döner.
    final grow = Curves.easeOutBack.transform((t / 0.2).clamp(0.0, 1.0));
    final scale = (0.55 + 0.45 * grow) * (1 - 0.12 * t);
    final turn = Curves.easeOut.transform(t) * math.pi * 0.75;
    _paintStarBody(
      canvas,
      look,
      at(t) + Offset(0, -radius * 0.6),
      radius * scale,
      turn,
    );
    return;
  }
  final s = splashMs <= 0 ? 1.0 : (ms - fallMs) / splashMs;
  if (s >= 1) return;
  _paintStarBurst(canvas, look, Offset(to.dx, barTop), s, radius);
}

const int _trail = 4;
const double _trailStep = 0.055;

/// Dört köşeli küçük parıltı ([sparklePath]) ve yumuşak ışıması.
void _sparkle(Canvas canvas, Offset c, double r, Color color, double alpha) {
  if (r <= 0 || alpha <= 0) return;
  final g = r * 2.4;
  canvas
    ..drawCircle(
      c,
      g,
      Paint()
        ..shader = ui.Gradient.radial(c, g, [
          fade(color, 0.6 * alpha),
          fade(color, 0),
        ]),
    )
    ..save()
    ..translate(c.dx, c.dy)
    ..scale(r)
    ..drawPath(sparklePath, Paint()..color = fade(color, alpha))
    ..restore();
}

/// Düşen yıldızın gövdesi: radyal ışıma, degrade dolgu, kontur ve ortada
/// küçük kristal yüzey.
void _paintStarBody(
  Canvas canvas,
  IyBonusDropLook look,
  Offset c,
  double r,
  double turn,
) {
  if (r <= 0) return;
  if (look.glow.a > 0) {
    final g = r * 2.2;
    canvas.drawCircle(
      c,
      g,
      Paint()
        ..shader = ui.Gradient.radial(c, g, [look.glow, fade(look.glow, 0)]),
    );
  }
  final path = look.round ? sparklePath : hatemMarkerPath(1);
  final box = Rect.fromCircle(center: Offset.zero, radius: 1);
  canvas
    ..save()
    ..translate(c.dx, c.dy)
    ..rotate(turn)
    ..scale(r)
    ..drawPath(
      path,
      Paint()..shader = verticalShader(box, look.fill, look.stops),
    );
  if (look.strokeWidth > 0 && look.stroke.a > 0) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = look.strokeWidth / r
        ..color = look.stroke,
    );
  }
  if (look.shine.a > 0 && !look.round) {
    canvas.drawPath(octagonPath(0.32), Paint()..color = look.shine);
  }
  canvas.restore();
}

/// İniş patlaması; [anchor] (x = iniş noktası, y = bar üstü), [s] 0–1.
void _paintStarBurst(
  Canvas canvas,
  IyBonusDropLook look,
  Offset anchor,
  double s,
  double radius,
) {
  final eased = Curves.easeOut.transform(s);
  final peak = look.splashPeak <= 0 ? 0.0001 : look.splashPeak;
  final opacity = s < peak ? s / peak : 1 - (s - peak) / (1 - peak);
  if (opacity <= 0) return;
  final center = Offset(
    anchor.dx,
    anchor.dy + look.splashTop + look.splashHeight / 2,
  );
  final color = look.splashGlow.a > 0 ? look.splashGlow : look.splashBorder;

  // Kısa parlama: yıldız bara değdiği yerde büyüyüp söner.
  final flash = (1 - s / 0.5).clamp(0.0, 1.0);
  if (flash > 0) {
    _paintStarBody(
      canvas,
      look,
      center,
      radius * (0.85 + 0.5 * eased) * flash,
      math.pi * 0.75,
    );
  }

  // Yukarı doğru yelpaze açılan parıltılar.
  const rays = 6;
  final reach = look.splashWidth * 0.75 * eased;
  for (var i = 0; i < rays; i++) {
    final a = (-165 + 150 * i / (rays - 1)) * math.pi / 180;
    final d = reach * (i.isEven ? 1.0 : 0.7);
    _sparkle(
      canvas,
      center + Offset(math.cos(a) * d, math.sin(a) * d * 0.8),
      radius * (i.isEven ? 0.42 : 0.3) * (1 - 0.5 * eased),
      color,
      opacity,
    );
  }

  // İnce halka (sıçrama halkasının yerine, daha hafif).
  final scale =
      look.splashScale.first +
      (look.splashScale.last - look.splashScale.first) * eased;
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..scale(scale)
    ..drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: look.splashWidth,
        height: look.splashHeight,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = look.splashBorderWidth / scale
        ..color = fade(look.splashBorder, opacity * 0.7),
    )
    ..restore();
}
