/// Yapay zekâ avatarı modülü (B6-E3; plan §4.1; ADR 0009, ADR 0023): profil
/// düzenlemeye "Yapay zekâ" sekmesini, profil ekranına "Yapay zekâ avatarı"
/// bölümünü ekler.
///
/// **18+ kapısı buradadır:** Dal 1 yalnız yaşı geçirir. Yaşı 18'in altında ya
/// da bilinmeyen profilde sekme ve bölüm yoktur; politika sorgusu dahil
/// hiçbir ağ çağrısı yapılmaz. Sunucu yetkisinin yerine geçmez.
library;

import 'package:go_router/go_router.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/online_localizations.dart';
import '../l10n/online_l10n_scope.dart';
import 'avatar_ai_section.dart';
import 'avatar_ai_tab.dart';

/// Yapay zekâ avatarı modülü.
final class OnlineAvatarModule implements UiFeatureModule, AvatarTabModule {
  /// Modül. [providers] bilgilendirmede adı geçebilen sağlayıcılardır
  /// ([clientAvatarProviders]).
  OnlineAvatarModule({
    required AvatarApi api,
    required AvatarConsentStore store,
    required Map<String, String> providers,
  }) : consent = AvatarConsentManager(
         api: api,
         store: store,
         providers: providers,
       );

  /// Modül kimliği.
  static const String moduleId = 'yz-avatar';

  /// Onay yöneticisi.
  final AvatarConsentManager consent;

  /// Öneri hizmeti.
  late final AvatarSuggestService service = AvatarSuggestService(
    api: consent.api,
    consent: consent,
  );

  @override
  String get id => moduleId;

  @override
  IntentParser? get intentParser => null;

  @override
  List<LeaderboardSource> get leaderboardSources => const [];

  @override
  List<HomeCardBuilder> get homeCards => const [];

  @override
  List<SettingsSectionBuilder> get settingsSections => [
    (context) => AvatarAiSection(consent: consent),
  ];

  @override
  List<RouteBase> get routes => const [];

  @override
  String? avatarTabNote(BuildContext context, AvatarTabRequest request) {
    // Kaydedilmemiş profilde sekme yerine yalnız açıklama; ağ çağrısı yok.
    if (request.profileKey != null || !avatarAgeAllows(request.age)) {
      return null;
    }
    return lookupOnlineLocalizations(const Locale('tr')).avatarAiCreateNote;
  }

  @override
  IyAvatarExtraTab? avatarTab(BuildContext context, AvatarTabRequest request) {
    final profileKey = request.profileKey;
    // Onay profile bağlıdır: kaydedilmemiş profilde sekme yoktur.
    if (profileKey == null || !avatarAgeAllows(request.age)) return null;
    final l10n = lookupOnlineLocalizations(const Locale('tr'));
    return IyAvatarExtraTab(
      label: l10n.avatarAiTabLabel,
      builder: (context) => OnlineL10nScope(
        child: AvatarAiTab(
          // Profil değişince durum (metin, öneriler) taşınmaz.
          key: ValueKey('yz-avatar-$profileKey'),
          consent: consent,
          service: service,
          request: request,
          profileKey: profileKey,
        ),
      ),
    );
  }

  /// Başlatmada iş yoktur: ağ çağrısı yapılmaz.
  @override
  Future<void> init(ModuleContext context) async {}
}
