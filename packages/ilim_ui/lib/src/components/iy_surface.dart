import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import '../foundation/iy_keyframes.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_components.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_glass_rim.dart';
import 'iy_inset_shadow.dart';

/// Cam yüzeylerde aynı anda çalışabilecek gerçek bulanıklık geçişi sayısı.
const int kMaxRealBlurs = 2;

/// Yüzey türü.
enum IySurfaceKind {
  /// Ana kart (Cam: `glass.surface`, Oyun: beyaz 3B kart, Modern: ince çizgili
  /// kart).
  card,

  /// Soluk yüzey (Cam: `glass.subtle`).
  soft,

  /// Renkli, vurgulu yüzey (Cam: `glass.tinted`).
  tinted,

  /// Seçili ("açık") yüzey (Cam: `glass.selected`, yumuşak ışımalı; seçili çip,
  /// karışık zorluk düğmesi, sıralama panosu ve "ben" kutusu). Oyun ve
  /// Modern'de [tinted] ile aynıdır.
  selected,
}

class _GlassScopeData extends InheritedWidget {
  const _GlassScopeData({
    required this.state,
    required this.backdrop,
    required super.child,
  });

  final _IyGlassScopeState state;
  final ImageProvider? backdrop;

  static _GlassScopeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GlassScopeData>();

  @override
  bool updateShouldNotify(_GlassScopeData oldWidget) =>
      backdrop != oldWidget.backdrop;
}

/// Cam yüzeylerin ortak üst öğesi.
///
/// Bir `BackdropGroup` kurar; gerçek bulanıklık ([GlassMode.real]) yalnızca
/// ilk [maxRealBlurs] yüzeye verilir, diğerleri taklit moduna düşer. Böylece
/// bir sahnede ne kadar cam yüzey olursa olsun bulanıklık bütçesi aşılmaz.
class IyGlassScope extends StatefulWidget {
  /// Kapsam kurar.
  const IyGlassScope({
    required this.child,
    this.maxRealBlurs = kMaxRealBlurs,
    this.blurredBackdrop,
    super.key,
  });

  /// Kapsamın içeriği (zemin ve yüzeyler).
  final Widget child;

  /// Gerçek bulanıklık verilebilecek en çok yüzey.
  final int maxRealBlurs;

  /// Taklit modunda yüzeylerin arkasına kırpılarak çizilen, önceden
  /// bulanıklaştırılmış tam ekran statik zemin (ör. `nur-gece.jpg`). Verilmezse
  /// taklit yüzeyler yalnızca yarı saydam dolguyla çizilir.
  final ImageProvider? blurredBackdrop;

  @override
  State<IyGlassScope> createState() => _IyGlassScopeState();
}

class _IyGlassScopeState extends State<IyGlassScope> {
  final List<_IySurfaceState> _holders = [];

  /// Bütçe dolu olduğu için taklite düşen, bütçe boşalınca yeniden çizilecek
  /// yüzeyler.
  final Set<_IySurfaceState> _waiting = {};
  bool _notifyScheduled = false;

  bool _acquire(_IySurfaceState holder) {
    if (_holders.contains(holder)) return true;
    if (_holders.length >= widget.maxRealBlurs) {
      _waiting.add(holder);
      return false;
    }
    _waiting.remove(holder);
    _holders.add(holder);
    return true;
  }

  /// Yüzey gerçek bulanıklık istemiyor artık (kip değişti ya da kaldırıldı).
  void _forget(_IySurfaceState holder) => _waiting.remove(holder);

