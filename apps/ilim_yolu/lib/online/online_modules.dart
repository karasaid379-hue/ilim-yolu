/// Çevrimiçi giriş noktasının (Dal 2) modül kurulumu (B5, B6; ADR 0023).
///
/// - Sunucu adresi `--dart-define=SERVER_URL=...` ile verilir; yoksa ya da
///   geçersizse modül kurulmaz ve uygulama çevrimdışı davranır.
/// - Çevrimiçi yapı yalnız debug ve profile kipinde çalışır; release kararı
///   ayrı bir ADR'dedir (sonraya kalanlar). Release'te modül kurulmaz.
/// - Geliştirici erişim belirteci yalnız debug'da okunur
///   (`ASSISTANT_DEV_ACCESS_TOKEN`); depoda ve logda yoktur.
library;

import 'package:flutter/foundation.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_online_features/ilim_online_features.dart';
import 'package:path_provider/path_provider.dart';

/// Sunucu adresinin dart-define anahtarı.
const String serverUrlDefine = 'SERVER_URL';

/// Sunucuya bildirilen uygulama sürümü: Flutter aracının pubspec'ten
/// verdiği yapı adı; tanımlı değilse pubspec'teki sürüm.
const String onlineAppVersion = String.fromEnvironment(
  'FLUTTER_BUILD_NAME',
  defaultValue: '1.0.0',
);

/// Çevrimiçi modülleri kurar; kurulamazsa boş liste (çevrimdışı davranış).
Future<List<UiFeatureModule>> createOnlineModules() async {
  if (kReleaseMode) {
    debugPrint('Çevrimiçi yapı release kipinde kapalı');
    return const [];
  }
  final url = normalizeServerUrl(const String.fromEnvironment(serverUrlDefine));
  if (url == null) {
    debugPrint(
      '$serverUrlDefine tanımlı değil ya da geçersiz; çevrimiçi kapalı',
    );
    return const [];
  }
  try {
    final directory = await getApplicationSupportDirectory();
    return [
      OnlineModule(
        api: AssistantApi(
          ServerpodAssistantTransport.connect(
            url,
            devToken: assistantDevToken(),
          ),
        ),
        store: OnlineAssistStore(directory),
        appVersion: onlineAppVersion,
        developerPreview: kDebugMode,
      ),
      // Yapay zekâ avatarı (yalnız 18+). Onayı Akıllı Rehber'inkinden
      // ayrıdır.
      OnlineAvatarModule(
        api: AvatarApi(
          ServerpodAvatarTransport.connect(url, devToken: assistantDevToken()),
        ),
        store: FileAvatarConsentStore(directory),
        providers: clientAvatarProviders(debug: kDebugMode),
      ),
    ];
  } on Object catch (error) {
    // Yol ya da ayrıntı yazılmaz; yalnız tür.
    debugPrint('Çevrimiçi modül kurulamadı (${error.runtimeType})');
    return const [];
  }
}
