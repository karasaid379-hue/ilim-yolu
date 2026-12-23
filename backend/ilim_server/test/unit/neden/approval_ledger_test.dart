import 'dart:convert';
import 'dart:io';

import 'package:ilim_server/src/neden/approval_ledger.dart';
import 'package:ilim_server/src/neden/question_store.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/paths.dart';

/// B5 görev 48: salt ekleme, özet zincirli onay defteri ve içerikle
/// tutarlılık.
void main() {
  late Directory temp;
  late File file;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('defter');
    file = File(p.join(temp.path, 'defter.jsonl'));
  });
  tearDown(() => temp.deleteSync(recursive: true));

  final at = DateTime.utc(2026, 12, 19, 10);
  final source = textDigest('Onaylı açıklama.');
  final v1 = textDigest('Sade bir.');
  final v2 = textDigest('Sade iki.');

  LedgerEntryDraft draft(
    LedgerKind kind, {
    String id = 'ahlak-0001',
    String sade = '',
    int? previous,
    String? reason,
    bool sensitive = false,
    String? second,
    String editor = 'Editör A',
  }) => LedgerEntryDraft(
    kind: kind,
    questionId: id,
    questionVersion: 1,
    sourceDigest: source,
    sadeDigest: sade.isEmpty ? v1 : sade,
    editor: editor,
    secondApprover: second,
    sensitive: sensitive,
    previous: previous,
    reason: reason,
    modelId: 'model-x',
    promptVersion: 'neden_sade_v1',
    at: at,
  );

  ContentExplanation content(
    String? simple, {
    String id = 'ahlak-0001',
    int version = 1,
  }) => ContentExplanation(
    questionId: id,
    version: version,
    explanation: 'Onaylı açıklama.',
    simple: simple,
  );

  group('zincir', () {
    test('onay → düzeltme → iptal; yeniden okununca geçerli', () {
      final ledger = ApprovalLedger.load(file);
      final first = ledger.append(draft(LedgerKind.onay));
      expect(first.sequence, 1);
      expect(first.json['onceki_ozet'], kGenesisDigest);
      final second = ledger.append(
        draft(
          LedgerKind.duzeltme,
          sade: v2,
          previous: 1,
          reason: 'yazım düzeltmesi',
        ),
      );
      expect(second.json['onceki_ozet'], first.digest);

      final reloaded = ApprovalLedger.load(file);
      expect(reloaded.isValid, isTrue, reason: '${reloaded.issues}');
      expect(reloaded.currentFor('ahlak-0001')!.sadeDigest, v2);
      expect(reloaded.retiredDigestsFor('ahlak-0001'), {v1});

      reloaded.append(
        draft(LedgerKind.iptal, sade: v2, previous: 2, reason: 'yanlış bilgi'),
      );
      final again = ApprovalLedger.load(file);
      expect(again.isValid, isTrue);
      expect(again.currentFor('ahlak-0001'), isNull);
      expect(again.retiredDigestsFor('ahlak-0001'), {v1, v2});
      expect(file.readAsLinesSync(), hasLength(3));
    });

    test('kayıt metin taşımaz; yalnız özet', () {
      ApprovalLedger.load(file).append(draft(LedgerKind.onay));
      final text = file.readAsStringSync();
      expect(text, isNot(contains('Sade bir')));
      expect(text, isNot(contains('Onaylı açıklama')));
      expect(text, contains(v1));
    });

    test('bir alan değişirse özet bozulur', () {
      final ledger = ApprovalLedger.load(file);
      ledger
        ..append(draft(LedgerKind.onay))
        ..append(draft(LedgerKind.onay, id: 'ahlak-0002'));
      final lines = file.readAsLinesSync();
      final tampered = (jsonDecode(lines[0]) as Map<String, Object?>)
        ..['editor'] = 'Başka';
      final keys = tampered.keys.toList()..sort();
      lines[0] = jsonEncode({for (final k in keys) k: tampered[k]});
      file.writeAsStringSync('${lines.join('\n')}\n');
      final reloaded = ApprovalLedger.load(file);
      expect(reloaded.isValid, isFalse);
      expect(
        reloaded.issues.map((i) => (i.line, i.code)),
        contains((1, 'ozet-bozuk')),
      );
    });

    test('satır silinir ya da yer değişirse zincir kırılır', () {
      final ledger = ApprovalLedger.load(file);
      ledger
        ..append(draft(LedgerKind.onay))
        ..append(draft(LedgerKind.onay, id: 'ahlak-0002'))
        ..append(draft(LedgerKind.onay, id: 'ahlak-0003'));
      final lines = file.readAsLinesSync();

      file.writeAsStringSync('${[lines[0], lines[2]].join('\n')}\n');
      final removed = ApprovalLedger.load(file);
      expect(removed.issues.map((i) => i.code), contains('zincir-kirik'));
      expect(removed.issues.map((i) => i.code), contains('sira-bozuk'));

      file.writeAsStringSync('${[lines[1], lines[0], lines[2]].join('\n')}\n');
      expect(ApprovalLedger.load(file).isValid, isFalse);
    });

    test('bozuk defterde ekleme yapılmaz', () {
      ApprovalLedger.load(file).append(draft(LedgerKind.onay));
      file.writeAsStringSync('${file.readAsStringSync()}{"bozuk": true}\n');
      final ledger = ApprovalLedger.load(file);
      expect(
        () => ledger.append(draft(LedgerKind.onay, id: 'ahlak-0002')),
        throwsStateError,
      );
    });
  });

  group('kurallar', () {
    test('ikinci onay düzeltme ister; düzeltme ve iptal gerekçe ister', () {
      final ledger = ApprovalLedger.load(file)..append(draft(LedgerKind.onay));
      expect(() => ledger.append(draft(LedgerKind.onay)), throwsStateError);
      expect(
        () => ledger.append(draft(LedgerKind.duzeltme, sade: v2, previous: 1)),
        throwsStateError,
      );
      expect(
        () => ledger.append(
          draft(LedgerKind.iptal, previous: 9, reason: 'gerekçe'),
        ),
        throwsStateError,
      );
    });

    test('hassas soruda farklı ikinci onaylayan zorunlu', () {
      final ledger = ApprovalLedger.load(file);
      expect(
        () => ledger.append(draft(LedgerKind.onay, sensitive: true)),
        throwsStateError,
      );
      expect(
        () => ledger.append(
          draft(LedgerKind.onay, sensitive: true, second: 'editör a'),
        ),
        throwsStateError,
      );
      final entry = ledger.append(
        draft(LedgerKind.onay, sensitive: true, second: 'Editör B'),
      );
      expect(entry.json['ikinci_onaylayan'], 'Editör B');
      expect(entry.sensitive, isTrue);
    });

    test('elle eklenmiş geçersiz kayıt (önceki kayıt yanlış) hatadır', () {
      final ledger = ApprovalLedger.load(file)..append(draft(LedgerKind.onay));
      // Kurala aykırı ama zinciri doğru bir satırı elle kur.
      final last = ledger.entries.last;
      final body = <String, Object?>{
        ...draft(LedgerKind.onay).toTestJson(),
        'sira': 2,
        'onceki_ozet': last.digest,
      };
      final keys = body.keys.toList()..sort();
      final canonical = jsonEncode({for (final k in keys) k: body[k]});
      final withDigest = {
        ...body,
        'ozet': sha256Hex(canonical),
      };
      final keys2 = withDigest.keys.toList()..sort();
      file.writeAsStringSync(
        '${file.readAsStringSync()}'
        '${jsonEncode({for (final k in keys2) k: withDigest[k]})}\n',
      );
      final reloaded = ApprovalLedger.load(file);
      expect(reloaded.issues.map((i) => i.code), contains('cift-onay'));
    });
  });

  group('içerikle tutarlılık', () {
    test('onaylı sürüm içerikte: tutarlı', () {
      final ledger = ApprovalLedger.load(file)..append(draft(LedgerKind.onay));
      expect(checkConsistency(ledger, [content('Sade bir.')]), isEmpty);
    });

    test('iptal edilmiş sürüm YAML\'da kalırsa kırılır', () {
      final ledger = ApprovalLedger.load(file)
        ..append(draft(LedgerKind.onay))
        ..append(draft(LedgerKind.iptal, previous: 1, reason: 'yanlış bilgi'));
      expect(
        checkConsistency(ledger, [content('Sade bir.')]).map((i) => i.code),
        ['iptal-edilmis-surum'],
      );
      expect(checkConsistency(ledger, [content(null)]), isEmpty);
    });

    test('düzeltmeyle geçersiz kılınan sürüm kalırsa kırılır', () {
      final ledger = ApprovalLedger.load(file)
        ..append(draft(LedgerKind.onay))
        ..append(
          draft(LedgerKind.duzeltme, sade: v2, previous: 1, reason: 'düzeltme'),
        );
      expect(
        checkConsistency(ledger, [content('Sade bir.')]).map((i) => i.code),
        ['iptal-edilmis-surum'],
      );
      expect(checkConsistency(ledger, [content('Sade iki.')]), isEmpty);
    });

    test('onaysız, farklı, kaynağı değişmiş ve içerikte olmayan', () {
      final empty = ApprovalLedger.load(file);
      expect(
        checkConsistency(empty, [content('Sade bir.')]).map((i) => i.code),
        ['onaysiz-sade'],
      );
      final ledger = ApprovalLedger.load(file)..append(draft(LedgerKind.onay));
      expect(
        checkConsistency(ledger, [content('Başka.')]).map((i) => i.code),
        ['ozet-uyusmuyor'],
      );
      expect(
        checkConsistency(ledger, [
          const ContentExplanation(
            questionId: 'ahlak-0001',
            version: 1,
            explanation: 'Değişmiş açıklama.',
            simple: 'Sade bir.',
          ),
        ]).map((i) => i.code),
        ['kaynak-degisti'],
      );
      expect(
        checkConsistency(ledger, [
          content('Sade bir.', version: 2),
        ]).map((i) => i.code),
        ['surum-degisti'],
        reason:
            'soru yeniden gözden geçirildiyse sade açıklama da yeniden '
            'onaylanmalı',
      );
      expect(
        checkConsistency(ledger, [content(null)]).map((i) => i.code),
        ['icerikte-yok'],
      );
      expect(
        checkConsistency(ledger, const []).map((i) => i.code),
        ['icerikte-yok'],
      );
    });

    test('zincir bozuksa tutarlılık da kırılır', () {
      ApprovalLedger.load(file).append(draft(LedgerKind.onay));
      file.writeAsStringSync(
        file.readAsStringSync().replaceFirst('Editör A', 'Editör Z'),
      );
      expect(
        checkConsistency(ApprovalLedger.load(file), [content('Sade bir.')]),
        isNotEmpty,
      );
    });
  });

  test('depodaki defter ve içerik tutarlı', () async {
    final root = await serverRoot();
    final repo = Directory(p.normalize(p.join(root.path, '..', '..')));
    final ledger = ApprovalLedger.load(File(p.join(repo.path, kLedgerPath)));
    final store = QuestionStore.load(
      Directory(p.join(repo.path, 'content', 'sorular')),
    );
    expect(store.questions, isNotEmpty);
    final issues = checkConsistency(
      ledger,
      store.questions.map((q) => q.toExplanation()),
    );
    expect(issues, isEmpty, reason: issues.join('\n'));
  });
}

extension on LedgerEntryDraft {
  Map<String, Object?> toTestJson() => {
    'tur': kind.name,
    'soru_id': questionId,
    'soru_surum': questionVersion,
    'aciklama_ozet': sourceDigest,
    'sade_ozet': sadeDigest,
    'onceki_kayit': previous,
    'gerekce': reason,
    'editor': editor,
    'ikinci_onaylayan': secondApprover,
    'hassas': sensitive,
    'model': modelId,
    'istem_surumu': promptVersion,
    'tarih': at.toUtc().toIso8601String(),
  };
}

String sha256Hex(String text) => textDigest(text);
