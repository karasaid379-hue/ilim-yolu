import 'package:flutter/painting.dart' show Color;
import 'package:ilim_core/ilim_core.dart';

import '../avatars/parts/avatar_colors.dart';

/// Bir ten tonunun renkleri (tokens.json `shared.avatar.skin.*`).
class IySkinColors {
  /// Ten ve üzerinde okunan ayrıntı rengi.
  const IySkinColors({required this.base, required this.detail});

  /// Ten rengi.
  final Color base;

  /// Yüz ve gözlük gibi ayrıntıların rengi: her tende koyu. t1–t4 üzerinde
  /// en az 4.5:1, t5 üzerinde en az 3:1; t6'da okunurluğu göz beyazı ve
  /// ayrıntı çevresi sağlar (bkz. avatar_colors_test).
  final Color detail;
}

/// Bir paletin renkleri (`shared.avatar.palette.*`).
class IyPaletteColors {
  /// Ana, ikincil, vurgu ve zemin renkleri.
  const IyPaletteColors({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.backdrop,
    required this.backdropAlt,
  });

  /// Ana renk (kıyafet, başlık, amblem çerçevesi).
  final Color primary;

  /// İkincil renk.
  final Color secondary;

  /// Vurgu rengi; ana renk üzerinde en az 3:1.
  final Color accent;

  /// Zeminin ana rengi (gökyüzü, duvar).
  final Color backdrop;

  /// Zeminin ikinci rengi (tepe, yapı, desen).
  final Color backdropAlt;
}

/// Birleşik avatar renkleri (B6). Değerler tokens.json `shared.avatar`
/// grubundadır; kimlikler avatar katalogundaki kimliklerdir.
abstract final class IyAvatarColors {
  /// Saç renkleri (`haircolor.*`; `shared.avatar.hairColors`).
  static const Map<String, Color> hairColors = {
    'haircolor.siyah': Color(0xFF2B2320),
    'haircolor.koyu_kahve': Color(0xFF3F291F),
    'haircolor.kahve': Color(0xFF5E3B2A),
    'haircolor.kumral': Color(0xFF8F6646),
    'haircolor.kizil': Color(0xFF9A4C2E),
    'haircolor.sari': Color(0xFFCFA262),
    'haircolor.kir': Color(0xFFA8A4A1),
  };

  /// Göz beyazı: her ten tonunda aynı sabit renk (`shared.avatar.eyeWhite`).
  static const Color eyeWhite = Color(0xFFFFFFFF);

  /// Ten tonları (`skin.t1` ... `skin.t6`).
  static const Map<String, IySkinColors> skins = {
    'skin.t1': IySkinColors(base: Color(0xFFFBE0CC), detail: Color(0xFF23150F)),
    'skin.t2': IySkinColors(base: Color(0xFFF7CFB3), detail: Color(0xFF23150F)),
    'skin.t3': IySkinColors(base: Color(0xFFE9B78F), detail: Color(0xFF23150F)),
    'skin.t4': IySkinColors(base: Color(0xFFCB9068), detail: Color(0xFF23150F)),
    'skin.t5': IySkinColors(base: Color(0xFFA9734E), detail: Color(0xFF1C100B)),
    'skin.t6': IySkinColors(base: Color(0xFF7A4F36), detail: Color(0xFF140A06)),
  };

  /// Paletler (`pal.*`). Zemin renkleri de paletindir: parça zeminleri
  /// (`bg.*`) bu iki rengi ya da kendi sabit renklerini kullanır.
  static const Map<String, IyPaletteColors> palettes = {
    'pal.turkuaz': IyPaletteColors(
      primary: Color(0xFF467F7E),
      secondary: Color(0xFFEFE0CC),
      accent: Color(0xFFF3D9A6),
      backdrop: Color(0xFFDDEBE9),
      backdropAlt: Color(0xFFB4CFCB),
    ),
    'pal.lacivert': IyPaletteColors(
      primary: Color(0xFF425A7C),
      secondary: Color(0xFFD9CBBB),
      accent: Color(0xFFEBC98F),
      backdrop: Color(0xFFE0E7EF),
      backdropAlt: Color(0xFFBAC8D8),
    ),
    'pal.yesil': IyPaletteColors(
      primary: Color(0xFF66866D),
      secondary: Color(0xFFF1EBDD),
      accent: Color(0xFFF7E3B5),
      backdrop: Color(0xFFE3ECE2),
      backdropAlt: Color(0xFFBDD0BD),
    ),
    'pal.bordo': IyPaletteColors(
      primary: Color(0xFFA04E59),
      secondary: Color(0xFFEAD5CA),
      accent: Color(0xFFF3D3A8),
      backdrop: Color(0xFFF0E4DD),
      backdropAlt: Color(0xFFDBC3B7),
    ),
    'pal.mor': IyPaletteColors(
      primary: Color(0xFF755872),
      secondary: Color(0xFFEADFE6),
      accent: Color(0xFFEFC9B4),
      backdrop: Color(0xFFE9E3ED),
      backdropAlt: Color(0xFFCCC1D7),
    ),
    'pal.turuncu': IyPaletteColors(
      primary: Color(0xFFB5674A),
      secondary: Color(0xFFF3E7D3),
      accent: Color(0xFFFBE6C4),
      backdrop: Color(0xFFF5E6DA),
      backdropAlt: Color(0xFFE3C8B2),
    ),
    'pal.sari': IyPaletteColors(
      primary: Color(0xFFD6A045),
      secondary: Color(0xFFF5E8CB),
      accent: Color(0xFF4F3B2A),
      backdrop: Color(0xFFF5EBD5),
      backdropAlt: Color(0xFFE3D0A8),
    ),
    'pal.gri': IyPaletteColors(
      primary: Color(0xFF5F6A75),
      secondary: Color(0xFFE2E1DD),
      accent: Color(0xFFF0CDA0),
      backdrop: Color(0xFFE7EAEC),
      backdropAlt: Color(0xFFC6CDD3),
    ),
  };

  /// Kimliklerden renkleri çözer. Bilinmeyen ya da `null` kimlik o yuvanın
  /// katalog varsayılanıyla çözülür (yalnız gösterimde; plan §5.5).
  static AvatarColors resolve({
    String? skinId,
    String? hairColorId,
    String? paletteId,
  }) {
    final catalog = AvatarCatalog.current;
    final skin =
        skins[skinId] ?? skins[catalog.defaultFor(AvatarSlot.skinTone)]!;
    final hair =
        hairColors[hairColorId] ??
        hairColors[catalog.defaultFor(AvatarSlot.hairColor)]!;
    final palette =
        palettes[paletteId] ??
        palettes[catalog.defaultFor(AvatarSlot.palette)]!;
    return AvatarColors(
      skin: skin.base,
      primary: palette.primary,
      secondary: palette.secondary,
      accent: palette.accent,
      hair: hair,
      detail: skin.detail,
      backdrop: palette.backdrop,
      backdropAlt: palette.backdropAlt,
      eyeWhite: eyeWhite,
    );
  }
}
