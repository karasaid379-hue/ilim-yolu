import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Ekranda görünen bir metnin, altındaki yüzeye göre kontrastı.
class TextContrast {
  /// Ölçümü kurar.
  const TextContrast({
    required this.text,
    required this.ratio,
    required this.large,
    required this.foreground,
    required this.background,
    required this.surface,
  });

  /// Metin (kısaltılmış).
  final String text;

  /// En kötü durumdaki kontrast oranı.
  final double ratio;

  /// Büyük metin mi (≥ 24 dp ya da ≥ 18.66 dp kalın): eşik 3.0.
  final bool large;

  /// En kötü durumda glifin ve hemen yanındaki zeminin bileşik renkleri.
  final Color foreground, background;

  /// Metni içeren en yakın yüzeyin tarifi (ör. `IySurface > DecoratedBox`,
  /// `sayfa zemini`).
  final String surface;

  /// Eşik: büyük metin 3.0, diğerleri 4.5.
  double get threshold => large ? kLargeContrast : kBodyContrast;

  /// Eşiği geçiyor mu.
  bool get passes => ratio >= threshold;

  static String _hex(Color c) =>
      '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

  @override
  String toString() =>
      '"$text" ${ratio.toStringAsFixed(2)}:1 (eşik $threshold) '
      'metin ${_hex(foreground)} / zemin ${_hex(background)} · $surface';
}

/// Ata zincirindeki bir adım: dolgu ya da saydamlık grubu.
sealed class _Step {}

/// Dolgu: verilen ekran noktasındaki renk (degradede konuma göre).
class _FillStep extends _Step {
  _FillStep(this.name, this.colorAt);
  final String name;
  final Color Function(Offset global) colorAt;
}

class _OpacityStep extends _Step {
  _OpacityStep(this.opacity);
  final double opacity;
}

/// [gradient]'in [box] içinde, ekran noktası [global]'deki rengi.
Color _gradientAt(Gradient gradient, RenderBox box, Offset global) {
  final rect = Offset.zero & box.size;
  var p = box.globalToLocal(global);
  final m = gradient.transform?.transform(
    rect,
    textDirection: TextDirection.ltr,
  );
  if (m != null) {
    final inverse = Matrix4.tryInvert(m);
    if (inverse != null) p = MatrixUtils.transformPoint(inverse, p);
  }
  final double t;
  switch (gradient) {
    case LinearGradient(:final begin, :final end):
      final a = begin.resolve(TextDirection.ltr).withinRect(rect);
      final b = end.resolve(TextDirection.ltr).withinRect(rect);
      final d = b - a;
      final len2 = d.dx * d.dx + d.dy * d.dy;
      t = len2 == 0 ? 0 : ((p.dx - a.dx) * d.dx + (p.dy - a.dy) * d.dy) / len2;
    case RadialGradient(:final center, :final radius):
      final c = center.resolve(TextDirection.ltr).withinRect(rect);
      final r = radius * rect.shortestSide;
      t = r == 0 ? 0 : (p - c).distance / r;
    default:
      // Bilinmeyen degrade: en kötü durum için ilk durak.
      return gradient.colors.first;
  }
  final colors = gradient.colors;
  final stops =
      gradient.stops ??
      [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
  final x = t.clamp(0.0, 1.0);
  if (x <= stops.first) return colors.first;
  for (var i = 1; i < stops.length; i++) {
    if (x <= stops[i]) {
      final span = stops[i] - stops[i - 1];
      final f = span == 0 ? 1.0 : (x - stops[i - 1]) / span;
      return Color.lerp(colors[i - 1], colors[i], f)!;
    }
  }
  return colors.last;
}

_FillStep? _decorationStep(Element owner, Decoration decoration) {
  final (Color? color, Gradient? gradient) = switch (decoration) {
    BoxDecoration(:final color, :final gradient) => (color, gradient),
    ShapeDecoration(:final color, :final gradient) => (color, gradient),
    _ => (null, null),
  };
  final name = _ownerName(owner);
  if (gradient != null) {
    final box = owner.renderObject! as RenderBox;
    return _FillStep(name, (g) => _gradientAt(gradient, box, g));
  }
  if (color != null && color.a > 0) return _FillStep(name, (_) => color);
  return null;
}

/// [element] için ata zincirinden, sayfa kökünden metne doğru adımlar.
///
/// Dolgu sayılanlar: arka plan `DecoratedBox` (renk ya da degrade; degrade
/// metnin konumunda örneklenir), `ColoredBox`, saydam olmayan `Material`,
/// `PhysicalModel`/`PhysicalShape`. Saydamlık: `Opacity`, `FadeTransition`
/// (`AnimatedOpacity` da bunu kurar). [pageColor] ile aynı renkteki opak
/// dolgu (Scaffold zemini) atlanır; sayfa zemini adaylarla ayrıca verilir.
List<_Step> _stepsFor(Element element, Color pageColor) {
  final steps = <_Step>[];
  bool page(Color c) => c == pageColor;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    switch (widget) {
      case DecoratedBox(
        :final decoration,
        position: DecorationPosition.background,
      ):
        final step = _decorationStep(ancestor, decoration);
        if (step != null) steps.add(step);
      case ColoredBox(:final color) when color.a > 0 && !page(color):
        steps.add(_FillStep(_ownerName(ancestor), (_) => color));
      case Material(:final type, :final color?)
          when type != MaterialType.transparency && color.a > 0 && !page(color):
        steps.add(_FillStep('Material', (_) => color));
      case PhysicalModel(:final color) when color.a > 0 && !page(color):
        steps.add(_FillStep('PhysicalModel', (_) => color));
      case PhysicalShape(:final color) when color.a > 0 && !page(color):
        steps.add(_FillStep('PhysicalShape', (_) => color));
      case Opacity(:final opacity):
        steps.add(_OpacityStep(opacity));
      case FadeTransition(:final opacity):
        steps.add(_OpacityStep(opacity.value));
    }
    return true;
  });
  return steps.reversed.toList();
}

