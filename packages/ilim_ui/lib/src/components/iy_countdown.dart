import 'dart:async';
import 'dart:math' as math;

import 'package:ilim_core/ilim_core.dart' show trUpper;
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../backgrounds/cam_zemin_text_scrim.dart';
import '../foundation/iy_keyframes.dart';
import '../foundation/iy_visual_settings.dart';
import '../motifs/motif_geometry.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_colors.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_glass_rim.dart';
import 'iy_inset_shadow.dart';
import 'iy_surface.dart';

/// Tur başlamadan önceki geri sayım ("3, 2, 1, Hazır ol").
///
/// Her adım [stepDuration] sürer (varsayılan `motion.countdownStep`, 1000 ms).
/// Son adımdan sonra [onFinished] bir kez çağrılır. Halka adım boyunca
/// boşalır; "hareketi azalt" açıkken halka dolu kalır ve Oyun'daki dönen
/// yıldız durur, sayılar yine her adımda değişir. Her yeni sayı ekran
/// okuyucuya duyurulur.
class IyCountdown extends StatefulWidget {
  /// Geri sayım kurar.
  const IyCountdown({
    this.from = 3,
    this.stepDuration,
    this.onFinished,
    this.subtitle,
    this.label,
    this.running = true,
    super.key,
  }) : assert(from > 0, 'from pozitif olmalı');

  /// Başlangıç sayısı.
  final int from;

  /// Adım süresi; verilmezse temanın `countdownStep` değeri.
  final Duration? stepDuration;

  /// Sayım bitince.
  final VoidCallback? onFinished;

  /// Sayının altındaki satır (ör. "Karışık · Orta · 10 soru").
  final String? subtitle;

  /// "Hazır ol" metni; verilmezse ARB'deki varsayılan.
  final String? label;

  /// `false` ise sayaç ilerlemez (galeri ve ekran görüntüleri için).
  final bool running;

  @override
  State<IyCountdown> createState() => _IyCountdownState();
}

