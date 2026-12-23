import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_glyph.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_components.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_inset_shadow.dart';
import 'iy_pressable.dart';
import 'iy_surface.dart';

/// Ana ekrandaki büyük yuvarlak "başlat" düğmesi (184–200 dp).
///
/// Oyun'da zıplar (`bob`, 2,4 sn), Cam'da nefes alır ve iki halka yayar
/// (4,8 sn), Modern'de hafifçe nefes alır (4 sn). "Hareketi azalt" açıkken bu
/// döngülerin hiçbiri çalışmaz. Cam'daki küre saydam degrade ve ışımayla
/// çizilir; Yüksek kalitede arkası tuvaldeki gibi gerçekten bulanır
/// ([IyGlassBackdrop.orb]: 14, saturate 1.8).
class IyStartButton extends StatefulWidget {
  /// Düğme kurar.
  const IyStartButton({
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.progress,
    this.semanticLabel,
    super.key,
  });

  /// Büyük etiket (ör. "Başlat"); Oyun ve Cam'da büyük harfe çevrilir.
  final String label;

  /// Etiketin altındaki küçük satır.
  final String? subtitle;

  /// Etiketin üstündeki simge; verilmezse tuvaldeki ▶ (etiket renginde).
  final Widget? icon;

  /// Modern'de düğmenin çevresindeki günlük hedef halkası (0–1). Diğer
  /// temalarda yok sayılır.
  final double? progress;

  /// Dokunulunca.
  final VoidCallback? onPressed;

  /// Ekran okuyucu etiketi; verilmezse [label] ve [subtitle].
  final String? semanticLabel;

  @override
  State<IyStartButton> createState() => _IyStartButtonState();
}

