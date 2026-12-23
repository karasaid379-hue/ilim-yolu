/// Dal 1 ekranlarının rotaları ve profil yönlendirmesi.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../about/about_screen.dart';
import '../about/licenses_screen.dart';
import '../board/leaderboard_screen.dart';
import '../history/badges_screen.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../module/ui_feature_module.dart';
import '../parent_gate/parent_gate_dialog.dart' show ParentGatePassed;
import '../profile/appearance_screen.dart';
import '../profile/profile_create_screen.dart';
import '../profile/profile_edit_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/sound_screen.dart';
import '../round/round_screen.dart';
import '../session/hooks.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import '../settings/quiz_settings_screen.dart';
import '../stats/result_screen.dart';
import '../stats/review_screen.dart';
import 'app_router.dart';
import 'paths.dart';

/// Dal 1 ekranlarının rotaları.
List<RouteBase> ilimRoutes() => [
  GoRoute(path: homePath, builder: (context, state) => const HomeScreen()),
  GoRoute(
    path: profileCreatePath,
    builder: (context, state) => const ProfileCreateScreen(),
  ),
  GoRoute(
    path: settingsPath,
    builder: (context, state) => QuizSettingsScreen(
      thisRoundOnly: state.uri.queryParameters['kip'] == settingsThisRoundQuery,
    ),
  ),
  GoRoute(
    path: profilePath,
    builder: (context, state) => const ProfileScreen(),
    routes: [
      GoRoute(
        path: 'duzenle/:id',
        builder: (context, state) => ProfileEditScreen(
          profileId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
      GoRoute(
        path: 'gorunum',
        builder: (context, state) => const AppearanceScreen(),
      ),
      GoRoute(path: 'ses', builder: (context, state) => const SoundScreen()),
      GoRoute(
        path: 'hakkinda',
        builder: (context, state) => const AboutScreen(),
        routes: [
          GoRoute(
            path: 'lisanslar',
            builder: (context, state) => const LicensesScreen(),
          ),
        ],
      ),
      GoRoute(
        path: 'gecmis',
        builder: (context, state) => const HistoryScreen(),
        routes: [
          GoRoute(
            path: 'rozetler',
            builder: (context, state) => const BadgesScreen(),
          ),
        ],
      ),
    ],
  ),
  // Yarışma geçişsiz açılır: geri sayım ekran açılınca başlar ve kendisi
  // girişi canlandırır; sayfa geçişi "3"ün üstüne binmesin.
  GoRoute(
    path: roundPath,
    pageBuilder: (context, state) =>
        NoTransitionPage<void>(key: state.pageKey, child: const RoundScreen()),
  ),
  GoRoute(
    path: resultPath,
    builder: (context, state) => ResultScreen(
      runId: state.pathParameters['runId'] ?? '',
      justFinished: state.uri.queryParameters[justFinishedQuery] != null,
    ),
    routes: [
      GoRoute(
        path: 'yanlislar',
        builder: (context, state) =>
            ReviewScreen(runId: state.pathParameters['runId'] ?? ''),
      ),
    ],
  ),
  GoRoute(
    path: leaderboardPath,
    builder: (context, state) => const LeaderboardScreen(),
  ),
];

/// Profil yönlendirmesi (K2):
/// - profil yoksa her konum profil oluşturmaya gider ([unguarded] hariç);
/// - profil varken profil oluşturma yalnızca ebeveyn kapısından geçilerek
///   ([ParentGateAction.newProfile] için [ParentGatePassed] yüküyle) açılır,
///   yoksa (yük yok ya da başka bir işlemin kanıtı) ana ekrana dönülür.
String? profileRedirect({
  required bool hasProfile,
  required GoRouterState state,
  Set<String> unguarded = const {},
}) {
  final location = state.matchedLocation;
  if (unguarded.contains(location)) return null;
  if (!hasProfile) {
    return location == profileCreatePath ? null : profileCreatePath;
  }
  if (location == profileCreatePath) {
    final extra = state.extra;
    final gated =
        extra is ParentGatePassed &&
        extra.action == ParentGateAction.newProfile;
    if (!gated) return homePath;
  }
  return null;
}

/// Profil durumunu izleyen yönlendirici. Son kullanılan profil varsa
/// uygulama doğrudan ana ekranla açılır.
///
/// [extraRoutes] uygulamanın kendi rotalarıdır (ör. geliştirme galerisi);
/// [unguarded] konumları profil olmadan da açılır.
GoRouter buildProfileAwareRouter({
  required Ref ref,
  required List<UiFeatureModule> modules,
  List<RouteBase> extraRoutes = const [],
  Set<String> unguarded = const {},
  String initialLocation = homePath,
}) {
  final hasProfile = ValueNotifier<bool>(
    ref.read(activeProfileProvider) != null,
  );
  ref
    ..listen(
      activeProfileProvider,
      (_, next) => hasProfile.value = next != null,
    )
    ..onDispose(hasProfile.dispose);
  return buildAppRouter(
    modules: modules,
    baseRoutes: [...ilimRoutes(), ...extraRoutes],
    initialLocation: initialLocation,
    refreshListenable: hasProfile,
    redirect: (context, state) {
      final profile = profileRedirect(
        hasProfile: hasProfile.value,
        state: state,
        unguarded: unguarded,
      );
      if (profile != null) return profile;
      // Başla'ya basılmadan yarışma açılmaz (K8).
      if (state.matchedLocation == roundPath &&
          ref.read(pendingRoundProvider) == null) {
        return homePath;
      }
      return null;
    },
  );
}