class _IyCountdownState extends State<IyCountdown>
    with TickerProviderStateMixin {
  late int _current = widget.from;
  late final AnimationController _step = AnimationController(vsync: this);

  /// Her yeni sayının giriş animasyonu (`.pop` / `.num`).
  late final AnimationController _pop = AnimationController(vsync: this);

  /// Cam diskindeki çokgenlerin yavaş dönüşü (`.turn 24s linear`).
  late final AnimationController _turn = AnimationController(vsync: this);
  Timer? _timer;
  bool _started = false;
  bool _finished = false;

  /// Hareketi azalt açıkken halka animasyonu yoktur; geçen süre bununla ölçülür.
  final Stopwatch _stepWatch = Stopwatch();
  bool _reduce = false;
  Duration _stepDuration = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final iy = IyTheme.of(context);
    _reduce = IyVisualSettings.of(context).reduceMotion;
    _stepDuration = widget.stepDuration ?? iy.motion.countdownStep;
    _step.duration = _stepDuration;
    _pop.duration = Duration(
      milliseconds: switch (iy.palette) {
        IyPalette.oyun => IyDetail.answerCorrectMsOyun,
        IyPalette.modern => IyDetail.countdownNumMsModern,
        _ => IyDetail.answerCorrectMsCam,
      }.round(),
    );
    _turn.duration = Duration(
      milliseconds: IyDetail.countdownPolygonTurnMs.round(),
    );
    if (_reduce) {
      _turn
        ..stop()
        ..value = 0;
      _pop.value = 1;
    } else if (iy.palette.isCam && !_turn.isAnimating) {
      _turn.repeat();
    }
    if (!_started && widget.running) {
      _started = true;
      _begin();
    } else if (!_started) {
      // Başlamamış (duraklatılmış) sayaçta ilk sayı giriş hareketi olmadan
      // görünür; yoksa halka içi boş kalır ve durum yalnızca "Hazır ol"
      // yazısından anlaşılır.
      _pop.value = 1;
    }
  }

  @override
  void didUpdateWidget(IyCountdown old) {
    super.didUpdateWidget(old);
    if (!widget.running) {
      if (old.running) _pause();
    } else if (!old.running) {
      if (!_started) {
        _started = true;
        _begin();
      } else {
        _resume();
      }
    }
  }

  /// Yeni bir adım başlatır.
  void _begin() {
    _step.value = 0;
    if (_reduce) {
      _pop.value = 1;
    } else {
      _pop.forward(from: 0);
    }
    _stepWatch
      ..reset()
      ..start();
    if (!_reduce) _step.forward();
    _timer = Timer(_stepDuration, _tick);
  }

  /// Bir adım doldu: sayıyı azaltır ya da sayımı bitirir.
  void _tick() {
    if (!mounted || !widget.running) return;
    if (_current <= 1) {
      _finished = true;
      _stepWatch.stop();
      _step.stop();
      widget.onFinished?.call();
      return;
    }
    setState(() => _current -= 1);
    _begin();
  }

  void _pause() {
    _timer?.cancel();
    _stepWatch.stop();
    _step.stop();
  }

  /// Duraklatılmış sayımı içinde bulunulan adımın kalan süresiyle sürdürür;
  /// adım başa sarılmaz ve son adım dolunca [IyCountdown.onFinished] çağrılır.
  void _resume() {
    if (_finished) return;
    final elapsed = _reduce ? _stepWatch.elapsed : _stepDuration * _step.value;
    final remaining = _stepDuration - elapsed;
    _stepWatch.start();
    if (!_reduce) _step.forward();
    _timer?.cancel();
    _timer = Timer(remaining.isNegative ? Duration.zero : remaining, _tick);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pop.dispose();
    _turn.dispose();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final palette = iy.palette;
    final comp = iy.components;
    final c = iy.colors;
    final size = comp.countdownSize;
    final index = (widget.from - _current).clamp(0, 2);

    final numberStyle = switch (palette) {
      IyPalette.oyun => iy.type.display.copyWith(
        fontSize: comp.countdownNumberSize,
        height: 1,
        color: c.text,
      ),
      IyPalette.modern => iy.type.title.copyWith(
        fontSize: comp.countdownNumberSize,
        fontWeight: FontWeight.w800,
        letterSpacing: IyDetail.countdownNumberSpacingModern,
        height: 1,
        color: c.text,
      ),
      _ => iy.type.display.copyWith(
        fontSize: comp.countdownNumberSize,
        fontWeight: FontWeight.w300,
        letterSpacing: 0,
        height: 1,
        color: c.text,
        // Işıma rengi rakama özgüdür: 3 turkuaz, 2 açık mavi, 1 krem.
        shadows: [
          Shadow(
            color: _ringColor(c, palette, index).withValues(
              alpha: index == 2
                  ? IyDetail.countdownTextGlowAlphaLast
                  : IyDetail.countdownTextGlowAlpha,
            ),
            blurRadius: IyDetail.countdownTextGlowBlur,
          ),
        ],
      ),
    };

    final ringColors = [for (var i = 0; i < 3; i++) _ringColor(c, palette, i)];
    final ringTrack = palette == IyPalette.modern
        ? comp.timerTrack
        : c.text.withValues(alpha: IyDetail.countdownRingTrackAlpha);
    final ringWidth = switch (palette) {
      IyPalette.modern => IyDetail.countdownRingWidthModern,
      _ => IyDetail.countdownRingWidth,
    };

    Widget disc() {
      switch (palette) {
        case IyPalette.oyun:
          final o = c.oyun!;
          return _SpinningStar(
            size: size,
            fillTop: o.goldTop,
            fillMid: o.goldMid,
            fillBottom: o.goldBottom,
            stroke: c.surface,
            spin: !_reduce,
          );
        case IyPalette.camNight:
        case IyPalette.camDay:
          final spec = iy.glass.surface;
          return IyOuterShadow(
            shadows: [
              BoxShadow(
                color: c.accentStrong.withValues(
                  alpha: IyDetail.countdownOrbGlowAlpha,
                ),
                blurRadius: IyDetail.countdownOrbGlowBlur,
              ),
            ],
            radius: BorderRadius.circular(size),
            // Disk, öteki cam yüzeylerle aynı kenar ve üst iç ışıkla çizilir
            // ([IyGlassRim]; ışık tuvaldeki `inset 0 1px 0 rgba(255,255,255,.4)`).
            // Yüksek'te disk tuvaldeki `.g` bulanıklığıyla çizilir.
            child: IyBackdropBlur(
              blur: GlassBlur(blur: spec.blur, saturate: spec.saturate),
              circle: true,
              child: IyGlassFinish(
                rim: IyGlassRim(
                  border: spec.border,
                  sheen: IyDetail.countdownOrbInset.color,
                ),
                circle: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: cssAngleGradient([spec.fillTop, spec.fillBottom]),
                  ),
                  child: SizedBox.square(dimension: size),
                ),
              ),
            ),
          );
        case IyPalette.modern:
          return SizedBox.square(dimension: size);
      }
    }

    final stack = SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: disc()),
          if (palette.isCam)
            Positioned.fill(
              child: RotationTransition(
                turns: _turn,
                child: const CustomPaint(painter: _PolygonPainter()),
              ),
            ),
          if (palette != IyPalette.oyun)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _step,
                builder: (context, _) => CustomPaint(
                  painter: _RingPainter(
                    progress: _reduce ? 1 : 1 - _step.value,
                    track: ringTrack,
                    fill: ringColors[index],
                    width: ringWidth,
                    inset: palette == IyPalette.modern
                        ? IyDetail.countdownRingInsetModern
                        : IyDetail.countdownRingInset,
                  ),
                ),
              ),
            ),
          AnimatedBuilder(
            animation: _pop,
            builder: (context, child) {
              final t = _pop.value;
              final ({double scale, double opacity}) v = switch (palette) {
                IyPalette.oyun => iyPopOyun(t),
                IyPalette.modern => (
                  scale: iyKeyframes(t, const [
                    (0, IyDetail.countdownNumFromModern),
                    (IyDetail.countdownNumPopAt, 1),
                    (1, 1),
                  ], curve: Curves.easeOut),
                  opacity: iyKeyframes(t, const [
                    (0, 0),
                    (IyDetail.countdownNumPopAt, 1),
                    (1, 1),
                  ], curve: Curves.easeOut),
                ),
                _ => iyPopCam(t),
              };
              return Opacity(
                opacity: v.opacity,
                child: Transform.scale(scale: v.scale, child: child),
              );
            },
            child: Text('$_current', style: numberStyle),
          ),
        ],
      ),
    );

    final labelStyle = switch (palette) {
      IyPalette.oyun => iy.type.display.copyWith(
        fontSize: IyDetail.countdownLabelSizeOyun,
        height: 1,
        color: c.onBackground,
        shadows: [
          Shadow(
            color: IyDetail.countdownLabelShadowOyun.color,
            offset: IyDetail.countdownLabelShadowOyun.offset,
          ),
        ],
      ),
      IyPalette.modern => iy.type.title.copyWith(
        fontSize: IyDetail.countdownLabelSizeModern,
        fontWeight: FontWeight.w800,
        color: c.text,
      ),
      _ => iy.type.title.copyWith(
        fontSize: IyDetail.countdownLabelSizeCam,
        color: c.text,
      ),
    };

    final spokenText =
        widget.label ??
        (palette == IyPalette.oyun
            ? l10n.countdownReadyOyun
            : l10n.countdownReady);
    final readyText = palette == IyPalette.oyun && widget.label == null
        ? trUpper(spokenText)
        : spokenText;
    final gap = switch (palette) {
      IyPalette.oyun => IyDetail.countdownGapOyun,
      IyPalette.modern => IyDetail.countdownGapModern,
      _ => IyDetail.countdownGapCam,
    };

    Widget? subtitle;
    if (widget.subtitle != null) {
      switch (palette) {
        case IyPalette.oyun:
          subtitle = IySurface(
            radius: iy.radii.chipRadius,
            depth: IyDetail.countdownSubDepthOyun,
            padding: const EdgeInsets.symmetric(
              horizontal: IyDetail.countdownSubPillPadX,
              vertical: IyDetail.countdownSubPillPadYOyun,
            ),
            child: Text(
              widget.subtitle!,
              style: iy.type.label.copyWith(
                color: c.text,
                fontSize: IyDetail.countdownSubSizeOyun,
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
            ),
          );
        case IyPalette.camNight:
        case IyPalette.camDay:
          subtitle = IySurface(
            kind: IySurfaceKind.soft,
            radius: iy.radii.chipRadius,
            padding: const EdgeInsets.symmetric(
              horizontal: IyDetail.countdownSubPillPadX,
              vertical: IyDetail.countdownSubPillPadYCam,
            ),
            child: Text(
              widget.subtitle!,
              style: iy.type.label.copyWith(
                // Açık alt yazı tuvalde yalnızca gece camındadır.
                color: palette == IyPalette.camNight
                    ? IyDetail.countdownSubCam
                    : c.text,
                fontSize: IyDetail.countdownSubSizeCam,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
          );
        case IyPalette.modern:
          subtitle = Text(
            widget.subtitle!,
            style: iy.type.body.copyWith(
              color: c.textMuted,
              fontSize: IyDetail.countdownSubSizeModern,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          );
      }
    }

    // Cam: üç noktalı adım göstergesi (yanan noktalar sayıya göre dolar).
    Widget? dots;
    if (palette.isCam) {
      final lit = ringColors.first;
      dots = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: IyDetail.countdownDotGap),
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _current <= 3 - i
                    ? lit
                    : c.text.withValues(alpha: IyDetail.countdownDotOffAlpha),
                boxShadow: _current <= 3 - i
                    ? [
                        BoxShadow(
                          color: lit.withValues(
                            alpha: IyDetail.countdownDotGlowAlpha,
                          ),
                          blurRadius: IyDetail.countdownDotGlowBlur,
                        ),
                      ]
                    : null,
              ),
              child: const SizedBox.square(
                dimension: IyDetail.countdownDotSize,
              ),
            ),
          ],
        ],
      );
    }

    return Semantics(
      container: true,
      liveRegion: true,
      label: '${l10n.countdownStep(_current)}, $spokenText',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            stack,
            SizedBox(height: gap),
            // Cam'da "Hazır ol" zemine doğrudan konan metindir: gece
            // zemininin parlayan anlarında da 4.5:1 kalsın diye okunurluk
            // katmanı üstünde durur (gündüz saydam; docs/06 CamZemin).
            if (palette.isCam)
              CamZeminTextScrim(
                child: Text(
                  readyText,
                  style: labelStyle,
                  textAlign: TextAlign.center,
                ),
              )
            else
              Text(readyText, style: labelStyle, textAlign: TextAlign.center),
            if (dots != null) ...[SizedBox(height: gap), dots],
            if (subtitle != null) ...[SizedBox(height: gap), subtitle],
          ],
        ),
      ),
    );
  }

  /// Halka ve rakam ışıması rengi: Cam'da rakama özgü, diğer temalarda vurgu.
  static Color _ringColor(IyColors c, IyPalette palette, int index) {
    if (!palette.isCam) return c.accent;
    if (palette == IyPalette.camDay) {
      return index == 0 ? c.accent : c.accentStrong;
    }
    return [c.accent, c.brand.acikMavi, c.brand.inci][index];
  }
}

