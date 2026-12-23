import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import 'iy_palette.dart';

List<BoxShadow> _lerpShadows(
  List<BoxShadow>? a,
  List<BoxShadow>? b,
  double t,
) => BoxShadow.lerpList(a, b, t) ?? const [];

/// Gölge tokenları. Oyun'da gölge, [depth] değerleriyle çizilen düz renkli 3B
/// alt kenardır; Cam ve Modern'de yumuşak gölgeler.
@immutable
class IyShadows extends ThemeExtension<IyShadows> {
  /// Gölge tokenları.
  const IyShadows({
    required this.card,
    required this.sheet,
    required this.tintedGlow,
    required this.orbGlow,
    required this.depthButton,
    required this.depthButtonLarge,
    required this.depthCard,
    required this.depthStartButton,
  });

  /// Palete göre gölgeler.
  ///
  /// [highContrast] açıkken parlama ve altlık kapalıdır (docs/06 §5): Cam'da
  /// kart gölgesi ve renkli ışıma boş döner; yüzeyi 2 dp çerçeve ayırır.
  factory IyShadows.forPalette(IyPalette palette, {bool highContrast = false}) {
    final base = _forPalette(palette);
    if (!highContrast) return base;
    return base.copyWith(
      card: const [],
      tintedGlow: const [],
      orbGlow: const [],
    );
  }

  static IyShadows _forPalette(IyPalette palette) => switch (palette) {
    IyPalette.oyun => const IyShadows(
      card: [],
      sheet: [],
      tintedGlow: [],
      orbGlow: [],
      depthButton: 5,
      depthButtonLarge: 7,
      depthCard: 6,
      depthStartButton: 10,
    ),
    IyPalette.camNight || IyPalette.camDay => IyShadows(
      card: [parseCssShadow('0 12 32 rgba(0,8,20,0.38)')],
      sheet: [parseCssShadow('0 12 32 rgba(0,8,20,0.38)')],
      tintedGlow: [parseCssShadow('0 12 34 rgba(31,181,176,0.38)')],
      orbGlow: [parseCssShadow('0 0 54 rgba(43,212,199,0.45)')],
      depthButton: 0,
      depthButtonLarge: 0,
      depthCard: 0,
      depthStartButton: 0,
    ),
    IyPalette.modern => IyShadows(
      card: [parseCssShadow('0 1 3 rgba(15,36,48,0.14)')],
      sheet: [parseCssShadow('0 -12 32 rgba(15,36,48,0.14)')],
      tintedGlow: const [],
      orbGlow: const [],
      depthButton: 0,
      depthButtonLarge: 0,
      depthCard: 0,
      depthStartButton: 0,
    ),
  };

  /// Kart gölgesi (Cam: `glass.surface.shadow`).
  final List<BoxShadow> card;

  /// Alt sayfa gölgesi.
  final List<BoxShadow> sheet;

  /// Renkli cam yüzeyin ışıması (`glass.tinted.glow`).
  final List<BoxShadow> tintedGlow;

  /// Cam küre ışıması (`glass.orb.glow`).
  final List<BoxShadow> orbGlow;

  /// Oyun 3B derinlikleri (dp): düğme, büyük düğme, kart, başlat düğmesi.
  final double depthButton, depthButtonLarge, depthCard, depthStartButton;

  @override
  IyShadows copyWith({
    List<BoxShadow>? card,
    List<BoxShadow>? sheet,
    List<BoxShadow>? tintedGlow,
    List<BoxShadow>? orbGlow,
    double? depthButton,
    double? depthButtonLarge,
    double? depthCard,
    double? depthStartButton,
  }) => IyShadows(
    card: card ?? this.card,
    sheet: sheet ?? this.sheet,
    tintedGlow: tintedGlow ?? this.tintedGlow,
    orbGlow: orbGlow ?? this.orbGlow,
    depthButton: depthButton ?? this.depthButton,
    depthButtonLarge: depthButtonLarge ?? this.depthButtonLarge,
    depthCard: depthCard ?? this.depthCard,
    depthStartButton: depthStartButton ?? this.depthStartButton,
  );

  @override
  IyShadows lerp(IyShadows? other, double t) {
    if (other == null) return this;
    double l(double a, double b) => lerpDouble(a, b, t)!;
    return IyShadows(
      card: _lerpShadows(card, other.card, t),
      sheet: _lerpShadows(sheet, other.sheet, t),
      tintedGlow: _lerpShadows(tintedGlow, other.tintedGlow, t),
      orbGlow: _lerpShadows(orbGlow, other.orbGlow, t),
      depthButton: l(depthButton, other.depthButton),
      depthButtonLarge: l(depthButtonLarge, other.depthButtonLarge),
      depthCard: l(depthCard, other.depthCard),
      depthStartButton: l(depthStartButton, other.depthStartButton),
    );
  }
}
