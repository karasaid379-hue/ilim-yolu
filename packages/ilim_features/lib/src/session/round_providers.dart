/// Konu kataloğu, günlük hedef ve ana ekrandan tur hazırlığı.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';

import '../data/data_providers.dart';
import 'profile_providers.dart';
import 'settings_providers.dart';

/// Konu ağacı (content.db).
final topicCatalogProvider = FutureProvider<TopicCatalog>(
  (ref) => ref.watch(contentRepositoryProvider).topicCatalog(),
);

/// Bugünkü tur sayısı ve gün serisi. Tur kaydı yokken 0/5 ve "Seri 0".
final dailyProgressProvider = FutureProvider<DailyProgress>((ref) async {
  final id = ref.watch(activeProfileProvider.select((p) => p?.id));
  if (id == null) return DailyProgress.empty;
  // Gün, turun kaydedildiği andaki yerel gündür (yeniden hesaplanmaz).
  final days = await ref.watch(roundStatsRepositoryProvider).localDays(id);
  return DailyProgress.compute([
    for (final day in days) RoundActivity(localDay: day),
  ], today: ref.read(clockProvider)());
});

/// Yanlış tekrarının planlayıcısı: Rehber'in saydığı ile turda sorulan aynı
/// yoldan gelir.
final reviewPlannerProvider = Provider<ReviewPlanner>(
  (ref) => ReviewPlanner(
    ref.watch(questionRepositoryProvider),
    ref.watch(mistakeRepositoryProvider),
    _ProviderClock(ref.watch(clockProvider)),
  ),
);

/// Turun soru kaynağı: ayarın `source` alanına göre olağan ya da tekrar.
final roundQuestionSourceProvider = Provider<RoundQuestionSource>(
  (ref) => RoutingRoundQuestionSource(
    standard: StandardRoundQuestionSource(
      ref.watch(questionRepositoryProvider),
      ref.watch(roundRepositoryProvider),
    ),
    review: ReviewRoundQuestionSource(ref.watch(reviewPlannerProvider)),
  ),
);

/// [clockProvider]'ı depo saati olarak verir.
final class _ProviderClock implements Clock {
  const _ProviderClock(this._now);

  final DateTime Function() _now;

  @override
  DateTime now() => _now().toUtc();
}

/// Ayarı tur ayarına çeviren çözümleyici.
final intentResolverProvider = Provider<IntentResolver>(
  (ref) => IntentResolver(
    ref.watch(questionRepositoryProvider),
    review: ref.watch(reviewPlannerProvider),
  ),
);

/// Ana ekrandaki Başlat'ın hazırlığı: oturum ayarı + seviye + bankadaki soru
/// sayısı. Profil yoksa `null`.
final homeRoundPlanProvider = FutureProvider<IntentResolution?>((ref) async {
  final rules = ref.watch(ageRulesProvider);
  if (rules == null) return null;
  final settings = await ref.watch(sessionSettingsProvider.future);
  final catalog = await ref.watch(topicCatalogProvider.future);
  return ref
      .watch(intentResolverProvider)
      .resolveSettings(settings, rules: rules, catalog: catalog);
});

/// Başlatılan turun ayarı. Başla'ya basılınca yazılır; yarışma ekranı (A4)
/// okur. Onaysız tur başlamaz: bu değer yalnızca Başla düğmelerinden yazılır.
final pendingRoundProvider = NotifierProvider<PendingRound, RoundConfig?>(
  PendingRound.new,
);

/// Başlatılan turu tutar.
class PendingRound extends Notifier<RoundConfig?> {
  @override
  RoundConfig? build() {
    ref.watch(activeProfileProvider.select((p) => p?.id));
    return null;
  }

  /// Turu başlatır.
  void start(RoundConfig config) => state = config;

  /// Turu bırakır.
  void clear() => state = null;
}
