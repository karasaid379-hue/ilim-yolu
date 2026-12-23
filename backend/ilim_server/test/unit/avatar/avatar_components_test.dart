import 'package:ilim_server/src/assistant/limits/rate_limiter.dart';
import 'package:ilim_server/src/avatar/auth/caller_authorizer.dart';
import 'package:ilim_server/src/avatar/avatar_components.dart';
import 'package:ilim_server/src/avatar/avatar_config.dart';
import 'package:ilim_server/src/avatar/avatar_events.dart';
import 'package:ilim_server/src/avatar/consent/consent_store.dart';
import 'package:ilim_server/src/avatar/limits/counter_store.dart';
import 'package:test/fake.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/avatar_fixture.dart';

final class _ProductionAuthorizer extends Fake implements CallerAuthorizer {
  @override
  bool get isProductionGrade => true;
}

final class _SharedConsentStore extends Fake implements ConsentStore {
  @override
  bool get isShared => true;
}

final class _SharedCounterStore extends Fake implements CounterStore {
  @override
  bool get isShared => true;
}

void main() {
  group('başlangıç denetimi (kilitten bağımsız)', () {
    void verify({
      String runMode = 'production',
      bool enabled = true,
      CallerAuthorizer? authorizer,
      ConsentStore? consentStore,
      CounterStore? counterStore,
      bool hasSigner = true,
    }) => verifyAvatarComponents(
      runMode: runMode,
      enabled: enabled,
      authorizer: authorizer ?? _ProductionAuthorizer(),
      consentStore: consentStore ?? _SharedConsentStore(),
      counterStore: counterStore ?? _SharedCounterStore(),
      hasSigner: hasSigner,
    );

    Matcher fails(String code) => throwsA(
      isA<AvatarConfigException>().having((e) => e.code, 'code', code),
    );

    test('uygun bileşenlerle geçer', () {
      expect(verify, returnsNormally);
    });

    test('kapalı ya da geliştirici yetkisi başlatmaz', () {
      for (final authorizer in [
        const ClosedAuthorizer(),
        const DevTokenAuthorizer(kTestDevToken),
        FakeEntitlementAuthorizer(),
      ]) {
        expect(
          () => verify(authorizer: authorizer),
          fails('avatar_authorizer_closed'),
        );
      }
    });

    test('bellek içi onay deposu başlatmaz', () {
      expect(
        () => verify(consentStore: InMemoryConsentStore()),
        fails('avatar_consent_store_in_memory'),
      );
    });

    test('bellek içi sayaç başlatmaz', () {
      expect(
        () => verify(runMode: 'staging', counterStore: InMemoryCounterStore()),
        fails('avatar_counter_store_in_memory'),
      );
    });

    test('imzalayıcısız başlatmaz', () {
      expect(() => verify(hasSigner: false), fails('consent_key_missing'));
    });

    test('özellik kapalıyken ve geliştirmede denetlenmez', () {
      expect(
        () => verify(enabled: false, consentStore: InMemoryConsentStore()),
        returnsNormally,
      );
      expect(
        () => verify(
          runMode: 'development',
          authorizer: const ClosedAuthorizer(),
          counterStore: InMemoryCounterStore(),
          hasSigner: false,
        ),
        returnsNormally,
      );
    });
  });

  group('kurulum', () {
    test('geliştirmede belirteçli yetki ve ayrı örnekler', () async {
      final parts = AvatarComponents.create(testAvatarConfig());
      expect(parts.authorizer, isA<DevTokenAuthorizer>());
      expect(parts.signer, isNotNull);
      expect(parts.concurrency.limit, 2);
      expect(parts.consentStore.isShared, isFalse);
      expect(parts.counterStore.isShared, isFalse);
      for (var i = 0; i < 3; i++) {
        expect(
          parts.rateLimiter.acquire(installId: kTestInstallId, ip: '10.0.0.1'),
          isA<RateAllowed>(),
        );
      }
      expect(
        parts.rateLimiter.acquire(installId: kTestInstallId, ip: '10.0.0.1'),
        isA<RateLimited>(),
      );
    });

    test('belirteç yoksa ve uzakta yetki kapalı', () {
      expect(
        AvatarComponents.create(testAvatarConfig(withToken: false)).authorizer,
        isA<ClosedAuthorizer>(),
      );
      final remote = AvatarComponents.create(
        testAvatarConfig(
          runMode: 'production',
          withToken: false,
          passwords: const {},
        ),
      );
      expect(remote.authorizer, isA<ClosedAuthorizer>());
      expect(remote.signer, isNull);
    });
  });

  group('yetki denetleyicileri', () {
    test('geliştirici belirteci', () async {
      const authorizer = DevTokenAuthorizer(kTestDevToken);
      final caller = await authorizer.authorize(
        context: testContext(),
        installId: kTestInstallId,
      );
      expect(caller!.subjectId, kTestInstallId);
      expect(caller.sessionId, isNull);
      for (final token in [null, '', '${kTestDevToken}x']) {
        expect(
          await authorizer.authorize(context: testContext(devToken: token)),
          isNull,
        );
      }
      expect('$authorizer', isNot(contains(kTestDevToken)));
    });

    test('kapalı denetleyici belirteci de kabul etmez', () async {
      expect(
        await const ClosedAuthorizer().authorize(context: testContext()),
        isNull,
      );
    });
  });

  test('olay sınıfları ayrı sayılır ve yalnız kod yazılır', () {
    final lines = <String>[];
    final log = AvatarEventLog(sink: lines.add);
    for (final event in AvatarSecurityEvent.values) {
      log.security(event);
    }
    for (final error in AvatarOperationError.values) {
      log
        ..operation(error)
        ..operation(error);
    }
    expect(lines.toSet(), {
      'avatar_security: consent_signature_invalid',
      'avatar_security: consent_binding_mismatch',
      'avatar_security: consent_revoked_used',
      'avatar_security: request_field_rejected',
      'avatar_error: provider_crash',
      'avatar_error: catalog_load_failed',
      'avatar_error: ledger_error',
      'avatar_error: internal_error',
    });
    for (final event in AvatarSecurityEvent.values) {
      expect(log.securityCount(event), 1);
    }
    for (final error in AvatarOperationError.values) {
      expect(log.operationCount(error), 2);
    }
  });
}
