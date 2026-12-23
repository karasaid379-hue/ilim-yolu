import 'dart:convert';
import 'dart:io';

import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/neden/approval_ledger.dart';
import 'package:ilim_server/src/neden/neden_cli.dart';
import 'package:ilim_server/src/neden/question_store.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../../support/paths.dart';

/// Sabit kurgu sorular: gerçek dinî bilgi yoktur. İçerikteki gerçek soru
/// dosyalarına dokunulmaz; her test geçici bir depo kökünde çalışır.
const String _questions = '''
# Test sabiti: kurgu sorular (gerçek dinî bilgi yok). Bu yorum korunmalı.
- id: ahlak-0901
  konu: siyer_ahlak.ahlak
  seviye: [filiz]
  zorluk: kolay
  soru: "Örnek soru bir?"
  siklar: ["Seçenek A", "Seçenek B"]
  dogru: 0
  aciklama: "Kurgu Kenti'nde iki kardeş her sabah komşularına yardım eder. Yardımlaşmak güzel bir davranıştır."
  kaynak: [{ eser: "Örnek Kitap", sayfa: 12 }]
  durum: onayli
  yazar: test
  onaylayan: Test Editör
  onay_tarihi: 2026-12-01
  surum: 1

- id: ahlak-0902
  konu: siyer_ahlak.ahlak
  seviye: [filiz]
  zorluk: kolay
  soru: "Örnek soru iki?"
  siklar: ["Seçenek A", "Seçenek B"]
  dogru: 1
  aciklama: "Taslak sorunun açıklama metni burada yer alır."
  kaynak: [{ eser: "Örnek Kitap" }]
  durum: taslak
  yazar: test
  onaylayan: null
  surum: 1

- id: namaz-0901
  konu: ilmihal.namaz
  seviye: [filiz]
  zorluk: kolay
  soru: "Örnek soru üç?"
  siklar: ["Seçenek A", "Seçenek B"]
  dogru: 0
  aciklama: "Örnek davranış için kurgu açıklama metni burada yer alır."
  kaynak: [{ eser: "Örnek Kitap" }]
  durum: onayli
  yazar: test
  onaylayan: Test Editör
  onay_tarihi: 2026-12-01
  surum: 2

- id: ahlak-0903
  konu: siyer_ahlak.ahlak
  seviye: [filiz]
  zorluk: kolay
  soru: "Örnek soru dört?"
  siklar: ["Seçenek A", "Seçenek B"]
  dogru: 0
  aciklama: "Kurgu Kenti'nde öğretmen “Örnek cümle burada” der. Yardımlaşmak güzeldir."
  kaynak: [{ eser: "Örnek Kitap" }]
  durum: onayli
  yazar: test
  onaylayan: Test Editör
  onay_tarihi: 2026-12-01
  surum: 1

- id: ahlak-0904
  konu: siyer_ahlak.ahlak
  seviye: [filiz]
  zorluk: kolay
  soru: "Örnek soru beş?"
  siklar: ["Seçenek A", "Seçenek B"]
  dogru: 0
  aciklama: "Kurgu tabelada \u0645\u062b\u0627\u0644 yazısı vardır."
  kaynak: [{ eser: "Örnek Kitap" }]
  durum: onayli
  yazar: test
  onaylayan: Test Editör
  onay_tarihi: 2026-12-01
  surum: 1
''';

const String _goodSade =
    'İki kardeş komşularına yardım eder. Yardımlaşmak güzeldir.';

