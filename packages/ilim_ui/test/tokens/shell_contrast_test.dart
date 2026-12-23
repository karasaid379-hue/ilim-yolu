import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../helpers/shell_pairs.dart';

void main() {
  for (final palette in IyPalette.values) {
    test('kabuk çiftleri · ${palette.name}', () {
      final failing = <String>[];
      for (final p in shellPairs(palette)) {
        if (p.ratio < p.threshold) {
          failing.add(
            '${p.name}: ${p.ratio.toStringAsFixed(2)} < ${p.threshold}',
          );
        }
      }
      expect(failing, isEmpty, reason: failing.join('\n'));
    });
  }
}
