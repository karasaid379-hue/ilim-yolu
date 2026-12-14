import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Bulanıklıksız (taklit) çizilen cam yüzeyin üstündeki gövde metninin
/// kontrastı, hareketli zemin döngüsü boyunca çizilen karelerden ölçülür.
///
/// "Dengeli" ve "Pil dostu" kalitede, ya da "Yüksek"te bulanıklık bütçesi
/// (en çok 2 yüzey) dolunca cam yüzeyler bulanıklıksız çizilir; önceden
/// bulanıklaştırılmış zemin görüntüsü verilmemişse kafes çizgileri, yol
/// ışığı ve şerit süpürmesi yüzeyin arkasında keskin kalır. Sözleşme: yüzeyin
/// üstündeki gövde metni (kart ve soluk camda `text` ve `textMuted`, renkli ve
/// seçili camda `text`) döngünün her anında ≥ 4.5:1'dir.
///
/// Ölçüm `cam_zemin_contrast_test` ile aynıdır: bir gövde metni satırı
/// boyunda (24 × 24 dp) kayan pencerenin ortalama rengi metin rengiyle
/// karşılaştırılır (yarı saydam metin önce bu renge bindirilir). Nur
/// yıldızlarının gövdesi metin altına konmayan süsleme sembolüdür, ölçüme
/// girmez (ışıması girer).
const int _window = 24;
const int _stride = 12;
const Size _screen = Size(390, 844);
const double _step = 0.25;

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

/// Görüntüdeki en kötü kontrast ve yeri ([texts] renklerinin en kötüsü).
({double ratio, Rect at}) _worst(ByteData data, List<Color> texts) {
  final w = _screen.width.round();
  final h = _screen.height.round();
  // Kanal başına toplam alan tabloları (summed-area table).
  final sats = [for (var k = 0; k < 3; k++) Float64List((w + 1) * (h + 1))];
  for (var k = 0; k < 3; k++) {
    final sat = sats[k];
    for (var y = 0; y < h; y++) {
      var row = 0.0;
      for (var x = 0; x < w; x++) {
        row += data.getUint8((y * w + x) * 4 + k);
        sat[(y + 1) * (w + 1) + x + 1] = sat[y * (w + 1) + x + 1] + row;
      }
    }
  }
  double mean(int k, int x, int y) {
    final sat = sats[k];
    return (sat[(y + _window) * (w + 1) + x + _window] -
            sat[y * (w + 1) + x + _window] -
            sat[(y + _window) * (w + 1) + x] +
            sat[y * (w + 1) + x]) /
        (_window * _window);
  }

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
      final bg = Color.fromARGB(
        255,
        mean(0, x, y).round(),
        mean(1, x, y).round(),
        mean(2, x, y).round(),
      );
      for (final text in texts) {
        final ratio = contrastRatio(text, bg);
        if (ratio < worst.ratio) worst = (ratio: ratio, at: rect);
      }
    }
  }
  return worst;
}

void main() {
  final frames = (IyNurOrguTokens.cycle / _step).round();
  final times = [for (var i = 0; i < frames; i++) i * _step];

  for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
    final colors = IyColors.forPalette(palette);
    for (final kind in IySurfaceKind.values) {
      testWidgets(
        'taklit cam yüzey (${palette.name}, ${kind.name}) üstündeki gövde '
        'metni döngü boyunca ≥ 4.5',
        (tester) async {
          final failures = <String>[];
          var worst = double.infinity;
          for (final t in times) {
            final at = Duration(milliseconds: (t * 1000).round());
            await pumpIy(
              tester,
              Stack(
                children: [
                  Positioned.fill(child: CamZemin.still(at: at)),
                  Positioned.fill(
                    child: IySurface(kind: kind, radius: BorderRadius.zero),
                  ),
                ],
              ),
              palette: palette,
              size: _screen,
            );
            final r = _worst(await captureScreen(tester), [
              colors.text,
              // Soluk metin yalnızca kart ve soluk camda kullanılır; renkli
              // ve seçili camın üstündeki metin `text`tir.
              if (kind == IySurfaceKind.card || kind == IySurfaceKind.soft)
                colors.textMuted,
            ]);
            worst = math.min(worst, r.ratio);
            if (r.ratio < kBodyContrast) {
              failures.add(
                't=${t.toStringAsFixed(2)} ${r.ratio.toStringAsFixed(2)} '
                '${r.at}',
              );
            }
          }
          expect(failures, isEmpty, reason: failures.take(10).join('\n'));
          expect(worst, greaterThanOrEqualTo(kBodyContrast));
        },
        timeout: const Timeout(Duration(minutes: 5)),
      );
    }
  }
}