void main() {
  late Directory repo;
  late File yaml;
  late File ledgerFile;
  late FakeLlmProvider provider;

  setUp(() async {
    repo = Directory.systemTemp.createTempSync('neden_cli');
    final server = await serverRoot();
    final real = Directory(p.normalize(p.join(server.path, '..', '..')));
    Directory(p.join(repo.path, 'content', 'schema'))
        .createSync(recursive: true);
    File(
      p.join(real.path, 'content', 'schema', 'konu-agaci.yaml'),
    ).copySync(p.join(repo.path, 'content', 'schema', 'konu-agaci.yaml'));
    final prompts = Directory(
      p.join(repo.path, 'backend', 'ilim_server', 'prompts'),
    )..createSync(recursive: true);
    for (final name in ['SURUMLER.json', '$kNedenPromptVersion.md']) {
      File(p.join(server.path, 'prompts', name)).copySync(
        p.join(prompts.path, name),
      );
    }
    Directory(p.join(repo.path, 'content', 'sorular')).createSync();
    yaml = File(p.join(repo.path, 'content', 'sorular', 'kurgu.yaml'))
      ..writeAsStringSync(_questions);
    ledgerFile = File(p.join(repo.path, kLedgerPath));
    provider = FakeLlmProvider(
      fallback: FakeRaw(jsonEncode({'aciklama_sade': _goodSade})),
    );
  });
  tearDown(() => repo.deleteSync(recursive: true));

  Future<({int code, String out, String err})> run(
    List<String> args, {
    List<String> input = const [],
    bool interactive = true,
  }) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final lines = List.of(input);
    final code = await runNedenAraci(
      ['--kok', repo.path, ...args],
      out: out,
      err: err,
      readLine: () => lines.isEmpty ? null : lines.removeAt(0),
      interactive: interactive,
      providerFactory: (_) => provider,
      environment: const {},
      now: () => DateTime.utc(2026, 12, 19, 10),
    );
    return (code: code, out: out.toString(), err: err.toString());
  }

  String draftPath(String id) =>
      p.join(repo.path, 'build', 'neden', '$id.taslak.json');

  /// Her soru hassastır: taslak `--hassas-ac` ister.
  Future<void> makeDraft(String id) async {
    final r = await run(['taslak', '--soru', id, '--hassas-ac']);
    expect(r.code, nedenOk, reason: r.err);
  }

  String? simpleOf(String id) {
    final list = loadYaml(yaml.readAsStringSync()) as YamlList;
    for (final item in list) {
      if ((item as YamlMap)['id'] == id) {
        return item['aciklama_sade'] as String?;
      }
    }
    return null;
  }

  group('taslak', () {
    test('taslak ve HTML rapor üretir; YAML\'a yazmaz', () async {
      final before = yaml.readAsStringSync();
      final r = await run(['taslak', '--soru', 'ahlak-0901', '--hassas-ac']);
      expect(r.code, nedenOk, reason: r.err);
      expect(yaml.readAsStringSync(), before);
      expect(ledgerFile.existsSync(), isFalse);
      final draft = jsonDecode(
        File(draftPath('ahlak-0901')).readAsStringSync(),
      ) as Map<String, Object?>;
      expect(draft['aciklama_sade'], _goodSade);
      expect(draft['istem_surumu'], 'neden_sade_v2');
      expect(draft['model'], 'fake-model');
      expect(draft['hassas'], isTrue);
      final html = File(
        p.join(repo.path, 'build', 'neden', 'ahlak-0901.html'),
      ).readAsStringSync();
      expect(html, contains('güvence değildir'));
      expect(html, contains('Örnek Kitap'));
      expect(r.out, contains('güvence değildir'));
    });

    test('modele sürümlü istem ve ayraçlı açıklama gider', () async {
      await makeDraft('ahlak-0901');
      final call = provider.calls.single;
      expect(call.systemPrompt, contains('Yeni bilgi'));
      // v2 kuralları: mezhep/rivayet kaydı, saygı ifadesi, gündelik karşılık
      // yasağı, emir kipi ve öğüt yok, 1–10 yaş.
      for (final rule in [
        'Hanefî mezhebine göre',
        'rivayete göre',
        'bazı âlimlere göre',
        '"Hz."',
        '"(s.a.v.)"',
        'gündelik bir karşılıkla',
        'Emir kipi, öğüt ve yargılayıcı dil kullanma',
        '1–10 yaş',
      ]) {
        expect(call.systemPrompt, contains(rule));
      }
      expect(
        call.userText,
        matches(
          RegExp(
            r'^<<<VERI-[0-9a-f]{16}>>>\nKurgu Kenti.*\n<<<SON-[0-9a-f]{16}>>>$',
          ),
        ),
      );
      expect(call.jsonSchema['required'], ['aciklama_sade']);
    });

    // Kullanıcı kararı 2026-12-20: alıntısız açıklama iki katmanda da
    // gönderilebilir; alıntı ya da Arapça harf içeren açıklama hiçbir
    // katmanda gönderilmez (--hassas-ac bunu aşamaz).
    group('gerçek sağlayıcı: katman beyanı ve alıntı kapısı', () {
      List<String> gemini(String id, List<String> extra) => [
        'taslak',
        '--soru',
        id,
        '--saglayici',
        'gemini',
        ...extra,
      ];

      test('gemini katmansız: reddedilir (katman beyanı zorunlu)', () async {
        final r = await run(gemini('ahlak-0901', ['--hassas-ac']));
        expect(r.code, nedenFailure);
        expect(r.err, contains('--katman ucretsiz'));
        expect(r.err, contains('--katman ucretli'));
        expect(provider.calls, isEmpty);
        expect(File(draftPath('ahlak-0901')).existsSync(), isFalse);
      });

      for (final tier in ['ucretsiz', 'ucretli']) {
        test('gemini --katman $tier, alıntısız açıklama: çalışır; yalnız '
            'açıklama gider', () async {
          final r = await run(
            gemini('ahlak-0901', ['--hassas-ac', '--katman', tier]),
          );
          expect(r.code, nedenOk, reason: r.err);
          final call = provider.calls.single;
          expect(
            call.userText,
            matches(
              RegExp(
                r'^<<<VERI-[0-9a-f]{16}>>>\nKurgu Kenti.*\n'
                r'<<<SON-[0-9a-f]{16}>>>$',
              ),
            ),
          );
          expect(call.userText, isNot(contains('Örnek soru')));
          expect(File(draftPath('ahlak-0901')).existsSync(), isTrue);
          if (tier == 'ucretsiz') {
            expect(r.out, contains('Ücretsiz katman'));
          } else {
            expect(r.out, isNot(contains('Ücretsiz katman')));
          }
        });

        for (final (id, label) in [
          ('ahlak-0903', 'tırnak içi bölüm'),
          ('ahlak-0904', 'Arapça harf'),
        ]) {
          for (final open in [true, false]) {
            test('gemini --katman $tier, $label'
                '${open ? ' (--hassas-ac ile)' : ''}: sağlayıcı çağrılmaz, '
                'atlandı', () async {
              final before = yaml.readAsStringSync();
              final r = await run(
                gemini(id, [if (open) '--hassas-ac', '--katman', tier]),
              );
              expect(r.code, nedenSkipped);
              expect(r.out, contains('alıntı içeriyor'));
              expect(r.out, contains('model taslağı istenmez'));
              expect(r.out, contains('elle sadeleştir'));
              expect(r.out, contains(label));
              expect(r.err, isNot(contains('HATA')));
              expect(provider.calls, isEmpty);
              expect(File(draftPath(id)).existsSync(), isFalse);
              expect(
                File(p.join(repo.path, 'build', 'neden', '$id.html'))
                    .existsSync(),
                isFalse,
              );
              expect(yaml.readAsStringSync(), before);
              expect(ledgerFile.existsSync(), isFalse);
            });
          }
        }
      }

      test(
        'gemini katmansız, alıntılı açıklama: yine sağlayıcı çağrılmaz',
        () async {
          final r = await run(gemini('ahlak-0903', ['--hassas-ac']));
          expect(r.code, nedenSkipped);
          expect(provider.calls, isEmpty);
        },
      );

      test('alıntılı açıklamada sağlayıcı kurulmaz bile (anahtar '
          'aranmaz)', () async {
        var built = 0;
        final out = StringBuffer();
        final err = StringBuffer();
        final code = await runNedenAraci(
          [
            '--kok',
            repo.path,
            ...gemini('ahlak-0903', ['--hassas-ac', '--katman', 'ucretsiz']),
          ],
          out: out,
          err: err,
          readLine: () => null,
          interactive: false,
          providerFactory: (_) {
            built++;
            return provider;
          },
          environment: const {},
        );
        expect(code, nedenSkipped);
        expect(built, 0);
        expect(err.toString(), isNot(contains(kNedenGeminiKeyEnv)));
      });

      test('sahte sağlayıcı varsayılandır ve katman istemez', () async {
        final r = await run([
          'taslak',
          '--soru',
          'ahlak-0901',
          '--hassas-ac',
        ]);
        expect(r.code, nedenOk, reason: r.err);
        expect(provider.calls, hasLength(1));
      });

      test('sahte (ağsız) sağlayıcı alıntılı açıklamada da elle '
          'sadeleştirme taslağı üretir', () async {
        final r = await run(['taslak', '--soru', 'ahlak-0903', '--hassas-ac']);
        expect(r.code, nedenOk, reason: r.err);
        expect(provider.calls, hasLength(1));
        expect(File(draftPath('ahlak-0903')).existsSync(), isTrue);
      });

      for (final tier in ['ucretsiz', 'ucretli']) {
        test('anahtar yoksa gerçek sağlayıcı kurulmaz ($tier)', () async {
          final out = StringBuffer();
          final err = StringBuffer();
          final code = await runNedenAraci(
            [
              '--kok',
              repo.path,
              ...gemini('ahlak-0901', ['--hassas-ac', '--katman', tier]),
            ],
            out: out,
            err: err,
            readLine: () => null,
            interactive: false,
            environment: const {},
          );
          expect(code, nedenFailure);
          expect(err.toString(), contains(kNedenGeminiKeyEnv));
        });
      }
    });

    test('onaysız soruda çalışmaz', () async {
      final r = await run(['taslak', '--soru', 'ahlak-0902']);
      expect(r.code, nedenFailure);
      expect(r.err, contains('onaylı değil'));
      expect(provider.calls, isEmpty);
    });

    test('her soruda (her konu grubunda) varsayılan kapalı; --hassas-ac '
        'ile açılır', () async {
      for (final id in ['namaz-0901', 'ahlak-0901']) {
        final closed = await run(['taslak', '--soru', id]);
        expect(closed.code, nedenFailure, reason: id);
        expect(closed.err, contains('--hassas-ac'), reason: id);
      }
      expect(provider.calls, isEmpty);
      await makeDraft('namaz-0901');
      final draft = jsonDecode(
        File(draftPath('namaz-0901')).readAsStringSync(),
      ) as Map<String, Object?>;
      expect(draft['hassas'], isTrue);
    });

    test('geçersiz model çıktısında taslak yok', () async {
      provider = FakeLlmProvider(
        script: [const FakeRaw('{"aciklama_sade": "a", "fazla": 1}')],
      );
      final r = await run(['taslak', '--soru', 'ahlak-0901']);
      expect(r.code, nedenFailure);
      expect(File(draftPath('ahlak-0901')).existsSync(), isFalse);
    });

    test('istem içeriği özetle uyuşmazsa çalışmaz', () async {
      File(
        p.join(
          repo.path,
          'backend',
          'ilim_server',
          'prompts',
          '$kNedenPromptVersion.md',
        ),
      ).writeAsStringSync('değiştirilmiş istem');
      final r = await run(['taslak', '--soru', 'ahlak-0901', '--hassas-ac']);
      expect(r.code, nedenFailure);
      expect(r.err, contains('SURUMLER.json'));
    });
  });

  group('onayla', () {
    test('etkileşimsiz ortamda reddedilir; onay bayrağı yoktur', () async {
      await makeDraft('ahlak-0901');
      final r = await run(
        ['onayla', '--taslak', draftPath('ahlak-0901')],
        input: ['Editör A', 'ahlak-0901', 'Editör B', 'ahlak-0901'],
        interactive: false,
      );
      expect(r.code, nedenFailure);
      expect(r.err, contains('etkileşimli'));
      expect(simpleOf('ahlak-0901'), isNull);
      for (final flag in ['--evet', '--yes', '--onay', '-y', '--force']) {
        final u = await run(['onayla', '--taslak', 'x', flag]);
        expect(u.code, nedenUsage, reason: flag);
      }
    });

    test('kimlik yanlış yazılırsa hiçbir şey yazılmaz', () async {
      await makeDraft('ahlak-0901');
      final before = yaml.readAsStringSync();
      final r = await run(
        ['onayla', '--taslak', draftPath('ahlak-0901')],
        input: ['Editör A', 'evet'],
      );
      expect(r.code, nedenFailure);
      expect(yaml.readAsStringSync(), before);
      expect(ledgerFile.existsSync(), isFalse);
    });

    test('editör onayıyla YAML (yaml_edit) ve defter yazılır', () async {
      await makeDraft('ahlak-0901');
      final r = await run(
        ['onayla', '--taslak', draftPath('ahlak-0901')],
        input: ['Editör A', 'ahlak-0901', 'Editör B', 'ahlak-0901'],
      );
      expect(r.code, nedenOk, reason: r.err);
      expect(simpleOf('ahlak-0901'), _goodSade);
      final text = yaml.readAsStringSync();
      expect(text, contains('Bu yorum korunmalı.'));
      expect(text, contains('kaynak: [{ eser: "Örnek Kitap", sayfa: 12 }]'));
      final ledger = ApprovalLedger.load(ledgerFile);
      expect(ledger.isValid, isTrue);
      final entry = ledger.entries.single;
      expect(entry.kind, LedgerKind.onay);
      expect(entry.json['editor'], 'Editör A');
      expect(entry.json['model'], 'fake-model');
      expect(entry.json['istem_surumu'], 'neden_sade_v2');
      expect((await run(['denetle'])).code, nedenOk);

      // İkinci onay reddedilir: düzeltme kullanılır.
      final again = await run(
        ['onayla', '--taslak', draftPath('ahlak-0901')],
        input: ['Editör A', 'ahlak-0901', 'Editör B', 'ahlak-0901'],
      );
      expect(again.code, nedenFailure);
      expect(again.err, contains('duzeltme'));
    });

    test('otomatik denetimde hata varsa onay verilmez', () async {
      provider = FakeLlmProvider(
        fallback: FakeRaw(
          jsonEncode({'aciklama_sade': 'İki kardeş 7 komşuya yardım eder.'}),
        ),
      );
      await makeDraft('ahlak-0901');
      final r = await run(
        ['onayla', '--taslak', draftPath('ahlak-0901')],
        input: ['Editör A', 'ahlak-0901', 'Editör B', 'ahlak-0901'],
      );
      expect(r.code, nedenFailure);
      expect(r.out, contains('yeni-sayi'));
      expect(simpleOf('ahlak-0901'), isNull);
    });

    test('açıklama taslaktan sonra değiştiyse onay verilmez', () async {
      await makeDraft('ahlak-0901');
      yaml.writeAsStringSync(
        yaml.readAsStringSync().replaceFirst('her sabah', 'her akşam'),
      );
      final r = await run(
        ['onayla', '--taslak', draftPath('ahlak-0901')],
        input: ['Editör A', 'ahlak-0901', 'Editör B', 'ahlak-0901'],
      );
      expect(r.code, nedenFailure);
      expect(r.err, contains('yeni taslak'));
    });

    test('her soruda farklı kişiden ikinci onay', () async {
      provider = FakeLlmProvider(
        fallback: FakeRaw(
          jsonEncode({'aciklama_sade': 'Örnek davranış için açıklama.'}),
        ),
      );
      await makeDraft('namaz-0901');
      final same = await run(
        ['onayla', '--taslak', draftPath('namaz-0901')],
        input: ['Editör A', 'namaz-0901', 'editör a', 'namaz-0901'],
      );
      expect(same.code, nedenFailure);
      expect(same.err, contains('farklı'));
      expect(ledgerFile.existsSync(), isFalse);

      final ok = await run(
        ['onayla', '--taslak', draftPath('namaz-0901')],
        input: ['Editör A', 'namaz-0901', 'Editör B', 'namaz-0901'],
      );
      expect(ok.code, nedenOk, reason: ok.err);
      final entry = ApprovalLedger.load(ledgerFile).entries.single;
      expect(entry.sensitive, isTrue);
      expect(entry.json['ikinci_onaylayan'], 'Editör B');
    });
  });

  group('düzeltme, iptal ve denetim', () {
    Future<void> approveFirst() async {
      await makeDraft('ahlak-0901');
      final r = await run(
        ['onayla', '--taslak', draftPath('ahlak-0901')],
        input: ['Editör A', 'ahlak-0901', 'Editör B', 'ahlak-0901'],
      );
      expect(r.code, nedenOk, reason: r.err);
    }

    test('düzeltme eski kaydı geçersiz kılar; eski sürüm geri konursa '
        'denetim kırılır', () async {
      await approveFirst();
      final fixed = File(p.join(repo.path, 'duzeltme.txt'))
        ..writeAsStringSync('İki kardeş komşularına yardım eder.');
      final r = await run(
        ['duzeltme', '--soru', 'ahlak-0901', '--metin', fixed.path],
        input: [
          'Editör A',
          'daha kısa ve sade',
          'ahlak-0901',
          'Editör B',
          'ahlak-0901',
        ],
      );
      expect(r.code, nedenOk, reason: r.err);
      expect(simpleOf('ahlak-0901'), 'İki kardeş komşularına yardım eder.');
      expect((await run(['denetle'])).code, nedenOk);

      // Eski (geçersiz kılınmış) sürüm elle geri konursa.
      final list = loadYaml(yaml.readAsStringSync()) as YamlList;
      expect((list[0] as YamlMap)['aciklama_sade'], isNotNull);
      yaml.writeAsStringSync(
        yaml.readAsStringSync().replaceFirst(
          'İki kardeş komşularına yardım eder.',
          _goodSade,
        ),
      );
      final audit = await run(['denetle']);
      expect(audit.code, nedenFailure);
      expect(audit.err, contains('iptal-edilmis-surum'));
    });

    test('iptal sade metni kaldırır; iptal edilen metin geri konursa '
        'denetim kırılır', () async {
      await approveFirst();
      final before = yaml.readAsStringSync();
      final r = await run(
        ['iptal', '--soru', 'ahlak-0901'],
        input: [
          'Editör A',
          'kaynakla uyuşmuyor',
          'ahlak-0901',
          'Editör B',
          'ahlak-0901',
        ],
      );
      expect(r.code, nedenOk, reason: r.err);
      expect(simpleOf('ahlak-0901'), isNull);
      expect((await run(['denetle'])).code, nedenOk);
      final ledger = ApprovalLedger.load(ledgerFile);
      expect(ledger.entries.map((e) => e.kind), [
        LedgerKind.onay,
        LedgerKind.iptal,
      ]);
      expect(ledger.entries.last.json['gerekce'], 'kaynakla uyuşmuyor');

      yaml.writeAsStringSync(before);
      final audit = await run(['denetle']);
      expect(audit.code, nedenFailure);
      expect(audit.err, contains('iptal-edilmis-surum'));
    });

    test('soru sürümü onaydan sonra değişirse denetim kırılır', () async {
      await approveFirst();
      expect((await run(['denetle'])).code, nedenOk);
      yaml.writeAsStringSync(
        yaml.readAsStringSync().replaceFirst(
          '  onay_tarihi: 2026-12-01\n  surum: 1\n',
          '  onay_tarihi: 2026-12-01\n  surum: 2\n',
        ),
      );
      final audit = await run(['denetle']);
      expect(audit.code, nedenFailure);
      expect(audit.err, contains('surum-degisti'));
    });

    test('duzeltme --taslak: soru sürümü taslaktan sonra değiştiyse '
        'reddedilir', () async {
      await approveFirst();
      await makeDraft('ahlak-0901');
      yaml.writeAsStringSync(
        yaml.readAsStringSync().replaceFirst(
          '  onay_tarihi: 2026-12-01\n  surum: 1\n',
          '  onay_tarihi: 2026-12-01\n  surum: 2\n',
        ),
      );
      final ledgerBefore = ledgerFile.readAsStringSync();
      final r = await run(
        [
          'duzeltme',
          '--soru',
          'ahlak-0901',
          '--taslak',
          draftPath('ahlak-0901'),
        ],
        input: [
          'Editör A',
          'yeni sürüme göre',
          'ahlak-0901',
          'Editör B',
          'ahlak-0901',
        ],
      );
      expect(r.code, nedenFailure);
      expect(r.err, contains('soru sürümüne'));
      expect(ledgerFile.readAsStringSync(), ledgerBefore);
    });

    test('defterde olmayan sade metin denetimde yakalanır', () async {
      yaml.writeAsStringSync(
        yaml.readAsStringSync().replaceFirst(
          '  durum: onayli\n  yazar: test\n  onaylayan: Test Editör\n'
              '  onay_tarihi: 2026-12-01\n  surum: 1\n',
          '  aciklama_sade: "Elle eklenmiş metin."\n'
              '  durum: onayli\n  yazar: test\n  onaylayan: Test Editör\n'
              '  onay_tarihi: 2026-12-01\n  surum: 1\n',
        ),
      );
      expect(simpleOf('ahlak-0901'), 'Elle eklenmiş metin.');
      final audit = await run(['denetle']);
      expect(audit.code, nedenFailure);
      expect(audit.err, contains('onaysiz-sade'));
    });

    test('defter elle değiştirilirse araç yeni kayıt eklemez', () async {
      await approveFirst();
      ledgerFile.writeAsStringSync(
        ledgerFile.readAsStringSync().replaceFirst('Editör A', 'Editör Z'),
      );
      final fixed = File(p.join(repo.path, 'duzeltme.txt'))
        ..writeAsStringSync('İki kardeş komşularına yardım eder.');
      final r = await run(
        ['duzeltme', '--soru', 'ahlak-0901', '--metin', fixed.path],
        input: [
          'Editör A',
          'gerekçe metni',
          'ahlak-0901',
          'Editör B',
          'ahlak-0901',
        ],
      );
      expect(r.code, nedenFailure);
      expect(r.err, contains('defter'));
      expect(simpleOf('ahlak-0901'), _goodSade);
    });
  });

  test('QuestionStore: her soru hassas; doğru şık', () {
    final store = QuestionStore.load(yaml.parent);
    for (final q in store.questions) {
      expect(q.isSensitive, isTrue, reason: q.id);
    }
    expect(store.byId('ahlak-0901')!.correctChoice, 'Seçenek A');
    expect(store.byId('ahlak-0902')!.isApproved, isFalse);
  });
}
