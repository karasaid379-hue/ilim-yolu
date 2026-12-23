/// Kenardan kenara çizimde sistem çubuklarının simge parlaklığı.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/iy_colors.dart';
import 'contrast.dart';

/// [background] üstünde açık renkli sistem simgeleri mi daha okunur.
bool _lightIcons(Color background) =>
    contrastRatio(const Color(0xFFFFFFFF), background) >=
    contrastRatio(const Color(0xFF000000), background);

/// Temanın zeminine göre sistem çubuğu stili.
///
/// Durum çubuğu saydamdır (zemin altından görünür). Gezinme çubuğu için
/// zeminin alt rengi de verilir: Android 15 ve sonrası kenardan kenara çizer
/// ve rengi yok sayar; öncesinde çubuk bu renkle, uyumlu simgelerle boyanır.
SystemUiOverlayStyle iySystemOverlayStyle(IyColors colors) {
  final top = _lightIcons(colors.bgTop);
  final bottom = _lightIcons(colors.bgBottom);
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarIconBrightness: top ? Brightness.light : Brightness.dark,
    statusBarBrightness: top ? Brightness.dark : Brightness.light,
    systemNavigationBarColor: colors.bgBottom.withValues(alpha: 1),
    systemNavigationBarIconBrightness: bottom
        ? Brightness.light
        : Brightness.dark,
  );
}

/// [child] ekranında sistem çubuğu stilini etkin temadan uygular. Uygulamanın
/// kökünde, temanın altında bir kez sarılır; daha içteki bir
/// `AnnotatedRegion` (ör. geliştirme şeridi) kendi alanında önceliklidir.
class IySystemBars extends StatelessWidget {
  /// Sarmalayıcı.
  const IySystemBars({required this.child, super.key});

  /// Ekran.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<IyColors>();
    if (colors == null) return child;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: iySystemOverlayStyle(colors),
      child: child,
    );
  }
}
