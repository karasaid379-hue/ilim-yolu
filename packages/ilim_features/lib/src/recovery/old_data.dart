/// Kurtarmadan kalan eski kayıt kopyası: sağlayıcılar ve kaldırma satırı.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/confirm_dialog.dart';
import '../common/controls.dart';
import '../session/hooks.dart';

/// Eski kayıt kopyası.
abstract interface class OldUserDataStore {
  /// Kopya var mı. Hata atmaz.
  Future<bool> exists();

  /// Kopyayı bu cihazdan kaldırır.
  Future<void> remove();
}

/// Eski kopyanın deposu; yoksa `null`. `bootstrap` verir.
final oldUserDataStoreProvider = Provider<OldUserDataStore?>((ref) => null);

/// Kaldırılabilecek bir eski kopya var mı.
final hasOldUserDataProvider = FutureProvider<bool>(
  (ref) async => await ref.watch(oldUserDataStoreProvider)?.exists() ?? false,
);

/// Kaldırma satırının anahtarı (testler).
const Key oldDataCopyKey = ValueKey('eski-kopya');

/// "Eski kayıt kopyasını kaldır" satırı: ebeveyn kapısı ve açık onaydan sonra
/// kaldırır. Yalnız [hasOldUserDataProvider] `true` iken yerleştirilir.
class OldDataCopyRow extends ConsumerWidget {
  /// Satır.
  const OldDataCopyRow({super.key});

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final store = ref.read(oldUserDataStoreProvider);
    if (store == null) return;
    final passed = await ref
        .read(parentGateProvider)
        .confirm(context, ParentGateAction.removeData);
    if (passed == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final accepted = await showConfirmDialog(
      context,
      title: l10n.oldCopyRemoveTitle,
      body: [l10n.oldCopyRemoveBody],
      confirmLabel: l10n.recoveryRemoveConfirm,
    );
    if (!accepted || !context.mounted) return;
    final container = ref.container;
    await runGuarded(context, store.remove);
    container.invalidate(hasOldUserDataProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    return IyPressable(
      key: oldDataCopyKey,
      onPressed: () => _remove(context, ref),
      semanticLabel: '${l10n.oldCopyTitle}. ${l10n.oldCopyNote}',
      focusRadius: BorderRadius.circular(iy.radii.tile),
      builder: (context, state) => IySurface(
        radius: BorderRadius.circular(iy.radii.tile),
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.l,
          vertical: iy.spacing.m,
        ),
        child: Row(
          spacing: iy.spacing.m,
          children: [
            IyGlyphIcon(
              IyGlyph.warning,
              size: IyDetail.profileRowGlyphSize,
              color: c.text,
            ),
            Expanded(
              child: IlimRowLabel(
                title: l10n.oldCopyTitle,
                note: l10n.oldCopyNote,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
