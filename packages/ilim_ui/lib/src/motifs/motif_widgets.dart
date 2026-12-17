import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_motifs.dart';
import 'motif_painters.dart';

/// Oyun teması zemini: zemin rengi üstünde tekrar eden hatem deseni
/// (`oyun-desen.svg`, 64 dp karo).
///
/// Desen durağandır; bir kez çizilir ve [RepaintBoundary] ile ayrılır.
/// Süs olduğundan ekran okuyucudan gizlidir. [child] deseni üstüne biner.
class OyunDesen extends StatelessWidget {
  /// Zemin kurar.
  const OyunDesen({
    this.tile = IyOyunDesenTokens.tile,
    this.backgroundColor,
    this.child,
    super.key,
  });

  /// Karo kenarı (dp).
  final double tile;

  /// Zemin rengi; verilmezse temanın `bgMid` rengi.
  final Color? backgroundColor;

  /// Desenin üstündeki içerik.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final color = backgroundColor ?? iy.colors.bgMid;
    return ColoredBox(
      color: color,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // Yüksek kontrast: metin desenli zeminin üstünde değil düz renkte
          // durur (desen çizgisi beyaz metni 3.9:1'e düşürür).
          if (!iy.highContrast)
            Positioned.fill(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(painter: OyunDesenPainter(tile: tile)),
                ),
              ),
            ),
          ?child,
        ],
      ),
    );
  }
}

/// Modern teması zemini: zemin rengi üstünde, ekranın alt yarısına yayılan
/// iç içe hatem filigranı (`modern-yildiz.svg`).
///
/// Konum ve boyut tuvaldeki `background-size` ve `background-position`
/// değerleridir ([IyModernFiligranTokens.screenEdge], `screenOrigin`).
/// Filigran durağandır ve ekran okuyucudan gizlidir.
class ModernFiligran extends StatelessWidget {
  /// Zemin kurar.
  const ModernFiligran({
    this.edge = IyModernFiligranTokens.screenEdge,
    this.origin = IyModernFiligranTokens.screenOrigin,
    this.backgroundColor,
    this.child,
    super.key,
  });

  /// Filigranın kenarı (dp).
  final double edge;

  /// Filigranın sol üst köşesinin konumu.
  final Offset origin;

  /// Zemin rengi; verilmezse temanın `bgMid` rengi.
  final Color? backgroundColor;

  /// Filigranın üstündeki içerik.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final color = backgroundColor ?? iy.colors.bgMid;
    return ColoredBox(
      color: color,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // Yüksek kontrast: süs filigranı çizilmez.
          if (!iy.highContrast)
            Positioned.fill(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: ModernFiligranPainter(edge: edge, origin: origin),
                  ),
                ),
              ),
            ),
          ?child,
        ],
      ),
    );
  }
}
