/// Plan §3.2 test listesi: her biri reddedilir; kabul bölümü geçilmediği için
/// sağlayıcı çağrılamaz (kabul bölümü sağlayıcıya bağlı değildir).
library;

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/avatar_events.dart';
import 'package:ilim_server/src/avatar/consent/consent_grant.dart';
import 'package:ilim_server/src/avatar/consent/consent_service.dart';
import 'package:ilim_server/src/avatar/pipeline/avatar_admission.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/avatar_fixture.dart';

Matcher _rejected(AvatarApiStatus status) =>
    isA<AvatarRejected>().having((r) => r.status, 'status', status);

// Log yakalama testi `print` çıktısını da toplar.
// ignore_for_file: avoid_print
void main() {
  late FakeEntitlementAuthorizer authorizer;
  late AvatarHarness h;

  setUp(() async {
    authorizer = FakeEntitlementAuthorizer();
    h = await AvatarHarness.create(authorizer: authorizer);
  });

  Future<AvatarAdmissionResult> admit(
    String grant, {
    String installId = kTestInstallId,
  }) => h.admit(h.request(grant, installId: installId));

  String signed({
    int disclosureVersion = 1,
    int processingPolicyVersion = 1,
    String providerId = 'fake',
    String audience = kAvatarGrantAudience,
  }) => h.signer!
      .issue(
        subjectId: 'yetiskin-1',
        installId: kTestInstallId,
        disclosureVersion: disclosureVersion,
        processingPolicyVersion: processingPolicyVersion,
        providerId: providerId,
        audience: audience,
      )
      .token;

  test('geçerli yetki kabul edilir', () async {
    expect(await admit(await h.grant()), isA<AvatarAdmitted>());
    expect(h.lines, isEmpty);
  });

  test('yetkisiz istek: consentRequired', () async {
    expect(await admit(''), _rejected(AvatarApiStatus.consentRequired));
  });

  test('iptal edilmiş yetki', () async {
    final grant = await h.grant();
    final claims = (h.signer!.verify(grant) as ConsentVerified).claims;
    await h.store.revoke(claims.grantId, expiresAt: claims.expiresAt);
    expect(await admit(grant), _rejected(AvatarApiStatus.consentInvalid));
    expect(h.events.securityCount(AvatarSecurityEvent.consentRevokedUsed), 1);
  });

  test('geri çekmeden sonra gelen istek', () async {
    final grant = await h.grant();
    expect(await admit(grant), isA<AvatarAdmitted>());
    await h.consent.revoke(
      AvatarRevokeRequest(consentGrant: grant, installId: kTestInstallId),
      testContext(),
    );
    expect(await admit(grant), _rejected(AvatarApiStatus.consentInvalid));
  });

  test('süresi geçmiş yetki', () async {
    final grant = await h.grant();
    h.clock.advance(const Duration(minutes: 15));
    expect(await admit(grant), _rejected(AvatarApiStatus.consentInvalid));
    expect(h.lines, isEmpty, reason: 'süre dolması güvenlik olayı değil');
  });

  test('imzası bozuk yetki', () async {
    final grant = await h.grant();
    final parts = grant.split('.');
    final first = parts[2][0] == 'A' ? 'B' : 'A';
    final broken = 'v1.${parts[1]}.$first${parts[2].substring(1)}';
    expect(await admit(broken), _rejected(AvatarApiStatus.consentInvalid));
    expect(
      h.events.securityCount(AvatarSecurityEvent.consentSignatureInvalid),
      1,
    );
  });

  test('başka bir kişiye ait yetki', () async {
    final grant = await h.grant();
    authorizer.subjectId = 'yetiskin-2';
    expect(await admit(grant), _rejected(AvatarApiStatus.consentInvalid));
    expect(
      h.events.securityCount(AvatarSecurityEvent.consentBindingMismatch),
      1,
    );
  });

  test('başka bir cihaza bağlı yetki (bindingId)', () async {
    final grant = await h.grant();
    expect(
      await admit(grant, installId: 'kurulum-test-000000000002'),
      _rejected(AvatarApiStatus.consentInvalid),
    );
    expect(
      h.events.securityCount(AvatarSecurityEvent.consentBindingMismatch),
      1,
    );
  });

  test('farklı audience', () async {
    expect(
      await admit(signed(audience: 'assistant.parse')),
      _rejected(AvatarApiStatus.consentInvalid),
    );
  });

  test('farklı bilgilendirme sürümü, politika sürümü, sağlayıcı', () async {
    for (final grant in [
      signed(disclosureVersion: 2),
      signed(processingPolicyVersion: 2),
      signed(providerId: 'anthropic'),
    ]) {
      expect(
        await admit(grant),
        _rejected(AvatarApiStatus.disclosureOutdated),
      );
    }
    final grant = await h.grant();
    for (final request in [
      h.request(grant, disclosureVersion: 2),
      h.request(grant, processingPolicyVersion: 2),
    ]) {
      expect(
        await h.admit(request),
        _rejected(AvatarApiStatus.disclosureOutdated),
      );
    }
  });

  test('sağlayıcı değişince eski yetki eskir', () async {
    final grant = await h.grant();
    final changed = await AvatarHarness.create(
      provider: const AvatarProviderInfo(
        id: 'anthropic',
        displayName: 'Anthropic Claude',
      ),
    );
    expect(
      await changed.admit(changed.request(grant)),
      _rejected(AvatarApiStatus.disclosureOutdated),
    );
  });

  test('bilinmeyen keyId', () async {
    final other = await AvatarHarness.create(signingKey: kTestSigningKey2);
    expect(
      await admit(await other.grant()),
      _rejected(AvatarApiStatus.consentInvalid),
    );
  });

  test('anahtar değişimi: önceki anahtarla yetki süresi içinde', () async {
    final grant = await h.grant();
    final rotated = await AvatarHarness.create(
      signingKey: kTestSigningKey2,
      previousKey: kTestSigningKey,
      clock: h.clock,
    );
    expect(await rotated.admit(rotated.request(grant)), isA<AvatarAdmitted>());
    h.clock.advance(const Duration(minutes: 15));
    expect(
      await rotated.admit(rotated.request(grant)),
      _rejected(AvatarApiStatus.consentInvalid),
    );
  });

  test('log yakalama: yetki, anahtar, kimlik ve metin görünmez', () async {
    const text = 'Gizli kalması gereken cümle: kedimle resim yaparım';
    late String grant;
    final output = await captureOutput(() async {
      // Olay defteri varsayılan hedefine (stderr) yazar.
      final logged = await AvatarHarness.create(authorizer: authorizer);
      final events = AvatarEventLog();
      final service = ConsentService(
        config: logged.config,
        authorizer: authorizer,
        signer: logged.signer,
        store: logged.store,
        provider: kTestProvider,
        events: events,
      );
      final admission = AvatarAdmission(consent: service, guard: logged.guard);
      final issued = await service.grant(logged.acceptance(), testContext());
      grant = issued.grant!;
      Future<void> send(AvatarSuggestRequest request) async {
        final result = await admission.admit(request, testContext());
        print('$result');
      }

      await send(logged.request(grant, text: text));
      await send(logged.request('$grant-bozuk', text: text));
      await send(
        logged.request(
          grant,
          text: text,
          installId: 'kurulum-test-000000000002',
        ),
      );
      await service.revoke(
        AvatarRevokeRequest(consentGrant: grant, installId: kTestInstallId),
        testContext(),
      );
      await send(logged.request(grant, text: text));
    });

    expect(output, contains('avatar_security: consent_signature_invalid'));
    expect(output, contains('avatar_security: consent_binding_mismatch'));
    expect(output, contains('avatar_security: consent_revoked_used'));
    expect(output, contains('AvatarAdmitted()'));
    for (final secret in [
      grant.split('.')[1],
      grant.split('.')[2],
      kTestSigningKey,
      kTestDevToken,
      kTestInstallId,
      'Gizli',
      'kedimle',
      'yetiskin-1',
    ]) {
      expect(output, isNot(contains(secret)));
    }
  });
}