  /// Bir yüzey bütçeyi bıraktı: bekleyen yüzeyler yeniden çizilir ve boşalan
  /// hakkı alır. Yüzey kaldırılırken ağaç kilitli olduğundan bildirim kare
  /// sonuna ertelenir.
  void _release(_IySurfaceState holder) {
    _waiting.remove(holder);
    if (!_holders.remove(holder) || _waiting.isEmpty || _notifyScheduled) {
      return;
    }
    _notifyScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notifyScheduled = false;
      for (final surface in _waiting.toList()) {
        if (surface.mounted) {
          surface._rebuild();
        } else {
          _waiting.remove(surface);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) => _GlassScopeData(
    state: this,
    backdrop: widget.blurredBackdrop,
    child: BackdropGroup(child: widget.child),
  );
}

ui.ImageFilter _blurSaturate(double blur, double saturate) {
  final s = saturate;
  final blurFilter = ui.ImageFilter.blur(
    sigmaX: blur,
    sigmaY: blur,
    tileMode: TileMode.clamp,
  );
  if (s == 1) return blurFilter;
  return ui.ImageFilter.compose(
    outer: ColorFilter.matrix(<double>[
      0.213 + 0.787 * s, 0.715 - 0.715 * s, 0.072 - 0.072 * s, 0, 0, //
      0.213 - 0.213 * s, 0.715 + 0.285 * s, 0.072 - 0.072 * s, 0, 0, //
      0.213 - 0.213 * s, 0.715 - 0.715 * s, 0.072 + 0.928 * s, 0, 0, //
      0, 0, 0, 1, 0,
    ]),
    inner: blurFilter,
  );
}

/// Önceden bulanıklaştırılmış tam ekran görüntüyü, bu kutunun ekrandaki
/// konumuna göre kaydırarak çizen ve kutuyla kırpan nesne.
class _ScreenAnchoredBackdrop extends SingleChildRenderObjectWidget {
  const _ScreenAnchoredBackdrop({required this.screenSize, super.child});

  final Size screenSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScreenAnchoredBackdrop(screenSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScreenAnchoredBackdrop renderObject,
  ) => renderObject.screenSize = screenSize;
}

class _RenderScreenAnchoredBackdrop extends RenderProxyBox {
  _RenderScreenAnchoredBackdrop(this._screenSize);

  Size _screenSize;
  set screenSize(Size value) {
    if (value == _screenSize) return;
    _screenSize = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    child?.layout(BoxConstraints.tight(_screenSize));
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    final topLeft = localToGlobal(Offset.zero);
    context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (ctx, o) => ctx.paintChild(c, o - topLeft),
    );
  }
}

class _OnSurfaceScope extends InheritedWidget {
  const _OnSurfaceScope({required super.child});

  @override
  bool updateShouldNotify(_OnSurfaceScope oldWidget) => false;
}

/// İçeriğini bir yüzeyin (kart, kutu, panel) üstüne yerleştirir.
///
/// Sayfa zemini üstündeki metnin rengi `onBackground`'dır (Oyun'da beyaz),
/// yüzey üstündekinin rengi `text`'tir. Rengi verilmemiş [Text] ve [Icon]
/// bu bağlamdan rengini alır: [DefaultTextStyle] ve [IconTheme] burada
/// `colors.text` olur. Rengini kendisi seçen bileşenler (ör. metin alanı
/// etiketi) yüzeyde olup olmadıklarını [IyOnSurface.of] ile okur.
///
/// [IySurface] ve [IyBox] içeriğini kendiliğinden buna sarar.
class IyOnSurface extends StatelessWidget {
  /// Bağlamı kurar.
  const IyOnSurface({required this.child, super.key});

  /// Yüzeyin içeriği.
  final Widget child;

  /// [context] bir yüzeyin içinde mi.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnSurfaceScope>() != null;

  @override
  Widget build(BuildContext context) {
    final text = IyTheme.of(context).colors.text;
    return _OnSurfaceScope(
      child: DefaultTextStyle.merge(
        style: TextStyle(color: text),
        child: IconTheme.merge(
          data: IconThemeData(color: text),
          child: child,
        ),
      ),
    );
  }
}

/// Üç temada ortak yüzey: Cam'da buzlu cam, Oyun'da 3B kart, Modern'de ince
/// çizgili kart.
///
/// Cam yüzeyin çizimi [IyVisualSettings] ile seçilir ([GlassMode]); gerçek
/// bulanıklık için üstte bir [IyGlassScope] gerekir, yoksa taklit çizilir.
/// İçerik [IyOnSurface] bağlamındadır: rengi verilmemiş metin ve simgeler
/// yüzey metin rengini (`colors.text`) alır.
class IySurface extends StatefulWidget {
  /// Yüzey kurar.
  const IySurface({
    this.kind = IySurfaceKind.card,
    this.radius,
    this.padding,
    this.depth,
    this.child,
    super.key,
  });

