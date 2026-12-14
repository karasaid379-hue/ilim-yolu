import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_palette.dart';

/// Kabuk bileşenlerinin başlık yazı tipi.
extension IyShellText on IyTheme {
  /// Başlık stili: Oyun'da Baloo 2, Cam'da Sora, Modern'de Manrope (Modern
  /// tuvalinde başlıklar gövde ailesiyle yazılır; serif yalnızca büyük
  /// sayılarda kullanılır).
  ///
  /// Tuvalde başlıklarda harf aralığı tanımlı değildir; `display` stilinin
  /// (-1) takibi miras alınmaz.
  TextStyle get heading =>
      (palette == IyPalette.modern ? type.body : type.display).copyWith(
        letterSpacing: 0,
      );
}
