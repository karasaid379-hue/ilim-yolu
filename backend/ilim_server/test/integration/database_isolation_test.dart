import 'package:ilim_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import '../support/ephemeral_database.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Test grupları arası veritabanı yalıtımı (B0 Görev 9).
///
/// `withServerpod` varsayılanı `ephemeralDatabase: true`: her grup kendi boş
/// veritabanını alır, grup bitince silinir. Birinci grup değişikliği KALICI
/// yazar (geri alma kapalı); ikinci grup ne o satırı ne de o veritabanını
/// görmelidir. Gruplar birbirine bağlı değildir: her grup kendi geçici
/// veritabanını doğrular; ikisi birlikte koşunca "farklı veritabanı" iddiası da
/// işler (`expectOwnEphemeralDatabase`).
const _marker = '7.7.7-yalitim';

void main() {
  withServerpod(
    'Given the first test group',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test('when it commits a change then the change is visible inside the '
          'same group', () async {
        final session = sessionBuilder.build();
        expectOwnEphemeralDatabase(await currentDatabase(session));
        final row = await AppVersionPolicy.db.findFirstRow(session);
        await AppVersionPolicy.db.updateRow(
          session,
          row!.copyWith(latestAppVersion: _marker, maintenance: true),
        );

        final info = await endpoints.version.get(sessionBuilder);

        expect(info.latestAppVersion, _marker);
        expect(info.maintenance, isTrue);
      });
    },
  );

  withServerpod('Given a second test group', (sessionBuilder, endpoints) {
    test('when it starts then it uses another database', () async {
      expectOwnEphemeralDatabase(await currentDatabase(sessionBuilder.build()));
    });

    test('when it reads the policy then it does not see the first group\'s '
        'committed rows', () async {
      final info = await endpoints.version.get(sessionBuilder);

      expect(info.latestAppVersion, '1.0.0');
      expect(info.maintenance, isFalse);
      final rows = await AppVersionPolicy.db.find(sessionBuilder.build());
      expect(rows, hasLength(1));
    });
  });
}
