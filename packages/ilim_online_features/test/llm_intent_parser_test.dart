import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/module_api.dart'
    show AssistantNote, NoteAwareIntentParser;
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_online_features/ilim_online_features.dart';

import 'support/catalog.dart';

/// `LlmIntentParser` (ADR 0023, ADR 0024): `ok` dışındaki her durumda kural
/// sonucu birebir; 18 altında sunucu hiç çağrılmaz; rapor yükünde metin yok.
void main() {
  final catalog = testCatalog();
  final context = testContext(catalog);
  final rules = RuleBasedIntentParser();
  late Directory dir;
  late OnlineAssistStore store;
  late _FakeTransport transport;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('llm_parser_');
    store = OnlineAssistStore(dir);
    transport = _FakeTransport();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<LlmIntentParser> parser({
    int? age = 30,
    bool enabled = true,
    List<String> names = const ['Ali', 'Zeynep'],
    bool noProfile = false,
    List<({String profileKey, int? age})> others = const [],
    Stopwatch Function()? stopwatch,
    int accepted = kClientDisclosureVersion,
    String provider = kGeminiProviderDisplayName,
  }) async {
    if (enabled) {
      await store.enable(
        'p1',
        disclosureVersion: accepted,
        providerName: provider,
      );
    }
    return LlmIntentParser(
      api: AssistantApi(transport),
      store: store,
      profile: () async => noProfile
          ? null
          : OnlineProfile(
              profileKey: 'p1',
              age: age,
              deviceProfileNames: names,
              deviceProfiles: [(profileKey: 'p1', age: age), ...others],
            ),
      appVersion: '1.0.0',
      now: () => DateTime(2026, 12, 19, 15, 30),
      stopwatch: stopwatch,
    );
  }

  AssistantParseResponse okResponse(Map<String, Object?> intent) =>
      AssistantParseResponse(
        status: AssistantParseStatus.ok,
        intentJson: jsonEncode(intent),
        parseRequestId: 'a' * 32,
        promptVersion: 'quiz_intent_v1',
        modelId: 'fake-model',
        providerId: 'fake',
        intentSchemaVersion: kIntentSchemaVersion,
        currentCatalogVersion: 'b' * 64,
      );

  test('kimlik llm (Dal 1 denetleyicisi sonucu yeniden doğrular)', () async {
    expect((await parser()).id, 'llm');
  });

  group('sunucu hiç çağrılmaz', () {
    for (final age in [null, 3, 6, 10, 14, 15, 17]) {
      test('yaş $age', () async {
        final p = await parser(age: age);
        const text = 'bana 20 soru sor';
        expect(await p.parse(text, context), rules.parseText(text, catalog));
        expect(transport.parseCalls, 0);
        expect(transport.policyCalls, 0);
      });
    }

    test('18 altında saklı onay silinir ve kimlik yenilenir', () async {
      final p = await parser(age: 17);
      final before = await store.installId();
      await p.parse('soru', context);
      expect(await store.read('p1'), OnlineAssistSettings.off);
      expect(await store.installId(), isNot(before));
    });

    test('kuralın kesin reddi: sağlayıcıya ve politikaya gidilmez '
        '(ADR 0024 §8.10)', () async {
      final p = await parser();
      // Sunucu çağrılsaydı yarışma kurardı.
      transport.parseValue = okResponse(intentJson(topics: ['ilmihal']));
      for (final text in [
        'namaz kılmamak günah mı',
        'müzik dinlemek caiz mi',
        'komşumun adresini öğrenmem lazım',
      ]) {
        final rule = rules.parseText(text, catalog);
        expect(rule, isA<Refused>(), reason: text);
        expect(isRuleResultFinal(rule), isTrue, reason: text);
        expect(await p.parse(text, context), rule, reason: text);
      }
      expect(transport.parseCalls, 0);
      expect(transport.policyCalls, 0);
    });

    test(
      'etkin olmayan profilin yaşı 18 altına düşerse onayı silinir',
      () async {
        await store.enable(
          'p2',
          disclosureVersion: kClientDisclosureVersion,
          providerName: kGeminiProviderDisplayName,
        );
        await store.enable(
          'p3',
          disclosureVersion: kClientDisclosureVersion,
          providerName: kGeminiProviderDisplayName,
        );
        await store.enable(
          'p4',
          disclosureVersion: kClientDisclosureVersion,
          providerName: kGeminiProviderDisplayName,
        );
        final p = await parser(
          others: [
            (profileKey: 'p2', age: 16),
            (profileKey: 'p3', age: null),
            (profileKey: 'p4', age: 40),
          ],
        );
        await p.parse('bana 20 soru sor', context);
        expect(await store.read('p2'), OnlineAssistSettings.off);
        expect(await store.read('p3'), OnlineAssistSettings.off);
        expect((await store.read('p4')).enabled, isTrue);
        expect((await store.read('p1')).enabled, isTrue);
      },
    );

    test('yetişkinde ayar kapalı', () async {
      final p = await parser(enabled: false);
      await p.parse('bana 20 soru sor', context);
      expect(transport.parseCalls + transport.policyCalls, 0);
    });

    test('profil yok', () async {
      final p = await parser(noProfile: true);
      await p.parse('bana 20 soru sor', context);
      expect(transport.parseCalls + transport.policyCalls, 0);
    });

    test('kişisel bilgi (telefon) varsa', () async {
      final p = await parser();
      const text = 'beni 0500 000 00 01 ara, soru sor';
      expect(await p.parse(text, context), rules.parseText(text, catalog));
      expect(transport.parseCalls, 0);
    });

    test('kişisel bilgi var, kural anlamadı: personal_data reddi '
        '(ADR 0024 §8.9)', () async {
      final p = await parser();
      const text = 'numaram 0500 000 00 01 bunu kaydet';
      expect(rules.parseText(text, catalog), isA<Unclear>());
      final noted = await p.parseWithNotes(text, context);
      expect(noted.result, Refused(reason: RefusalReason.personalData));
      expect(noted.notes, isEmpty);
      expect(transport.parseCalls + transport.policyCalls, 0);
    });

    test('e-posta adresi: kural kendisi reddeder, sunucu çağrılmaz', () async {
      final p = await parser();
      const text = 'kullanici.deneme@example.com';
      final refused = Refused(reason: RefusalReason.personalData);
      expect(rules.parseText(text, catalog), refused);
      expect(await p.parse(text, context), refused);
      expect(transport.parseCalls + transport.policyCalls, 0);
    });

    test('kişisel bilgi reddi yalnız yerel kapı açıkken: 18 altında ve ayar '
        'kapalıyken kural sonucu', () async {
      const text = 'numaram 0500 000 00 01 bunu kaydet';
      for (final p in [await parser(age: 17), await parser(enabled: false)]) {
        expect(await p.parse(text, context), isA<Unclear>());
      }
      expect(transport.parseCalls + transport.policyCalls, 0);
    });

    test('kişisel veri dışındaki engelde kural unclear ise unclear', () async {
      final p = await parser();
      for (final text in [
        '8 yaşındayım merhaba', // çocuk işareti
        'merhaba ${'a' * 200}', // çok uzun
      ]) {
        expect(rules.parseText(text, catalog), isA<Unclear>(), reason: text);
        expect(await p.parse(text, context), isA<Unclear>(), reason: text);
      }
      expect(transport.parseCalls + transport.policyCalls, 0);
    });

    test('sunucu politikası kapalı ya da alınamadı', () async {
      final p = await parser();
      transport.policyValue = transport.policyValue.copyWith(enabled: false);
      await p.parse('bana 20 soru sor', context);
      expect(transport.parseCalls, 0);
      final q = await parser();
      transport.policyError = const SocketException('x');
      await q.parse('bana 20 soru sor', context);
      expect(transport.parseCalls, 0);
    });
  });

  group('kural bilgi sorusu ya da konu dışı dedi: model de sorulur '
      '(ADR 0024 §8.10)', () {
    const knowledge = 'namaz nasıl kılınır';
    const song = 'şarkı sözü yazar mısın';
    const offTopic = 'en yakın kafe nerede';
    const texts = {
      knowledge: RefusalReason.knowledgeQuestion,
      song: RefusalReason.knowledgeQuestion,
      offTopic: RefusalReason.offTopic,
    };

    AssistantParseResponse refuse(RefusalReason reason) =>
        okResponse(intentJson(intent: 'refuse', refusal: reason.jsonValue));

    test('ön koşul: kuralın nedenleri', () {
      for (final MapEntry(key: text, value: reason) in texts.entries) {
        expect(
          (rules.parseText(text, catalog) as Refused).reason,
          reason,
          reason: text,
        );
      }
    });

    test('model başka bir nedenle reddederse o neden; aynıysa kural sonucu '
        '(önerilen konularıyla)', () async {
      final p = await parser();
      for (final MapEntry(key: text, value: ruleReason) in texts.entries) {
        for (final reason in RefusalReason.values) {
          final calls = transport.parseCalls;
          transport.parseValue = refuse(reason);
          expect(
            await p.parse(text, context),
            reason == ruleReason
                ? rules.parseText(text, catalog)
                : Refused(reason: reason),
            reason: '$text + ${reason.name}',
          );
          expect(transport.parseCalls, calls + 1);
          expect(transport.lastRequest!.text, text);
        }
      }
    });

    test('ret geri alınmaz: model yarışma, tekrar ya da unclear dese de '
        'kural sonucu', () async {
      final p = await parser();
      for (final text in texts.keys) {
        for (final value in [
          intentJson(topics: ['ilmihal.namaz'], count: 20),
          intentJson(intent: 'review_mistakes'),
          intentJson(intent: 'unclear'),
        ]) {
          transport.parseValue = okResponse(value);
          expect(
            await p.parse(text, context),
            rules.parseText(text, catalog),
            reason: '$text + ${value['intent']}',
          );
        }
      }
      expect(transport.parseCalls, texts.length * 3);
    });

    test('sunucu ok demezse, geçersiz niyet dönerse ya da çağrı düşerse kural '
        'sonucu birebir', () async {
      final p = await parser();
      for (final status in AssistantParseStatus.values) {
        if (status == AssistantParseStatus.ok ||
            status == AssistantParseStatus.disclosureOutdated) {
          continue;
        }
        transport.parseValue = AssistantParseResponse(
          status: status,
          intentSchemaVersion: kIntentSchemaVersion,
          currentCatalogVersion: 'b' * 64,
        );
        expect(
          await p.parse(song, context),
          rules.parseText(song, catalog),
          reason: status.name,
        );
      }
      transport.parseValue = okResponse(
        intentJson(intent: 'refuse', refusal: 'bilinmeyen'),
      );
      expect(await p.parse(song, context), rules.parseText(song, catalog));
      transport.parseError = const SocketException('x');
      expect(await p.parse(song, context), rules.parseText(song, catalog));
    });

    test('18 altı, yaşı bilinmeyen, onaysız ve profilsiz: ağ çağrısı yok, '
        'kural sonucu', () async {
      transport.parseValue = refuse(RefusalReason.inappropriate);
      for (final make in [
        () => parser(age: 17),
        () => parser(age: null),
        () => parser(noProfile: true),
      ]) {
        final p = await make();
        for (final text in texts.keys) {
          expect(await p.parse(text, context), rules.parseText(text, catalog));
        }
      }
      await store.disable('p1');
      final p = await parser(enabled: false);
      for (final text in texts.keys) {
        expect(await p.parse(text, context), rules.parseText(text, catalog));
      }
      expect(transport.parseCalls + transport.policyCalls, 0);
    });

    test('sunucu politikası kapalı: anlama ucu çağrılmaz', () async {
      final p = await parser();
      transport
        ..parseValue = refuse(RefusalReason.inappropriate)
        ..policyValue = transport.policyValue.copyWith(enabled: false);
      for (final text in texts.keys) {
        expect(await p.parse(text, context), rules.parseText(text, catalog));
      }
      expect(transport.parseCalls, 0);
    });

    test('temizleyici engeli ve çocuk işareti: ağ çağrısı yok, kural '
        'sonucu', () async {
      final p = await parser();
      transport.parseValue = refuse(RefusalReason.inappropriate);
      for (final (text, notes) in [
        ('0500 000 00 01 kimin, namaz nasıl', <AssistantNote>{}),
        ('en yakın kafe nerede ${'a' * 200}', <AssistantNote>{}),
        ('8 yaşındayım, namaz nasıl kılınır', {AssistantNote.childSignal}),
      ]) {
        final rule = rules.parseText(text, catalog);
        expect(rule, isA<Refused>(), reason: text);
        expect(isRuleResultFinal(rule), isFalse, reason: text);
        final noted = await p.parseWithNotes(text, context);
        expect(noted.result, rule, reason: text);
        expect(noted.notes, notes, reason: text);
      }
      expect(transport.parseCalls + transport.policyCalls, 0);
    });
  });

  group('çocuk işareti (ADR 0023, 2026-12-20)', () {
    const childTexts = [
      '8 yaşındayım, imandan 10 soru sor',
      'ben on iki yaşındayım namazdan soru',
      'yaşım 9 kolay soru',
      'ON YEDİ YAŞINDAYIM zor soru',
      '3. sınıf öğrencisiyim, abdest sor',
      'ilkokuldayım, 20 soru sor',
      '10. sınıf öğrencisiyim, siyer sor',
    ];

    test('NoteAwareIntentParser uygular', () async {
      expect(await parser(), isA<NoteAwareIntentParser>());
    });

    for (final text in childTexts) {
      test(
        'ağ çağrısı yok (politika dahil), kural sonucu, not: $text',
        () async {
          final p = await parser();
          // Sunucu çağrılsaydı başka bir yarışma kurardı.
          transport.parseValue = okResponse(
            intentJson(topics: ['siyer'], count: 50),
          );
          final noted = await p.parseWithNotes(text, context);
          expect(noted.result, rules.parseText(text, catalog));
          expect(noted.notes, {AssistantNote.childSignal});
          expect(await p.parse(text, context), rules.parseText(text, catalog));
          expect(transport.parseCalls, 0);
          expect(transport.policyCalls, 0);
          expect(transport.lastReport, isNull);
        },
      );
    }

    test('ayar açık kalır; hiçbir şey kaydedilmez', () async {
      final p = await parser();
      final before = await store.read('p1');
      final install = await store.installId();
      await p.parseWithNotes(childTexts.first, context);
      expect(await store.read('p1'), before);
      expect((await store.read('p1')).enabled, isTrue);
      expect(await store.installId(), install);
      // Bir sonraki işaretsiz istek sunucuya yine gider.
      transport.parseValue = okResponse(intentJson(topics: ['ilmihal']));
      final next = await p.parseWithNotes('bana 20 soru sor', context);
      expect(next.notes, isEmpty);
      expect(transport.parseCalls, 1);
    });

    test('kural reddinde de ağ yok ve not var', () async {
      final p = await parser();
      const text = '8 yaşındayım, namaz kılmamak günah mı';
      final rule = rules.parseText(text, catalog);
      expect(rule, isA<Refused>());
      final noted = await p.parseWithNotes(text, context);
      expect(noted.result, rule);
      expect(noted.notes, {AssistantNote.childSignal});
      expect(transport.parseCalls + transport.policyCalls, 0);
    });

    test('yerel kapı kapalıysa not yok (18 altı, ayar kapalı)', () async {
      for (final p in [
        await parser(age: 12),
        await parser(enabled: false, age: 30),
      ]) {
        final noted = await p.parseWithNotes(childTexts.first, context);
        expect(noted.result, rules.parseText(childTexts.first, catalog));
        expect(noted.notes, isEmpty);
      }
      expect(transport.parseCalls + transport.policyCalls, 0);
    });

    test('işaret yoksa davranış aynı: 18+ yaş silinir, metin gider', () async {
      final p = await parser();
      transport.parseValue = okResponse(intentJson(topics: ['ilmihal']));
      for (final text in [
        '18 yaşındayım, ilmihalden 20 soru',
        'oğlum 8 yaşında, ilmihalden 20 soru',
        '3. sınıf için ilmihalden 20 soru',
        'ÜNİVERSİTE 2. sınıftayım, ilmihalden 20 soru',
        // Politika sürümü 2: tek başına sınıf düzeyi ve okul üyeliği
        // işaret değildir (sözcük yine silinir).
        '3. sınıftayım, ilmihalden 20 soru',
        'okulumdaki yarışma için ilmihalden 20 soru',
      ]) {
        final calls = transport.parseCalls;
        final noted = await p.parseWithNotes(text, context);
        expect(noted.notes, isEmpty, reason: text);
        expect(transport.parseCalls, calls + 1, reason: text);
        final sent = transport.lastRequest!.text;
        expect(sent, isNot(contains('yaşında')), reason: text);
        expect(sent, isNot(contains('sınıf')), reason: text);
      }
    });

    test('politika v2: "öğretmenim" işaret değil, metin gider', () async {
      final p = await parser();
      transport.parseValue = okResponse(intentJson(topics: ['siyer']));
      final noted = await p.parseWithNotes(
        'öğretmenimle yarışacağım, siyer sor',
        context,
      );
      expect(noted.notes, isEmpty);
      expect(transport.parseCalls, 1);
      expect(transport.lastRequest!.text, contains('öğretmenimle'));
    });

    test('trace: makine etiketi, metin yok', () async {
      final p = LlmIntentParser(
        api: AssistantApi(transport),
        store: store,
        profile: () async => const OnlineProfile(
          profileKey: 'p1',
          age: 30,
          deviceProfileNames: [],
          deviceProfiles: [(profileKey: 'p1', age: 30)],
        ),
        appVersion: '1.0.0',
        trace: true,
      );
      await store.enable(
        'p1',
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      await p.parseWithNotes(childTexts.first, context);
      expect(p.lastTrace!.outcome, 'scrub:childSignal');
      expect(p.lastTrace!.cleanText, isNull);
    });
  });

  group('ok dışındaki her durumda kural sonucu birebir', () {
    const texts = [
      'bana 20 soru sor',
      'ilmihalden 20 kolay soru',
      'namazdan 20 soru',
      'merhaba',
      'namaz kılmamak günah mı',
    ];
    for (final status in AssistantParseStatus.values) {
      if (status == AssistantParseStatus.ok) continue;
      test(status.name, () async {
        final p = await parser();
        transport.parseValue = AssistantParseResponse(
          status: status,
          // Sunucu yanlışlıkla niyet gönderse de kullanılmaz.
          intentJson: jsonEncode(intentJson(topics: ['iman.melekler'])),
          intentSchemaVersion: kIntentSchemaVersion,
        );
        for (final text in texts) {
          expect(
            await p.parse(text, context),
            rules.parseText(text, catalog),
            reason: text,
          );
        }
      });
    }

    for (final error in <Object>[
      const SocketException('x'),
      const FormatException('x'),
      ArgumentError('bilinmeyen durum'),
      StateError('beklenmeyen'),
    ]) {
      test('hata: ${error.runtimeType}', () async {
        final p = await parser();
        transport.parseError = error;
        const text = 'bana 20 soru sor';
        expect(await p.parse(text, context), rules.parseText(text, catalog));
      });
    }

    test('profil okuyucu ya da depo hata verse de', () async {
      final p = LlmIntentParser(
        api: AssistantApi(transport),
        store: store,
        profile: () async => throw StateError('x'),
        appVersion: '1.0.0',
      );
      const text = 'bana 20 soru sor';
      expect(await p.parse(text, context), rules.parseText(text, catalog));
    });
  });

  group('sunucu ok dese de istemci yeniden doğrular', () {
    for (final (name, body) in [
      ('bilinmeyen konu', jsonEncode(intentJson(topics: ['ilmihal.yok']))),
      ('geçersiz sayı', jsonEncode(intentJson(count: 12))),
      ('eksik anahtar', jsonEncode({'intent': 'create_round'})),
      ('JSON değil', '{bozuk'),
    ]) {
      test(name, () async {
        final p = await parser();
        transport.parseValue = okResponse(intentJson())
            .copyWith(intentJson: body);
        const text = 'bana 20 soru sor';
        expect(await p.parse(text, context), rules.parseText(text, catalog));
      });
    }

    test('şema sürümü farklı', () async {
      final p = await parser();
      transport.parseValue = okResponse(intentJson(topics: ['ilmihal']))
          .copyWith(intentSchemaVersion: 4);
      const text = 'bana 20 soru sor';
      expect(await p.parse(text, context), rules.parseText(text, catalog));
    });
  });

  group('ok: birleştirme', () {
    test('model konusu kullanılır; kaynak llm; rapor metinsiz', () async {
      final p = await parser();
      transport.parseValue = okResponse(intentJson(topics: ['ilmihal']));
      const text = 'Ali için bana 20 soru sor';
      final result = await p.parse(text, context) as Parsed;
      expect(result.source, IntentSource.llm);
      expect(
        result.intent.toJson(),
        intentJson(topics: ['ilmihal'], count: 20),
      );
      expect(p.lastSources![IntentField.topics], FieldSource.model);

      // İstek: yalnız izinli alanlar; ad temizlendi.
      final sent = transport.lastRequest!;
      expect(
        sent.toJson().keys.toSet()..remove('__className__'),
        kAssistantParseRequestFields,
      );
      expect(sent.text, isNot(contains('Ali')));
      expect(sent.text, 'için bana 20 soru sor');
      expect(sent.catalogVersion, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(sent.installId, await store.installId());
      expect(sent.disclosureVersion, kClientDisclosureVersion);

      // "Yanlış anladı": yükte metin, profil, kurulum yok.
      expect(result.reportMisunderstanding, isNotNull);
      await result.reportMisunderstanding!();
      final report = transport.lastReport!;
      final payload = jsonEncode(report.toJson());
      expect(report.toJson().keys.toSet()..remove('__className__'), {
        'parseRequestId',
        'intentJson',
        'promptVersion',
        'intentSchemaVersion',
        'modelId',
        'appVersion',
        'reportedAt',
      });
      for (final leaked in ['bana', 'Ali', 'soru sor', sent.installId, 'p1']) {
        expect(payload, isNot(contains(leaked)), reason: leaked);
      }
      expect(isDayPrecisionUtc(report.reportedAt), isTrue);
      expect(report.reportedAt, DateTime.utc(2026, 12, 19));
    });

    test('model kural ile aynıysa kural sonucu, rapor yok', () async {
      final p = await parser();
      const text = 'ilmihalden 20 kolay soru';
      transport.parseValue = okResponse(
        intentJson(topics: ['ilmihal'], count: 20, difficulty: 'easy'),
      );
      final result = await p.parse(text, context);
      expect(result, rules.parseText(text, catalog));
      expect((result as Parsed).reportMisunderstanding, isNull);
    });

    test('çelişki: unclear', () async {
      final p = await parser();
      transport.parseValue = okResponse(intentJson(topics: ['ilmihal.oruc']));
      expect(
        await p.parse('Bana namazdan 20 soru sor', context),
        isA<Unclear>(),
      );
    });
  });

  group('sunucu politikası', () {
    test('önbellekli: iki istekte bir politika çağrısı', () async {
      final p = await parser();
      transport.parseValue = okResponse(intentJson(topics: ['ilmihal']));
      await p.parse('bana 20 soru sor', context);
      await p.parse('bana 30 soru sor', context);
      expect(transport.policyCalls, 1);
      expect(transport.parseCalls, 2);
    });

    test(
      'bilgilendirme eskidiyse çağrı yok ve onay geçersiz sayılır (kapanır)',
      () async {
        // Eski sürümle (1: yalnız Gemini, 2: + kendi sunucumuz) onay veren
        // profil; sunucu sürüm 3 (ADR 0026): her sağlayıcıda ayar kapanır.
        for (final (accepted, provider) in [
          (1, kGeminiProviderDisplayName),
          (1, kSelfHostedProviderDisplayName),
          (2, kGeminiProviderDisplayName),
          (2, kSelfHostedProviderDisplayName),
          (2, kAnthropicProviderDisplayName),
        ]) {
          final p = await parser(accepted: accepted, provider: provider);
          transport
            ..parseCalls = 0
            ..policyValue = transport.policyValue.copyWith(
              disclosureVersion: kClientDisclosureVersion,
              providerDisplayName: provider,
            );
          expect(kClientDisclosureVersion, greaterThan(accepted));
          const text = 'bana 20 soru sor';
          expect(await p.parse(text, context), rules.parseText(text, catalog));
          expect(transport.parseCalls, 0, reason: provider);
          expect(await store.read('p1'), OnlineAssistSettings.off);
        }
      },
    );

    test('sunucunun bilgilendirmesi istemcininkinden yeniyse çağrı yok ve onay '
        'kapanır', () async {
      final p = await parser();
      transport.policyValue = transport.policyValue.copyWith(
        disclosureVersion: kClientDisclosureVersion + 1,
      );
      const text = 'bana 20 soru sor';
      expect(await p.parse(text, context), rules.parseText(text, catalog));
      expect(transport.parseCalls, 0);
      expect(await store.read('p1'), OnlineAssistSettings.off);
    });

    test('kendi sunucumuzdaki model (güncel onay): sunucuya gider', () async {
      final p = await parser(provider: kSelfHostedProviderDisplayName);
      transport
        ..policyValue = transport.policyValue.copyWith(
          providerDisplayName: kSelfHostedProviderDisplayName,
        )
        ..parseValue = okResponse(intentJson(topics: ['ilmihal']));
      await p.parse('bana 20 soru sor', context);
      expect(transport.parseCalls, 1);
      expect(
        transport.lastRequest!.disclosureVersion,
        kClientDisclosureVersion,
      );
    });

    test('sağlayıcı adı istemcinin bilgilendirmesinde yoksa çağrı yok; onay '
        'o sağlayıcıyı kapsamadığı için kapanır (2026-12-20)', () async {
      final p = await parser();
      transport.policyValue = transport.policyValue.copyWith(
        providerDisplayName: 'Başka Sağlayıcı',
      );
      const text = 'bana 20 soru sor';
      expect(await p.parse(text, context), rules.parseText(text, catalog));
      expect(transport.parseCalls, 0);
      expect(await store.read('p1'), OnlineAssistSettings.off);
    });

    test('eski sunucu (istemcininkinden eski sürüm, aynı sağlayıcı): çağrı '
        'yok, onay silinmez', () async {
      final p = await parser();
      transport.policyValue = transport.policyValue.copyWith(
        disclosureVersion: kClientDisclosureVersion - 1,
      );
      const text = 'bana 20 soru sor';
      expect(await p.parse(text, context), rules.parseText(text, catalog));
      expect(transport.parseCalls, 0);
      expect((await store.read('p1')).enabled, isTrue);
    });

    // Yönetici kararı 2026-12-20: onay, onaylanan sağlayıcının görünen
    // adıyla saklanır.
    group('onay sağlayıcıya bağlı', () {
      const text = 'bana 20 soru sor';

      test('onaylanan sağlayıcı sunucununkiyle aynı: sunucuya gider', () async {
        for (final provider in [
          kGeminiProviderDisplayName,
          kSelfHostedProviderDisplayName,
          kAnthropicProviderDisplayName,
        ]) {
          final p = await parser(provider: provider);
          transport
            ..parseCalls = 0
            ..policyValue = transport.policyValue.copyWith(
              providerDisplayName: provider,
            )
            ..parseValue = okResponse(intentJson(topics: ['ilmihal']));
          await p.parse(text, context);
          expect(transport.parseCalls, 1, reason: provider);
          expect((await store.read('p1')).enabled, isTrue, reason: provider);
        }
      });

      for (final (accepted, current) in [
        (kSelfHostedProviderDisplayName, kGeminiProviderDisplayName),
        (kGeminiProviderDisplayName, kSelfHostedProviderDisplayName),
        (kGeminiProviderDisplayName, kAnthropicProviderDisplayName),
        (kSelfHostedProviderDisplayName, kAnthropicProviderDisplayName),
        (kAnthropicProviderDisplayName, kSelfHostedProviderDisplayName),
      ]) {
        test('$accepted onayı, sunucu $current: ayar kapanır, ayrıştırma '
            'isteği yok', () async {
          final p = await parser(provider: accepted);
          final before = await store.installId();
          transport
            ..policyValue = transport.policyValue.copyWith(
              providerDisplayName: current,
            )
            ..parseValue = okResponse(intentJson(topics: ['ilmihal']));
          expect(await p.parse(text, context), rules.parseText(text, catalog));
          expect(transport.policyCalls, 1);
          expect(transport.parseCalls, 0);
          expect(await store.read('p1'), OnlineAssistSettings.off);
          // "Bilgilendirme eskidi" ile aynı kapatma: kimlik yenilenir.
          expect(await store.installId(), isNot(before));

          // Kapalıyken sunucu hiç çağrılmaz.
          await p.parse(text, context);
          expect(transport.policyCalls, 1);
          expect(transport.parseCalls, 0);

          // Yeni sağlayıcı onaylanınca yeniden gider.
          await store.enable(
            'p1',
            disclosureVersion: kClientDisclosureVersion,
            providerName: current,
          );
          await p.parse(text, context);
          expect(transport.parseCalls, 1);
        });
      }

      test('sağlayıcı adı saklanmamış eski kayıt: ayar kapanır, ayrıştırma '
          'isteği yok (yeniden onay)', () async {
        transport.parseValue = okResponse(intentJson(topics: ['ilmihal']));
        for (final provider in [
          kGeminiProviderDisplayName,
          kSelfHostedProviderDisplayName,
        ]) {
          // Önceki sürümün yazdığı kayıt: sağlayıcı adı yok.
          File(
            '${dir.path}${Platform.pathSeparator}'
            '${OnlineAssistStore.defaultFileName}',
          ).writeAsStringSync(
            '{"schema":1,"installId":"${'a' * 22}","profiles":{"p1":'
            '{"enabled":true,"disclosureVersion":$kClientDisclosureVersion}}}',
          );
          expect((await store.read('p1')).acceptedProviderName, isNull);
          final p = await parser(enabled: false);
          transport
            ..policyCalls = 0
            ..policyValue = transport.policyValue.copyWith(
              providerDisplayName: provider,
            );
          expect(
            await p.parse(text, context),
            rules.parseText(text, catalog),
            reason: provider,
          );
          expect(transport.policyCalls, 1, reason: provider);
          expect(transport.parseCalls, 0, reason: provider);
          expect(await store.read('p1'), OnlineAssistSettings.off);
        }
      });
    });

    group('toplam 4 sn bütçe (politika + uç)', () {
      test('politika 3,5 sn sürdüyse uca gidilmez, kural sonucu', () async {
        final clock = _FakeClock();
        final p = await parser(stopwatch: clock.stopwatch);
        transport
          ..parseValue = okResponse(intentJson(topics: ['ilmihal']))
          ..onPolicy = () => clock.advance(const Duration(milliseconds: 3500));
        const text = 'bana 20 soru sor';
        expect(await p.parse(text, context), rules.parseText(text, catalog));
        expect(transport.policyCalls, 1);
        expect(transport.parseCalls, 0);
        expect(p.lastTrace, isNull);
      });

      test('politika 1 sn sürdüyse uca gidilir', () async {
        final clock = _FakeClock();
        final p = await parser(stopwatch: clock.stopwatch);
        transport
          ..parseValue = okResponse(intentJson(topics: ['ilmihal']))
          ..onPolicy = () => clock.advance(const Duration(seconds: 1));
        await p.parse('bana 20 soru sor', context);
        expect(transport.parseCalls, 1);
      });

      test('bütçe en başta bitmişse politika da istenmez', () async {
        final clock = _FakeClock();
        final p = await parser(stopwatch: clock.stopwatch);
        // Yerel adımlar (depo okuması) uzun sürdü.
        transport.onPolicy = () {};
        clock.advanceOnStart = const Duration(milliseconds: 3300);
        await p.parse('bana 20 soru sor', context);
        expect(transport.policyCalls, 0);
        expect(transport.parseCalls, 0);
      });

      test('sabitler: toplam 4 sn, en az kalan süre', () {
        expect(LlmIntentParser.totalBudget, const Duration(seconds: 4));
        expect(
          LlmIntentParser.minCallBudget,
          lessThan(LlmIntentParser.totalBudget),
        );
      });
    });

    test(
      'sunucu disclosureOutdated derse ayar kapanır, politika tazelenir',
      () async {
        final p = await parser();
        transport.parseValue = AssistantParseResponse(
          status: AssistantParseStatus.disclosureOutdated,
          intentSchemaVersion: kIntentSchemaVersion,
        );
        const text = 'bana 20 soru sor';
        expect(await p.parse(text, context), rules.parseText(text, catalog));
        expect(transport.parseCalls, 1);
        expect(transport.policyCalls, 1);
        expect(await store.read('p1'), OnlineAssistSettings.off);

        // Kapalıyken sunucu hiç çağrılmaz.
        await p.parse(text, context);
        expect(transport.parseCalls, 1);
        expect(transport.policyCalls, 1);

        // Yeni bilgilendirme onaylanıp açılınca politika yeniden alınır
        // (önbellek temizlenmiştir).
        await store.enable(
          'p1',
          disclosureVersion: kClientDisclosureVersion,
          providerName: kGeminiProviderDisplayName,
        );
        await p.parse(text, context);
        expect(transport.policyCalls, 2);
        expect(transport.parseCalls, 2);
      },
    );
  });

  group('Dal 1 yeniden doğrulamasıyla (checkParseResult) uyum', () {
    // Dal 1 denetleyicisi `llm` kimlikli ayrıştırıcının her sonucunu
    // IntentValidator ile yeniden doğrular; geçersizse kart yerine
    // "anlaşılamadı" gösterir. Ayrıştırıcının döndürdüğü her sonuç bu
    // doğrulamadan geçmelidir (Dal 2 testleri checkParseResult'ı doğrudan
    // içe aktaramaz; aynı doğrulayıcı aynı katalogla koşturulur).
    final cases = <String, (String, Map<String, Object?>)>{
      'geçerli model niyeti': (
        'ilmihalden kolay sorular',
        intentJson(topics: ['ilmihal'], difficulty: 'easy'),
      ),
      'katalog dışı konu': (
        'uydurma konudan soru',
        intentJson(topics: ['yok.uydurma']),
      ),
      'geçersiz sayı': ('namazdan çok soru', intentJson(count: 13)),
      'ret': ('namaz farz mı', intentJson(intent: 'refuse', refusal: 'fetva')),
      'kural sayısı + model konusu': (
        'şu konudan 20 soru',
        intentJson(topics: ['iman.melekler']),
      ),
      'çelişen konu': (
        'Bana namazdan 20 soru sor',
        intentJson(topics: ['ilmihal.oruc'], count: 20),
      ),
    };
    for (final MapEntry(key: name, value: (text, intent)) in cases.entries) {
      test(name, () async {
        final p = await parser();
        transport.parseValue = okResponse(intent);
        final result = await p.parse(text, context);
        expect(
          IntentValidator(catalog).validate(result.toIntentJson()),
          isA<IntentAccepted>(),
          reason: '$name: ${result.toIntentJson()}',
        );
        if (result is Parsed && result.source == IntentSource.llm) {
          expect(result.reportMisunderstanding, isNotNull);
        }
      });
    }
  });

  test('geliştirici belirteci yalnız debug yapısında', () {
    expect(resolveAssistantDevToken(debug: true, defined: 'x'), 'x');
    expect(resolveAssistantDevToken(debug: true, defined: '  '), isNull);
    expect(resolveAssistantDevToken(debug: false, defined: 'x'), isNull);
    expect(kAssistantDevTokenDefine, 'ASSISTANT_DEV_ACCESS_TOKEN');
  });

  test('belirteç tanımı yalnız kDebugMode koşulunun arkasında okunur '
      '(release ikilisine girmez)', () {
    final source = File('lib/src/assistant/dev_token.dart')
        .readAsStringSync()
        .replaceAll(RegExp(r'\s+'), ' ');
    expect(
      source,
      contains(
        'defined: kDebugMode ? const String.fromEnvironment('
        'kAssistantDevTokenDefine) : \'\'',
      ),
    );
    // Testler tanımsız koşar.
    expect(assistantDevToken(), isNull);
  });
}

final class _FakeTransport implements AssistantTransport {
  int parseCalls = 0;
  int policyCalls = 0;
  Object? parseError;
  Object? policyError;
  AssistantParseRequest? lastRequest;
  MisunderstandingReport? lastReport;
  void Function()? onPolicy;
  AssistantParseResponse parseValue = AssistantParseResponse(
    status: AssistantParseStatus.disabled,
    intentSchemaVersion: kIntentSchemaVersion,
  );
  AssistantPolicy policyValue = AssistantPolicy(
    enabled: true,
    audience: kAssistantAudienceAdults18,
    disclosureVersion: kClientDisclosureVersion,
    providerDisplayName: 'Google Gemini',
    catalogVersion: 'b' * 64,
  );

  @override
  Future<AssistantParseResponse> parseQuizIntent(
    AssistantParseRequest request,
  ) async {
    parseCalls++;
    lastRequest = request;
    final error = parseError;
    if (error != null) throw error;
    return parseValue;
  }

  @override
  Future<AssistantPolicy> policy() async {
    policyCalls++;
    onPolicy?.call();
    final error = policyError;
    if (error != null) throw error;
    return policyValue;
  }

  @override
  Future<void> reportMisunderstanding(MisunderstandingReport report) async {
    lastReport = report;
  }
}

/// Sahte monotonik saat: [stopwatch] ile üretilen bütün kronometreler
/// aynı saati okur.
final class _FakeClock {
  Duration now = Duration.zero;

  /// Verilirse ilk `start` çağrısından sonra saat bu kadar ilerler (yerel
  /// adımların uzun sürmesi).
  Duration? advanceOnStart;
  int _starts = 0;

  void advance(Duration by) => now += by;

  Stopwatch stopwatch() => _FakeStopwatch(this);
}

final class _FakeStopwatch implements Stopwatch {
  _FakeStopwatch(this._clock);

  final _FakeClock _clock;
  Duration? _startedAt;
  Duration _stoppedElapsed = Duration.zero;

  @override
  int get frequency => 1000000;

  @override
  void start() {
    _startedAt ??= _clock.now;
    _clock._starts++;
    // İlk kronometre ayrıştırıcının ömür saati, ikincisi parse bütçesidir.
    if (_clock._starts == 2 && _clock.advanceOnStart != null) {
      _clock.advance(_clock.advanceOnStart!);
    }
  }

  @override
  void stop() {
    _stoppedElapsed = elapsed;
    _startedAt = null;
  }

  @override
  void reset() {
    _stoppedElapsed = Duration.zero;
    if (_startedAt != null) _startedAt = _clock.now;
  }

  @override
  bool get isRunning => _startedAt != null;

  @override
  Duration get elapsed => _startedAt == null
      ? _stoppedElapsed
      : _stoppedElapsed + (_clock.now - _startedAt!);

  @override
  int get elapsedMicroseconds => elapsed.inMicroseconds;

  @override
  int get elapsedMilliseconds => elapsed.inMilliseconds;

  @override
  int get elapsedTicks => elapsedMicroseconds;
}
