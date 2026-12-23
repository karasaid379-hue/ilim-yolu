import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// `<polygon points="...">` öğelerini kaynak SVG'den okur.
List<List<Offset>> _polygons(String file) {
  final svg = File('../../design/assets/$file').readAsStringSync();
  return [
    for (final m in RegExp(r'<polygon points="([^"]+)"').allMatches(svg))
      [
        for (final pair in m.group(1)!.trim().split(RegExp(r'\s+')))
          Offset(
            double.parse(pair.split(',')[0]),
            double.parse(pair.split(',')[1]),
          ),
      ],
  ];
}

/// SVG yalnızca iki ondalık yazar; yarım birimin altı eşit sayılır.
const _tolerance = 0.006;

void expectPointsEqual(List<Offset> actual, List<Offset> expected, String why) {
  expect(actual, hasLength(expected.length), reason: why);
  for (var i = 0; i < actual.length; i++) {
    expect(
      (actual[i] - expected[i]).distance,
      lessThan(_tolerance * 2),
      reason: '$why, nokta $i: ${actual[i]} != ${expected[i]}',
    );
  }
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).toUpperCase().padLeft(6, '0')}';

void main() {
  group('Nur yıldızı (16 köşeli)', () {
    final svg = _polygons('motifs/nur-yildizi-16.svg');
    final dart = nurStar16Facets();

    test('32 yüzey, noktalar SVG ile eşit', () {
      expect(svg, hasLength(32));
      expect(dart, hasLength(32));
      for (var i = 0; i < 32; i++) {
        expectPointsEqual(dart[i].points, svg[i], 'yüzey $i');
      }
    });

    test('renkler SVG dolgularıyla eşit', () {
      final text = File('../../design/assets/motifs/nur-yildizi-16.svg')
          .readAsStringSync();
      final fills = RegExp(r'<polygon [^>]*fill="(#[0-9A-Fa-f]{6})"')
          .allMatches(text)
          .map((m) => m.group(1)!.toUpperCase())
          .toList();
      expect([for (final f in dart) _hex(f.color)], fills);
    });
  });

  group('Faset beş köşeli yıldız', () {
    final svg = _polygons('motifs/yildiz-5-faset.svg');
    final dart = facetStar5Facets();

    test('10 yüzey, noktalar ve renkler SVG ile eşit', () {
      expect(svg, hasLength(10));
      for (var i = 0; i < 10; i++) {
        expectPointsEqual(dart[i].points, svg[i], 'yüzey $i');
      }
      final text = File('../../design/assets/motifs/yildiz-5-faset.svg')
          .readAsStringSync();
      final fills = RegExp(r'fill="(#[0-9A-Fa-f]{6})"')
          .allMatches(text)
          .map((m) => m.group(1)!.toUpperCase())
          .toList();
      expect([for (final f in dart) _hex(f.color)], fills);
    });
  });

  group('Oyun deseni', () {
    final svg = _polygons('patterns/oyun-desen.svg');

    test('beş hatem, noktalar SVG ile eşit', () {
      final centers = oyunDesenHatemCenters();
      expect(svg, hasLength(centers.length));
      for (var i = 0; i < svg.length; i++) {
        expectPointsEqual(
          hatem8Points(centers[i], IyOyunDesenTokens.radius),
          svg[i],
          'hatem $i',
        );
      }
    });

    test('noktalar SVG dairelerine eşit', () {
      final text = File('../../design/assets/patterns/oyun-desen.svg')
          .readAsStringSync();
      final circles = [
        for (final m in RegExp(
          r'<circle cx="([\d.]+)" cy="([\d.]+)" r="([\d.]+)"',
        ).allMatches(text))
          (
            Offset(double.parse(m.group(1)!), double.parse(m.group(2)!)),
            double.parse(m.group(3)!),
          ),
      ];
      final dots = oyunDesenDots();
      expect(dots, hasLength(circles.length));
      for (var i = 0; i < dots.length; i++) {
        expect(dots[i].$1, circles[i].$1, reason: 'nokta $i');
        expect(dots[i].$2, circles[i].$2, reason: 'yarıçap $i');
      }
    });

    test('karo boyutu SVG width/height ile eşit', () {
      final text = File('../../design/assets/patterns/oyun-desen.svg')
          .readAsStringSync();
      expect(text, contains('width="${IyOyunDesenTokens.tile.toInt()}"'));
    });
  });

  group('Modern filigranı', () {
    final svg = _polygons('patterns/modern-yildiz.svg');

    test('üç hatem SVG ile eşit; daire merkezde', () {
      const c = Offset(
        IyModernFiligranTokens.tile / 2,
        IyModernFiligranTokens.tile / 2,
      );
      expect(svg, hasLength(modernFiligranHatemRadii.length));
      for (var i = 0; i < svg.length; i++) {
        expectPointsEqual(
          hatem8Points(c, modernFiligranHatemRadii[i]),
          svg[i],
          'hatem $i',
        );
      }
      final text = File('../../design/assets/patterns/modern-yildiz.svg')
          .readAsStringSync();
      expect(
        text,
        contains(
          '<circle cx="260" cy="260" r="${IyModernFiligranTokens.circleRadius.toInt()}"',
        ),
      );
      expect(text, contains('width="${IyModernFiligranTokens.tile.toInt()}"'));
    });
  });

  group('Nur zemini görselleri', () {
    for (final name in ['nur-gece.jpg', 'nur-gunduz.jpg']) {
      test('$name tasarım dosyasıyla aynı bayt dizisi', () {
        final a = File('assets/backgrounds/$name').readAsBytesSync();
        final b = File('../../design/assets/backgrounds/$name')
            .readAsBytesSync();
        expect(a, b);
      });
    }
  });
}
