import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import 'iy_palette.dart';

/// Köşe yarıçapı tokenları.
@immutable
class IyRadii extends ThemeExtension<IyRadii> {
  /// Köşe tokenları.
  const IyRadii({
    required this.chip,
    required this.button,
    required this.card,
    required this.cardLarge,
    required this.field,
    required this.tile,
  });

  /// Palete göre köşeler. Tokenda olmayan alanlar `button`/`card` değerini alır.
  factory IyRadii.forPalette(IyPalette palette) => switch (palette) {
    IyPalette.oyun => const IyRadii(
      chip: 999,
      button: 20,
      card: 28,
      cardLarge: 28,
      field: 20,
      tile: 20,
    ),
    IyPalette.camNight || IyPalette.camDay => const IyRadii(
      chip: 999,
      button: 18,
      card: 24,
      cardLarge: 26,
      field: 15,
      tile: 18,
    ),
    IyPalette.modern => const IyRadii(
      chip: 999,
      button: 16,
      card: 20,
      cardLarge: 20,
      field: 14,
      tile: 16,
    ),
  };

  /// Hap, düğme, kart, büyük kart, metin alanı ve şık kutusu köşeleri.
  final double chip, button, card, cardLarge, field, tile;

  /// [chip] için köşe.
  BorderRadius get chipRadius => BorderRadius.circular(chip);

  /// [button] için köşe.
  BorderRadius get buttonRadius => BorderRadius.circular(button);

  /// [card] için köşe.
  BorderRadius get cardRadius => BorderRadius.circular(card);

  @override
  IyRadii copyWith({
    double? chip,
    double? button,
    double? card,
    double? cardLarge,
    double? field,
    double? tile,
  }) => IyRadii(
    chip: chip ?? this.chip,
    button: button ?? this.button,
    card: card ?? this.card,
    cardLarge: cardLarge ?? this.cardLarge,
    field: field ?? this.field,
    tile: tile ?? this.tile,
  );

  @override
  IyRadii lerp(IyRadii? other, double t) {
    if (other == null) return this;
    double l(double a, double b) => lerpDouble(a, b, t)!;
    return IyRadii(
      chip: l(chip, other.chip),
      button: l(button, other.button),
      card: l(card, other.card),
      cardLarge: l(cardLarge, other.cardLarge),
      field: l(field, other.field),
      tile: l(tile, other.tile),
    );
  }
}
