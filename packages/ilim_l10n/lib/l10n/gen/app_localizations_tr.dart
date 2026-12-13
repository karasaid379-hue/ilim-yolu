// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'İlim Yolu';

  @override
  String get devPackLabel => 'Geliştirme paketi';

  @override
  String get dataErrorTitle => 'Veriler açılamadı';

  @override
  String get dataErrorBody =>
      'Hiçbir kayıt silinmedi. Uygulamayı kapatıp yeniden açın. Sorun sürerse uygulamayı güncelleyin.';
}
