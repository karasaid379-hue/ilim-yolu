import 'dart:convert';
import 'dart:io';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

/// Akıllı Rehber çevrimiçi anlama sözleşmesi (B5 görev 4; ADR 0024 §1-2, §7).
void main() {
  Map<String, dynamic> roundTrip(Map<String, dynamic> json) =>
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

  AssistantParseRequest request() => AssistantParseRequest(
    text: 'namazdan 20 soru sor',
    catalogVersion: 'a' * 64,
    installId: '3f1c2b9e-0d7a-4c55-9a1e-6b2f8d4e7c10',
    disclosureVersion: 1,
    appVersion: '1.2.3',
    intentSchemaVersion: kIntentSchemaVersion,
  );

  group('AssistantParseRequest', () {
    test('alan izin listesi: toJson anahtarları tam olarak altı alan', () {
      final keys = request().toJson().keys.toSet()..remove('__className__');
      expect(keys, kAssistantParseRequestFields);
    });

    test('izin listesinde yaş, ad, seviye, profil ya da hesap alanı yok', () {
      const forbidden = [
        'age',
        'name',
        'level',
        'profileId',
        'profileKey',
        'accountId',
        'playerId',
        'history',
        'ip',
      ];
      for (final field in forbidden) {
        expect(kAssistantParseRequestFields, isNot(contains(field)));
      }
    });

    test('JSON gidiş-dönüş alanları korur', () {
      final copy = AssistantParseRequest.fromJson(
        roundTrip(request().toJson()),
      );
      expect(copy.text, 'namazdan 20 soru sor');
      expect(copy.catalogVersion, 'a' * 64);
      expect(copy.installId, '3f1c2b9e-0d7a-4c55-9a1e-6b2f8d4e7c10');
      expect(copy.disclosureVersion, 1);
      expect(copy.appVersion, '1.2.3');
      expect(copy.intentSchemaVersion, 3);
    });
  });

  group('AssistantParseStatus', () {
    test('durum kümesi ADR 0024 §2 ile birebir (13 değer, sıra dahil)', () {
      expect(AssistantParseStatus.values.map((s) => s.name).toList(), [
        'ok',
        'disabled',
        'disclosureOutdated',
        'badRequest',
        'rejectedTooLong',
        'rejectedPii',
        'rejectedInappropriate',
        'rateLimited',
        'budgetExhausted',
        'busy',
        'catalogUnsupported',
        'providerUnavailable',
        'invalidOutput',
      ]);
    });

    test('adla serileşir', () {
      expect(AssistantParseStatus.rejectedPii.toJson(), 'rejectedPii');
      expect(
        AssistantParseStatus.fromJson('budgetExhausted'),
        AssistantParseStatus.budgetExhausted,
      );
    });

    test('bilinmeyen durum adı seriden çözülürken hata verir', () {
      expect(
        () => AssistantParseStatus.fromJson('teapot'),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => AssistantParseResponse.fromJson({
          'status': 'teapot',
          'intentSchemaVersion': 3,
        }),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('yalnız ok yedeğe düşmez', () {
      for (final status in AssistantParseStatus.values) {
        expect(
          assistantStatusFallsBack(status),
          status != AssistantParseStatus.ok,
          reason: status.name,
        );
      }
    });
  });

  group('AssistantParseResponse', () {
    test('ok yanıtı gidiş-dönüşte korunur', () {
      final response = AssistantParseResponse(
        status: AssistantParseStatus.ok,
        intentJson: '{"intent":"create_round"}',
        parseRequestId: 'b1d0c8e4f2a94a6b8c3d2e1f0a9b8c7d',
        promptVersion: 'quiz_intent_v1',
        modelId: 'gemini-4-hydrogen',
        providerId: 'gemini',
        intentSchemaVersion: 3,
        currentCatalogVersion: 'b' * 64,
      );
      final copy = AssistantParseResponse.fromJson(
        roundTrip(response.toJson()),
      );
      expect(copy.status, AssistantParseStatus.ok);
      expect(copy.intentJson, '{"intent":"create_round"}');
      expect(copy.parseRequestId, 'b1d0c8e4f2a94a6b8c3d2e1f0a9b8c7d');
      expect(copy.promptVersion, 'quiz_intent_v1');
      expect(copy.modelId, 'gemini-4-hydrogen');
      expect(copy.providerId, 'gemini');
      expect(copy.intentSchemaVersion, 3);
      expect(copy.currentCatalogVersion, 'b' * 64);
    });

    test('hata yanıtında isteğe bağlı alanlar boş kalabilir', () {
      final copy = AssistantParseResponse.fromJson(
        roundTrip(
          AssistantParseResponse(
            status: AssistantParseStatus.catalogUnsupported,
            intentSchemaVersion: 3,
            currentCatalogVersion: 'c' * 64,
          ).toJson(),
        ),
      );
      expect(copy.status, AssistantParseStatus.catalogUnsupported);
      expect(copy.intentJson, isNull);
      expect(copy.parseRequestId, isNull);
      expect(copy.currentCatalogVersion, 'c' * 64);
    });

    test('istek ayarları (0.2.0) gidiş-dönüşte korunur', () {
      const settings =
          'thinking=reasoning_effort;disableThinking=true;strict=false;'
          'format=json_object';
      final json = roundTrip(
        AssistantParseResponse(
          status: AssistantParseStatus.ok,
          intentSchemaVersion: 3,
          requestSettings: settings,
        ).toJson(),
      );
      expect(json['requestSettings'], settings);
      expect(AssistantParseResponse.fromJson(json).requestSettings, settings);
      final copy = AssistantParseResponse.fromJson(
        roundTrip(
          AssistantParseResponse(
            status: AssistantParseStatus.ok,
            intentSchemaVersion: 3,
            requestSettings: settings,
          ).toJsonForProtocol(),
        ),
      );
      expect(copy.requestSettings, settings);
    });

    test('geriye uyum: alanı göndermeyen eski sunucu yanıtı çözülür (null); '
        'null alan seride yer almaz', () {
      // 0.1.0 sunucusunun yanıtı: requestSettings anahtarı yok.
      final old = AssistantParseResponse.fromJson({
        '__className__': 'AssistantParseResponse',
        'status': 'ok',
        'intentJson': '{"intent":"unclear"}',
        'promptVersion': 'quiz_intent_v1',
        'modelId': 'm',
        'providerId': 'selfhosted',
        'intentSchemaVersion': 3,
      });
      expect(old.status, AssistantParseStatus.ok);
      expect(old.requestSettings, isNull);
      expect(old.toJson().containsKey('requestSettings'), isFalse);
    });

    test('ileri uyum: yeni alan eski istemcinin bildiği alanları bozmaz', () {
      final json = roundTrip(
        AssistantParseResponse(
          status: AssistantParseStatus.ok,
          intentJson: '{"intent":"unclear"}',
          providerId: 'gemini',
          intentSchemaVersion: 3,
          requestSettings: 'thinking=low;format=json_schema',
        ).toJson(),
      );
      // Eski istemci yalnız bildiği anahtarları okur; ötekiler aynı kalır.
      expect(json.keys.toSet(), {
        '__className__',
        'status',
        'intentJson',
        'providerId',
        'intentSchemaVersion',
        'requestSettings',
      });
      expect(json['status'], 'ok');
      expect(json['intentSchemaVersion'], 3);
    });

    test('sözleşme sürümü alan eklemesiyle minor artırıldı (≥ 0.2.0)', () {
      final match = RegExp(
        r'^version: (\d+)\.(\d+)\.(\d+)\s*$',
        multiLine: true,
      ).firstMatch(File('pubspec.yaml').readAsStringSync());
      expect(match, isNotNull);
      final version = (int.parse(match!.group(1)!), int.parse(match.group(2)!));
      // requestSettings 0.2.0 ile eklendi (ADR 0024 §1). API sürümü kırıcı
      // olmayan eklemede değişmez.
      expect(
        version.$1 > 0 || version.$2 >= 2,
        isTrue,
        reason: 'pubspec version ${match.group(0)}',
      );
      expect(kApiVersion, '1');
    });

    test('yanıtta kullanıcı metni alanı yok', () {
      final keys = AssistantParseResponse(
        status: AssistantParseStatus.ok,
        intentSchemaVersion: 3,
      ).toJson().keys;
      expect(keys, isNot(contains('text')));
    });
  });

  group('AssistantPolicy', () {
    test('gidiş-dönüş ve kitle sabiti', () {
      final policy = AssistantPolicy(
        enabled: true,
        audience: kAssistantAudienceAdults18,
        disclosureVersion: 2,
        providerDisplayName: 'Google Gemini',
        catalogVersion: 'd' * 64,
      );
      final copy = AssistantPolicy.fromJson(roundTrip(policy.toJson()));
      expect(copy.enabled, isTrue);
      expect(copy.audience, 'adults18');
      expect(copy.disclosureVersion, 2);
      expect(copy.providerDisplayName, 'Google Gemini');
      expect(copy.catalogVersion, 'd' * 64);
    });
  });

  group('MisunderstandingReport', () {
    MisunderstandingReport report(DateTime day) => MisunderstandingReport(
      parseRequestId: 'b1d0c8e4f2a94a6b8c3d2e1f0a9b8c7d',
      intentJson: '{"intent":"create_round"}',
      promptVersion: 'quiz_intent_v1',
      intentSchemaVersion: 3,
      modelId: 'gemini-4-hydrogen',
      appVersion: '1.2.3',
      reportedAt: day,
    );

    test('alanlar tam olarak yedi; kullanıcı metni ve kimlik yok', () {
      final keys = report(DateTime.utc(2026, 12, 19)).toJson().keys.toSet()
        ..remove('__className__');
      expect(keys, {
        'parseRequestId',
        'intentJson',
        'promptVersion',
        'intentSchemaVersion',
        'modelId',
        'appVersion',
        'reportedAt',
      });
      for (final field in ['text', 'installId', 'profileId', 'age', 'name']) {
        expect(keys, isNot(contains(field)));
      }
    });

    test('gidiş-dönüşte gün korunur', () {
      final copy = MisunderstandingReport.fromJson(
        roundTrip(report(DateTime.utc(2026, 12, 19)).toJson()),
      );
      expect(copy.reportedAt, DateTime.utc(2026, 12, 19));
      expect(isDayPrecisionUtc(copy.reportedAt), isTrue);
      expect(copy.intentSchemaVersion, 3);
    });

    test('gün kesinliği: saat taşıyan an geçersiz, utcDayOf saati atar', () {
      expect(isDayPrecisionUtc(DateTime.utc(2026, 12, 19, 13, 5)), isFalse);
      expect(isDayPrecisionUtc(DateTime(2026, 12, 19)), isFalse);
      expect(
        utcDayOf(DateTime.utc(2026, 12, 19, 23, 59, 59)),
        DateTime.utc(2026, 12, 19),
      );
      expect(isDayPrecisionUtc(utcDayOf(DateTime.now())), isTrue);
    });
  });

  test('sabitler: şema 3, 200 karakter, adults18', () {
    expect(kIntentSchemaVersion, 3);
    expect(kAssistantMaxTextChars, 200);
    expect(kAssistantAudienceAdults18, 'adults18');
  });
}
