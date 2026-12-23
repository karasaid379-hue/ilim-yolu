import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show immutable;

/// Parça SVG'lerinin kullandığı renk yuvaları (B6).
///
/// Çizimler ayrılmış yer tutucu renkleri (`#FF00F1` ...) kullanır; üretici
/// bunları `colors.of(AvatarColorSlot.x)` çağrısına çevirir. Yuva ile yer
/// tutucu eşlemesi `tools/svg_kod` içindedir (`kAvatarColorPlaceholders`).
enum AvatarColorSlot {
  /// Ten (`#FF00F1`).
  skin,

  /// Palet ana rengi (`#FF00F2`).
  primary,

  /// Palet ikincil rengi (`#FF00F3`).
  secondary,

  /// Palet vurgu rengi (`#FF00F4`).
  accent,

  /// Saç (`#FF00F5`).
  hair,

  /// Yüz ve gözlük gibi ayrıntılar; ten üzerinde okunur (`#FF00F6`).
  detail,

  /// Zeminin ana rengi (`#FF00F7`).
  backdrop,

  /// Zeminin ikinci rengi (`#FF00F8`).
  backdropAlt,

  /// Göz beyazı ve ayrıntı çevresi (`#FF00F9`). Her ten tonunda aynı sabit
  /// renktir (token `shared.avatar.eyeWhite`).
  eyeWhite,
}

/// Bir avatarın çözülmüş renkleri: her yuva için tek renk.
@immutable
class AvatarColors {
  /// Bütün yuvaları verilen renklerle kurar.
  const AvatarColors({
    required this.skin,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.hair,
    required this.detail,
    required this.backdrop,
    required this.backdropAlt,
    required this.eyeWhite,
  });

  /// Ten.
  final Color skin;

  /// Palet ana rengi.
  final Color primary;

  /// Palet ikincil rengi.
  final Color secondary;

  /// Palet vurgu rengi.
  final Color accent;

  /// Saç.
  final Color hair;

  /// Ayrıntı (yüz, gözlük çerçevesi).
  final Color detail;

  /// Zeminin ana rengi.
  final Color backdrop;

  /// Zeminin ikinci rengi.
  final Color backdropAlt;

  /// Göz beyazı (her ten tonunda aynı sabit renk).
  final Color eyeWhite;

  /// [slot] yuvasının rengi.
  Color of(AvatarColorSlot slot) => switch (slot) {
    AvatarColorSlot.skin => skin,
    AvatarColorSlot.primary => primary,
    AvatarColorSlot.secondary => secondary,
    AvatarColorSlot.accent => accent,
    AvatarColorSlot.hair => hair,
    AvatarColorSlot.detail => detail,
    AvatarColorSlot.backdrop => backdrop,
    AvatarColorSlot.backdropAlt => backdropAlt,
    AvatarColorSlot.eyeWhite => eyeWhite,
  };

  @override
  bool operator ==(Object other) =>
      other is AvatarColors &&
      other.skin == skin &&
      other.primary == primary &&
      other.secondary == secondary &&
      other.accent == accent &&
      other.hair == hair &&
      other.detail == detail &&
      other.backdrop == backdrop &&
      other.backdropAlt == backdropAlt &&
      other.eyeWhite == eyeWhite;

  @override
  int get hashCode => Object.hash(
    skin,
    primary,
    secondary,
    accent,
    hair,
    detail,
    backdrop,
    backdropAlt,
    eyeWhite,
  );
}
