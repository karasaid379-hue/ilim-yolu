/// Tasarım tokenlarındaki CSS biçimli renk ve gölge dizelerinin ayrıştırıcıları.
library;

import 'package:flutter/painting.dart';

/// `#RGB`, `#RRGGBB`, `#RRGGBBAA`, `rgb(r,g,b)` ve `rgba(r,g,b,a)` biçimlerini
/// ayrıştırır. `rgba` alfası 0–1 arasıdır. Geçersiz girdide [FormatException].
Color parseCssColor(String input) {
  final s = input.trim().toLowerCase();
  if (s.startsWith('#')) {
    var hex = s.substring(1);
    if (hex.length == 3) {
      hex = hex.split('').map((c) => '$c$c').join();
    }
    if (hex.length != 6 && hex.length != 8) {
      throw FormatException('Geçersiz hex renk', input);
    }
    final value = int.tryParse(hex, radix: 16);
    if (value == null) throw FormatException('Geçersiz hex renk', input);
    if (hex.length == 6) return Color(0xFF000000 | value);
    // #RRGGBBAA -> ARGB
    final rgb = value >> 8;
    final a = value & 0xFF;
    return Color((a << 24) | rgb);
  }
  final match = RegExp(
    r'^rgba?\(\s*([\d.]+)\s*,\s*([\d.]+)\s*,\s*([\d.]+)\s*(?:,\s*([\d.]+)\s*)?\)$',
  ).firstMatch(s);
  if (match == null) throw FormatException('Desteklenmeyen renk biçimi', input);
  int channel(int group) {
    final v = double.parse(match.group(group)!);
    if (v < 0 || v > 255) throw FormatException('Kanal aralık dışı', input);
    return v.round();
  }

  final alpha = match.group(4) == null ? 1.0 : double.parse(match.group(4)!);
  if (alpha < 0 || alpha > 1) throw FormatException('Alfa aralık dışı', input);
  return Color.fromARGB(
    (alpha * 255).round(),
    channel(1),
    channel(2),
    channel(3),
  );
}

/// `"<x> <y> <blur> [<yayılma>] <renk>"` biçimindeki bir gölgeyi ayrıştırır;
/// ör. `0 12 32 rgba(0,8,20,0.38)`. Sayılar mantıksal piksel, CSS gibi blur
/// yarıçapıdır (Flutter `blurRadius` ile aynı anlam).
BoxShadow parseCssShadow(String input) {
  final s = input.trim();
  final colorStart = s.indexOf(RegExp('rgba?\\(|#'));
  if (colorStart < 0) throw FormatException('Gölgede renk yok', input);
  final numbers = s
      .substring(0, colorStart)
      .trim()
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .map(double.parse)
      .toList();
  if (numbers.length < 3 || numbers.length > 4) {
    throw FormatException('Gölge sayıları 3 veya 4 olmalı', input);
  }
  return BoxShadow(
    color: parseCssColor(s.substring(colorStart)),
    offset: Offset(numbers[0], numbers[1]),
    blurRadius: numbers[2],
    spreadRadius: numbers.length == 4 ? numbers[3] : 0,
  );
}

/// Virgülle ayrılmış (rgba içindeki virgüller korunur) gölge listesi.
List<BoxShadow> parseCssShadows(String input) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var i = 0; i < input.length; i++) {
    final c = input[i];
    if (c == '(') depth++;
    if (c == ')') depth--;
    if (c == ',' && depth == 0) {
      parts.add(input.substring(start, i));
      start = i + 1;
    }
  }
  parts.add(input.substring(start));
  return parts.where((p) => p.trim().isNotEmpty).map(parseCssShadow).toList();
}

/// [top] rengini [bottom] üzerine alfa bindirir (kaynak-üstte). [bottom]
/// opaksa sonuç opaktır.
Color overlayColor(Color top, Color bottom) {
  final ta = top.a;
  final ba = bottom.a;
  final outA = ta + ba * (1 - ta);
  if (outA == 0) return const Color(0x00000000);
  double mix(double t, double b) => (t * ta + b * ba * (1 - ta)) / outA;
  return Color.from(
    alpha: outA,
    red: mix(top.r, bottom.r),
    green: mix(top.g, bottom.g),
    blue: mix(top.b, bottom.b),
  );
}
