/// Veri katmanının sağlayıcıları. `bootstrap` hepsini geçersiz kılar;
/// testler de gerekenleri aynı yolla verir.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';

Never _missing(String name) => throw UnimplementedError(
  '$name geçersiz kılınmadı: ProviderScope overrides içinde verin.',
);

/// Soru bankası.
final questionRepositoryProvider = Provider<QuestionRepository>(
  (ref) => _missing('questionRepositoryProvider'),
);

/// Konu ağacı.
final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => _missing('contentRepositoryProvider'),
);

/// Profiller.
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => _missing('profileRepositoryProvider'),
);

/// Bitmiş turlar.
final roundRepositoryProvider = Provider<RoundRepository>(
  (ref) => _missing('roundRepositoryProvider'),
);

/// Geçmiş, sıralama ve istatistik sorguları.
final roundStatsRepositoryProvider = Provider<RoundStatsRepository>(
  (ref) => _missing('roundStatsRepositoryProvider'),
);

/// Yanlışlar ve zayıf konular.
final mistakeRepositoryProvider = Provider<MistakeRepository>(
  (ref) => _missing('mistakeRepositoryProvider'),
);

/// Rozetler.
final badgeRepositoryProvider = Provider<BadgeRepository>(
  (ref) => _missing('badgeRepositoryProvider'),
);

/// Kurulu içerik paketinin durumu.
final contentPackStateProvider = Provider<ContentPackState>(
  (ref) => _missing('contentPackStateProvider'),
);

/// Cihaz ayarları (görsel kalite, ebeveyn kapısı sayacı).
final deviceSettingsRepositoryProvider = Provider<DeviceSettingsRepository>(
  (ref) => _missing('deviceSettingsRepositoryProvider'),
);
