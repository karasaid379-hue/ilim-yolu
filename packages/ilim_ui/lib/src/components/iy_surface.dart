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

/// Cam yüzeylerde aynı anda çalışabilecek gerçek bulanıklık geçişi sayısı;
/// `null` sınırsızdır.
///
/// Kullanıcı kararı 2026-12-15: Yüksek kalite azami kalitedir, bütçe yoktur.
/// Bir [IyGlassScope] içindeki her üst düzey cam yüzey kendi tuval
/// değeriyle gerçek bulanıklık alır; zayıf cihazları "Otomatik" kalite korur
/// (`docs/06-tasarim-sistemi.md` §5). Sınır yalnızca
/// [IyGlassScope.maxRealBlurs] açıkça verilirse uygulanır.
const int? kMaxRealBlurs = null;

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

/// Gerçek bulanıklıklı bir camın içi ([active]): buradaki cam ikinci
/// bulanıklık çizmez.
///
/// Cam bileşenler bunu kaliteden bağımsız olarak her zaman kurar (ağaç
/// şekli sabit kalır, alttaki durum korunur); yalnızca [active] değişir.
class _RealGlassScope extends InheritedWidget {
  const _RealGlassScope({required this.active, required super.child});

  /// Bu kapsam (ya da üstündeki) gerçek bulanıklık çiziyor mu.
  final bool active;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RealGlassScope>()?.active ??
      false;

  @override
  bool updateShouldNotify(_RealGlassScope oldWidget) =>
      active != oldWidget.active;
}

/// Bulanıklığın, taklit zemin görüntüsünün ya da hiçbirinin çizildiği arka
/// katman ile önündeki camın sabit ağacı.
///
/// Kalite (Dengeli ↔ Yüksek, "Otomatik"in kendiliğinden geçişi dahil) ya da
/// şeffaflığı azalt değişince yalnızca [layer] değişir; [child] hep aynı
/// yerde kalır, böylece içindeki durum (metin alanının odağı, denetleyiciler,
/// animasyonlar) sıfırlanmaz. `StackFit.passthrough`: [child] üst öğenin
/// kısıtını olduğu gibi alır (katman yokmuş gibi boyutlanır).
Widget _layered({
  required Widget? layer,
  required bool realGlass,
  required Widget child,
}) => Stack(
  fit: StackFit.passthrough,
  clipBehavior: Clip.none,
  children: [
    Positioned.fill(child: layer ?? const SizedBox.shrink()),
    _RealGlassScope(active: realGlass, child: child),
  ],
);

/// [context]'te gerçek bulanıklık çizilebilir mi: Yüksek kalite (şeffaflığı
/// azalt kapalı), bir [IyGlassScope] içinde ve gerçek bulanıklıklı bir
/// camın içinde değil.
bool _canBlur(BuildContext context) =>
    IyVisualSettings.of(context).glassMode == GlassMode.real &&
    _GlassScopeData.maybeOf(context) != null &&
    !_RealGlassScope.of(context);

