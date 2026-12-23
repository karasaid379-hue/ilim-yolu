/// Soru paketi ya da konu kataloğu kullanılamadığında gösterilen bölüm.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/labels.dart';
import '../data/data_providers.dart';
import '../session/round_providers.dart';

/// Soru paketini yeniden kurup açan işlem; `null` ise "Yeniden dene"
/// gösterilmez. `bootstrap` verir.
final contentReloadProvider = Provider<Future<void> Function()?>((ref) => null);

/// Soru paketi bu oturumda yeniden kuruldu mu. Kurulum ağacı baştan
/// oluşturduğu için başarısız deneme bilgisi buradan gelir. `bootstrap` verir.
final contentReloadedProvider = Provider<bool>((ref) => false);

/// Paket kullanılamıyor ya da konu kataloğu okunamıyor mu. Seçimde soru
/// olmaması bu durum değildir.
final contentProblemProvider = Provider<bool>(
  (ref) =>
      ref.watch(contentPackStateProvider) is ContentPackUnavailable ||
      ref.watch(topicCatalogProvider).hasError,
);

/// Yeniden dene düğmesinin anahtarı (testler).
const Key contentRetryKey = ValueKey('icerik-yeniden');

/// Açıklama ve "Yeniden dene".
class ContentProblemPanel extends ConsumerStatefulWidget {
  /// Bölüm.
  const ContentProblemPanel({super.key});

  @override
  ConsumerState<ContentProblemPanel> createState() =>
      _ContentProblemPanelState();
}

class _ContentProblemPanelState extends ConsumerState<ContentProblemPanel> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _retry(Future<void> Function() reload) async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    var done = false;
    await runGuarded(context, () async {
      await reload();
      done = true;
    });
    if (mounted) {
      setState(() {
        _busy = false;
        _failed = !done;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final reload = ref.watch(contentReloadProvider);
    final failed = !_busy && (_failed || ref.watch(contentReloadedProvider));
    return IySurface(
      padding: EdgeInsets.all(iy.spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.m,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.contentErrorTitle,
              style: iy.type.question.copyWith(color: iy.colors.text),
            ),
          ),
          Text(
            isFormal(context)
                ? l10n.contentErrorBodyFormal
                : l10n.contentErrorBody,
            style: iy.type.body.copyWith(color: iy.colors.text),
          ),
          if (failed)
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.dataRetryFailed,
                style: iy.type.body.copyWith(color: iy.colors.text),
              ),
            ),
          if (reload != null)
            IyButton(
              key: contentRetryKey,
              label: _busy ? l10n.dataRetryBusy : l10n.dataErrorRetry,
              onPressed: _busy ? null : () => _retry(reload),
            ),
        ],
      ),
    );
  }
}