/// Cam diskinin içinde dönen iki hatem çokgeni (tuvalde 200 birimlik viewBox).
class _PolygonPainter extends CustomPainter {
  const _PolygonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 200;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * IyDetail.countdownPolygonRadius;
    void polygon(List<Offset> points, Color color, double width) {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * unit
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    }

    polygon(
      hatem8Points(center, radius),
      IyDetail.countdownPolygonHatemColor,
      IyDetail.countdownPolygonStrokeHatem,
    );
    final turn = IyDetail.countdownPolygonStarTurnDeg * math.pi / 180;
    polygon(
      [
        for (final p in hatem8Points(center, radius))
          center + _rotate(p - center, turn),
      ],
      IyDetail.countdownPolygonStarColor,
      IyDetail.countdownPolygonStrokeStar,
    );
  }

  static Offset _rotate(Offset v, double a) => Offset(
    v.dx * math.cos(a) - v.dy * math.sin(a),
    v.dx * math.sin(a) + v.dy * math.cos(a),
  );

  @override
  bool shouldRepaint(_PolygonPainter old) => false;
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.fill,
    required this.width,
    required this.inset,
  });

  /// Halkanın kenardan içeri payı (boyutun oranı; tuvalde r92/200 ve r54/120).
  final double inset;

  final double progress;
  final Color track;
  final Color fill;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final arc = (Offset.zero & size).deflate(size.shortestSide * inset);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(arc, 0, 2 * math.pi, false, paint..color = track)
      ..drawArc(
        arc,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        paint..color = fill,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.track != track ||
      old.fill != fill ||
      old.width != width ||
      old.inset != inset;
}

