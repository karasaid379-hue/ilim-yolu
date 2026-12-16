import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_glass_rim.dart';
import '../components/iy_surface.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_score.dart';
import 'score_clock.dart';
import 'score_shapes.dart';

/// Seri madalyonu (v3): ortada xN, arkasında 16 köşeli Nur yıldızı, altında
/// beş basamak noktası (x2…x6).
///
/// [streak] art arda doğru sayısıdır; 2'nin altında rozet görünmez, x6'da
/// kalır. Her artışta rozet büyür (`motion.streakPop`, 450 ms), seri
/// bozulunca söner (`motion.streakFade`, 250 ms). Seviye arttıkça yıldız
/// ışınları uzar ve ışıltı artar; x6'da tam altın hâle ve yavaş dönen ışınlar.
/// Oyun: alev ve kıvılcım, seviye renkleri; Cam: cam madalyon, içten nur;
/// Modern: sade hap ve beş nokta. Yüzde yazmaz.
///
/// Ekran okuyucu "Seri N" okur. Bütün efektler tek bir [AnimationController]
/// ile çizilir; "hareketi azalt" açıkken değişimler anlıktır ve döngüler
/// durur.
class IyStreakBadge extends StatefulWidget {
  /// Rozeti kurar.
  const IyStreakBadge({required this.streak, super.key});

  /// Art arda doğru sayısı (bu cevap dahil).
  final int streak;

  /// Gösterilen en büyük seviye.
  static const int maxLevel = StreakRules.maxBadge;

  /// Rozetin göründüğü en küçük seri.
  static const int minLevel = StreakRules.minBadge;

  /// [streak] değerinin rozet seviyesi (0: görünmez, 2–6). Kural
  /// `ilim_core`'daki [StreakRules.badgeLevel]'dadır.
  static int levelFor(int streak) => StreakRules.badgeLevel(streak);

  /// Rozetin yerleşim kutusunun (hap) üstüne ve altına taşan çizimin payı:
  /// Nur yıldızı, x6 hâlesi ve nabzı, ışıma ve basamak noktaları (en büyük
  /// seviye, x6). Çizim yerleşimi etkilemez; rozetleri alt alta dizen yerler
  /// (ör. birden çok satıra sarılan liste) satır aralığını buna göre ayırır.
  /// Hap yüksekliği metin ölçeğiyle büyüdüğü için bağlamdan hesaplanır.
  static EdgeInsets inkOverflow(BuildContext context) {
    final look = IyTheme.of(context).score.badge;
    final scaler = MediaQuery.textScalerOf(context);
    final content = math.max(
      scaler.scale(look.textSize),
      look.flame?.size ?? 0,
    );
    final h = math.max(look.height, content + 2 * look.borderWidth);
    final half = h / 2;
    final star = look.starOpacity > 0 ? h * look.starTo / 2 : 0.0;
    final glow = look.glow.a > 0
        ? h * look.starTo * 0.3 + look.glowBlurMax
        : 0.0;
    final halo = look.halo.a > 0 ? h * look.haloScale / 2 : 0.0;
    final shadow =
        half +
        math.max(
          look.outlineWidth,
          math.max(look.maxBlurMax, look.maxSpread) +
              look.shadow.offset.dy.abs() +
              look.shadow.blurRadius,
        );
    final common = [star, glow, halo, shadow].reduce(math.max);
    final dots = half + look.dotTop + look.dotSize + look.dotOutlineWidth / 2;
    final scale = math.max(1, look.maxScale);
    return EdgeInsets.only(
      top: scale * common - half,
      bottom: scale * math.max(common, dots) - half,
    );
  }

  @override
  State<IyStreakBadge> createState() => _IyStreakBadgeState();
}

