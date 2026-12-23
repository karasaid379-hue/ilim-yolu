/// Yapay zekâ avatarının bilgilendirme diyaloğu ve açma akışı (B6-E3; plan
/// §3.3).
///
/// Diyalog hizmeti, sağlayıcının **sunucudan gelen** adını, işlem metnini,
/// cihazda kalan seçimleri ve veri işleme politikası sürümünü ayrı ayrı
/// gösterir; mutlak güvence vermez. Onay ve Vazgeç eşit ağırlıktadır ve metin
/// kayarken altta sabit durur.
/// Varsayılan seçim yoktur; dışarı dokunmak ya da geri tuşu "Vazgeç" sayılır.
///
/// Akıllı Rehber'in onayı avatar için geçmez: bu onay ayrıdır.
library;

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/online_localizations.dart';
import '../l10n/online_l10n_scope.dart';
import 'avatar_ai_widgets.dart';

/// Onay düğmesinin anahtarı (testler).
const Key avatarAiAcceptKey = ValueKey('yz-avatar-onay');

/// Vazgeç düğmesinin anahtarı (testler).
const Key avatarAiCancelKey = ValueKey('yz-avatar-vazgec');

/// Açma akışının sonucu.
enum AvatarAiEnableResult {
  /// Onay verildi.
  enabled,

  /// Kullanıcı vazgeçti ya da ekran/profil değişti.
  cancelled,

  /// Sunucu özelliği kapattı.
  disabled,

  /// Açılamadı.
  unavailable,
}

/// Politikayı sorar, bilgilendirmeyi gösterir ve kullanıcı açıkça onaylarsa
/// onayı kaydeder. [stillCurrent] her beklemeden sonra ekranın ve profilin
/// aynı olduğunu söyler. 18 altında hiçbir ağ çağrısı yapılmaz.
Future<AvatarAiEnableResult> enableAvatarAi(
  BuildContext context, {
  required AvatarConsentManager consent,
  required String profileKey,
  required int? age,
  required bool Function() stillCurrent,
}) async {
  try {
    final offer = await consent.offer(age: age);
    if (!context.mounted || !stillCurrent()) {
      return AvatarAiEnableResult.cancelled;
    }
    switch (offer) {
      case AvatarOfferRefused(:final reason):
        return reason == AvatarOfferRefusal.disabled
            ? AvatarAiEnableResult.disabled
            : AvatarAiEnableResult.unavailable;
      case AvatarOfferReady(:final policy):
        final accepted = await showAvatarAiConsent(context, policy: policy);
        if (!accepted || !stillCurrent()) {
          return AvatarAiEnableResult.cancelled;
        }
        final result = await consent.accept(
          profileKey: profileKey,
          age: age,
          shown: policy,
        );
        return switch (result) {
          AvatarAcceptResult.accepted => AvatarAiEnableResult.enabled,
          AvatarAcceptResult.disabled => AvatarAiEnableResult.disabled,
          AvatarAcceptResult.outdated ||
          AvatarAcceptResult.failed => AvatarAiEnableResult.unavailable,
        };
    }
  } on Object catch (error) {
    // Ayrıntı loglanmaz; yalnız tür.
    debugPrint('Yapay zekâ avatarı: açılamadı (${error.runtimeType})');
    return AvatarAiEnableResult.unavailable;
  }
}

/// Diyaloğu açar; kullanıcı açıkça onaylarsa `true`.
Future<bool> showAvatarAiConsent(
  BuildContext context, {
  required AvatarPolicy policy,
}) async {
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) =>
        OnlineL10nScope(child: AvatarAiConsentDialog(policy: policy)),
  );
  return accepted ?? false;
}

/// Bilgilendirme diyaloğu.
class AvatarAiConsentDialog extends StatefulWidget {
  /// Diyalog.
  const AvatarAiConsentDialog({required this.policy, super.key});

  /// Sunucu politikası (sağlayıcı adı ve işleme politikası sürümü).
  final AvatarPolicy policy;

  @override
  State<AvatarAiConsentDialog> createState() => _AvatarAiConsentDialogState();
}

class _AvatarAiConsentDialogState extends State<AvatarAiConsentDialog> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Etiket–değer satırı; sığmazsa değer alta geçer.
  Widget _pair(String label, String value) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return MergeSemantics(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: iy.spacing.m,
        runSpacing: iy.spacing.xxs,
        children: [
          Text(label, style: iy.type.label.copyWith(color: c.textMuted)),
          Text(
            value,
            style: iy.type.label.copyWith(
              color: c.text,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = OnlineLocalizations.of(context);
    final c = iy.colors;
    final body = iy.type.body.copyWith(color: c.text);
    final caption = iy.type.caption.copyWith(color: c.textMuted);
    final visual = IyVisualSettings.of(context);
    final policy = widget.policy;
    final provider = policy.providerDisplayName;
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.avatarAiDialogTitle,
            style: iy.type.question.copyWith(color: c.text),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: iy.spacing.xs,
          children: [
            _pair(
              l10n.avatarAiDialogServiceLabel,
              l10n.avatarAiDialogServiceValue,
            ),
            _pair(l10n.avatarAiDialogProviderLabel, provider),
          ],
        ),
        AvatarAiSoftBox(
          child: Text(l10n.avatarAiDialogDisclosure, style: body),
        ),
        Text(l10n.avatarAiDialogReview(provider), style: body),
        Text(l10n.avatarAiDialogAbroad, style: body),
        Text(l10n.avatarAiDialogDeviceOnly, style: body),
        Text(l10n.avatarAiDialogLimits, style: body),
        Text(
          l10n.avatarAiDialogPolicy(policy.processingPolicyVersion),
          style: caption,
        ),
        Text(l10n.avatarAiDialogTurnOff, style: caption),
      ],
    );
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  // Kaydırma çubuğu yuvarlak köşenin içinde kalır.
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: iy.spacing.m,
                      right: iy.spacing.xs,
                    ),
                    child: Scrollbar(
                      controller: _scroll,
                      // Devamı olduğu görülsün.
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _scroll,
                        padding: EdgeInsets.fromLTRB(
                          iy.spacing.xl,
                          iy.spacing.s,
                          iy.spacing.xl - iy.spacing.xs,
                          iy.spacing.m,
                        ),
                        child: text,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    iy.spacing.xl,
                    iy.spacing.m,
                    iy.spacing.xl,
                    iy.spacing.l,
                  ),
                  // İki düğme eşit ağırlıkta ve eşit boydadır.
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: iy.spacing.m,
                      children: [
                        Expanded(
                          child: IyButton(
                            key: avatarAiAcceptKey,
                            label: l10n.avatarAiAccept,
                            variant: IyButtonVariant.secondary,
                            onCard: true,
                            onPressed: () => Navigator.of(context).pop(true),
                          ),
                        ),
                        Expanded(
                          child: IyButton(
                            key: avatarAiCancelKey,
                            label: l10n.avatarAiCancel,
                            variant: IyButtonVariant.secondary,
                            onCard: true,
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: l10n.avatarAiDialogTitle,
      child: dialog,
    );
  }
}
