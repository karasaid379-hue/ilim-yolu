import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/text_contrast.dart';

/// Ana ekran ve ayar ekranları için erişilebilirlik kılavuzları: dokunma
/// hedefi 48 dp (Android; iOS 44 dp'yi de karşılar), etiketli hedef ve metin
/// kontrastı; dört palet, normal ve yüksek kontrast. Kullanıcı kararı:
/// hedefler 48 dp (tuvalde 44-46 dp'den bilinçli sapma, docs/06).
void main() {
  final screens = <(String, String, bool)>[
    ('ana ekran', homePath, false),
    ('profil', profilePath, false),
    ('görünüm', appearancePath, false),
    ('ses', soundPath, false),
    ('ses · ekran okuyucu açık', soundPath, true),
    ('yarışma ayarları', settingsPath, false),
    ('yarışma ayarları · ekran okuyucu açık', settingsPath, true),
    ('profil düzenleme', '/profil/duzenle/1', false),
  ];

  for (final (name, path, screenReader) in screens) {
    for (final palette in IyPalette.values) {
      for (final highContrast in const [false, true]) {
        testWidgets(
          '$name · ${palette.name}${highContrast ? ' · yüksek kontrast' : ''}: '
          'hedefler 48 dp, etiketli, kontrastlı',
          (tester) async {
            final handle = tester.ensureSemantics();
            await pumpApp(
              tester,
              palette: palette,
              highContrast: highContrast,
              accessibleNavigation: screenReader,
              profile: sampleProfile(age: ageForPalette(palette)),
              initialLocation: path,
            );
            expect(tester.takeException(), isNull);
            await expectAccessibilityGuidelines(tester);
            // Uzun sayfalarda (Ses, Görünüm) ekran dışındaki satırlar
            // kılavuzlarca ölçülmez: sayfa baştan sona kaydırılarak her
            // dilim ayrıca denetlenir.
            final scrollable = find.byType(SingleChildScrollView);
            var slices = 0;
            if (scrollable.evaluate().isNotEmpty) {
              for (var i = 0; i < 6; i++) {
                final before = tester
                    .state<ScrollableState>(
                      find
                          .descendant(
                            of: scrollable.first,
                            matching: find.byType(Scrollable),
                          )
                          .first,
                    )
                    .position
                    .pixels;
                await tester.drag(scrollable.first, const Offset(0, -500));
                await tester.pumpAndSettle();
                final after = tester
                    .state<ScrollableState>(
                      find
                          .descendant(
                            of: scrollable.first,
                            matching: find.byType(Scrollable),
                          )
                          .first,
                    )
                    .position
                    .pixels;
                if (after == before) break;
                slices++;
                await expectAccessibilityGuidelines(tester);
              }
            }
            if (path == soundPath) {
              expect(slices, greaterThan(0), reason: 'Ses sayfası uzundur');
            }
            handle.dispose();
          },
        );
      }
    }
  }

  for (final palette in IyPalette.values) {
    testWidgets('profil oluşturma · ${palette.name}: hedefler 48 dp, '
        'etiketli, kontrastlı', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, palette: palette);
      expect(find.byType(ProfileCreateScreen), findsOneWidget);
      await expectAccessibilityGuidelines(tester);
      handle.dispose();
    });
  }
}