class _IyStreakBadgeState extends State<IyStreakBadge>
    with SingleTickerProviderStateMixin {
  static const double _never = -1e9;

  late final ScoreClock _clock = ScoreClock(this);
  late int _level = IyStreakBadge.levelFor(widget.streak);

  /// Sönerken gösterilmeye devam eden seviye.
  late int _shownLevel = _level;
  double _popStart = _never;
  double _fadeStart = _never;
  bool _appearing = false;
  bool _motionOn = true;
  bool _loopsOn = true;
  late IyTheme _iy;

  @override
  void initState() {
    super.initState();
    _clock.controller.addListener(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _iy = IyTheme.of(context);
    final visual = IyVisualSettings.of(context);
    _motionOn = !visual.reduceMotion;
    _loopsOn = _motionOn && visual.quality != VisualQuality.batterySaver;
    if (!_motionOn) {
      _popStart = _never;
      _fadeStart = _never;
      _shownLevel = _level;
    }
    _updateClock();
  }

  @override
  void didUpdateWidget(IyStreakBadge old) {
    super.didUpdateWidget(old);
    final next = IyStreakBadge.levelFor(widget.streak);
    if (next == _level) return;
    final prev = _level;
    _level = next;
    final now = _clock.now;
    if (next > 0) {
      _shownLevel = next;
      _fadeStart = _never;
      if (_motionOn && (next > prev || widget.streak > old.streak)) {
        _appearing = prev == 0;
        _popStart = now;
      }
    } else if (_motionOn) {
      _fadeStart = now;
    } else {
      _shownLevel = 0;
    }
    _updateClock();
  }

  @override
  void dispose() {
    _clock.controller.removeListener(_tick);
    _clock.dispose();
    super.dispose();
  }

  bool _active(double start, Duration d, double now) =>
      now >= start && now < start + seconds(d);

  bool _needsClock(double now) {
    if (!_motionOn || _shownLevel == 0) return false;
    final look = _iy.score.badge;
    if (_active(_popStart, _iy.motion.streakPop, now)) return true;
    if (_active(_fadeStart, _iy.motion.streakFade, now)) return true;
    final fx = look.fx;
    if (fx != null && _active(_popStart, fx.duration, now)) return true;
    if (_loopsOn && _level > 0) {
      if (look.flame != null) return true;
      if (_level == IyStreakBadge.maxLevel) return true;
    }
    return false;
  }

  void _updateClock() {
    if (_needsClock(_clock.now)) {
      _clock.start();
    } else {
      _clock.stop();
    }
  }

  void _tick() {
    final now = _clock.now;
    if (_level == 0 &&
        _shownLevel > 0 &&
        !_active(_fadeStart, _iy.motion.streakFade, now)) {
      setState(() => _shownLevel = 0);
    }
    if (!_needsClock(now)) _clock.stop();
  }

  _BadgeFrame _frame() {
    final now = _clock.now;
    final look = _iy.score.badge;
    final motion = _iy.motion;
    double phase(Duration cycle) =>
        cycle <= Duration.zero ? 0 : (now / seconds(cycle)) % 1.0;

    var scale = 1.0;
    var turn = 0.0;
    var opacity = 1.0;
    if (_active(_popStart, motion.streakPop, now)) {
      final p = (now - _popStart) / seconds(motion.streakPop);
      final e = motion.easeStandard.transform(p);
      scale = keyframeValue(look.pop, e);
      turn = keyframeValue(look.popTurn, e);
      if (_appearing && look.pop.length > 1) {
        opacity = (e / look.pop[1].$1).clamp(0.0, 1.0);
      }
    }
    if (_level == 0 && _active(_fadeStart, motion.streakFade, now)) {
      final p = (now - _fadeStart) / seconds(motion.streakFade);
      opacity = 1 - p;
      scale = lerpDouble(1, 0.8, p)!;
    }
    final isMax = _shownLevel == IyStreakBadge.maxLevel;
    final maxLoop = _loopsOn && isMax;
    final maxPhase = phase(look.maxCycle);
    final pulse = maxLoop
        ? 0.5 - 0.5 * math.cos(2 * math.pi * maxPhase)
        : (isMax ? 0.5 : 0.0);
    double? fx;
    final fxLook = look.fx;
    if (fxLook != null && _active(_popStart, fxLook.duration, now)) {
      fx = (now - _popStart) / seconds(fxLook.duration);
    }
    final flame = look.flame;
    var flameScale = 1.0;
    var flameTurn = 0.0;
    if (flame != null && _loopsOn) {
      final w = 0.5 - 0.5 * math.cos(2 * math.pi * phase(flame.cycle));
      flameScale = lerpDouble(1, flame.scale, w)!;
      flameTurn = lerpDouble(-flame.turn, flame.turn, w)!;
    }
    return _BadgeFrame(
      level: _shownLevel,
      scale: scale * (isMax ? lerpDouble(1, look.maxScale, pulse)! : 1),
      turn: turn,
      opacity: opacity,
      pulse: isMax ? pulse : 0,
      haloTurn: maxLoop ? 2 * math.pi * phase(look.haloSpin) : 0,
      fx: fx,
      flameScale: flameScale,
      flameTurn: flameTurn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = _shownLevel;
    if (level == 0) return const SizedBox.shrink();
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = iy.score.badge;
    final isMax = level == IyStreakBadge.maxLevel;
    final base = look.font == IyFontRole.display
        ? iy.type.display
        : iy.type.body;
    final textStyle = base.copyWith(
      fontSize: look.textSize,
      fontWeight: FontWeight.values[look.textWeight ~/ 100 - 1],
      letterSpacing: look.tracking,
      color: isMax ? look.textMax : look.text,
      height: 1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final List<Color> fill;
    final List<double> stops;
    if (isMax) {
      fill = look.fillMax;
      stops = look.fillMaxStops;
    } else if (look.ladder && iy.colors.oyun != null) {
      final c = iy.colors.oyun!.streakLadder[level - IyStreakBadge.minLevel];
      fill = [c, c];
      stops = const [0, 1];
    } else {
      fill = look.fill;
      stops = look.fillStops;
    }

    final pill = AnimatedBuilder(
      animation: _clock.controller,
      builder: (context, _) {
        final f = _frame();
        final shadows = <BoxShadow>[
          // CSS’te ilk gölge üsttedir; Flutter sırayla çizer.
          if (look.outlineWidth > 0)
            BoxShadow(color: look.outline, spreadRadius: look.outlineWidth),
          if (look.shadow.color.a > 0) look.shadow,
          if (isMax && look.maxBlurMax > 0)
            BoxShadow(
              color: look.maxGlow,
              blurRadius: lerpDouble(
                look.maxBlurMin,
                look.maxBlurMax,
                f.pulse,
              )!,
            ),
          if (isMax && look.maxSpread > 0)
            BoxShadow(
              color: fade(look.maxGlow, 1 - f.pulse),
              spreadRadius: look.maxSpread * f.pulse,
            ),
        ];
        final flame = look.flame;
        // Kenar ve üst iç ışık cam yüzeylerin ortak reçetesiyle çizilir
        // ([IyGlassRim]): çerçeve dört kenarda eşit, ışık çerçevenin içinde
        // köşeleri izler. Çerçevenin yeri iç boşluğa eklenir (CSS kutusu).
        final bw = look.borderWidth;
        final finish = IyGlassFinish(
          rim: IyGlassRim(
            border: isMax ? look.borderMax : look.border,
            width: bw,
            sheen: look.insetHighlight,
          ),
          radius: iy.radii.chipRadius,
          child: Container(
            constraints: BoxConstraints(
              minHeight: look.height,
              minWidth: look.minWidth,
            ),
            padding: EdgeInsetsDirectional.only(
              start: look.padStart + bw,
              end: look.padEnd + bw,
              top: bw,
              bottom: bw,
            ),
            decoration: BoxDecoration(
              borderRadius: iy.radii.chipRadius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: fill,
                stops: stops,
              ),
              boxShadow: shadows,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (flame != null) ...[
                  Transform(
                    alignment: const Alignment(0, 0.6),
                    transform: Matrix4.identity()
                      ..rotateZ(f.flameTurn * math.pi / 180)
                      ..scaleByDouble(f.flameScale, f.flameScale, 1, 1),
                    child: CustomPaint(
                      size: Size.square(flame.size),
                      painter: _FlamePainter(flame),
                    ),
                  ),
                  SizedBox(width: look.gap),
                ],
                Text(l10n.streakBadgeText(level), style: textStyle),
              ],
            ),
          ),
        );
        // Cam: Yüksek'te tuvaldeki rozet bulanıklığı.
        return iy.palette.isCam
            ? IyBackdropBlur(
                blur: IyGlassBackdrop.streak,
                radius: iy.radii.chipRadius,
                child: finish,
              )
            : finish;
      },
    );

    return Semantics(
      container: true,
      liveRegion: true,
      label: l10n.streakBadgeLabel(level),
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _clock.controller,
          builder: (context, child) {
            final f = _frame();
            return Opacity(
              opacity: f.opacity.clamp(0.0, 1.0),
              child: Transform.rotate(
                angle: f.turn * math.pi / 180,
                child: Transform.scale(scale: f.scale, child: child),
              ),
            );
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _BadgeBackPainter(
                    look: look,
                    frame: _frame,
                    repaint: _clock.controller,
                  ),
                ),
              ),
              pill,
              Positioned.fill(
                child: CustomPaint(
                  painter: _BadgeFrontPainter(
                    look: look,
                    frame: _frame,
                    repaint: _clock.controller,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@immutable
class _BadgeFrame {
  const _BadgeFrame({
    required this.level,
    required this.scale,
    required this.turn,
    required this.opacity,
    required this.pulse,
    required this.haloTurn,
    required this.fx,
    required this.flameScale,
    required this.flameTurn,
  });

  final int level;
  final double scale, turn, opacity, pulse, haloTurn, flameScale, flameTurn;
  final double? fx;
}

/// Seviye oranı: x2 → 0, x6 → 1.
double _levelT(int level) =>
    ((level - IyStreakBadge.minLevel) /
            (IyStreakBadge.maxLevel - IyStreakBadge.minLevel))
        .clamp(0.0, 1.0);

/// Hapın arkası: x6 hâlesi, ışıltı ve Nur yıldızı (hap sınırlarının dışına
/// taşar; yerleşimi etkilemez).
class _BadgeBackPainter extends CustomPainter {
  _BadgeBackPainter({required this.look, required this.frame, super.repaint});

  final IyStreakBadgeLook look;
  final _BadgeFrame Function() frame;

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame();
    if (f.level == 0) return;
    final c = size.center(Offset.zero);
    final h = size.height;
    final t = _levelT(f.level);
    final isMax = f.level == IyStreakBadge.maxLevel;
    if (isMax && look.halo.a > 0 && look.haloScale > 0) {
      final r = h * look.haloScale / 2;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(colors: [look.halo, fade(look.halo, 0)])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
    if (look.starOpacity <= 0) return;
    final d = h * lerpDouble(look.starFrom, look.starTo, t)!;
    final glowBlur =
        look.glowBlurMax * (f.level - 1) / (IyStreakBadge.maxLevel - 1);
    if (look.glow.a > 0 && glowBlur > 0) {
      canvas.drawCircle(c, d * 0.3, glowPaint(look.glow, glowBlur));
    }
    paintNurStar(canvas, c, d, opacity: look.starOpacity, rotation: f.haloTurn);
  }

  @override
  bool shouldRepaint(_BadgeBackPainter old) => true;
}

/// Hapın önü ve altı: basamak noktaları ve artış efekti.
class _BadgeFrontPainter extends CustomPainter {
  _BadgeFrontPainter({required this.look, required this.frame, super.repaint});

  final IyStreakBadgeLook look;
  final _BadgeFrame Function() frame;

  // Tuvaldeki kıvılcım yönleri (Oyun-Soru `sp1`…`sp4` uç noktaları).
  static const List<Offset> _sparkDirections = [
    Offset(-0.707, -0.707),
    Offset(0.581, -0.814),
    Offset(0.832, 0.555),
    Offset(-0.894, 0.447),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame();
    if (f.level == 0) return;
    // Beş basamak noktası: x2'de bir, x6'da beş dolu.
    const count = IyStreakBadge.maxLevel - 1;
    final filled = f.level - 1;
    final total = count * look.dotSize + (count - 1) * look.dotGap;
    final y = size.height + look.dotTop + look.dotSize / 2;
    var x = (size.width - total) / 2 + look.dotSize / 2;
    for (var i = 0; i < count; i++) {
      final c = Offset(x, y);
      canvas.drawCircle(
        c,
        look.dotSize / 2,
        Paint()..color = i < filled ? look.dotOn : look.dotOff,
      );
      if (look.dotOutlineWidth > 0) {
        canvas.drawCircle(
          c,
          look.dotSize / 2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = look.dotOutlineWidth
            ..color = look.dotOutline,
        );
      }
      x += look.dotSize + look.dotGap;
    }

    final fx = look.fx;
    final p = f.fx;
    if (fx == null || p == null) return;
    final center = size.center(Offset.zero);
    if (fx.spark) {
      for (var i = 0; i < _sparkDirections.length; i++) {
        // Kıvılcımlar sırayla çıkar; her biri sürenin %55'i kadar yaşar.
        final local = (p - i * 0.15) / 0.55;
        if (local < 0 || local > 1) continue;
        final opacity = local < 0.3 ? local / 0.3 : 1 - (local - 0.3) / 0.7;
        final pos = center + _sparkDirections[i] * fx.travel * local;
        final s = fx.size * lerpDouble(fx.scale.first, fx.scale.last, local)!;
        canvas
          ..save()
          ..translate(pos.dx, pos.dy)
          ..rotate(math.pi / 4);
        final rect = Rect.fromCenter(center: Offset.zero, width: s, height: s);
        if (fx.glow.a > 0) {
          canvas.drawRect(rect, glowPaint(fade(fx.glow, opacity), s));
        }
        canvas
          ..drawRect(rect, Paint()..color = fade(fx.color, opacity))
          ..restore();
      }
    } else {
      final e = Curves.easeOut.transform(p);
      final scale = lerpDouble(fx.scale.first, fx.scale.last, e)!;
      final rect = Rect.fromCenter(
        center: center,
        width: size.width * scale,
        height: size.height * scale,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = fx.size
          ..color = fade(fx.color, 1 - p),
      );
    }
  }

  @override
  bool shouldRepaint(_BadgeFrontPainter old) => true;
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.look);

  final IyStreakFlameLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24;
    canvas
      ..save()
      ..scale(s);
    final path = flamePath();
    canvas
      ..drawPath(
        path,
        Paint()
          ..shader = verticalShader(
            const Rect.fromLTWH(0, 0, 24, 24),
            look.fill,
            look.stops,
          ),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = look.strokeWidth
          ..color = look.stroke,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_FlamePainter old) => old.look != look;
}
