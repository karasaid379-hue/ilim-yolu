/// Kullanıcı verisi açılamadığında gösterilen ekranlar.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Kurtarma ekranının ebeveyn kapısı durum dosyası (uygulama destek
/// klasöründe, `user/` dışında).
const String recoveryGateFileName = 'recovery_gate.json';

/// Geçici hata ya da daha yeni şema: veriye dokunan hiçbir işlem sunulmaz.
/// Tema Modern'dir (sade, yüksek kontrast).
class DataErrorApp extends StatelessWidget {
  /// Hata ekranını oluşturur.
  const DataErrorApp({
    this.problem = UserDataProblem.unavailable,
    this.onRetry,
    super.key,
  });

  /// Neden.
  final UserDataProblem problem;

  /// Yeniden açmayı dener.
  final FutureOr<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) => _ErrorShell(
    home: DataErrorScreen(problem: problem, onRetry: onRetry),
  );
}

/// Gerçek bozuklukta açılan kurtarma uygulaması. Ebeveyn kapısı durumunu
/// veritabanı yerine [recoveryGateFileName] dosyasında tutar.
class DataRecoveryApp extends StatelessWidget {
  /// Kurtarma ekranını oluşturur.
  const DataRecoveryApp({
    required this.gateStore,
    required this.screen,
    super.key,
  });

  /// Kapının kalıcı durumu.
  final DeviceSettingsRepository gateStore;

  /// Ekran.
  final DataRecoveryScreen screen;

  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [
      deviceSettingsRepositoryProvider.overrideWithValue(gateStore),
      parentGateProvider.overrideWithValue(const DialogParentGate()),
    ],
    child: _ErrorShell(home: screen),
  );
}

class _ErrorShell extends StatelessWidget {
  const _ErrorShell({required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: buildIyTheme(AppTheme.modern),
      highContrastTheme: buildIyTheme(AppTheme.modern, highContrast: true),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => IySystemBars(child: child!),
      home: home,
    );
  }
}

/// [DataErrorApp] içindeki ekran; bir [buildIyTheme] teması altında çizilir.
class DataErrorScreen extends StatefulWidget {
  /// Ekranı oluşturur.
  const DataErrorScreen({
    this.problem = UserDataProblem.unavailable,
    this.onRetry,
    super.key,
  });

  /// Neden; [UserDataProblem.newerVersion] güncelleme metni gösterir.
  final UserDataProblem problem;

  /// Verilirse "Yeniden dene" düğmesi gösterilir.
  final FutureOr<void> Function()? onRetry;

  @override
  State<DataErrorScreen> createState() => _DataErrorScreenState();
}

class _DataErrorScreenState extends State<DataErrorScreen> {
  bool _busy = false;
  bool _failed = false;

  /// Başarılı açılış kök ağacı değiştirir ve bu ekran bir daha çizilmez; ekran
  /// yerinde kalıyorsa veri yine açılamamıştır.
  Future<void> _retry() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await widget.onRetry!();
    } on Object catch (error) {
      debugPrint('Yeniden deneme başarısız (${error.runtimeType})');
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final iy = IyTheme.of(context);
    final newer = widget.problem == UserDataProblem.newerVersion;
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
                    newer ? l10n.dataNewerTitle : l10n.dataErrorTitle,
                    textAlign: TextAlign.center,
                    style: iy.type.title.copyWith(
                      color: iy.colors.onBackground,
                    ),
                  ),
                ),
                Text(
                  newer ? l10n.dataNewerBody : l10n.dataErrorBody,
                  textAlign: TextAlign.center,
                  style: iy.type.body.copyWith(color: iy.colors.onBackground),
                ),
                if (_failed)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.dataRetryFailed,
                      textAlign: TextAlign.center,
                      style: iy.type.body.copyWith(
                        color: iy.colors.onBackground,
                      ),
                    ),
                  ),
                if (widget.onRetry != null)
                  IyButton(
                    label: _busy ? l10n.dataRetryBusy : l10n.dataErrorRetry,
                    onPressed: _busy ? null : _retry,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