/// Dolguyu çizen en yakın tanınır bileşenin adı (rapor için).
String _ownerName(Element element) {
  var name = element.widget.runtimeType.toString();
  element.visitAncestorElements((a) {
    final type = a.widget.runtimeType.toString();
    if (type.startsWith('Iy') || type == 'CamZeminTextScrim') {
      name = '$type > $name';
      return false;
    }
    return true;
  });
  return name;
}

/// Glif ve yanındaki zemin pikselinin [point] noktasındaki bileşik renkleri.
///
/// Saydamlık grubu, içeriği altındaki renge doğru `opacity` kadar karıştırır
/// (kaynak-üstü bileşimde kesin sonuç).
(Color, Color) _composite(
  List<_Step> steps,
  int index,
  Color under,
  Color text,
  Offset point,
) {
  if (index == steps.length) return (Color.alphaBlend(text, under), under);
  switch (steps[index]) {
    case _FillStep(:final colorAt):
      final over = Color.alphaBlend(colorAt(point), under);
      return _composite(steps, index + 1, over, text, point);
    case _OpacityStep(:final opacity):
      final (t, s) = _composite(steps, index + 1, under, text, point);
      return (Color.lerp(under, t, opacity)!, Color.lerp(under, s, opacity)!);
  }
}

/// Metin, `IyPressable` ile devre dışı bırakılmış bir denetimin içinde mi
/// (WCAG 1.4.3: etkin olmayan denetim muaftır).
bool _insideDisabledControl(Element element) {
  var disabled = false;
  element.visitAncestorElements((a) {
    final w = a.widget;
    if (w is IyPressable) {
      disabled = w.onPressed == null;
      return false;
    }
    return true;
  });
  return disabled;
}

/// Ata zincirinde görünmez kılan bir öğe (Offstage, Visibility) var mı.
bool _hidden(Element element) {
  var hidden = false;
  element.visitAncestorElements((a) {
    final w = a.widget;
    if ((w is Offstage && w.offstage) || (w is Visibility && !w.visible)) {
      hidden = true;
      return false;
    }
    return true;
  });
  return hidden;
}

String _plain(InlineSpan span) {
  final text = span.toPlainText(includePlaceholders: false).trim();
  return text.length > 40 ? '${text.substring(0, 40)}…' : text;
}