  /// Yüzey türü.
  final IySurfaceKind kind;

  /// Köşe; verilmezse temanın kart ya da kutu köşesi.
  final BorderRadius? radius;

  /// İç boşluk.
  final EdgeInsetsGeometry? padding;

  /// Oyun'da 3B alt kenarın kalınlığı; verilmezse temadan.
  final double? depth;

  /// İçerik.
  final Widget? child;

  @override
  State<IySurface> createState() => _IySurfaceState();
}

class _IySurfaceState extends State<IySurface> {
  _IyGlassScopeState? _scope;
  bool _holds = false;

  void _releaseIfHeld() {
    if (_holds) {
      _scope?._release(this);
    } else {
      _scope?._forget(this);
    }
    _holds = false;
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _releaseIfHeld();
    super.dispose();
  }

  GlassSpec _spec(IyGlass glass) => switch (widget.kind) {
    IySurfaceKind.card => glass.surface,
    IySurfaceKind.soft => glass.subtle,
    IySurfaceKind.tinted => glass.tinted,
    IySurfaceKind.selected => glass.selected,
  };

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final radius =
        widget.radius ??
        (widget.kind == IySurfaceKind.card
            ? iy.radii.cardRadius
            : BorderRadius.circular(iy.radii.tile));
    final child = widget.child == null
        ? null
        : IyOnSurface(child: widget.child!);
    final padded = widget.padding == null
        ? child
        : Padding(padding: widget.padding!, child: child);

    if (palette.isCam) {
      return _buildGlass(context, iy, radius, padded);
    }
    if (palette == IyPalette.oyun) {
      final o = iy.colors.oyun!;
      final (fill, edge) = switch (widget.kind) {
        IySurfaceKind.card => (iy.colors.surface, o.surfaceShadow),
        IySurfaceKind.soft => (iy.colors.surfaceSoft, o.surfaceSoftShadow),
        IySurfaceKind.tinted ||
        IySurfaceKind.selected => (o.turquoise, o.turquoiseShadow),
      };
      final depth =
          widget.depth ??
          (widget.kind == IySurfaceKind.card
              ? iy.shadows.depthCard
              : iy.shadows.depthButton);
      return Padding(
        padding: EdgeInsets.only(bottom: depth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            boxShadow: [BoxShadow(color: edge, offset: Offset(0, depth))],
          ),
          child: padded,
        ),
      );
    }
    // Modern
    final m = iy.colors.modern!;
    // Tuvaldaki Modern kartlar: beyaz, 1 dp hairline çerçeve, gölgesiz.
    final (fill, border) = switch (widget.kind) {
      IySurfaceKind.card => (iy.colors.surface, m.hairline),
      IySurfaceKind.soft => (iy.colors.surfaceSoft, m.hairline),
      IySurfaceKind.tinted ||
      IySurfaceKind.selected => (m.accentSoft, iy.colors.accent),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(color: border),
      ),
      child: padded,
    );
  }

  Widget _buildGlass(
    BuildContext context,
    IyTheme iy,
    BorderRadius radius,
    Widget? content,
  ) {
    final visual = IyVisualSettings.of(context);
    final scopeData = _GlassScopeData.maybeOf(context);
    _scope = scopeData?.state;
    var mode = visual.glassMode;
    final spec = _spec(iy.glass);
    final scrim =
        widget.kind == IySurfaceKind.tinted ||
            widget.kind == IySurfaceKind.selected
        ? IyComponents.textScrim(iy.palette)
        : Colors.transparent;

    // Gerçek bulanıklık bütçesi: kapsam yoksa ya da bütçe doluysa taklit.
    if (mode == GlassMode.real && spec.blur > 0) {
      final ok = _scope?._acquire(this) ?? false;
      _holds = ok;
      if (!ok) mode = GlassMode.imitation;
    } else {
      _releaseIfHeld();
      if (mode == GlassMode.real) mode = GlassMode.imitation;
    }

    // Bulanıklıksız ve bulanık zemin görüntüsü olmadan çizilen camda zemin
    // ışıkları keskin kalır; dolgunun altına koyu katman serilir
    // ([IyGlass.imitationUnderlay]).
    final underlay = mode == GlassMode.imitation && scopeData?.backdrop == null
        ? iy.glass.imitationUnderlay
        : Colors.transparent;
    Color fill(Color color) =>
        Color.alphaBlend(scrim, Color.alphaBlend(color, underlay));

    final shadows = switch (widget.kind) {
      IySurfaceKind.card => iy.shadows.card,
      IySurfaceKind.soft => const <BoxShadow>[],
      IySurfaceKind.tinted => iy.shadows.tintedGlow,
      IySurfaceKind.selected => [IyDetail.selectedGlowCam],
    };
    return IyGlassPane(
      fillTop: fill(spec.fillTop),
      fillBottom: fill(spec.fillBottom),
      rim: IyGlassRim.of(spec),
      radius: radius,
      shadows: shadows,
      filter: mode == GlassMode.real
          ? _blurSaturate(spec.blur, spec.saturate)
          : null,
      child: content,
    );
  }
}

