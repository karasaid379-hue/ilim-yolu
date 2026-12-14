import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Boşluk ve dokunma hedefi tokenları (bütün temalarda ortak).
@immutable
class IySpacing extends ThemeExtension<IySpacing> {
  /// Boşluk tokenları.
  const IySpacing({
    this.xxs = 4,
    this.xs = 6,
    this.s = 8,
    this.m = 12,
    this.l = 16,
    this.xl = 20,
    this.xxl = 24,
    this.xxxl = 32,
    this.minTarget = 44,
    this.answerMinHeight = 56,
  });

  /// Boşluk ölçeği.
  final double xxs, xs, s, m, l, xl, xxl, xxxl;

  /// En küçük dokunma hedefi (dp).
  final double minTarget;

  /// Şık kutusunun en küçük yüksekliği (dp).
  final double answerMinHeight;

  @override
  IySpacing copyWith({
    double? xxs,
    double? xs,
    double? s,
    double? m,
    double? l,
    double? xl,
    double? xxl,
    double? xxxl,
    double? minTarget,
    double? answerMinHeight,
  }) => IySpacing(
    xxs: xxs ?? this.xxs,
    xs: xs ?? this.xs,
    s: s ?? this.s,
    m: m ?? this.m,
    l: l ?? this.l,
    xl: xl ?? this.xl,
    xxl: xxl ?? this.xxl,
    xxxl: xxxl ?? this.xxxl,
    minTarget: minTarget ?? this.minTarget,
    answerMinHeight: answerMinHeight ?? this.answerMinHeight,
  );

  @override
  IySpacing lerp(IySpacing? other, double t) {
    if (other == null) return this;
    double l_(double a, double b) => lerpDouble(a, b, t)!;
    return IySpacing(
      xxs: l_(xxs, other.xxs),
      xs: l_(xs, other.xs),
      s: l_(s, other.s),
      m: l_(m, other.m),
      l: l_(l, other.l),
      xl: l_(xl, other.xl),
      xxl: l_(xxl, other.xxl),
      xxxl: l_(xxxl, other.xxxl),
      minTarget: l_(minTarget, other.minTarget),
      answerMinHeight: l_(answerMinHeight, other.answerMinHeight),
    );
  }
}
