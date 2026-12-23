import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../helpers/contrast_pairs.dart';
import '../helpers/shell_pairs.dart';

/// Yüksek kontrast paleti (`highContrast` tokenları): dört palet için
/// gövde metni ≥ 7:1, büyük metin ≥ 4.5:1, arayüz kenarı ve simge ≥ 3:1.
/// Token tabanlıdır (widget çizmez); bileşenlerin gerçek çizimi
/// `high_contrast_widgets_test.dart` içinde ölçülür.
void main() {
  for (final palette in IyPalette.values) {
    group('yüksek kontrast · ${palette.name}', () {
      for (final pair in contrastPairs(palette, highContrast: true)) {
        test('${pair.name} ≥ ${pair.threshold}', () {
          expect(
            pair.ratio,
            greaterThanOrEqualTo(pair.threshold),
            reason: '${pair.name} oranı ${pair.ratio.toStringAsFixed(2)}',
          );
        });
      }
    });
  }

  for (final palette in IyPalette.values) {
    test('yüksek kontrast kabuk çiftleri · ${palette.name}', () {
      final failing = <String>[];
      for (final p in shellPairs(palette, highContrast: true)) {
        if (p.ratio < p.threshold) {
          failing.add(
            '${p.name}: ${p.ratio.toStringAsFixed(2)} < ${p.threshold}',
          );
        }
      }
      expect(failing, isEmpty, reason: failing.join('\n'));
    });
  }

  test('rapor: yüksek kontrast oranları', () {
    final lines = <String>[];
    for (final p in IyPalette.values) {
      for (final pair in contrastPairs(p, highContrast: true)) {
        final ok = pair.ratio >= pair.threshold;
        lines.add(
          '${ok ? 'OK  ' : 'FAIL'} ${p.name}: ${pair.name} '
          '${pair.ratio.toStringAsFixed(2)} (eşik ${pair.threshold})',
        );
      }
    }
    // ignore: avoid_print
    print(lines.join('\n'));
  });
}
