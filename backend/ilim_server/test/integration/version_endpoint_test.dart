import 'dart:async';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/endpoints/version_endpoint.dart';
import 'package:ilim_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' show DatabaseException, Session;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// VersionEndpoint entegrasyon testleri (gerçek gömülü PostgreSQL).
///
/// Her test, grubun kendi boş veritabanında ve geri alınan bir işlem içinde
/// koşar; göçün eklediği ilk satır her testin başında vardır.
void main() {
  withServerpod('Given VersionEndpoint', (sessionBuilder, endpoints) {
    Future<AppVersionPolicy> activeRow() async {
      final row = await AppVersionPolicy.db.findFirstRow(
        sessionBuilder.build(),
        where: (t) => t.singletonKey.equals('active'),
      );
      return row!;
    }

    Future<void> expectGenericFailure({
      List<String> forbidden = const [],
    }) async {
      Object? caught;
      try {
        await endpoints.version.get(sessionBuilder);
      } on Object catch (e) {
        caught = e;
      }
      expect(
        caught,
        isA<ApiUnavailableException>(),
        reason: 'İstemciye yalnız genel hata türü gitmeli',
      );
      final error = caught! as ApiUnavailableException;
      expect(error.code, VersionEndpoint.publicErrorCode);
      final text = '${error.code} ${error.toString()} ${error.toJson()}'
          .toLowerCase();
      for (final word in [
        'app_version_policy',
        'select',
        'insert',
        'sql',
        'postgres',
        'singletonkey',
        'stack',
        'exception:',
        '#0',
        ...forbidden,
      ]) {
        expect(
          text,
          isNot(contains(word.toLowerCase())),
          reason: 'Hata gövdesinde iç ayrıntı olmamalı: $word',
        );
      }
    }

    test(
      'when the migration seed is untouched '
      'then returns the default 1.0.0 / 1.0.0 / not in maintenance',
      () async {
        final info = await endpoints.version.get(sessionBuilder);

        expect(info.apiVersion, kApiVersion);
        expect(info.minimumSupportedAppVersion, '1.0.0');
        expect(info.latestAppVersion, '1.0.0');
        expect(info.maintenance, isFalse);
      },
    );

    test('when the policy row is updated '
        'then the new values are returned', () async {
      final row = await activeRow();
      await AppVersionPolicy.db.updateRow(
        sessionBuilder.build(),
        row.copyWith(
          minimumSupportedAppVersion: '1.2.0',
          latestAppVersion: '1.4.1+7',
        ),
      );

      final info = await endpoints.version.get(sessionBuilder);

      expect(info.minimumSupportedAppVersion, '1.2.0');
      expect(info.latestAppVersion, '1.4.1+7');
      expect(info.maintenance, isFalse);
    });

    test('when latest equals minimum then it is accepted', () async {
      final row = await activeRow();
      await AppVersionPolicy.db.updateRow(
        sessionBuilder.build(),
        row.copyWith(
          minimumSupportedAppVersion: '2.0.0-rc.1',
          latestAppVersion: '2.0.0-rc.1',
        ),
      );

      final info = await endpoints.version.get(sessionBuilder);

      expect(info.minimumSupportedAppVersion, '2.0.0-rc.1');
    });

    test('when maintenance is true then maintenance is reported', () async {
      final row = await activeRow();
      await AppVersionPolicy.db.updateRow(
        sessionBuilder.build(),
        row.copyWith(maintenance: true),
      );

      final info = await endpoints.version.get(sessionBuilder);

      expect(info.maintenance, isTrue);
      expect(info.apiVersion, kApiVersion);
    });

    test('when calling without authentication then it still works '
        '(public endpoint)', () async {
      final info = await endpoints.version.get(
        sessionBuilder.copyWith(
          authentication: AuthenticationOverride.unauthenticated(),
        ),
      );

      expect(info.latestAppVersion, '1.0.0');
    });

    test('when a second active row is inserted '
        'then the unique index rejects it', () async {
      final session = sessionBuilder.build();

      await expectLater(
        AppVersionPolicy.db.insertRow(
          session,
          AppVersionPolicy(
            minimumSupportedAppVersion: '1.0.0',
            latestAppVersion: '9.9.9',
          ),
        ),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('when a row with an explicit duplicate key is inserted '
        'then the unique index rejects it', () async {
      final session = sessionBuilder.build();

      await expectLater(
        AppVersionPolicy.db.insertRow(
          session,
          AppVersionPolicy(
            singletonKey: 'active',
            minimumSupportedAppVersion: '3.0.0',
            latestAppVersion: '3.0.0',
            maintenance: true,
          ),
        ),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('when the policy row is missing '
        'then a generic error is thrown without details', () async {
      final row = await activeRow();
      await AppVersionPolicy.db.deleteRow(sessionBuilder.build(), row);

      await expectGenericFailure();
    });

    test('when latest is below minimum '
        'then a generic error is thrown without the versions', () async {
      final row = await activeRow();
      await AppVersionPolicy.db.updateRow(
        sessionBuilder.build(),
        row.copyWith(
          minimumSupportedAppVersion: '2.5.0',
          latestAppVersion: '2.4.9',
        ),
      );

      await expectGenericFailure(forbidden: ['2.5.0', '2.4.9']);
    });

    test('when a version string is not valid semver '
        'then a generic error is thrown without the value', () async {
      final row = await activeRow();
      await AppVersionPolicy.db.updateRow(
        sessionBuilder.build(),
        row.copyWith(
          minimumSupportedAppVersion: 'sürüm-bozuk-xyz',
          latestAppVersion: '1.0.0',
        ),
      );

      await expectGenericFailure(forbidden: ['sürüm-bozuk', 'xyz']);
    });

    test('when the latest version string is not valid semver '
        'then a generic error is thrown without the value', () async {
      final row = await activeRow();
      await AppVersionPolicy.db.updateRow(
        sessionBuilder.build(),
        row.copyWith(latestAppVersion: '1.0'),
      );

      await expectGenericFailure();
    });

    test('when a version string has a leading v or whitespace '
        'then it is treated as invalid', () async {
      final row = await activeRow();
      await AppVersionPolicy.db.updateRow(
        sessionBuilder.build(),
        row.copyWith(minimumSupportedAppVersion: ' v1.0.0'),
      );

      await expectGenericFailure();
    });
  });

  // Veritabanı OKUMA hatası yolu (logReadFailed). Tablo yeniden adlandırılarak
  // sorgu gerçekten düşürülür; işlem içinde yapılsaydı hata işlemi "aborted"
  // bırakırdı, bu yüzden grup geri almasızdır (kendi geçici veritabanında koşar)
  // ve tablo her durumda tearDown'da geri konur.
  withServerpod(
    'Given VersionEndpoint when the database read fails',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      const table = 'app_version_policy';
      const renamed = 'app_version_policy_gecici';

      tearDown(() async {
        final session = sessionBuilder.build();
        final exists = await session.db.unsafeQuery(
          "SELECT to_regclass('public.$renamed') IS NOT NULL",
        );
        if (exists.first.first! as bool) {
          await session.db.unsafeSimpleExecute(
            'ALTER TABLE "$renamed" RENAME TO "$table"',
          );
        }
      });

      test('when the policy table cannot be read '
          'then the client gets only the generic error and the server log '
          'only the short code', () async {
        final session = sessionBuilder.build();
        await session.db.unsafeSimpleExecute(
          'ALTER TABLE "$table" RENAME TO "$renamed"',
        );

        Object? caught;
        try {
          await endpoints.version.get(
            sessionBuilder.copyWith(enableLogging: true),
          );
        } on Object catch (e) {
          caught = e;
        }

        // İstemci: yalnız genel hata, iç ayrıntı yok.
        expect(caught, isA<ApiUnavailableException>());
        final error = caught! as ApiUnavailableException;
        expect(error.code, VersionEndpoint.publicErrorCode);
        final clientText = '${error.code} ${error.toString()} ${error.toJson()}'
            .toLowerCase();
        for (final word in [
          table,
          renamed,
          'select',
          'relation',
          'does not exist',
          '42p01',
          'postgres',
          'migration',
          'stack',
          '#0',
        ]) {
          expect(clientText, isNot(contains(word)), reason: 'istemci: $word');
        }

        // Sunucu logu: oturum log satırları yazılana kadar bekler (en çok 10 sn).
        final logs = await _sessionLogRows(session);
        expect(logs, hasLength(1), reason: 'tek log satırı: kısa kod');
        final row = logs.single;
        expect(row.message, VersionEndpoint.logReadFailed);
        expect(row.error, isNull, reason: 'log satırında hata metni yok');
        expect(row.stackTrace, isNull, reason: 'log satırında iz yok');
        final logText = row.message.toLowerCase();
        for (final word in ['select', 'from', 'insert', '1.0.0', 'active']) {
          expect(logText, isNot(contains(word)), reason: 'log: $word');
        }
        // Not: Serverpod başarısız sorguyu kendi SORGU logunda (serverpod_query_log)
        // metniyle yazar; bu belgelenmiş bulgudur (ADR 0020, sorgu logu) ve
        // burada denetlenen oturum log satırlarının (serverpod_log) dışındadır.

        // Tablo geri konunca uç yeniden çalışır (kalıcı bozulma yok).
        await session.db.unsafeSimpleExecute(
          'ALTER TABLE "$renamed" RENAME TO "$table"',
        );
        final info = await endpoints.version.get(sessionBuilder);
        expect(info.latestAppVersion, '1.0.0');
      });
    },
  );
}

class _LogRow {
  _LogRow(this.message, this.error, this.stackTrace);
  final String message;
  final String? error;
  final String? stackTrace;
}

/// `serverpod_log` satırları (oturum log girdileri). Log yazımı oturum
/// kapanınca olur; en çok 10 sn yoklanır.
Future<List<_LogRow>> _sessionLogRows(Session session) async {
  final deadline = DateTime.now().add(const Duration(seconds: 10));
  while (true) {
    final result = await session.db.unsafeQuery(
      'SELECT "message", "error", "stackTrace" FROM serverpod_log '
      'ORDER BY "order"',
    );
    if (result.isNotEmpty || DateTime.now().isAfter(deadline)) {
      return [
        for (final r in result)
          _LogRow(r[0]! as String, r[1] as String?, r[2] as String?),
      ];
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}
