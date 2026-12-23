/// Kullanıcı verisi bozuk olduğunda gösterilen kurtarma ekranı.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/confirm_dialog.dart';
import '../session/hooks.dart';

/// "Yeniden dene" düğmesinin anahtarı (testler).
const Key recoveryRetryKey = ValueKey('kurtarma-yeniden');

/// "Yeni başla" düğmesinin anahtarı (testler).
const Key recoveryStartFreshKey = ValueKey('kurtarma-yeni');

/// Kalıcı kaldırma düğmesinin anahtarı (testler).
const Key recoveryRemoveKey = ValueKey('kurtarma-kaldir');

/// Kurtarma ekranı. Veritabanı açılmadan çalışır; bu yüzden yalnız verilen
/// bilgileri ve işlemleri kullanır. Kendiliğinden hiçbir şey değiştirmez.
///
/// [onStartFresh] ve [onRemove] ebeveyn kapısı ve açık onaydan sonra
/// çağrılır. Geri yükleme sunulmaz ve vaat edilmez.
class DataRecoveryScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const DataRecoveryScreen({
    required this.hasOldCopy,
    required this.readableProfiles,
    required this.onRetry,
    required this.onStartFresh,
    required this.onRemove,
    super.key,
  });

  /// Daha önce saklanmış bir kopya var mı.
  final bool hasOldCopy;

  /// Bozuk dosyada okunabilen profil sayısı.
  final int readableProfiles;

  /// Yeniden açmayı dener.
  final Future<void> Function() onRetry;

  /// Eski dosyayı kenara alıp boş kayıtla başlar.
  final Future<void> Function() onStartFresh;

  /// Okunamayan dosyayı ve varsa eski kopyayı kaldırır.
  final Future<void> Function() onRemove;

  @override
  ConsumerState<DataRecoveryScreen> createState() => _DataRecoveryScreenState();
}

class _DataRecoveryScreenState extends ConsumerState<DataRecoveryScreen> {
  bool _busy = false;
  bool _failed = false;
  bool _retrying = false;
  bool _retryFailed = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _failed = false;
      _retryFailed = false;
    });
    var failed = false;
    try {
      await action();
    } on Object catch (error) {
      // İleti dosya yolu taşıyabilir; yalnızca tür yazılır.
      debugPrint('Kurtarma işlemi başarısız (${error.runtimeType})');
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = failed;
    });
  }

  /// Başarılı açılış kök ağacı değiştirir ve bu ekran bir daha çizilmez; ekran
  /// yerinde kalıyorsa veri yine açılamamıştır.
  Future<void> _retry() async {
    setState(() => _retrying = true);
    await _run(widget.onRetry);
    if (!mounted) return;
    setState(() {
      _retrying = false;
      _retryFailed = !_failed;
    });
  }

  Future<void> _guarded({
    required ParentGateAction gate,
    required String title,
    required List<String> body,
    required String confirmLabel,
    required Future<void> Function() action,
  }) async {
    final passed = await ref.read(parentGateProvider).confirm(context, gate);
    if (passed == null || !mounted) return;
    final accepted = await showConfirmDialog(
      context,
      title: title,
      body: body,
      confirmLabel: confirmLabel,
    );
    if (!accepted || !mounted) return;
    await _run(action);
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final color = iy.colors.onBackground;
    Widget text(String value) => Text(
      value,
      textAlign: TextAlign.center,
      style: iy.type.body.copyWith(color: color),
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: iy.spacing.xxl,
              vertical: iy.spacing.l,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: iy.spacing.l,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.recoveryTitle,
                    textAlign: TextAlign.center,
                    style: iy.type.title.copyWith(color: color),
                  ),
                ),
                text(l10n.recoveryBody),
                if (_failed || _retryFailed)
                  Semantics(
                    liveRegion: true,
                    child: text(
                      _failed
                          ? l10n.recoveryActionFailed
                          : l10n.dataRetryFailed,
                    ),
                  ),
                IyButton(
                  key: recoveryRetryKey,
                  label: _retrying ? l10n.dataRetryBusy : l10n.dataErrorRetry,
                  onPressed: _busy ? null : _retry,
                ),
                if (widget.readableProfiles > 0)
                  text(l10n.recoveryReadableProfiles(widget.readableProfiles)),
                text(l10n.recoveryNoBackup),
                SizedBox(height: iy.spacing.l),
                IyButton(
                  key: recoveryStartFreshKey,
                  label: l10n.recoveryStartFresh,
                  variant: IyButtonVariant.secondary,
                  onPressed: _busy
                      ? null
                      : () => _guarded(
                          gate: ParentGateAction.startFresh,
                          title: l10n.recoveryStartFreshTitle,
                          body: [
                            l10n.recoveryStartFreshBody,
                            if (widget.hasOldCopy) l10n.recoveryHasOldCopy,
                          ],
                          confirmLabel: l10n.recoveryStartFresh,
                          action: widget.onStartFresh,
                        ),
                ),
                // Geri alınamayan işlem en altta ve ayrı durur.
                Divider(height: iy.spacing.xxl, color: iy.colors.border),
                IyButton(
                  key: recoveryRemoveKey,
                  label: l10n.recoveryRemove,
                  variant: IyButtonVariant.secondary,
                  leading: IyGlyphIcon(
                    IyGlyph.warning,
                    size: IyDetail.profileSmallGlyphSize,
                    color: iy.colors.text,
                  ),
                  onPressed: _busy
                      ? null
                      : () => _guarded(
                          gate: ParentGateAction.removeData,
                          title: l10n.recoveryRemoveTitle,
                          body: [l10n.recoveryRemoveBody],
                          confirmLabel: l10n.recoveryRemoveConfirm,
                          action: widget.onRemove,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
