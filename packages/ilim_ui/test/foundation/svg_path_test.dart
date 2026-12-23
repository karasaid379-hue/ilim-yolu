import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

void main() {
  test('mutlak ve göreli çizgi komutları', () {
    final b = parseSvgPath('M4 11l8-7 8 7v9h-5v-6H9v6H4z').getBounds();
    expect(b.left, 4);
    expect(b.right, 20);
    expect(b.top, 4);
    expect(b.bottom, 20);
  });

  test('komuttan sonra art arda koordinat kümeleri örtük tekrar eder', () {
    // l'den sonra gelen ikinci çift de çizgidir.
    final b = parseSvgPath('M0 0l5 0 0 5').getBounds();
    expect(b, const Rect.fromLTRB(0, 0, 5, 5));
  });

  test('M sonrası fazladan çift çizgi sayılır', () {
    final b = parseSvgPath('M1 1 9 9').getBounds();
    expect(b, const Rect.fromLTRB(1, 1, 9, 9));
  });

  test('c ve s: düzgün eğri ilk kontrol noktasını yansıtır', () {
    final p = parseSvgPath('M4 21c1.5-4 4.5-6 8-6s6.5 2 8 6');
    final b = p.getBounds();
    expect(b.left, closeTo(4, 1e-9));
    expect(b.right, closeTo(20, 1e-9));
    expect(b.bottom, closeTo(21, 1e-9));
    expect(b.top, greaterThanOrEqualTo(15 - 0.5));
  });

  test('s, önünde eğri yoksa ilk kontrol noktası geçerli noktadır', () {
    final p = parseSvgPath('M0 0s4 4 8 0');
    expect(p.getBounds().right, closeTo(8, 1e-9));
  });

  test('yay komutu desteklenmez ve hata verir', () {
    expect(() => parseSvgPath('M0 0A5 5 0 0 1 10 10'), throwsFormatException);
  });

  test('ondalık sayılar eksi işaretiyle ve noktayla ayrılabilir', () {
    final b = parseSvgPath('M12 3l1.8 4.6L18 9l-4.2 1.4z').getBounds();
    expect(b.top, 3);
    expect(b.right, closeTo(18, 1e-9));
  });

  for (final glyph in IyGlyph.values) {
    test('${glyph.name}: bütün yollar 24 birimlik alanın içinde', () {
      for (final d in glyph.paths) {
        final b = parseSvgPath(d).getBounds();
        expect(b.left, greaterThanOrEqualTo(0), reason: d);
        expect(b.top, greaterThanOrEqualTo(0), reason: d);
        expect(b.right, lessThanOrEqualTo(24), reason: d);
        expect(b.bottom, lessThanOrEqualTo(24), reason: d);
      }
    });
  }
}