/// Cam yüzeylerin ortak üst öğesi.
///
/// Bir `BackdropGroup` kurar. Yüksek kalitede ([GlassMode.real]) kapsamdaki
/// her **üst düzey** cam yüzey gerçek bulanıklık alır; [maxRealBlurs]
/// verilirse yalnızca ilk o kadar yüzey alır, diğerleri taklit moduna düşer.
///
/// İç içe cam (gerçek bulanıklıklı bir camın içindeki segment izi, seçili
/// satır, çip, anahtar, şık kutusu…) ikinci bulanıklık çizmez. Tuvalde
/// `backdrop-filter` taşıyan öğe bir "backdrop root"tur: içindeki camın
/// arkası yalnızca üst camın dolgusudur, sayfa zemini değil. Bulanıklık
/// üstüne bulanıklık bu yüzden tuvalden daha bulanık ve doygun görünürdü;
/// iç cam üst camın canlı bulanıklığı üstüne dolgu, kenar ve ışıkla çizilir.
/// Taklit zemin görüntüsü çizilmez (canlı zeminle kayardı); dolgunun altına
/// ise [IyGlass.imitationUnderlay] serilir: üst camın dolgusu üstüne binen
/// renkli ya da soluk dolgu metni aksi hâlde 4.5:1'in altına düşürür
/// (`iy_surface_contrast_test`). Kullanıcı kararları 2026-12-15.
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

  /// Gerçek bulanıklık verilebilecek en çok üst düzey yüzey; `null`
  /// sınırsız ([kMaxRealBlurs]).
  final int? maxRealBlurs;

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
    final max = widget.maxRealBlurs;
    if (max != null && _holders.length >= max) {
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

/// Yüksek kalitede [child]'ın arkasını [blur] ile gerçekten bulanıklaştırır
/// (köşe [radius] ya da [circle]). Gerçek bulanıklık çizilemiyorsa (Dengeli,
/// Pil dostu, şeffaflığı azalt, [enabled] kapalı, kapsam yok ya da gerçek
/// bulanıklıklı bir camın içi) arka katman boştur ve [child] aynen çizilir.
///
/// Ağaç şekli kaliteden bağımsızdır: [child] hep aynı yerdedir, kalite
/// değişince durumu korunur. [child] üst öğenin kısıtını olduğu gibi alır
/// (sarmalayıcı yokmuş gibi boyutlanır) ve kırpılmaz.
///
/// [IyGlassPane] kullanmayan cam bileşenler (başlat küresi, seri rozeti,
/// anahtar yolu, alt sayfa) bununla sarılır.
class IyBackdropBlur extends StatelessWidget {
  /// Sarar.
  const IyBackdropBlur({
    required this.blur,
    required this.child,
    this.radius = BorderRadius.zero,
    this.circle = false,
    this.enabled = true,
    super.key,
  });

  /// Bulanıklık istenir mi (ör. yalnızca Cam'da). Kapalıyken de ağaç aynıdır.
  final bool enabled;

  /// Bulanıklık ve doygunluk.
  final GlassBlur blur;

  /// Köşe.
  final BorderRadius radius;

  /// Daire kırpma.
  final bool circle;

  /// İçerik (camın dolgusu ve içi).
  final Widget child;

  /// [context]'te gerçek bulanıklık çizilir mi.
  static bool active(BuildContext context) => _canBlur(context);

  @override
  Widget build(BuildContext context) {
    final on = enabled && _canBlur(context);
    Widget? layer;
    if (on) {
      // Bulanıklık ayrı, kırpılmış bir katmandır; [child] kırpılmaz (dış
      // gölge ve ışımalar korunur).
      final filter = BackdropFilter.grouped(
        filter: _blurSaturate(blur.blur, blur.saturate),
        child: const SizedBox.expand(),
      );
      layer = circle
          ? ClipOval(child: filter)
          : ClipRRect(borderRadius: radius, child: filter);
    }
    return _layered(
      layer: layer,
      realGlass: on || _RealGlassScope.of(context),
      child: child,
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
    this.backdrop,
    this.child,
    super.key,
  });

  /// Yüzey türü.
  final IySurfaceKind kind;

  /// Yüksek kalitede gerçek bulanıklık; verilmezse türün tarifi
  /// ([GlassSpec.blur], [GlassSpec.saturate]). Tuvalde kendi değeri olan
  /// bileşenler (çip, ikincil düğme) verir ([IyGlassBackdrop]).
  final GlassBlur? backdrop;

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
            border: iy.highContrast
                ? Border.all(color: iy.colors.border, width: iy.hairline)
                : null,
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
        border: Border.all(color: border, width: iy.hairline),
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
        ? IyComponents.textScrim(iy.palette, highContrast: iy.highContrast)
        : Colors.transparent;

    // Gerçek bulanıklık: kapsam yoksa, yüzey başka bir yüzeyin içindeyse
    // (iç içe cam) ya da [IyGlassScope.maxRealBlurs] doluysa yok.
    final nested = IyOnSurface.of(context);
    // Gerçek bulanıklıklı bir camın içi: ikinci bulanıklık yok, dolgu üst
    // camın canlı bulanıklığı üstüne çizilir (tuvaldeki backdrop root).
    final overRealGlass = mode == GlassMode.real && _RealGlassScope.of(context);
    if (mode == GlassMode.real && spec.blur > 0 && !nested && !overRealGlass) {
      final ok = _scope?._acquire(this) ?? false;
      _holds = ok;
      if (!ok) mode = GlassMode.imitation;
    } else {
      _releaseIfHeld();
      if (mode == GlassMode.real) mode = GlassMode.imitation;
    }

    // Bulanıklıksız ve bulanık zemin görüntüsü olmadan çizilen camda zemin
    // ışıkları keskin kalır; dolgunun altına koyu katman serilir
    // ([IyGlass.imitationUnderlay]). Gerçek camın içindeki cam da bu katmanı
    // alır: üst camın dolgusu üstüne binen renkli ya da soluk dolgu metni
    // aksi hâlde 4.5:1'in altına düşürür (`iy_surface_contrast_test`).
    // Gerçek bulanıklıkta aydınlık bölgeler metnin arkasında kalır; daha
    // açık bir katman serilir ([IyGlass.realUnderlay]).
    final underlay = switch (mode) {
      GlassMode.imitation when scopeData?.backdrop == null || overRealGlass =>
        iy.glass.imitationUnderlay,
      GlassMode.real => iy.glass.realUnderlay,
      _ => Colors.transparent,
    };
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
          ? _blurSaturate(
              widget.backdrop?.blur ?? spec.blur,
              widget.backdrop?.saturate ?? spec.saturate,
            )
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
/// [IySurface] bunu [filter] ile kullanır. Şık kutusu ve geri bildirim hapı
/// [backdrop] verir: Yüksek kalitede ve kapsam içinde tuvaldeki kendi
/// değeriyle gerçek bulanıklık alırlar, değilse taklit çizilirler. Süre
/// çubuğu izi tuvalde bulanıklık taşımaz.
///
/// Gerçek bulanıklıklı bir camın içindeki pane ne bulanıklık ne taklit zemin
/// görüntüsü çizer: arkası üst camın canlı bulanıklığıdır. Tarifli pane
/// orada dolgusunun altına [IyGlass.imitationUnderlay] serer (kontrast).
///
/// Ağaç şekli kaliteden bağımsızdır: kalite ya da şeffaflığı azalt değişince
/// yalnızca arka katman değişir, [child]'ın durumu korunur.
class IyGlassPane extends StatelessWidget {
  /// Cam yüzey çizer.
  const IyGlassPane({
    required this.fillTop,
    required this.fillBottom,
    required this.rim,
    required this.radius,
    this.shadows = const <BoxShadow>[],
    this.filter,
    this.backdrop,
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

  /// Gerçek arka plan bulanıklığı; [IySurface] hak almışsa verir.
  final ui.ImageFilter? filter;

  /// [filter] yokken Yüksek kalitede kullanılacak bulanıklık tarifi
  /// ([IyGlassBackdrop]); gerçek bulanıklık çizilemiyorsa yok sayılır.
  final GlassBlur? backdrop;

  /// İçerik.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final opaque = IyVisualSettings.of(context).glassMode == GlassMode.opaque;
    final overRealGlass = !opaque && _RealGlassScope.of(context);
    final b = backdrop;
    // [filter] yoksa ve tarif verildiyse bulanıklık burada seçilir; bu
    // durumda dolgunun altına gerçek camın koyu katmanı serilir
    // ([IyGlass.realUnderlay]; [IySurface] kendi dolgusuna katar).
    final own = filter == null && b != null && !opaque && _canBlur(context)
        ? _blurSaturate(b.blur, b.saturate)
        : null;
    final effective = opaque ? null : filter ?? own;
    // Tarifli pane (şık kutusu, geri bildirim hapı) gerçek bulanıklıklı bir
    // camın içindeyse ikinci bulanıklık çizmez; arkasındaki üst camın
    // dolgusu metni 4.5:1'in altına düşürmesin diye [IySurface]'in iç
    // camı gibi [IyGlass.imitationUnderlay] alır.
    final underlay = own != null
        ? iy.glass.realUnderlay
        : b != null && overRealGlass
        ? iy.glass.imitationUnderlay
        : null;
    Color under(Color c) =>
        underlay == null ? c : Color.alphaBlend(c, underlay);
    final bg = iy.colors.bgMid;
    final top = opaque ? overlayColor(fillTop, bg) : under(fillTop);
    final bottom = opaque ? overlayColor(fillBottom, bg) : under(fillBottom);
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

    final image = opaque || effective != null || overRealGlass
        ? null
        : _GlassScopeData.maybeOf(context)?.backdrop;
    // Arka katman: gerçek bulanıklık, taklit zemin görüntüsü ya da hiçbiri.
    // Ağaç şekli sabittir (bkz. [_layered]); kalite değişince içerik
    // yeniden kurulmaz.
    final Widget? layer = effective != null
        ? BackdropFilter.grouped(
            filter: effective,
            child: const SizedBox.expand(),
          )
        : image != null
        ? _ScreenAnchoredBackdrop(
            screenSize: MediaQuery.sizeOf(context),
            child: Image(image: image, fit: BoxFit.cover),
          )
        : null;
    body = _layered(
      layer: layer,
      realGlass: effective != null || overRealGlass,
      child: body,
    );
    body = ClipRRect(borderRadius: radius, child: body);
    if (shadows.isEmpty) return body;
    return IyOuterShadow(shadows: shadows, radius: radius, child: body);
  }
}
