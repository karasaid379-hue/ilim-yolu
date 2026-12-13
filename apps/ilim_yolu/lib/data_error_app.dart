/// Kullanıcı verisi açılamadığında gösterilen ekran.
library;

import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Veri ortamı kurulamadığında uygulamanın yerine açılır.
///
/// Yalnızca bilgi verir: kullanıcı verisini silen veya sıfırlayan bir işlem
/// sunmaz.
class DataErrorApp extends StatelessWidget {
  /// Hata ekranını oluşturur.
  const DataErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: buildPlaceholderTheme(),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const _DataErrorScreen(),
    );
  }
}

class _DataErrorScreen extends StatelessWidget {
  const _DataErrorScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        // Büyük metin ölçeğinde ve kısa ekranda kaydırılır.
        child: Center(
          child: SingleChildScrollView(
            // Geçici boşluklar: A2'de tasarım tokenlarına bağlanacak.
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.dataErrorTitle,
                    textAlign: TextAlign.center,
                    style: text.headlineSmall,
                  ),
                ),
                Text(
                  l10n.dataErrorBody,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
