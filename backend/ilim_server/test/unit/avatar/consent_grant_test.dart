import 'dart:convert';

import 'package:ilim_server/src/avatar/consent/consent_grant.dart';
import 'package:ilim_server/src/avatar/consent/consent_store.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/avatar_fixture.dart';

Matcher _invalid(ConsentRejection reason) =>
    isA<ConsentInvalid>().having((r) => r.reason, 'reason', reason);

void main() {
  late TestClock clock;
  late ConsentGrantSigner signer;

  ConsentGrantSigner signerWith(String active, {String? previous}) =>
      ConsentGrantSigner(
        activeKey: active,
        previousKey: previous,
        clock: clock.call,
      );

  IssuedConsent issue(
    ConsentGrantSigner by, {
    String audience = kAvatarGrantAudience,
    String? sessionId,
  }) => by.issue(
    subjectId: 'yetiskin-1',
    installId: kTestInstallId,
    disclosureVersion: 1,
    processingPolicyVersion: 1,
    providerId: 'fake',
    sessionId: sessionId,
    audience: audience,
  );

  setUp(() {
    clock = TestClock();
    signer = signerWith(kTestSigningKey);
  });

  String payloadOf(String token) =>
      utf8.decode(base64Url.decode(token.split('.')[1]));

  test('alanlar imzalanır ve geri okunur; süre 15 dakikadır', () {
    final issued = issue(signer);
    final claims = (signer.verify(issued.token) as ConsentVerified).claims;
    expect(claims.grantId, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(claims.subjectId, 'yetiskin-1');
    expect(claims.disclosureVersion, 1);
    expect(claims.processingPolicyVersion, 1);
    expect(claims.providerId, 'fake');
    expect(claims.audience, 'avatar.suggest');
    expect(claims.issuedAt, clock.now);
    expect(
      claims.expiresAt.difference(claims.issuedAt),
      const Duration(minutes: 15),
    );
    expect(claims.keyId, hasLength(16));
    expect(claims.bindingId, isNot(contains(kTestInstallId)));
    expect(payloadOf(issued.token), isNot(contains(kTestInstallId)));
    expect(issue(signer).claims.grantId, isNot(claims.grantId));
  });

  test('cihaz ve oturum bağı', () {
    final claims = issue(signer, sessionId: 'oturum-1').claims;
    bool bound(String installId, String? sessionId) => signer.isBoundTo(
      claims,
      installId: installId,
      sessionId: sessionId,
    );
    expect(bound(kTestInstallId, 'oturum-1'), isTrue);
    expect(bound(kTestInstallId, 'oturum-2'), isFalse);
    expect(bound(kTestInstallId, null), isFalse);
    expect(bound('kurulum-test-000000000002', 'oturum-1'), isFalse);
  });

  test('süre dolunca reddedilir', () {
    final token = issue(signer).token;
    clock.advance(const Duration(minutes: 15) - const Duration(seconds: 1));
    expect(signer.verify(token), isA<ConsentVerified>());
    clock.advance(const Duration(seconds: 1));
    expect(signer.verify(token), _invalid(ConsentRejection.expired));
  });

  test('ileri tarihli yetki reddedilir', () {
    final token = issue(signer).token;
    clock.advance(const Duration(minutes: -5));
    expect(signer.verify(token), _invalid(ConsentRejection.notYetValid));
  });

  test('imza, içerik ve biçim bozulunca reddedilir', () {
    final token = issue(signer).token;
    final parts = token.split('.');
    final forged = base64Url.encode(
      utf8.encode(payloadOf(token).replaceAll('yetiskin-1', 'yetiskin-2')),
    );
    expect(
      signer.verify('v1.$forged.${parts[2]}'),
      _invalid(ConsentRejection.badSignature),
    );
    final last = parts[2][0] == 'A' ? 'B' : 'A';
    expect(
      signer.verify('v1.${parts[1]}.$last${parts[2].substring(1)}'),
      _invalid(ConsentRejection.badSignature),
    );
    for (final bad in [
      'abc',
      'v2.${parts[1]}.${parts[2]}',
      'v1.!!!.${parts[2]}',
      'v1.${base64Url.encode(utf8.encode('[1]'))}.${parts[2]}',
      '$token.fazla',
      'v1.${'A' * 3000}.x',
    ]) {
      expect(signer.verify(bad), _invalid(ConsentRejection.malformed));
    }
  });

  test('başka kitle reddedilir', () {
    expect(
      signer.verify(issue(signer, audience: 'assistant.parse').token),
      _invalid(ConsentRejection.audience),
    );
  });

  test('bilinmeyen keyId reddedilir', () {
    final other = issue(signerWith(kTestSigningKey2)).token;
    expect(signer.verify(other), _invalid(ConsentRejection.unknownKey));
  });

  group('anahtar değişimi', () {
    test('önceki anahtarla süresi dolmamış yetki kabul edilir', () {
      final old = issue(signer);
      final rotated = signerWith(kTestSigningKey2, previous: kTestSigningKey);
      final claims = (rotated.verify(old.token) as ConsentVerified).claims;
      expect(rotated.isBoundTo(claims, installId: kTestInstallId), isTrue);
      final fresh = issue(rotated);
      expect(fresh.claims.keyId, isNot(old.claims.keyId));
      expect(
        signer.verify(fresh.token),
        _invalid(ConsentRejection.unknownKey),
      );
    });

    test('değişimden sonra süresi dolan önceki yetki reddedilir', () {
      final old = issue(signer).token;
      final rotated = signerWith(kTestSigningKey2, previous: kTestSigningKey);
      clock.advance(const Duration(minutes: 15));
      expect(rotated.verify(old), _invalid(ConsentRejection.expired));
    });

    test('önceki anahtar kaldırılınca reddedilir', () {
      final old = issue(signer).token;
      expect(
        signerWith(kTestSigningKey2).verify(old),
        _invalid(ConsentRejection.unknownKey),
      );
    });
  });

  test('toString yetki, anahtar ve alan taşımaz', () {
    final issued = issue(signer);
    final text = '$signer $issued ${issued.claims} ${signer.verify('x')}';
    expect(text, isNot(contains(issued.token)));
    expect(text, isNot(contains(issued.claims.grantId)));
    expect(text, isNot(contains(kTestSigningKey)));
    expect(text, isNot(contains('yetiskin-1')));
  });

  test('iptal kaydı yetkinin süresi dolana kadar tutulur', () async {
    final store = InMemoryConsentStore(clock: clock.call);
    final claims = issue(signer).claims;
    await store.revoke(claims.grantId, expiresAt: claims.expiresAt);
    expect(await store.isRevoked(claims.grantId), isTrue);
    expect(await store.isRevoked('baska'), isFalse);
    clock.advance(const Duration(minutes: 15));
    expect(await store.isRevoked(claims.grantId), isFalse);
    expect(store.length, 0);
  });
}
