import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_l10n/ilim_l10n.dart';

void main() {
  testWidgets('tr temsilcisi yüklenir ve appTitle doğrudur', (tester) async {
    late String title;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('tr'),
        delegates: AppLocalizations.localizationsDelegates,
        child: Builder(
          builder: (context) {
            title = AppLocalizations.of(context).appTitle;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(title, 'İlim Yolu');
    expect(AppLocalizations.supportedLocales.first, const Locale('tr'));
  });
}
