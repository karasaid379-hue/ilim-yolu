/// Geri alınamayan işlemler için açık onay kutusu.
library;

import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'ilim_dialog.dart';

/// Onay düğmesinin anahtarı (testler).
const Key confirmAcceptKey = ValueKey('onay-evet');

/// Vazgeç bağlantısının anahtarı (testler).
const Key confirmCancelKey = ValueKey('onay-vazgec');

/// [title] ve [body] ile sorar; yalnız [confirmLabel] düğmesine basılırsa
/// `true` döner. Geri alınamayan işlem içindir: birincil ve ilk odaklanan
/// düğme vazgeçmektir, onay ikincildir.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required List<String> body,
  required String confirmLabel,
}) async {
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) {
      final iy = IyTheme.of(context);
      return IlimDialog(
        title: title,
        children: [
          for (final paragraph in body)
            Text(
              paragraph,
              style: iy.type.body.copyWith(color: iy.colors.text),
            ),
          IyButton(
            key: confirmCancelKey,
            label: AppLocalizations.of(context).cancel,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          IyButton(
            key: confirmAcceptKey,
            label: confirmLabel,
            variant: IyButtonVariant.secondary,
            onCard: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      );
    },
  );
  return accepted ?? false;
}
