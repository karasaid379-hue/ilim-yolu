import 'package:material_ui/material_ui.dart';

/// Nur yıldızı (16 köşeli) tokenları (`shared.motifs.nurStar16`).
abstract final class IyNurStar16Tokens {
  /// SVG `viewBox` yarı genişliği (`-104 -104 208 208`).
  static const double viewBox = 104;

  /// Dört ışında bir yinelenen uç yarıçapları.
  static const List<double> tipRadii = [100, 78, 92, 78];

  /// İç köşe yarıçapı.
  static const double innerRadius = 31;

  /// Yüzey çizgisi kalınlığı (dolgu rengiyle çizilir; dikişi kapatır).
  static const double strokeWidth = 0.4;

  /// 32 yüzeyin renkleri; sıra, ışınların saat yönündeki sırasıdır
  /// (her ışın için sol, sonra sağ yüzey).
  static const List<Color> facets = [
    Color(0xFFE7CA5C),
    Color(0xFF9F7C1D),
    Color(0xFFF0D669),
    Color(0xFF927016),
    Color(0xFFF3DA6E),
    Color(0xFF8E6C14),
    Color(0xFFF0D669),
    Color(0xFF927016),
    Color(0xFFE7CA5C),
    Color(0xFF9F7C1D),
    Color(0xFFD9B849),
    Color(0xFFB28E27),
    Color(0xFFC9A332),
    Color(0xFFC9A332),
    Color(0xFFB28E27),
    Color(0xFFD9B849),
    Color(0xFF9F7C1D),
    Color(0xFFE7CA5C),
    Color(0xFF927016),
    Color(0xFFF0D669),
    Color(0xFF8E6C14),
    Color(0xFFF3DA6E),
    Color(0xFF927016),
    Color(0xFFF0D669),
    Color(0xFF9F7C1D),
    Color(0xFFE7CA5C),
    Color(0xFFB28E27),
    Color(0xFFD9B849),
    Color(0xFFC9A332),
    Color(0xFFC9A332),
    Color(0xFFD9B849),
    Color(0xFFB28E27),
  ];
}

/// Faset beş köşeli yıldız tokenları (`shared.motifs.facetStar5`).
abstract final class IyFacetStar5Tokens {
  /// SVG `viewBox` yarı genişliği.
  static const double viewBox = 104;

  /// Uç yarıçapı.
  static const double tipRadius = 100;

  /// İç köşe yarıçapı.
  static const double innerRadius = 40;

  /// Yüzey çizgisi kalınlığı.
  static const double strokeWidth = 0.4;

  /// 10 yüzeyin renkleri (her ışın için sol, sonra sağ yüzey).
  static const List<Color> facets = [
    Color(0xFFE7CA5C),
    Color(0xFF9F7C1D),
    Color(0xFFEED467),
    Color(0xFF947217),
    Color(0xFFC09A2D),
    Color(0xFFD0AC3B),
    Color(0xFF8F6D14),
    Color(0xFFF2D96D),
    Color(0xFFAE8A24),
    Color(0xFFDCBC4D),
  ];
}

/// Oyun teması deseni tokenları (`shared.motifs.oyunDesen`).
abstract final class IyOyunDesenTokens {
  /// Karo kenarı (dp).
  static const double tile = 64;

  /// Hatem (8 köşeli yıldız) dış yarıçapı.
  static const double radius = 13;

  /// Çizgi rengi ve kalınlığı. Tuvalde alfa .13 (0x21); A6'da .08 (0x14):
  /// desen çizgisinin üstündeki küçük beyaz metin ≥ 4.5:1 kalsın.
  static const Color stroke = Color(0x14FFFFFF);
  static const double strokeWidth = 1.6;

  /// Nokta rengi ve yarıçapları. Tuvalde alfa .16 (0x29); A6'da ≈.106
  /// (0x1B), çizgiyle aynı gerekçe.
  static const Color dot = Color(0x1BFFFFFF);
  static const double dotRadius = 1.6;
  static const double centerDotRadius = 2;
}

/// Modern teması filigranı tokenları (`shared.motifs.modernFiligran`).
abstract final class IyModernFiligranTokens {
  /// Çizim alanı (SVG `width`/`height`).
  static const double tile = 520;

  /// Çizgi rengi ve kalınlığı.
  static const Color stroke = Color(0x121E5AA8);
  static const double strokeWidth = 2;

  /// Dış, orta ve iç hatem yarıçapları; dairenin yarıçapı.
  static const double outerRadius = 250;
  static const double midRadius = 190;
  static const double circleRadius = 120;
  static const double innerRadius = 110;

  /// Ekran zemininde filigranın kenarı (dp), tuvaldeki `background-size`.
  static const double screenEdge = 620;

  /// Ekran zemininde filigranın sol üst köşesi, tuvaldeki
  /// `background-position`.
  static const Offset screenOrigin = Offset(-115, 300);
}
