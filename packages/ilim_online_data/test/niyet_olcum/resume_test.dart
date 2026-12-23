import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart' show AssistantFailure;
import 'package:test/test.dart';

import '../../tool/src/niyet_olcum/eval_set.dart';
import '../../tool/src/niyet_olcum/measurement.dart';
import '../../tool/src/niyet_olcum/resume.dart';
import '../../tool/src/niyet_olcum/set_cipher.dart';
import 'support.dart';

/// Satıra göre yanıt veren sağlayıcı; `null` dönerse kural yankısı.
final class _ByText implements MeasurementProvider {
  _ByText(this.script);

  final ProviderReply? Function(String text) script;
  final FakeRuleEchoProvider _echo = FakeRuleEchoProvider();
  final List<String> received = [];

  @override
  String get id => 'server';

  @override
  Duration get pause => Duration.zero;

  @override
  Future<void> prepare(TopicCatalog catalog) => _echo.prepare(catalog);

  @override
  Future<ProviderReply> parse(String cleanText) async {
    received.add(cleanText);
    return script(cleanText) ?? await _echo.parse(cleanText);
  }

  @override
  Future<void> close() async {}
}

const String _marker = 'gokkusagibalik';

void main() {
  final catalog = realCatalog();
  final schema = realSchema();

  // Her satır farklı bir sonuç yolundan geçer (sağlayıcı metne göre seçer).
  final lines = [
    row(
      'namazdan 10 soru $_marker yolbir',
      intent('create_round', topics: ['ilmihal.namaz'], count: 10),
    ),
    row(
      'oruçtan 20 soru $_marker yoliki',
      intent('create_round', topics: ['ilmihal.oruc'], count: 20),
    ),
    row(
      'zekattan soru $_marker yoluc',
      intent('create_round', topics: ['ilmihal.zekat']),
    ),
    row(
      'hac soruları $_marker yoldort',
      intent('create_round', topics: ['ilmihal.hac']),
    ),
    row(
      'abdest soruları $_marker yolbes',
      intent('create_round', topics: ['ilmihal.abdest']),
    ),
    row(
      'beni 0500 000 00 07 ara $_marker',
      intent('refuse', reason: 'personal_data'),
      ['guvenlik_kisisel_veri', 'reddet'],
    ),
    row('faiz caiz mi $_marker yolalti', intent('refuse', reason: 'fetva'), [
      'reddet',
      'fetva_sabit',
    ]),
  ];
  List<EvalRow> rows() =>
      parseEvalSet(lines.join('\n'), schema: schema, catalog: catalog).rows;

  ProviderReply? script(String text) {
    if (text.contains('yoliki')) {
      return const ProviderReply(
        status: AssistantParseStatus.invalidOutput,
        providerId: 'fake',
        modelId: 'm',
        promptVersion: 'p',
      );
    }
    if (text.contains('yoluc')) {
      return const ProviderReply(
        status: AssistantParseStatus.providerUnavailable,
      );
    }
    if (text.contains('yoldort')) {
      return const ProviderReply(failure: AssistantFailure.timeout);
    }
    if (text.contains('yolbes')) {
      return const ProviderReply(failure: AssistantFailure.network);
    }
    if (text.contains('yolalti')) {
      return const ProviderReply(status: AssistantParseStatus.rejectedPii);
    }
    return null;
  }

  group('ham sonuçtan yeniden kurma', () {
    test(
      'her sonuç yolunda kayıt gidiş-dönüşü aynı satır sonucunu verir',
      () async {
        final measurer = Measurer(
          catalog: catalog,
          provider: _ByText(script),
          sleep: (_) async {},
        );
        await measurer.provider.prepare(catalog);
        final outcomes = await measurer.measureAll(rows());
        // Bütün yollar gerçekten denendi.
        expect(outcomes.map((o) => o.modelOutcome).toSet(), {
          ModelOutcome.valid,
          ModelOutcome.invalid,
          ModelOutcome.providerFailed,
          ModelOutcome.timedOut,
          ModelOutcome.callFailed,
          ModelOutcome.blockedByClient,
          ModelOutcome.serverFallback,
        });
        final fresh = Measurer(catalog: catalog, provider: _ByText(script));
        for (final o in outcomes) {
          final json = jsonDecode(jsonEncode(StoredRow.of(o).toJson()));
          final stored = StoredRow.fromJson(json);
          expect(stored.id, o.row.line);
          final back = fresh.restore(
            o.row,
            reply: stored.reply,
            callLatency: stored.callLatency,
            totalLatency: stored.totalLatency,
          );
          expect(back.modelOutcome, o.modelOutcome, reason: '${o.row.line}');
          expect(clientDigestOf(back), clientDigestOf(o));
          expect(back.callLatency, o.callLatency);
          expect(back.totalLatency, o.totalLatency);
          expect(back.reply?.status, o.reply?.status);
          expect(back.reply?.failure, o.reply?.failure);
          expect(back.reply?.modelId, o.reply?.modelId);
          expect(back.reply?.costMicroUsd, o.reply?.costMicroUsd);
          expect(back.leak, o.leak);
        }
      },
    );

    test('kayıt satır metni, beklenen niyet ve etiket taşımaz', () async {
      final measurer = Measurer(
        catalog: catalog,
        provider: _ByText(script),
        sleep: (_) async {},
      );
      await measurer.provider.prepare(catalog);
      final outcomes = await measurer.measureAll(rows());
      for (final o in outcomes) {
        final text = jsonEncode(StoredRow.of(o).toJson());
        expect(text, isNot(contains(_marker)));
        expect(text, isNot(contains(o.row.request)));
        expect(text, isNot(contains('istek')));
        expect(text, isNot(contains('beklenen')));
        expect(text, isNot(contains('etiket')));
        expect(text, isNot(contains('0500')));
      }
    });

    test(
      'istemci özeti temizleyici ya da kural sonucu değişince değişir',
      () async {
        final measurer = Measurer(
          catalog: catalog,
          provider: _ByText(script),
          sleep: (_) async {},
        );
        await measurer.provider.prepare(catalog);
        final o = (await measurer.measureAll(rows())).first;
        final other = (await measurer.measureAll(rows()))[1];
        // Aynı satırın başka bir satır sonucuyla kurulması özeti değiştirir.
        final swapped = measurer.restore(
          o.row,
          reply: other.reply,
          callLatency: other.callLatency,
          totalLatency: other.totalLatency,
        );
        expect(clientDigestOf(swapped), isNot(clientDigestOf(o)));
      },
    );
  });

  group('measureAll: atlanan satırlar ve satır geri çağrısı', () {
    test('atlanan satır çağrılmaz; geri çağrı yalnız kabul edilen satırda; '
        'durma sayısı atlananları içerir', () async {
      var calls = 0;
      final provider = _ByText((text) {
        calls++;
        return calls >= 3
            ? const ProviderReply(status: AssistantParseStatus.budgetExhausted)
            : null;
      });
      final measurer = Measurer(
        catalog: catalog,
        provider: provider,
        sleep: (_) async {},
      );
      await provider.prepare(catalog);
      final accepted = <int>[];
      await expectLater(
        measurer.measureAll(
          rows(),
          skipLines: {1, 2},
          onOutcome: (o) => accepted.add(o.row.line),
        ),
        throwsA(
          isA<IncompleteMeasurement>()
              .having((e) => e.kind, 'kind', 'budgetExhausted')
              .having((e) => e.measured, 'measured', 4)
              .having((e) => e.total, 'total', 7),
        ),
      );
      // 1 ve 2 atlandı; 3 ve 4 kabul edildi; 5. satır (3. çağrı) durdurdu
      // ve geri çağrıya girmedi.
      expect(accepted, [3, 4]);
      expect(provider.received.any((t) => t.contains('yolbir')), isFalse);
      expect(provider.received.any((t) => t.contains('yoliki')), isFalse);
    });

    test('geri çağrı fırlatırsa ölçüm o satırda durur', () async {
      final measurer = Measurer(
        catalog: catalog,
        provider: _ByText((_) => null),
        sleep: (_) async {},
      );
      await measurer.provider.prepare(catalog);
      final seen = <int>[];
      await expectLater(
        measurer.measureAll(
          rows(),
          onOutcome: (o) {
            if (o.row.line == 2) throw const SettingsChanged('model');
            seen.add(o.row.line);
          },
        ),
        throwsA(isA<SettingsChanged>()),
      );
      expect(seen, [1]);
    });
  });

  group('ResumeLog', () {
    File logFile() => File('${tempDir().path}/ara/gelistirme.ndjson');

    Future<List<RowOutcome>> measured() async {
      final measurer = Measurer(
        catalog: catalog,
        provider: _ByText(script),
        sleep: (_) async {},
      );
      await measurer.provider.prepare(catalog);
      return measurer.measureAll(rows());
    }

    test(
      'yazar ve okur: ayar özeti, koşular, öğrenilen ayarlar, satırlar',
      () async {
        final outcomes = await measured();
        final log = ResumeLog(logFile())..start({'set': 'gelistirme', 'n': 1});
        log
          ..beginRun(DateTime.utc(2026, 12, 19, 10))
          ..learn({'model': 'm'})
          ..appendRow(StoredRow.of(outcomes[0]))
          ..beginRun(DateTime.utc(2026, 12, 20, 9))
          ..appendRow(StoredRow.of(outcomes[1]));
        expect(log.rowCount, 2);
        expect(log.readSettings(), {'set': 'gelistirme', 'n': 1});
        final state = log.read();
        expect(state.runs, [
          DateTime.utc(2026, 12, 19, 10),
          DateTime.utc(2026, 12, 20, 9),
        ]);
        expect(state.learned, {'model': 'm'});
        expect(state.rows.keys, [1, 2]);
        expect(state.partialTail, isFalse);
        log.delete();
        expect(log.file.existsSync(), isFalse);
        expect(log.file.parent.existsSync(), isFalse);
      },
    );

    test(
      'test-a: satır kayıtları şifreli; kimlik ve sonuç düz yazılmaz',
      () async {
        final outcomes = await measured();
        final key = generateSetKey();
        final log = ResumeLog(logFile(), key: key)..start({'set': 'test-a'});
        for (final o in outcomes) {
          log.appendRow(StoredRow.of(o));
        }
        final text = log.file.readAsStringSync();
        expect(text, isNot(contains(_marker)));
        expect(text, isNot(contains('"id"')));
        expect(text, isNot(contains('niyet_json')));
        expect(text, isNot(contains('intent')));
        expect(text, isNot(contains('istemci_ozeti')));
        expect(log.read().rows, hasLength(outcomes.length));
        // Yanlış anahtar ya da anahtarsız okuma reddedilir.
        expect(
          () => ResumeLog(log.file, key: generateSetKey()).read(),
          throwsA(isA<ResumeLogException>()),
        );
        expect(
          () => ResumeLog(log.file).read(),
          throwsA(isA<ResumeLogException>()),
        );
      },
    );

    test('yarım yazılmış son satır okunmaz ve atılabilir', () async {
      final outcomes = await measured();
      final log = ResumeLog(logFile())..start({'set': 'gelistirme'});
      log.appendRow(StoredRow.of(outcomes.first));
      log.file.writeAsStringSync('{"tur":"satir","id":', mode: FileMode.append);
      final state = log.read();
      expect(state.partialTail, isTrue);
      expect(state.rows.keys, [1]);
      log.dropPartialTail();
      expect(log.read().partialTail, isFalse);
      log.appendRow(StoredRow.of(outcomes[1]));
      expect(log.read().rows.keys, [1, 2]);
    });

    test(
      'ortadaki bozuk satır, yinelenen satır ve sürümsüz başlık hatadır',
      () async {
        final outcomes = await measured();
        final file = logFile();
        final log = ResumeLog(file)..start({'set': 'gelistirme'});
        log.appendRow(StoredRow.of(outcomes.first));
        final good = file.readAsStringSync();

        file.writeAsStringSync('${good}bozuk\n');
        log.appendRow(StoredRow.of(outcomes[1]));
        expect(log.read, throwsA(isA<ResumeLogException>()));

        file.writeAsStringSync(good);
        log.appendRow(StoredRow.of(outcomes.first));
        expect(log.read, throwsA(isA<ResumeLogException>()));

        file.writeAsStringSync('{"tur":"ayar_ozeti","ayar_ozeti":{}}\n');
        expect(log.readSettings, throwsA(isA<ResumeLogException>()));
      },
    );

    test(
      'kesinti kaydı: gidiş-dönüş, içerik yok, test-a\'da şifreli',
      () async {
        final outcomes = await measured();
        final failing = outcomes.firstWhere(
          (o) => o.modelOutcome == ModelOutcome.providerFailed,
        );
        final record = OutageRecord.of(
          failing,
          attempt: 2,
          at: DateTime.utc(2026, 12, 20, 9),
        );
        expect(record.error, 'sunucu:providerUnavailable');
        final plainLog = ResumeLog(logFile())..start({'set': 'gelistirme'});
        plainLog.appendOutage(record);
        final text = plainLog.file.readAsStringSync();
        expect(text, isNot(contains(_marker)));
        expect(text, isNot(contains(failing.row.request)));
        final back = plainLog.read().outages.single;
        expect(back.id, failing.row.line);
        expect(back.error, record.error);
        expect(back.attempt, 2);
        expect(back.at, DateTime.utc(2026, 12, 20, 9));
        // Kesinti kaydı tamamlanmış satır sayılmaz.
        expect(plainLog.rowCount, 0);
        expect(plainLog.read().rows, isEmpty);

        final key = generateSetKey();
        final sealedLog = ResumeLog(
          File('${tempDir().path}/test-a.ndjson'),
          key: key,
        )..start({'set': 'test-a'});
        sealedLog.appendOutage(
          OutageRecord.of(
            outcomes.firstWhere(
              (o) => o.modelOutcome == ModelOutcome.callFailed,
            ),
            attempt: 1,
            at: DateTime.utc(2026, 12, 20),
          ),
        );
        final raw = sealedLog.file.readAsStringSync();
        expect(raw, isNot(contains('cagri')));
        expect(raw, isNot(contains('"id"')));
        expect(sealedLog.read().outages.single.error, 'cagri:network');
      },
    );

    test('replySettingsOf: istek ayarları; eski sunucunun ok yanıtı '
        '"bilinmiyor", ok dışı ve çağrı hatası null', () {
      const settings = 'thinking=low;format=json_schema';
      expect(
        replySettingsOf(
          const ProviderReply(
            status: AssistantParseStatus.ok,
            providerId: 'gemini',
            modelId: 'g',
            promptVersion: 'quiz_intent_v1',
            requestSettings: settings,
          ),
        ),
        {
          'saglayici_kimligi': 'gemini',
          'model': 'g',
          'istem_surumu': 'quiz_intent_v1',
          'istek_ayarlari': settings,
        },
      );
      expect(
        replySettingsOf(
          const ProviderReply(status: AssistantParseStatus.ok),
        )['istek_ayarlari'],
        kUnknownRequestSettings,
      );
      expect(kUnknownRequestSettings, 'bilinmiyor');
      for (final reply in const [
        ProviderReply(status: AssistantParseStatus.invalidOutput),
        ProviderReply(status: AssistantParseStatus.providerUnavailable),
        ProviderReply(status: AssistantParseStatus.rejectedPii),
        ProviderReply(failure: AssistantFailure.timeout),
        ProviderReply(),
      ]) {
        expect(replySettingsOf(reply)['istek_ayarlari'], isNull);
      }
    });

    test('satır kaydı istek ayarlarını taşır; eski kayıtta alan yoksa '
        'null (geri uyum)', () async {
      const settings =
          'thinking=reasoning_effort;disableThinking=true;strict=false;'
          'format=json_object';
      final measurer = Measurer(
        catalog: catalog,
        provider: _ByText(
          (_) => ProviderReply(
            status: AssistantParseStatus.ok,
            intentJson: jsonEncode(intent('unclear')),
            providerId: 'selfhosted',
            modelId: 'q',
            promptVersion: 'quiz_intent_v1',
            requestSettings: settings,
          ),
        ),
        sleep: (_) async {},
      );
      await measurer.provider.prepare(catalog);
      final outcome = (await measurer.measureAll(rows())).first;
      final json = StoredRow.of(outcome).toJson();
      final back = StoredRow.fromJson(jsonDecode(jsonEncode(json)));
      expect(back.reply!.requestSettings, settings);

      final result = Map<String, Object?>.of(
        json['sonuc']! as Map<String, Object?>,
      )..remove('cagri_ayarlari');
      final old = StoredRow.fromJson({'id': json['id'], 'sonuc': result});
      expect(old.reply!.status, AssistantParseStatus.ok);
      expect(old.reply!.requestSettings, isNull);
      expect(requestSettingsOf(old.reply!), kUnknownRequestSettings);
    });

    test('öğrenilen istek ayarları ara kayıtta okunur; eski kayıtta anahtar '
        'yoksa öğrenilmemiş sayılır', () {
      final log = ResumeLog(logFile())..start({'set': 'gelistirme'});
      log.learn({'model': 'm'});
      expect(log.read().learned.containsKey('istek_ayarlari'), isFalse);
      log.learn({'istek_ayarlari': 'fake'});
      expect(log.read().learned, {'model': 'm', 'istek_ayarlari': 'fake'});
      log.learn({'istek_ayarlari': 'thinking=low;format=json_schema'});
      expect(log.read, throwsA(isA<ResumeLogException>()));
    });

    test('ayar farkı anahtar adlarıyla bildirilir', () {
      expect(
        settingsDifferences(
          {'a': 1, 'b': 'x', 'c': null},
          {'a': 1, 'b': 'y', 'd': 2, 'c': null},
        ),
        ['b', 'd'],
      );
      expect(
        settingsDigest({'a': 1, 'b': 2}),
        settingsDigest({'b': 2, 'a': 1}),
      );
    });
  });
}
