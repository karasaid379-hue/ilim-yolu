import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../helpers/surface_contrast.dart';

/// Bölünmüş cam kontrast denetimlerinin kilidi: palet, an, eşik ve denetim
/// sayısı. Ölçümler `iy_surface_contrast_*_test.dart` dosyalarında koşar.
void main() {
  test('palet, an, eşik ve pencere değişmedi', () {
    expect(contrastPalettes, [IyPalette.camNight, IyPalette.camDay]);
    expect(contrastStep, 0.25);
    expect(contrastTimes, hasLength(144));
    expect(contrastTimes.first, 0);
    expect(contrastTimes.last, 35.75);
    expect(kBodyContrast, 4.5);
    expect(contrastWindow, 24);
    expect(contrastStride, 12);
  });

  test('toplam 50 denetim (7.200 kare); adlar benzersiz', () {
    final cases = contrastCases();
    expect(cases, hasLength(50));
    expect(cases.length * contrastTimes.length, 7200);
    expect({for (final c in cases) c.name}, hasLength(50));
    for (final palette in contrastPalettes) {
      int count(ContrastGroup group) =>
          cases.where((c) => c.palette == palette && c.group == group).length;
      expect(count(ContrastGroup.stripsInCard), 7);
      expect(count(ContrastGroup.strips), 7);
      expect(count(ContrastGroup.glass), 7);
      expect(count(ContrastGroup.imitation), 4);
    }
  });

  test('her palet ve grup tam bir dosyada koşar', () {
    final call = RegExp(
      r'runContrastShard\(\s*IyPalette\.(\w+),\s*ContrastGroup\.(\w+),?\s*\)',
    );
    final run = [
      for (final f in Directory('test/components').listSync().whereType<File>())
        if (f.path.endsWith('_test.dart'))
          for (final m in call.allMatches(f.readAsStringSync()))
            '${m.group(1)}.${m.group(2)}',
    ];
    expect(
      run,
      unorderedEquals([
        for (final palette in contrastPalettes)
          for (final group in ContrastGroup.values)
            '${palette.name}.${group.name}',
      ]),
    );
  });
}
