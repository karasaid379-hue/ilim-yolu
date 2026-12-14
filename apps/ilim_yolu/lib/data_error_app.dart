/// Kullanıcı verisi açılamadığında gösterilen ekran.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Veri ortamı kurulamadığında uygulamanın yerine açılır.
///
/// Yalnızca bilgi verir: kullanıcı verisini silen veya sıfırlayan bir işlem
/// sunmaz. Tema Modern'dir (sade, yüksek kontrast).
class DataErrorApp extends StatelessWidget {
  /// Hata ekranını oluşturur.
  const DataErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: buildIyTheme(AppTheme.modern),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const DataErrorScreen(),
    );
  }
}

/// [DataErrorApp] içindeki ekran; bir [buildIyTheme] teması altında çizilir.
class DataErrorScreen extends StatelessWidget {
  /// Ekranı oluşturur.
  const DataErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final iy = IyTheme.of(context);
    return Scaffold(
      body: SafeArea(
        // Büyük metin ölçeğinde ve kısa ekranda kaydırılır.
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(iy.spacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: iy.spacing.l,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.dataErrorTitle,
                    textAlign: TextAlign.center,
                    style: iy.type.title.copyWith(
                      color: iy.colors.onBackground,
                    ),
                  ),
                ),
                Text(
                  l10n.dataErrorBody,
                  textAlign: TextAlign.center,
                  style: iy.type.body.copyWith(color: iy.colors.onBackground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
