/// Çevrimiçi anlama modülü (B5): Akıllı Rehber'e `LlmIntentParser`'ı,
/// profil ekranına "Çevrimiçi anlama" bölümünü ve (yalnız debug) geliştirici
/// önizlemesini ekler (ADR 0009, ADR 0023).
library;

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_data/ilim_online_data.dart';

import '../assistant/llm_intent_parser.dart';
import '../dev/assistant_dev_preview.dart';
import '../settings/online_assist_section.dart';

/// Çevrimiçi anlama modülü.
final class OnlineModule implements UiFeatureModule {
  /// Modül. [developerPreview] yalnız debug yapısında etkilidir.
  ///
  /// [debugBuild] yapı türüdür (varsayılan `kDebugMode`); yalnız testte
  /// verilir. Sahte sağlayıcının görünen adı bilgilendirme izin listesine
  /// yalnız debug yapısında girer (yönetici kararı 2026-12-19; yayın ve
  /// profil yapısında liste yalnız [kClientDisclosedProviders]).
  OnlineModule({
    required this.api,
    required this.store,
    required String appVersion,
    bool developerPreview = false,
    bool debugBuild = kDebugMode,
  }) : developerPreview = developerPreview && kDebugMode,
       disclosedProviders = clientDisclosedProviders(debug: debugBuild),
       parser = LlmIntentParser(
         api: api,
         store: store,
         appVersion: appVersion,
         trace: developerPreview && kDebugMode,
         disclosedProviders: clientDisclosedProviders(debug: debugBuild),
       );

  /// Modül kimliği.
  static const String moduleId = 'cevrimici-anlama';

  /// Sunucu ucu.
  final AssistantApi api;

  /// Profil başına ayar.
  final OnlineAssistSettingsStore store;

  /// Geliştirici önizlemesi açık mı (yalnız debug).
  final bool developerPreview;

  /// Rehber'e bağlanan ayrıştırıcı.
  final LlmIntentParser parser;

  /// Bilgilendirmede adı geçebilen sağlayıcılar (yapıya göre).
  final Set<String> disclosedProviders;

  @override
  String get id => moduleId;

  @override
  IntentParser? get intentParser => parser;

  @override
  List<LeaderboardSource> get leaderboardSources => const [];

  @override
  List<HomeCardBuilder> get homeCards => const [];

  @override
  List<SettingsSectionBuilder> get settingsSections => [
    (context) => OnlineAssistSection(
      store: store,
      api: api,
      devPreviewPath: developerPreview ? assistantDevPreviewPath : null,
      disclosedProviders: disclosedProviders,
    ),
  ];

  @override
  List<RouteBase> get routes => [
    if (developerPreview)
      GoRoute(
        path: assistantDevPreviewPath,
        builder: (context, state) =>
            AssistantDevPreviewScreen(trace: parser.lastTrace),
      ),
  ];

  /// Başlatmada iş yoktur: ağ çağrısı yapılmaz (politika yalnız kullanıcı
  /// açarken ya da yetişkin profilde Rehber komutunda istenir).
  @override
  Future<void> init(ModuleContext context) async {}
}

/// `SERVER_URL` değerini Serverpod istemcisinin beklediği biçime getirir:
/// yalnız mutlak `http`/`https` adresi, sonu `/`. Geçersizse `null`.
String? normalizeServerUrl(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;
  final uri = Uri.tryParse(text);
  if (uri == null ||
      !(uri.isScheme('http') || uri.isScheme('https')) ||
      uri.host.isEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return text.endsWith('/') ? text : '$text/';
}