/// Oyun geri sayımının arkasında yavaşça dönen altın hatem yıldızı.
class _SpinningStar extends StatefulWidget {
  const _SpinningStar({
    required this.size,
    required this.fillTop,
    required this.fillMid,
    required this.fillBottom,
    required this.stroke,
    required this.spin,
  });

  final double size;
  final Color fillTop, fillMid, fillBottom, stroke;
  final bool spin;

  @override
  State<_SpinningStar> createState() => _SpinningStarState();
}

class _SpinningStarState extends State<_SpinningStar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _c.duration = IyTheme.of(context).motion.countdownStarSpin;
    if (widget.spin && !_c.isAnimating) _c.repeat();
  }

  @override
  void didUpdateWidget(_SpinningStar old) {
    super.didUpdateWidget(old);
    if (widget.spin && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.spin) {
      _c
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _c,
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: _StarPainter(
        top: widget.fillTop,
        mid: widget.fillMid,
        bottom: widget.fillBottom,
        stroke: widget.stroke,
      ),
    ),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.top,
    required this.mid,
    required this.bottom,
    required this.stroke,
  });

  final Color top, mid, bottom, stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.shortestSide * 0.04;
    final radius = size.shortestSide / 2 - strokeWidth / 2;
    final points = hatem8Points(size.center(Offset.zero), radius);
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas
      ..drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, mid, bottom],
            stops: const [0, 0.45, 1],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeJoin = StrokeJoin.round
          ..color = stroke,
      );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.top != top ||
      old.mid != mid ||
      old.bottom != bottom ||
      old.stroke != stroke;
}
