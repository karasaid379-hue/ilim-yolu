import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../helpers/contrast_pairs.dart';

/// Eşiği geçemeyen bilinen çiftler. Eşik DÜŞÜRÜLMEZ; çiftler tasarım kararı
/// bekler ve rapora girer. Düzeltilince bu listeden çıkarılır (aşağıdaki
/// "bilinen açıklar hâlâ açık" testi bunu zorunlu kılar).
///
/// A6 normal mod düzeltmeleri (kullanıcı onayı): uyarı simgesi (#8A6100),
/// süre çubuğu izi (koyu kuyu) ve düşük dolgu listeden çıktı.
const _knownGaps = <String, String>{
  'modern: border / bg (bileşen)':
      'D5E1E6 / F5F8F8 1.25:1; süs çerçevesi, kart yüzeyi ayırır '
      '(yüksek kontrastta 2 dp koyu çerçeve; normal modda tuval değeri)',
};

void main() {
  for (final palette in IyPalette.values) {
    group('kontrast · ${palette.name}', () {
      for (final pair in contrastPairs(palette)) {
        final key = '${palette.name}: ${pair.name}';
        if (_knownGaps.containsKey(key)) continue;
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

  test('bilinen açıklar hâlâ açık (düzelen çift listeden çıkarılmalı)', () {
    final all = {
      for (final p in IyPalette.values)
        for (final pair in contrastPairs(p)) '${p.name}: ${pair.name}': pair,
    };
    for (final key in _knownGaps.keys) {
      expect(all.containsKey(key), isTrue, reason: 'çift yok: $key');
      expect(all[key]!.ratio, lessThan(all[key]!.threshold), reason: key);
    }
  });

  test('rapor: bütün oranlar', () {
    final lines = <String>[];
    for (final p in IyPalette.values) {
      for (final pair in contrastPairs(p)) {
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