/// [span] içindeki her boş olmayan metin parçasının birleşik stili.
void _visitRuns(
  InlineSpan span,
  TextStyle inherited,
  void Function(TextStyle style) onRun,
) {
  final style = inherited.merge(span.style);
  if (span is TextSpan) {
    if ((span.text ?? '').trim().isNotEmpty) onRun(style);
    for (final child in span.children ?? const <InlineSpan>[]) {
      _visitRuns(child, style, onRun);
    }
  }
}

bool _isLarge(TextStyle style, TextScaler scaler) {
  final size = scaler.scale(style.fontSize ?? 14);
  final bold = (style.fontWeight ?? FontWeight.w400).value >= 700;
  return size >= 24 || (bold && size >= 18.66);
}

/// [root] altındaki bütün görünür metinlerin kontrastını ölçer.
///
/// Her `RichText` için ata zincirindeki dolgular ve saydamlıklar, sayfa
/// zemininin her adayı (`bgTop`, `bgMid`, `bgBottom`) üstüne ve metin
/// kutusunun ortasında ve iki ucunda bindirilir; en kötü durum döner. Devre dışı
/// denetimler, gizli ve tamamen saydam metinler atlanır. Kardeş katmanlar ve
/// özel çizim (`CustomPaint`) dolguları görülmez; böyle bir zeminde duran
/// metin en yakın ata dolgusuna (yoksa sayfa zeminine) göre ölçülür.
List<TextContrast> measureTextContrast(WidgetTester tester, Finder root) {
  final results = <TextContrast>[];
  void visit(Element element) {
    final widget = element.widget;
    if (widget is RichText) _measure(element, widget, results);
    element.visitChildren(visit);
  }

  root.evaluate().single.visitChildren(visit);
  return results;
}

/// Oyun geri sayımının rakamı ([style] rakam boyutunda) için altın yıldızın
/// rengi; başka metinler için `null`.
Color? _countdownDisc(Element element, TextStyle style) {
  final iy = IyTheme.of(element);
  if (iy.palette != IyPalette.oyun) return null;
  if (style.fontSize != iy.components.countdownNumberSize) return null;
  var inside = false;
  element.visitAncestorElements((a) {
    if (a.widget is IyCountdown) {
      inside = true;
      return false;
    }
    return true;
  });
  return inside ? iy.colors.oyun!.goldMid : null;
}

void _measure(Element element, RichText widget, List<TextContrast> out) {
  final render = element.renderObject;
  if (render is! RenderParagraph || !render.hasSize || render.size.isEmpty) {
    return;
  }
  if (_hidden(element) || _insideDisabledControl(element)) return;
  final c = IyTheme.of(element).colors;
  final steps = _stepsFor(element, c.bgMid);
  final visible = steps.whereType<_OpacityStep>().fold<double>(
    1,
    (p, s) => p * s.opacity,
  );
  if (visible == 0) return; // Kasıtlı olarak gizli (ör. animasyon başı).
  final fills = steps.whereType<_FillStep>();
  final surface = fills.isEmpty ? 'sayfa zemini' : fills.last.name;
  final size = render.size;
  final points = [
    for (final (fx, fy) in const [(0.5, 0.5), (0.15, 0.5), (0.85, 0.5)])
      render.localToGlobal(Offset(size.width * fx, size.height * fy)),
  ];
  final label = _plain(widget.text);
  _visitRuns(widget.text, const TextStyle(), (style) {
    final color = style.color ?? style.foreground?.color;
    if (color == null) return;
    // Oyun geri sayım rakamı özel çizilen altın yıldızın üstündedir
    // (`CustomPaint` görülmez); yıldızın rengi adım olarak eklenir.
    final disc = _countdownDisc(element, style);
    final runSteps = disc == null
        ? steps
        : [_FillStep('IyCountdown > altın yıldız', (_) => disc), ...steps];
    TextContrast? worst;
    for (final base in [c.bgTop, c.bgMid, c.bgBottom]) {
      for (final point in points) {
        final (fg, bg) = _composite(runSteps, 0, base, color, point);
        final ratio = contrastRatio(fg, bg);
        if (worst == null || ratio < worst.ratio) {
          worst = TextContrast(
            text: label,
            ratio: ratio,
            large: _isLarge(style, widget.textScaler),
            foreground: fg,
            background: bg,
            surface: disc == null ? surface : 'IyCountdown > altın yıldız',
          );
        }
      }
    }
    if (worst != null) out.add(worst);
  });
}
