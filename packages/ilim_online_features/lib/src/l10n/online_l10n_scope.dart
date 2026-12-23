/// Dal 2 metinlerini (kendi ARB dosyası, ADR 0010) bölgeye ekler.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/online_localizations.dart';

/// [child] altında [OnlineLocalizations] kullanılabilir. Uygulamanın kökü
/// (Dal 1) bu temsilciyi bilmez; modülün her parçası kendini sarar.
class OnlineL10nScope extends StatelessWidget {
  /// Kapsam.
  const OnlineL10nScope({required this.child, super.key});

  /// İçerik.
  final Widget child;

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    delegates: const [OnlineLocalizations.delegate],
    child: child,
  );
}
