import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Yer tutucu ana ekran. A2 ve A3'te gerçek ana ekranla değişir.
class PlaceholderHomeScreen extends StatelessWidget {
  /// Yer tutucu ana ekranı oluşturur.
  const PlaceholderHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(child: Text(AppLocalizations.of(context).appTitle)),
      ),
    );
  }
}
