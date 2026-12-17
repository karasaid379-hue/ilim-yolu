import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_features/ilim_features.dart';

void main() {
  test('veri sağlayıcıları geçersiz kılınmadan kullanılamaz', () {
    final container = ProviderContainer(retry: (_, _) => null);
    addTearDown(container.dispose);

    for (final (name, provider) in [
      ('questionRepositoryProvider', questionRepositoryProvider),
      ('contentRepositoryProvider', contentRepositoryProvider),
      ('profileRepositoryProvider', profileRepositoryProvider),
      ('roundRepositoryProvider', roundRepositoryProvider),
      ('roundStatsRepositoryProvider', roundStatsRepositoryProvider),
      ('mistakeRepositoryProvider', mistakeRepositoryProvider),
      ('badgeRepositoryProvider', badgeRepositoryProvider),
      ('contentPackStateProvider', contentPackStateProvider),
      ('deviceSettingsRepositoryProvider', deviceSettingsRepositoryProvider),
    ]) {
      expect(
        () => container.read(provider),
        throwsA(
          predicate((error) => '$error'.contains('$name geçersiz kılınmadı')),
        ),
        reason: name,
      );
    }
  });
}