/// Bütün cam yüzeylerin ortak çizimi: 160° degrade dolgu, [IyGlassRim] kenarı
/// ve üst iç ışığı, dış gölge/ışıma; arkasında gerçek bulanıklık ([filter]),
/// önceden bulanıklaştırılmış zemin görüntüsü (taklit, [IyGlassScope]) ya da
/// "şeffaflığı azalt" açıkken opak dolgu.
///
/// [IySurface] bunu bulanıklık bütçesiyle kullanır. Şık kutusu, geri bildirim
/// hapı ve süre çubuğu izi gerçek bulanıklık almaz ([filter] `null`, bütçe 2'de
/// kalır) ama aynı dolgu, kenar, ışık ve taklit zeminiyle çizilir.
class IyGlassPane extends StatelessWidget {
  /// Cam yüzey çizer.
  const IyGlassPane({
    required this.fillTop,
    required this.fillBottom,
    required this.rim,
    required this.radius,
    this.shadows = const <BoxShadow>[],
    this.filter,
    this.child,
    super.key,
  });

  /// Üst ve alt dolgu (aynıysa düz renk).
  final Color fillTop, fillBottom;

  /// Kenar ve üst iç ışık.
  final IyGlassRim rim;

  /// Köşe.
  final BorderRadius radius;

  /// Kenarın dışına düşen gölge ve ışımalar.
  final List<BoxShadow> shadows;

  /// Gerçek arka plan bulanıklığı; yalnızca bütçeden hak almış yüzey verir.
  final ui.ImageFilter? filter;

  /// İçerik.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final opaque = IyVisualSettings.of(context).glassMode == GlassMode.opaque;
    final bg = iy.colors.bgMid;
    final top = opaque ? overlayColor(fillTop, bg) : fillTop;
    final bottom = opaque ? overlayColor(fillBottom, bg) : fillBottom;
    final edge = opaque ? rim.opaqueOver(bg) : rim;

    Widget body = IyGlassFinish(
      rim: edge,
      radius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: top == bottom ? null : cssAngleGradient([top, bottom]),
          color: top == bottom ? top : null,
        ),
        child: child,
      ),
    );

    final image = opaque || filter != null
        ? null
        : _GlassScopeData.maybeOf(context)?.backdrop;
    if (filter != null && !opaque) {
      body = BackdropFilter.grouped(filter: filter!, child: body);
    } else if (image != null) {
      body = Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: _ScreenAnchoredBackdrop(
              screenSize: MediaQuery.sizeOf(context),
              child: Image(image: image, fit: BoxFit.cover),
            ),
          ),
          body,
        ],
      );
    }
    body = ClipRRect(borderRadius: radius, child: body);
    if (shadows.isEmpty) return body;
    return IyOuterShadow(shadows: shadows, radius: radius, child: body);
  }
}
