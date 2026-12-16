import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_keyframes.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';

/// Doğru cevapta puan kartının üstünde yükselip kaybolan "+91" etiketi
/// (tuval `rise`). Yalnızca ham puan artışını gösterir; sayı ekranda puan
/// barında toplam olarak güncellenir (karar 9).
///
/// - Cam: `rise 1.1s ease-out`; 6 dp aşağıdan 30 dp yukarıya, opaklık
///   0 → 1 (%25) → 0.
/// - Oyun: `rise 1.1s`; 6 dp aşağıdan 40 dp yukarıya, ölçek .8 → 1.15 (%25)
///   → 1, koyu dış çizgili altın etiket.
/// - Modern: `rise 1s`; 4 dp aşağıdan 24 dp yukarıya.
///
/// Süreler `motion.pointsRise` ve `motion.pointsRiseModern`. Etiket ekran
/// okuyucuya okunmaz (aynı bilgi geri bildirim hapında). Hareketi azalt
/// açıkken yükselme yoktur: etiket anında ve yerinde görünür, çağıran
/// kaldırana kadar durur. Pil dostu kalitede tek seferlik yükselme sürer.
class IyPointsRise extends StatefulWidget {
  /// Etiket kurar.
  const IyPointsRise({required this.points, super.key});

  /// Kazanılan ham puan.
  final int points;

  @override
  State<IyPointsRise> createState() => _IyPointsRiseState();
}

class _IyPointsRiseState extends State<IyPointsRise>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;
  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final iy = IyTheme.of(context);
    _reduce = IyVisualSettings.of(context).reduceMotion;
    if (_reduce) return;
    _controller
      ..duration = iy.palette == IyPalette.modern
          ? iy.motion.pointsRiseModern
          : iy.motion.pointsRise
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final text = AppLocalizations.of(context).roundPointsRise(widget.points);

    final TextStyle style;
    final double from, to;
    switch (palette) {
      case IyPalette.oyun:
        const w = IyDetail.riseOutlineWidthOyun;
        final outline = IyDetail.riseOutlineOyun;
        style = iy.type.display.copyWith(
          fontSize: IyDetail.riseSizeOyun,
          height: 1.1,
          letterSpacing: 0,
          color: iy.colors.gold,
          shadows: [
            Shadow(color: outline, offset: const Offset(0, w)),
            Shadow(color: outline, offset: const Offset(w, 0)),
            Shadow(color: outline, offset: const Offset(-w, 0)),
            Shadow(color: outline, offset: const Offset(0, -w)),
          ],
        );
        from = IyDetail.riseFromOyun;
        to = IyDetail.riseToOyun;
      case IyPalette.camNight:
      case IyPalette.camDay:
        style = iy.type.title.copyWith(
          fontSize: IyDetail.riseSizeCam,
          fontWeight: FontWeight.w700,
          height: 1.1,
          letterSpacing: 0,
          color: palette == IyPalette.camNight
              ? IyDetail.riseColorCamNight
              : iy.colors.success,
        );
        from = IyDetail.riseFromCam;
        to = IyDetail.riseToCam;
      case IyPalette.modern:
        style = iy.type.body.copyWith(
          fontSize: IyDetail.riseSizeModern,
          fontWeight: FontWeight.w800,
          height: 1.1,
          letterSpacing: 0,
          color: iy.components.feedbackCorrect.text,
        );
        from = IyDetail.riseFromModern;
        to = IyDetail.riseToModern;
    }

    final label = Text(text, style: style, maxLines: 1, softWrap: false);
    if (_reduce) return ExcludeSemantics(child: label);

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          // CSS `ease-out` her anahtar kare bölümünde ayrı uygulanır.
          final opacity = iyKeyframes(t, const [
            (0, 0),
            (IyDetail.risePeak, 1),
            (1, 0),
          ], curve: Curves.easeOut).clamp(0.0, 1.0);
          final double dy;
          var scale = 1.0;
          if (palette == IyPalette.oyun) {
            dy = iyKeyframes(t, [
              (0, from),
              (IyDetail.risePeak, 0),
              (1, to),
            ], curve: Curves.easeOut);
            scale = iyKeyframes(t, const [
              (0, IyDetail.riseScaleFromOyun),
              (IyDetail.risePeak, IyDetail.riseScalePeakOyun),
              (1, 1),
            ], curve: Curves.easeOut);
          } else {
            dy = iyKeyframes(t, [(0, from), (1, to)], curve: Curves.easeOut);
          }
          if (opacity <= 0) return Opacity(opacity: 0, child: child);
          return Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(0, dy),
              child: Transform.scale(scale: scale, child: child),
            ),
          );
        },
        child: label,
      ),
    );
  }
}
