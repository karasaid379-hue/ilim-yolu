/// Çevrimiçi anlamanın onay diyaloğu (ADR 0023 §2, §3).
///
/// Metin mutlak güvence vermez: onaylı bilgilendirme cümlesi, sağlayıcının
/// adı, sağlayıcının (adı sunucudan gelir) güvenlik amaçlı olası incelemesi
/// ve ayarın her zaman kapatılabileceği söylenir. Metin sağlayıcıya göre
/// seçilir ([disclosureKindFor]): kendi sunucumuzdaki açık model için
/// (ADR 0025) metnin bir yapay zekâ şirketine gönderilmediği söylenir ve
/// sağlayıcı inceleme cümlesi gösterilmez. Onay ve Vazgeç eşit
/// ağırlıktadır. Varsayılan seçim yoktur; diyalog dışına
/// dokunmak ya da geri tuşu "Vazgeç" sayılır.
library;

import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/online_localizations.dart';
import '../l10n/online_l10n_scope.dart';

/// Onay düğmesinin anahtarı (testler).
const Key onlineAssistAcceptKey = ValueKey('cevrimici-onay');

/// Vazgeç düğmesinin anahtarı (testler).
const Key onlineAssistCancelKey = ValueKey('cevrimici-vazgec');

/// Diyaloğu açar; kullanıcı açıkça onaylarsa `true`.
Future<bool> showOnlineAssistConsent(
  BuildContext context, {
  required String providerName,
}) async {
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) => OnlineL10nScope(
      child: OnlineAssistConsentDialog(providerName: providerName),
    ),
  );
  return accepted ?? false;
}

/// Onay diyaloğu.
class OnlineAssistConsentDialog extends StatelessWidget {
  /// Diyalog.
  const OnlineAssistConsentDialog({required this.providerName, super.key});

  /// Sağlayıcının sunucudan gelen görünen adı.
  final String providerName;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = OnlineLocalizations.of(context);
    final c = iy.colors;
    final body = iy.type.body.copyWith(color: c.text);
    final visual = IyVisualSettings.of(context);
    final selfHosted =
        disclosureKindFor(providerName) == DisclosureKind.selfHosted;
    final dialog = Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: iy.spacing.xl,
        vertical: iy.spacing.xxl,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: IyDetail.dialogMaxWidth),
        // Diyalog sayfanın üstünde durur: yüzey her kalitede opaktır.
        child: IyVisualSettings(
          quality: visual.quality,
          reduceMotion: visual.reduceMotion,
          reduceTransparency: true,
          highContrast: visual.highContrast,
          camBrightness: visual.camBrightness,
          child: IySurface(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(iy.spacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: iy.spacing.m,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.onlineAssistDialogTitle,
                      style: iy.type.question.copyWith(color: c.text),
                    ),
                  ),
                  Text(
                    selfHosted
                        ? l10n.onlineAssistDisclosureSelfHosted
                        : l10n.onlineAssistDisclosure,
                    style: body.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(l10n.onlineAssistProvider(providerName), style: body),
                  // Sağlayıcının güvenlik amaçlı saklama ve incelemesi yalnız
                  // bir yapay zekâ şirketine giden metin için geçerlidir.
                  if (!selfHosted)
                    Text(
                      l10n.onlineAssistGoogleReview(providerName),
                      style: body,
                    ),
                  Text(l10n.onlineAssistTurnOffAnytime, style: body),
                  SizedBox(height: iy.spacing.xs),
                  // İki düğme eşit ağırlıktadır: onay yönünde görsel
                  // yönlendirme yapılmaz.
                  IyButton(
                    key: onlineAssistAcceptKey,
                    label: l10n.onlineAssistAccept,
                    variant: IyButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                  IyButton(
                    key: onlineAssistCancelKey,
                    label: l10n.onlineAssistCancel,
                    variant: IyButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: l10n.onlineAssistDialogTitle,
      child: dialog,
    );
  }
}
