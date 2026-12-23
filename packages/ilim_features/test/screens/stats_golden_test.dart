/// Sonuç, yanlış inceleme, sıralama, geçmiş ve rozet ekranları (A5, plan
/// görev 20): dört palet × metin ölçeği 1.0 ve 1.6 golden; kontrast, 48 dp ve
/// etiket yönergeleri. Sorular kukladır.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/stats_cases.dart';

void main() {
  for (final item in statsCases) {
    screenGoldens(
      item.name,
      location: item.location,
      otherProfiles: statsOthers,
      rounds: item.rounds,
      badges: statsBadges,
      questions: statsQuestions,
      beforeCapture: item.before,
    );
  }
  // Uzun ekranların tamamı (kaydırma altı): döküm, rozet, künye, grafik.
  for (final item in statsCases.take(2)) {
    screenGoldens(
      '${item.name}_uzun',
      location: item.location,
      size: const Size(390, 1600),
      rounds: item.rounds,
      badges: statsBadges,
      questions: statsQuestions,
    );
  }

  group('erişilebilirlik yönergeleri', () {
    for (final item in statsCases) {
      for (final palette in IyPalette.values) {
        testWidgets('${item.name} · ${palette.name}', (tester) async {
          final semantics = tester.ensureSemantics();
          await pumpStatsCase(tester, item, palette);
          await expectStatsGuidelines(tester, item, palette);
          semantics.dispose();
        });
      }
    }
  });
}
