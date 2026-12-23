import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/src/foundation/contrast.dart';
import 'package:ilim_ui/src/foundation/css_values.dart';

void main() {
  group('parseCssColor', () {
    test('hex biçimleri', () {
      expect(parseCssColor('#07304D'), const Color(0xFF07304D));
      expect(parseCssColor('#fff'), const Color(0xFFFFFFFF));
      expect(parseCssColor('#11223380'), const Color(0x80112233));
    });
    test('rgb ve rgba', () {
      expect(parseCssColor('rgb(1, 2, 3)'), const Color(0xFF010203));
      final c = parseCssColor('rgba(255,255,255,0.18)');
      expect(c.a, closeTo(0.18, 0.005));
      expect(parseCssColor('rgba(0,0,0,.5)').a, closeTo(0.5, 0.005));
    });
    test('geçersiz girdi', () {
      expect(() => parseCssColor('mavi'), throwsFormatException);
      expect(() => parseCssColor('#12'), throwsFormatException);
      expect(() => parseCssColor('rgba(0,0,0,2)'), throwsFormatException);
      expect(() => parseCssColor('rgb(300,0,0)'), throwsFormatException);
    });
  });

  group('parseCssShadow', () {
    test('x y blur renk', () {
      final s = parseCssShadow('0 12 32 rgba(0,8,20,0.38)');
      expect(s.offset, const Offset(0, 12));
      expect(s.blurRadius, 32);
      expect(s.spreadRadius, 0);
      expect(s.color.a, closeTo(0.38, 0.005));
    });
    test('yayılma ve liste', () {
      expect(parseCssShadow('0 0 8 2 #fff').spreadRadius, 2);
      final list = parseCssShadows('0 3 0 #24a052, 0 0 54 rgba(1,2,3,0.5)');
      expect(list, hasLength(2));
      expect(list[1].blurRadius, 54);
    });
    test('geçersiz', () {
      expect(() => parseCssShadow('0 12 rgba(0,0,0,1)'), throwsFormatException);
      expect(() => parseCssShadow('0 1 2'), throwsFormatException);
    });
  });

  group('kontrast', () {
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    test('siyah beyaz 21', () {
      expect(contrastRatio(black, white), closeTo(21, 0.001));
      expect(contrastRatio(white, white), closeTo(1, 0.001));
    });
    test('bilinen değer', () {
      // #767676 beyaz üstünde yaklaşık 4.54
      expect(
        contrastRatio(const Color(0xFF767676), white),
        closeTo(4.54, 0.01),
      );
    });
    test('alfa bindirme', () {
      expect(
        overlayColor(const Color(0x80FFFFFF), black).r,
        closeTo(0.5, 0.01),
      );
      expect(overlayColor(const Color(0x00FFFFFF), black), black);
      // yarı saydam beyaz yazı siyah üstünde, gri gibi hesaplanır
      final ratio = contrastRatio(const Color(0x80FFFFFF), black);
      expect(ratio, greaterThan(4));
      expect(ratio, lessThan(21));
    });
  });
}
