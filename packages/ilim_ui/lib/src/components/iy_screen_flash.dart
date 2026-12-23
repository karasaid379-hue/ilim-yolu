import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../foundation/iy_keyframes.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import 'iy_feedback_pill.dart';

/// Cevaptan sonra bütün ekranı kaplayan, tek seferlik geri bildirim
/// parlaması (tuval `*-Soru.dc.html`).
///
/// - Cam: `flash .9s ease-out`; opaklık 0 → 1 (%18) → 0; merkezi ekranın
///   %50 / %62'sinde olan radyal degrade (doğru yeşil, yanlış kırmızı),
///   %70'te saydam.
/// - Modern: `fade .9s`; opaklık 0 → 1 (%20) → 0; kenarlarda ince iç halka
///   ve iç ışıma.
/// - Oyun: tuvalde tam ekran parlama yoktur; hiçbir şey çizilmez.
///
/// "Süre doldu"da parlama yoktur. Hareketi azalt, platformun "animasyonları
/// kapat" ayarı ve Pil dostu kalitede parlama hiç çizilmez: bilgi hap, simge
/// ve şık durumuyla zaten verilir. Dokunuşu engellemez, ekran okuyucuya
/// girmez. Süre `motion.flash`; yeni bir parlama için yeni anahtarla kurulur.
class IyScreenFlash extends StatefulWidget {
  /// Parlama kurar.
  const IyScreenFlash({required this.kind, super.key});

  /// Geri bildirim türü.
  final IyFeedbackKind kind;

  @override
  State<IyScreenFlash> createState() => _IyScreenFlashState();
}

class _IyScreenFlashState extends State<IyScreenFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;
  bool _enabled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final iy = IyTheme.of(context);
    final visual = IyVisualSettings.of(context);
    _enabled =
        iy.palette != IyPalette.oyun &&
        widget.kind != IyFeedbackKind.late &&
        visual.animateBackground;
    if (!_enabled) return;
    _controller
      ..duration = iy.motion.flash
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_enabled) return const SizedBox.shrink();
    final palette = IyTheme.of(context).palette;
    final correct = widget.kind == IyFeedbackKind.correct;
    final peak = palette == IyPalette.modern
        ? IyDetail.flashPeakModern
        : IyDetail.flashPeakCam;
    return IgnorePointer(
      child: ExcludeSemantics(
        // Kendi boyama sınırı: parlama sürerken alttaki sayfa her karede
        // yeniden boyanmaz.
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              // CSS `ease-out` her anahtar kare bölümünde ayrı uygulanır.
              final opacity = iyKeyframes(_controller.value, [
                (0, 0),
                (peak, 1),
                (1, 0),
              ], curve: Curves.easeOut).clamp(0.0, 1.0);
              if (opacity <= 0) return const SizedBox.expand();
              return CustomPaint(
                painter: palette == IyPalette.modern
                    ? _ModernFlashPainter(correct: correct, opacity: opacity)
                    : _CamFlashPainter(correct: correct, opacity: opacity),
              );
            },
          ),
        ),
      ),
    );
  }
}

Color _scaled(Color color, double opacity) =>
    color.withValues(alpha: color.a * opacity);

/// Cam: `radial-gradient(circle at 50% 62%, renk, saydam 70%)`. CSS'te
/// dairenin boyu en uzak köşeye uzaklıktır.
class _CamFlashPainter extends CustomPainter {
  const _CamFlashPainter({required this.correct, required this.opacity});

  final bool correct;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = Offset(
      size.width / 2,
      size.height * IyDetail.flashCenterYCam,
    );
    final radius = [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ].map((c) => (c - center).distance).reduce(math.max);
    if (radius <= 0) return;
    final color = _scaled(
      correct ? IyDetail.flashCorrectCam : IyDetail.flashWrongCam,
      opacity,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, IyDetail.flashCenterYCam * 2 - 1),
          radius: radius / size.shortestSide,
          colors: [color, color.withValues(alpha: 0)],
          stops: const [0, IyDetail.flashStopCam],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_CamFlashPainter old) =>
      old.correct != correct || old.opacity != opacity;
}

/// Modern: `box-shadow: inset 0 0 0 4px halka, inset 0 0 60px ışıma`.
class _ModernFlashPainter extends CustomPainter {
  const _ModernFlashPainter({required this.correct, required this.opacity});

  final bool correct;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ring = _scaled(
      correct ? IyDetail.flashRingCorrectModern : IyDetail.flashRingWrongModern,
      opacity,
    );
    final glow = _scaled(
      correct ? IyDetail.flashGlowCorrectModern : IyDetail.flashGlowWrongModern,
      opacity,
    );
    canvas
      ..save()
      ..clipRect(rect);
    // İç ışıma: kutunun dışı bulanık çizilir, içeri sızan kısmı kalır.
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect.inflate(IyDetail.flashGlowModern * 2)),
      Path()..addRect(rect),
    );
    canvas
      ..drawPath(
        outside,
        Paint()
          ..color = glow
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            Shadow.convertRadiusToSigma(IyDetail.flashGlowModern),
          ),
      )
      ..drawRect(
        rect.deflate(IyDetail.flashRingModern / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = IyDetail.flashRingModern
          ..color = ring,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ModernFlashPainter old) =>
      old.correct != correct || old.opacity != opacity;
}
