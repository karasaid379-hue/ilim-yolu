import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart' show AvatarKind, kAvatarMaxTextChars;
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

/// Yapay zekâ avatarı sözleşmesi (B6-D1; plan §3.2, §5.1, §8.1).
void main() {
  Map<String, dynamic> roundTrip(Map<String, dynamic> json) =>
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

  Set<String> keysOf(Map<String, dynamic> json) =>
      json.keys.toSet()..remove('__className__');

  AvatarSuggestRequest request() => AvatarSuggestRequest(
    text: 'kitap okumayı severim',
    kind: AvatarKindDto.character,
    catalogVersion: 1,
    disclosureVersion: 1,
    processingPolicyVersion: 1,
    consentGrant: 'v1.payload.imza',
    installId: '3f1c2b9e-0d7a-4c55-9a1e-6b2f8d4e7c10',
  );

  /// Cihazda kalan alanlar ve kimlik bilgisi: hiçbir istekte bulunamaz.
  const forbidden = [
    'figure',
    'figureId',
    'personType',
    'gender',
    'skin',
    'skinToneId',
    'hair',
    'hairId',
    'hairColor',
    'hairColorId',
    'headwear',
    'headwearId',
    'beard',
    'facialHair',
    'facialHairId',
    'face',
    'faceId',
    'age',
    'name',
    'displayName',
    'profileId',
    'profileKey',
    'accountId',
    'spec',
    'draft',
    'consent',
  ];

  group('AvatarSuggestRequest', () {
    test('alan izin listesi: toJson anahtarları tam olarak yedi alan', () {
      expect(keysOf(request().toJson()), kAvatarSuggestRequestFields);
      expect(kAvatarSuggestRequestFields, hasLength(7));
      expect(
        keysOf(request().toJsonForProtocol()),
        kAvatarSuggestRequestFields,
      );
    });

    test('cihazda kalan alan, yaş ya da ad alanı yok', () {
      for (final field in forbidden) {
        expect(kAvatarSuggestRequestFields, isNot(contains(field)));
        expect(kAvatarConsentAcceptanceFields, isNot(contains(field)));
        expect(kAvatarRevokeRequestFields, isNot(contains(field)));
      }
    });

    test('spy tanımı izin listesiyle aynı (yeni alan izin listesi ister)', () {
      for (final (file, fields) in [
        ('avatar_suggest_request', kAvatarSuggestRequestFields),
        ('avatar_consent_acceptance', kAvatarConsentAcceptanceFields),
        ('avatar_revoke_request', kAvatarRevokeRequestFields),
      ]) {
        final declared = RegExp(r'^  ([A-Za-z0-9_]+):', multiLine: true)
            .allMatches(File('lib/src/$file.spy.yaml').readAsStringSync())
            .map((m) => m.group(1)!)
            .toSet();
        expect(declared, fields, reason: file);
      }
    });

    test('JSON gidiş-dönüş alanları korur', () {
      final copy = AvatarSuggestRequest.fromJson(roundTrip(request().toJson()));
      expect(copy.text, 'kitap okumayı severim');
      expect(copy.kind, AvatarKindDto.character);
      expect(copy.catalogVersion, 1);
      expect(copy.disclosureVersion, 1);
      expect(copy.processingPolicyVersion, 1);
      expect(copy.consentGrant, 'v1.payload.imza');
      expect(copy.installId, '3f1c2b9e-0d7a-4c55-9a1e-6b2f8d4e7c10');
    });

    test('tür değerleri ilim_core AvatarKind ile aynı', () {
      expect(
        AvatarKindDto.values.map((v) => v.name),
        AvatarKind.values.map((v) => v.name),
      );
    });

    test('bilinmeyen tür seriden çözülürken hata verir', () {
      expect(
        () => AvatarKindDto.fromJson('photo'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('metin sınırı ilim_core ile aynı', () {
      expect(kAvatarApiMaxTextChars, kAvatarMaxTextChars);
      expect(kAvatarApiMaxTextChars, 200);
    });
  });

  group('AvatarApiStatus', () {
    test('plan §8.1 kodlarının tamamı, hat sırasıyla', () {
      expect(AvatarApiStatus.values.map((s) => s.name).toList(), [
        'ok',
        'disabled',
        'consentRequired',
        'consentInvalid',
        'badRequest',
        'disclosureOutdated',
        'rejectedTooLong',
        'rejectedChildSignal',
        'rejectedPii',
        'rejectedSensitive',
        'nothingToSend',
        'rejectedInappropriate',
        'rejectedOffTopic',
        'rateLimited',
        'budgetExhausted',
        'catalogUnsupported',
        'busy',
        'providerUnavailable',
        'invalidOutput',
      ]);
    });

    test('adla serileşir; bilinmeyen ad hata verir', () {
      expect(AvatarApiStatus.consentInvalid.toJson(), 'consentInvalid');
      expect(
        AvatarApiStatus.fromJson('nothingToSend'),
        AvatarApiStatus.nothingToSend,
      );
      expect(
        () => AvatarApiStatus.fromJson('teapot'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('yanıtlar ve öteki istekler', () {
    test('AvatarSuggestResponse gidiş-dönüş ve metinsizlik', () {
      final response = AvatarSuggestResponse(
        status: AvatarApiStatus.ok,
        drafts: const ['{"a":1}', '{"a":2}'],
        promptVersion: 'avatar_suggest_v1',
        modelId: 'm',
        providerId: 'fake',
      );
      final copy = AvatarSuggestResponse.fromJson(roundTrip(response.toJson()));
      expect(copy.status, AvatarApiStatus.ok);
      expect(copy.drafts, ['{"a":1}', '{"a":2}']);
      expect(copy.currentCatalogVersion, isNull);
      expect(response.toJson().keys, isNot(contains('text')));
      expect(response.toJson().keys, isNot(contains('consentGrant')));
    });

    test('hata yanıtında yalnız durum (ve sürüm) taşınır', () {
      final json = AvatarSuggestResponse(
        status: AvatarApiStatus.catalogUnsupported,
        currentCatalogVersion: 1,
      ).toJson();
      expect(keysOf(json), {'status', 'currentCatalogVersion'});
    });

    test('AvatarPolicy gidiş-dönüş', () {
      final policy = AvatarPolicy(
        enabled: true,
        audience: kAvatarAudienceAdults18,
        disclosureVersion: 1,
        processingPolicyVersion: 1,
        providerId: 'anthropic',
        providerDisplayName: 'Anthropic Claude',
        catalogVersion: 1,
      );
      final copy = AvatarPolicy.fromJson(roundTrip(policy.toJson()));
      expect(copy.enabled, isTrue);
      expect(copy.audience, 'adults18');
      expect(copy.providerId, 'anthropic');
      expect(copy.providerDisplayName, 'Anthropic Claude');
      expect(copy.catalogVersion, 1);
    });

    test('kabul, yetki ve iptal gidiş-dönüş', () {
      final acceptance = AvatarConsentAcceptance(
        disclosureVersion: 1,
        processingPolicyVersion: 1,
        providerId: 'fake',
        installId: '3f1c2b9e-0d7a-4c55-9a1e-6b2f8d4e7c10',
      );
      expect(keysOf(acceptance.toJson()), kAvatarConsentAcceptanceFields);
      expect(
        AvatarConsentAcceptance.fromJson(roundTrip(acceptance.toJson()))
            .providerId,
        'fake',
      );

      final expires = DateTime.utc(2026, 12, 22, 10, 15);
      final grant = AvatarConsentGrant.fromJson(
        roundTrip(
          AvatarConsentGrant(
            status: AvatarApiStatus.ok,
            grant: 'v1.a.b',
            expiresAt: expires,
          ).toJson(),
        ),
      );
      expect(grant.grant, 'v1.a.b');
      expect(grant.expiresAt, expires);
      expect(
        keysOf(AvatarConsentGrant(status: AvatarApiStatus.disabled).toJson()),
        {'status'},
      );

      final revoke = AvatarRevokeRequest(
        consentGrant: 'v1.a.b',
        installId: 'kurulum-kimligi-0001',
      );
      expect(keysOf(revoke.toJson()), kAvatarRevokeRequestFields);
    });
  });

  group('eski istemci uyumu (0.3.0 yalnız ekleme)', () {
    test('sözleşme sürümü minor artırıldı, API sürümü değişmedi', () {
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('version: 0.3.0'),
      );
      expect(kApiVersion, '1');
    });

    test('B5 isteğinin alanları değişmedi', () {
      expect(kAssistantParseRequestFields, {
        'text',
        'catalogVersion',
        'installId',
        'disclosureVersion',
        'appVersion',
        'intentSchemaVersion',
      });
      expect(AssistantParseStatus.values.map((s) => s.name), hasLength(13));
    });

    test('avatar modelleri ortak protokole kayıtlı', () {
      final protocol = Protocol();
      final status = protocol.decodeWithType(
        protocol.encodeWithType(
          AvatarSuggestResponse(status: AvatarApiStatus.disabled),
        ),
      );
      expect(status, isA<AvatarSuggestResponse>());
    });
  });
}
