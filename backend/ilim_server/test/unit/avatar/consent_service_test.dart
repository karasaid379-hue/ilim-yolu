import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/avatar_config.dart';
import 'package:ilim_server/src/avatar/avatar_events.dart';
import 'package:ilim_server/src/avatar/consent/consent_service.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/avatar_fixture.dart';

void main() {
  group('avatar.policy', () {
    test('yetkili çağırana güncel politika', () async {
      final h = await AvatarHarness.create();
      final policy = await h.consent.policy(testContext());
      expect(policy.enabled, isTrue);
      expect(policy.audience, 'adults18');
      expect(policy.disclosureVersion, 1);
      expect(policy.processingPolicyVersion, 1);
      expect(policy.providerId, 'fake');
      expect(policy.providerDisplayName, 'Sahte sağlayıcı (geliştirme)');
      expect(policy.catalogVersion, 1);
    });

    test('yetkisiz çağırana ve kapalı özellikte kapalı', () async {
      final closed = [
        await AvatarHarness.create(
          authorizer: FakeEntitlementAuthorizer(subjectId: null),
        ),
        await AvatarHarness.create(signingKey: null),
        await AvatarHarness.create(provider: null),
        await AvatarHarness.create(
          provider: const AvatarProviderInfo(
            id: 'gemini',
            displayName: 'Google Gemini',
          ),
        ),
        await AvatarHarness.create(
          config: testAvatarConfig(env: {AvatarEnv.enabled: 'false'}),
        ),
      ];
      for (final h in closed) {
        final policy = await h.consent.policy(testContext());
        expect(policy.enabled, isFalse);
        expect(policy.providerId, isEmpty);
        expect(policy.providerDisplayName, isEmpty);
      }
    });
  });

  group('avatar.grantConsent', () {
    Future<void> refused(
      AvatarHarness h,
      AvatarApiStatus status, {
      AvatarConsentAcceptance? acceptance,
    }) async {
      final result = await h.consent.grant(
        acceptance ?? h.acceptance(),
        testContext(),
      );
      expect(result.status, status);
      expect(result.grant, isNull);
      expect(result.expiresAt, isNull);
    }

    test('açık kabulle 15 dakikalık yetki', () async {
      final h = await AvatarHarness.create();
      final result = await h.consent.grant(h.acceptance(), testContext());
      expect(result.status, AvatarApiStatus.ok);
      expect(result.grant, isNotEmpty);
      expect(result.expiresAt, h.clock.now.add(const Duration(minutes: 15)));
    });

    test('kabul güncel değerlerle birebir eşleşmiyorsa yetki yok', () async {
      final h = await AvatarHarness.create();
      for (final acceptance in [
        h.acceptance(disclosureVersion: 0),
        h.acceptance(disclosureVersion: 2),
        h.acceptance(processingPolicyVersion: 0),
        h.acceptance(processingPolicyVersion: 2),
        h.acceptance(providerId: 'anthropic'),
        h.acceptance(providerId: ''),
      ]) {
        await refused(
          h,
          AvatarApiStatus.disclosureOutdated,
          acceptance: acceptance,
        );
      }
    });

    test('yetkisiz çağıran ve kapalı politika: yetki yok', () async {
      await refused(
        await AvatarHarness.create(
          authorizer: FakeEntitlementAuthorizer(subjectId: null),
        ),
        AvatarApiStatus.disabled,
      );
      await refused(
        await AvatarHarness.create(signingKey: null),
        AvatarApiStatus.disabled,
      );
      await refused(
        await AvatarHarness.create(
          config: testAvatarConfig(env: {AvatarEnv.enabled: 'false'}),
        ),
        AvatarApiStatus.disabled,
      );
    });

    test('biçim: kurulum kimliği ve alan izin listesi', () async {
      final h = await AvatarHarness.create();
      await refused(
        h,
        AvatarApiStatus.badRequest,
        acceptance: h.acceptance(installId: 'kisa'),
      );
      final extra = await h.consent.grant(
        h.acceptance(),
        testContext(
          requestKeys: {...kAvatarConsentAcceptanceFields, 'age'},
        ),
      );
      expect(extra.status, AvatarApiStatus.badRequest);
      expect(
        h.events.securityCount(AvatarSecurityEvent.requestFieldRejected),
        1,
      );
    });
  });

  group('avatar.revokeConsent', () {
    Future<AvatarApiStatus> revoke(
      AvatarHarness h,
      String grant, {
      String installId = kTestInstallId,
    }) => h.consent.revoke(
      AvatarRevokeRequest(consentGrant: grant, installId: installId),
      testContext(),
    );

    test('yetkiyi iptal listesine alır', () async {
      final h = await AvatarHarness.create();
      final grant = await h.grant();
      expect(await revoke(h, grant), AvatarApiStatus.ok);
      expect(h.store.length, 1);
    });

    test('oturuma bağlı yetki aynı oturumla geri çekilir', () async {
      final h = await AvatarHarness.create(
        authorizer: FakeEntitlementAuthorizer(sessionId: 'oturum-1'),
      );
      final grant = await h.grant();
      expect(await revoke(h, grant), AvatarApiStatus.ok);
      expect(h.store.length, 1);
    });

    test('özellik kapatılsa ve yetki düşse de çalışır', () async {
      final issuer = await AvatarHarness.create();
      final grant = await issuer.grant();
      final h = await AvatarHarness.create(
        config: testAvatarConfig(env: {AvatarEnv.enabled: 'false'}),
        authorizer: FakeEntitlementAuthorizer(subjectId: null),
      );
      expect(await revoke(h, grant), AvatarApiStatus.ok);
    });

    test('başka cihaz, bozuk yetki ve süresi geçmiş yetki', () async {
      final h = await AvatarHarness.create();
      final grant = await h.grant();
      expect(
        await revoke(h, grant, installId: 'kurulum-test-000000000002'),
        AvatarApiStatus.consentInvalid,
      );
      expect(await revoke(h, 'bozuk'), AvatarApiStatus.consentInvalid);
      expect(h.store.length, 0);
      h.clock.advance(const Duration(minutes: 15));
      expect(await revoke(h, grant), AvatarApiStatus.ok);
      expect(h.store.length, 0);
    });

    test('anahtar yoksa ve uzak kipte disabled', () async {
      final issuer = await AvatarHarness.create();
      final grant = await issuer.grant();
      final noKey = await AvatarHarness.create(signingKey: null);
      expect(await revoke(noKey, grant), AvatarApiStatus.disabled);
      final remote = await AvatarHarness.create(
        config: testAvatarConfig(runMode: 'production', withToken: false),
      );
      expect(await revoke(remote, grant), AvatarApiStatus.disabled);
    });
  });
}
