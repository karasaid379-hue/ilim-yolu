import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Zemin üstündeki metnin kontrastı, döngü boyunca çizilen karelerden
/// ölçülür.
///
/// Etkin zemin: bir gövde metni satırı boyunda (24 × 24 dp) kayan pencerenin
/// doğrusal ışıklık ortalaması (12 dp adımla, ekranın her yerinde). İnce kafes
/// çizgileri tek tek değil, metnin kapladığı alanda ortalanarak etkiler.
/// Nur yıldızlarının gövdesi süsleme sembolüdür ve metin üstüne konmaz; ölçüme
/// girmez (ışıma dairesi girer).
///
/// Sözleşme: zemine doğrudan konan gövde metni [CamZeminTextScrim] üstünde
/// durur ve döngünün her anında ≥ 4.5:1'dir; büyük metin katmansız da
/// ≥ 3.0:1'dir. Katman ekranın tamamına serilerek ölçülür (metin her yerde
/// olabilir). İstisna listesi yoktur.
const int _window = 24;
const int _stride = 12;
const Size _screen = Size(390, 844);

/// Örnekleme adımı (sn): döngü boyunca 360 kare; her biçim penceresinin
/// tamamı taranır.
const double _step = 0.1;

double _linear(int c) {
  final v = c / 255;
  return v <= 0.03928
      ? v / 12.92
      : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
}

bool _onNurStar(Rect window) {
  for (final s in IyNurOrguTokens.nurStars) {
    final r = 100 * s.scale * IyNurOrguTokens.pulseScale;
    final c = Offset(s.x, s.y);
    final nearest = Offset(
      c.dx.clamp(window.left, window.right),
      c.dy.clamp(window.top, window.bottom),
    );
    if ((nearest - c).distance <= r) return true;
  }
  return false;
}

/// Görüntüdeki en kötü kontrast ve yeri.
({double ratio, Rect at}) _worst(ByteData data, Color text) {
  final w = _screen.width.round();
  final h = _screen.height.round();
  // Toplam alan tablosu (summed-area table).
  final sat = Float64List((w + 1) * (h + 1));
  for (var y = 0; y < h; y++) {
    var row = 0.0;
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      row +=
          0.2126 * _linear(data.getUint8(i)) +
          0.7152 * _linear(data.getUint8(i + 1)) +
          0.0722 * _linear(data.getUint8(i + 2));
      sat[(y + 1) * (w + 1) + x + 1] = sat[y * (w + 1) + x + 1] + row;
    }
  }
  double sum(int x, int y) =>
      sat[(y + _window) * (w + 1) + x + _window] -
      sat[y * (w + 1) + x + _window] -
      sat[(y + _window) * (w + 1) + x] +
      sat[y * (w + 1) + x];

  final textL = relativeLuminance(text);
  final xs = {for (var x = 0; x + _window <= w; x += _stride) x, w - _window};
  final ys = {for (var y = 0; y + _window <= h; y += _stride) y, h - _window};
  var worst = (ratio: double.infinity, at: Rect.zero);
  for (final y in ys) {
    for (final x in xs) {
      final rect = Rect.fromLTWH(
        x.toDouble(),
        y.toDouble(),
        _window.toDouble(),
        _window.toDouble(),
      );
      if (_onNurStar(rect)) continue;
      final bg = sum(x, y) / (_window * _window);
      final ratio = (math.max(bg, textL) + 0.05) / (math.min(bg, textL) + 0.05);
      if (ratio < worst.ratio) worst = (ratio: ratio, at: rect);
    }
  }
  return worst;
}

/// [at] anındaki zemin; [scrim] açıksa üstüne ekran boyu metin katmanı.
Widget _scene(Duration at, {required bool scrim}) => Stack(
  children: [
    Positioned.fill(child: CamZemin.still(at: at)),
    if (scrim)
      Positioned.fill(
        child: Builder(
          builder: (context) =>
              ColoredBox(color: CamZeminTextScrim.colorOf(context)),
        ),
      ),
  ],
);

void main() {
  final frames = (IyNurOrguTokens.cycle / _step).round();
  final times = [for (var i = 0; i < frames; i++) i * _step];

  for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
    final text = IyColors.forPalette(palette).onBackground;
    testWidgets('zemin üstündeki metin (${palette.name}, döngü boyunca): '
        'gövde CamZeminTextScrim üstünde ≥ 4.5, büyük metin katmansız ≥ 3.0', (
      tester,
    ) async {
      final failures = <String>[];
      var bodyWorst = double.infinity;
      var largeWorst = double.infinity;
      for (final t in times) {
        final at = Duration(milliseconds: (t * 1000).round());
        final label = 't=${t.toStringAsFixed(1)}';

        await pumpIy(
          tester,
          _scene(at, scrim: true),
          palette: palette,
          size: _screen,
        );
        final body = _worst(await captureScreen(tester), text);
        bodyWorst = math.min(bodyWorst, body.ratio);
        if (body.ratio < kBodyContrast) {
          failures.add(
            '$label gövde ${body.ratio.toStringAsFixed(2)} < 4.5 ${body.at}',
          );
        }

        await pumpIy(
          tester,
          _scene(at, scrim: false),
          palette: palette,
          size: _screen,
        );
        final large = _worst(await captureScreen(tester), text);
        largeWorst = math.min(largeWorst, large.ratio);
        if (large.ratio < kLargeContrast) {
          failures.add(
            '$label büyük metin ${large.ratio.toStringAsFixed(2)} < 3.0 '
            '${large.at}',
          );
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
      // Ölçümün gerçekten yapıldığını ve anlamlı olduğunu doğrula.
      expect(bodyWorst, greaterThanOrEqualTo(kBodyContrast));
      expect(largeWorst, greaterThanOrEqualTo(kLargeContrast));
      expect(bodyWorst, greaterThanOrEqualTo(largeWorst));
    }, timeout: const Timeout(Duration(minutes: 5)));
  }

  test('gündüz katmanı saydam: gündüz zemini katmansız ≥ 4.5 sınanır', () {
    // Gündüz katmanı saydam olduğu için yukarıdaki gövde ölçümü gündüzde
    // doğrudan zemini ölçer.
    expect(IyCamZeminLook.day.textScrim.a, 0);
    expect(IyCamZeminLook.night.textScrim.a, greaterThan(0));
  });
}