class _IyStartButtonState extends State<IyStartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final iy = IyTheme.of(context);
    final visual = IyVisualSettings.of(context);
    _controller.duration = switch (iy.palette) {
      IyPalette.oyun => iy.motion.startBreathOyun,
      IyPalette.camNight || IyPalette.camDay => iy.motion.startBreathCam,
      IyPalette.modern => iy.motion.startBreathModern,
    };
    if (visual.reduceMotion) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 0 → 1 → 0 yumuşak tek tepe (CSS `ease-in-out` ile `alternate`).
  double get _wave => (1 - math.cos(_controller.value * 2 * math.pi)) / 2;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final comp = iy.components;
    final size = comp.startSize;
    final semantic =
        widget.semanticLabel ??
        [
          widget.label,
          if (widget.subtitle != null) widget.subtitle!,
        ].join(', ');

    return IyPressable(
      onPressed: widget.onPressed,
      semanticLabel: semantic,
      minSize: size,
      focusRadius: BorderRadius.circular(size),
      // Durağan gövde (degrade, gölge, metin) basışta bir kez kurulur ve
      // `AnimatedBuilder`'a hazır verilir; her karede yalnızca dönüşüm ve
      // halka saydamlığı yeniden kurulur. `RepaintBoundary` döngünün yeniden
      // boyamasını düğmeyle sınırlar.
      builder: (context, state) => RepaintBoundary(
        child: switch (palette) {
          IyPalette.oyun => _oyun(iy, state.pressed),
          IyPalette.camNight || IyPalette.camDay => _cam(iy),
          IyPalette.modern => _modern(iy),
        },
      ),
    );
  }

  Widget _content(IyTheme iy, {required Color color, required Color sub}) {
    final palette = iy.palette;
    final gap = switch (palette) {
      IyPalette.oyun => IyDetail.startGapOyun,
      IyPalette.modern => IyDetail.startGapModern,
      _ => IyDetail.startGapCam,
    };
    final caps = palette != IyPalette.modern;
    final labelStyle = switch (palette) {
      IyPalette.oyun => iy.type.display.copyWith(
        fontSize: iy.components.startLabelSize,
        height: 1,
      ),
      IyPalette.modern => iy.type.title.copyWith(
        fontSize: iy.components.startLabelSize,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
      _ => iy.type.display.copyWith(
        fontSize: iy.components.startLabelSize,
        fontWeight: FontWeight.w700,
        letterSpacing: 3,
        height: 1.1,
      ),
    }.copyWith(color: color);
    // Küre sabit boyutludur; etiket ve alt yazı tek satırdır (sözcük ortasından
    // bölünmez). Büyük metin ölçeğinde içerik küreye sığmazsa bir bütün olarak
    // orantılı küçültülür ([_FitInCircle]); sığdığı sürece ölçek 1'dir.
    return _FitInCircle(
      inset: iy.spacing.s,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.icon ??
              IyGlyphIcon(
                IyGlyph.play,
                size: switch (palette) {
                  IyPalette.oyun => IyDetail.startPlayIconOyun,
                  IyPalette.modern => IyDetail.startPlayIconModern,
                  _ => IyDetail.startPlayIconCam,
                },
                color: color,
              ),
          SizedBox(height: gap),
          Text(
            caps ? trUpper(widget.label) : widget.label,
            style: labelStyle,
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
          ),
          if (widget.subtitle != null) ...[
            SizedBox(height: gap),
            _subtitleScrim(
              iy,
              Text(
                widget.subtitle!,
                style: iy.type.caption.copyWith(
                  color: sub,
                  fontSize: IyDetail.startSubtitleSize,
                  // Tuvalde alt yazının ağırlığı belirtilmemiştir (400).
                  fontWeight: palette == IyPalette.oyun
                      ? null
                      : FontWeight.w400,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Alt yazının altındaki kontrast katmanı
  /// ([IyComponents.startSubtitleScrim]); saydamsa katman çizilmez.
  Widget _subtitleScrim(IyTheme iy, Widget text) {
    final scrim = IyComponents.startSubtitleScrim(
      iy.palette,
      highContrast: iy.highContrast,
    );
    if (scrim.a == 0) return text;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scrim,
        borderRadius: iy.radii.chipRadius,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: iy.spacing.xs),
        child: text,
      ),
    );
  }

  Widget _oyun(IyTheme iy, bool pressed) {
    final comp = iy.components;
    final o = iy.colors.oyun!;
    final depth = iy.shadows.depthStartButton;
    final ring = comp.startRing;
    final shift = pressed ? depth * IyDetail.pressDepthFraction : 0.0;
    final size = comp.startSize;
    final face = RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: o.green,
          boxShadow: [
            // Basılıyken (.go:active) zemin gölgesi kalkar: yalnızca alt kenar
            // ve beyaz halka kalır.
            if (!pressed)
              BoxShadow(
                color: comp.startShadow,
                offset: const Offset(0, IyDetail.startShadowDrop),
                spreadRadius: ring,
              ),
            BoxShadow(color: comp.startRingTrack, spreadRadius: ring),
            BoxShadow(color: o.greenShadow, offset: Offset(0, depth - shift)),
          ],
        ),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: _content(iy, color: iy.colors.text, sub: iy.colors.text),
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ring,
        ring,
        ring,
        ring + IyDetail.startBottomExtra,
      ),
      child: AnimatedBuilder(
        animation: _controller,
        child: face,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, -IyDetail.startBob * _wave + shift),
          child: child,
        ),
      ),
    );
  }

  Widget _cam(IyTheme iy) {
    final comp = iy.components;
    final size = comp.startSize;
    const halo = IyDetail.startHalo;
    final haloBox = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: comp.startHalo),
      ),
    );
    Widget haloRing(double phase) {
      final t = Curves.easeOut.transform((_controller.value + phase) % 1);
      return Positioned(
        left: -halo,
        top: -halo,
        right: -halo,
        bottom: -halo,
        child: Opacity(
          opacity: _controller.isAnimating
              ? IyDetail.startHaloOpacity * (1 - t)
              : 0,
          child: Transform.scale(
            scale:
                IyDetail.startHaloScaleFrom + IyDetail.startHaloScaleSpan * t,
            child: haloBox,
          ),
        ),
      );
    }

    final orb = _camOrb(iy);
    return Padding(
      padding: const EdgeInsets.all(halo + IyDetail.startHaloPad),
      child: SizedBox(
        width: size,
        height: size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              haloRing(0),
              haloRing(0.5),
              Positioned.fill(
                child: Transform.scale(
                  scale: 1 + IyDetail.startBreathScaleCam * _wave,
                  child: orb,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Cam küresi (durağan; nefes dönüşümü dışarıda uygulanır).
  Widget _camOrb(IyTheme iy) {
    final comp = iy.components;
    final orb = iy.glass.orb;
    final size = comp.startSize;
    return RepaintBoundary(
      // Yüksek'te tuvaldeki küre bulanıklığı ([IyGlassBackdrop.orb]).
      child: IyBackdropBlur(
        blur: IyGlassBackdrop.orb,
        circle: true,
        child: _camOrbBody(iy, orb, size),
      ),
    );
  }

  Widget _camOrbBody(IyTheme iy, OrbSpec orb, double size) {
    final comp = iy.components;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: orb.border,
          width: iy.highContrast ? iy.hairline : IyDetail.startOrbBorderWidth,
        ),
        gradient: RadialGradient(
          center: const Alignment(0, -0.44),
          radius: IyDetail.startOrbRadiusCam,
          colors: orb.stops,
          stops: IyDetail.startOrbStops,
        ),
        boxShadow: [
          ...iy.shadows.orbGlow,
          BoxShadow(
            color: comp.startShadow,
            offset: const Offset(0, IyDetail.startShadowDrop),
            blurRadius: IyDetail.startShadowBlur,
          ),
        ],
      ),
      child: IyInsetShadow(
        shadows: [IyDetail.startInsetBottomCam, IyDetail.startInsetTopCam],
        circle: true,
        child: Stack(
          children: [
            Positioned(
              top: IyDetail.startHighlightTop,
              left: IyDetail.startHighlightSide,
              right: IyDetail.startHighlightSide,
              height: IyDetail.startHighlightHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      comp.startHighlight,
                      comp.startHighlight.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Center(
              // Beyaz etiket tuvalde gece küresi içindir; gündüz küresi açık
              // zemin üstünde yarı saydamdır, etiket koyu metin olur.
              child: iy.palette == IyPalette.camNight
                  ? _content(
                      iy,
                      color: IyDetail.startLabelCam,
                      sub: IyDetail.startSubtitleCam,
                    )
                  : _content(iy, color: iy.colors.text, sub: iy.colors.text),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modern(IyTheme iy) {
    final comp = iy.components;
    final c = iy.colors;
    final size = comp.startSize;
    const inset = IyDetail.startModernInset;
    final orb = RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.44),
            radius: IyDetail.startOrbRadiusModern,
            colors: [comp.startHighlight, c.accent, c.accentStrong],
            stops: const [0, 0.45, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: comp.startShadow,
              offset: const Offset(0, IyDetail.startModernShadowDrop),
              blurRadius: IyDetail.startShadowBlur,
            ),
          ],
        ),
        child: IyInsetShadow(
          shadows: [IyDetail.startInsetHighlightModern],
          circle: true,
          child: Center(
            child: _content(
              iy,
              color: c.onAccent,
              // Tuvalde beyaz %82; 11.5 dp metin için 4.5:1 sağlanamadığından
              // tam opak (erişilebilirlik tuvalin önüne geçer; tokens.json
              // `$aciklama`).
              sub: c.onAccent,
            ),
          ),
        ),
      ),
    );
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          if (widget.progress != null)
            Positioned.fill(
              child: CustomPaint(
                painter: _RingPainter(
                  progress: widget.progress!.clamp(0, 1),
                  track: comp.startRingTrack,
                  fill: c.accent,
                ),
              ),
            ),
          Positioned.fill(
            left: inset,
            top: inset,
            right: inset,
            bottom: inset,
            child: AnimatedBuilder(
              animation: _controller,
              child: orb,
              builder: (context, child) => Transform.scale(
                scale: 1 + IyDetail.startBreathScaleModern * _wave,
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.fill,
  });

  final double progress;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = IyDetail.startRingStroke;
    final rect = Offset.zero & size;
    // Tuvalde yarıçap 88, merkez 92 (viewBox 184): kenardan 4 içeride.
    final arc = rect.deflate(IyDetail.startRingInsetModern);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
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
      old.progress != progress || old.track != track || old.fill != fill;
}

/// Çocuğunu doğal boyutunda (genişlik sınırı olmadan) yerleştirir ve kutunun
/// ortasına koyar. Çocuğun köşeleri kutuya çizilen dairenin [inset] kadar
/// içine sığmazsa çocuk ortalanmış hâlde orantılı küçültülür.
class _FitInCircle extends SingleChildRenderObjectWidget {
  const _FitInCircle({required this.inset, super.child});

  /// Daire kenarı ile içerik köşeleri arasında bırakılan pay.
  final double inset;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFitInCircle(inset);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFitInCircle renderObject,
  ) => renderObject.inset = inset;
}

class _RenderFitInCircle extends RenderProxyBox {
  _RenderFitInCircle(this._inset);

  double _inset;
  set inset(double value) {
    if (value == _inset) return;
    _inset = value;
    markNeedsLayout();
  }

  double _scale = 1;

  /// Çocuğun koordinatlarından bu kutunun koordinatlarına dönüşüm.
  Matrix4 get _transform {
    final c = child!;
    final center = size.center(Offset.zero);
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(_scale, _scale, 1, 1)
      ..translateByDouble(-c.size.width / 2, -c.size.height / 2, 0, 1);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final c = child;
    if (c == null) return;
    c.layout(const BoxConstraints(), parentUsesSize: true);
    final radius = math.max(0, size.shortestSide / 2 - _inset);
    final half = math.sqrt(
      math.pow(c.size.width / 2, 2) + math.pow(c.size.height / 2, 2),
    );
    _scale = half <= radius || half == 0 ? 1 : radius / half;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    if (_scale == 1) {
      context.paintChild(
        c,
        offset +
            Offset(
              (size.width - c.size.width) / 2,
              (size.height - c.size.height) / 2,
            ),
      );
      return;
    }
    context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(c, offset),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_transform);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => c.hitTest(result, position: position),
    );
  }
}
