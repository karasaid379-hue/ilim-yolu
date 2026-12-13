import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_yolu/main_offline.dart' as app;
import 'package:integration_test/integration_test.dart';

/// Çevrimdışı gerileme testi; gerçek giriş noktasından başlar. A3'te tam akışa
/// genişler (profil, ayarlar, 10 soruluk tur, sonuç, cihaz sıralaması).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('çevrimdışı uygulama açılır', (tester) async {
    await app.main();
    await tester.pumpAndSettle();
    expect(find.text('İlim Yolu'), findsOneWidget);
  });
}
