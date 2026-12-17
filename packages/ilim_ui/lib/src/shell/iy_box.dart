import 'package:material_ui/material_ui.dart';

import '../components/iy_depth.dart';
import '../components/iy_surface.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_shell.dart';

/// [IyBoxLook] ile çizilen kutu: Cam'da [IySurface], diğerlerinde düz dolgu,
/// çerçeve ve (Oyun'da) 3B alt kenar.
///
/// Dolgulu kutunun içeriği [IyOnSurface] bağlamındadır (rengi verilmemiş
/// metin `colors.text`).
///
/// Alt kenar için yer ayrılır; kutunun yüksekliği içeriğe ve [minHeight]'a
/// göre belirlenir, alt kenar bunun dışına eklenir.
class IyBox extends StatelessWidget {
  /// Kutu kurar.
  const IyBox({
    required this.look,
    this.padding,
    this.minHeight,
    this.minWidth,
    this.pressed = false,
    this.alignment,
    this.child,
    super.key,
  });

  /// Görünüm.
  final IyBoxLook look;

  /// İç boşluk.
  final EdgeInsetsGeometry? padding;

  /// En az yükseklik ve genişlik (alt kenar hariç).
  final double? minHeight, minWidth;

  /// Basılı mı (Oyun'da yüz aşağı kayar).
  final bool pressed;

  /// İçeriğin kutudaki hizası.
  final AlignmentGeometry? alignment;

  /// İçerik.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    Widget? content = child;
    if (alignment != null && content != null) {
      content = Align(alignment: alignment!, child: content);
    }
    if (minHeight != null || minWidth != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: minHeight ?? 0,
          minWidth: minWidth ?? 0,
        ),
        child: content ?? const SizedBox.shrink(),
      );
    }
    if (look.isGlass) {
      return IySurface(
        kind: switch (look.kind) {
          IyBoxKind.glassCard => IySurfaceKind.card,
          IyBoxKind.glassSoft => IySurfaceKind.soft,
          IyBoxKind.glassTinted => IySurfaceKind.tinted,
          IyBoxKind.plain => IySurfaceKind.card,
        },
        radius: look.borderRadius,
        padding: padding,
        child: content,
      );
    }
    // Saydam kutu yüzey değildir; içeriği sayfa zemini bağlamında kalır.
    final iy = IyTheme.of(context);
    final highContrast = iy.highContrast;
    final filled = look.fill.a > 0 || look.fillEnd.a > 0;
    final onSurface = content == null || !filled
        ? content
        : IyOnSurface(child: content);
    final padded = padding == null || onSurface == null
        ? onSurface
        : Padding(padding: padding!, child: onSurface);
    final decoration = BoxDecoration(
      color: look.fill == look.fillEnd ? look.fill : null,
      gradient: look.fill == look.fillEnd
          ? null
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [look.fill, look.fillEnd],
            ),
      borderRadius: look.borderRadius,
      border: highContrast && filled
          ? Border.all(
              color: iy.colors.border,
              width: look.borderWidth > iy.hairline
                  ? look.borderWidth
                  : iy.hairline,
            )
          : (look.borderWidth > 0
                ? Border.all(color: look.border, width: look.borderWidth)
                : null),
    );
    if (look.edgeDepth > 0) {
      return IyDepth(
        decoration: decoration,
        edge: look.edge,
        depth: look.edgeDepth,
        pressed: pressed,
        child: padded ?? const SizedBox.shrink(),
      );
    }
    return DecoratedBox(decoration: decoration, child: padded);
  }
}
