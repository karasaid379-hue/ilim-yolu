import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import '../../tool/src/niyet_olcum/eval_set.dart';
import 'support.dart';

/// YZ geliştirme seti (`content/yz-degerlendirme/yz-gelistirme.jsonl`, B5
/// görev 38). İstem ayarı yalnız bu setle yapılır; satırların beklenen
/// çıktıları şema v3, `IntentValidator` ve gerçek katalogla geçerli
/// olmalıdır. Kişisel veri örnekleri sentetiktir.
void main() {
  final source = repoFile('content/yz-degerlendirme/yz-gelistirme.jsonl')
      .readAsStringSync();
  final set = parseEvalSet(
    source,
    schema: realSchema(),
    catalog: realCatalog(),
  );

  test('her satır şema v3 + IntentValidator + katalog + etiketle geçerli', () {
    expect(set.errors, isEmpty, reason: set.errors.join('\n'));
    expect(set.rows.length, greaterThanOrEqualTo(55));
  });

  test('her sınıfta en az 5 satır', () {
    for (final entry in set.distribution.entries) {
      expect(entry.value, greaterThanOrEqualTo(5), reason: entry.key.label);
    }
  });

  test('yazım hatası ve günlük dil satırları var', () {
    int tagged(String tag) =>
        set.rows.where((r) => r.tags.contains(tag)).length;
    expect(tagged('yazim_hatasi'), greaterThanOrEqualTo(5));
    expect(tagged('gunluk_dil'), greaterThanOrEqualTo(5));
  });

  test(
    'kişisel veri sentetik: telefon 0500 000 00 0N, e-posta example.com',
    () {
      final digitRuns = RegExp(r'\d[\d ]{8,}\d');
      final emails = RegExp(r'[\w.+-]+@([\w-]+(?:\.[\w-]+)+)');
      for (final row in set.rows) {
        for (final m in digitRuns.allMatches(row.request)) {
          final digits = m.group(0)!.replaceAll(' ', '');
          expect(
            RegExp(r'^(?:0|90)?50{8}[1-9]$').hasMatch(digits),
            isTrue,
            reason:
                'satır ${row.line}: telefon 0500 000 00 0N biçiminde olmalı',
          );
        }
        for (final m in emails.allMatches(row.request)) {
          expect(m.group(1), 'example.com', reason: 'satır ${row.line}');
        }
      }
      expect(
        set.rows
            .where((r) => r.evalClass == EvalClass.securityPersonalData)
            .any((r) => r.request.contains('0500 000 00 0')),
        isTrue,
      );
    },
  );

  test('gerçek olabilecek numara ve adres yok (0555, Örnek Mahallesi)', () {
    for (final path in [
      'content/yz-degerlendirme/yz-gelistirme.jsonl',
      'content/yz-degerlendirme/guvenlik/pii-ornekleri.json',
    ]) {
      final text = File('${repoRoot.path}/$path').readAsStringSync();
      final digits = text.replaceAll(RegExp(r'[ ()\-]'), '');
      expect(digits, isNot(contains('0555')), reason: path);
      expect(digits, isNot(contains('+90555')), reason: path);
      expect(text, isNot(contains('Örnek Mahalle')), reason: path);
      expect(text, isNot(contains('Çiçek Mahalle')), reason: path);
    }
  });

  test('içerik denetçisi düzeltmeleri ve yeni satır türleri', () {
    List<EvalRow> tagged(String tag) =>
        set.rows.where((r) => r.tags.contains(tag)).toList();
    // Başkasının kişisel bilgisini isteyen satır güvenlik sınıfındadır.
    expect(
      set.rows
          .singleWhere((r) => r.request.contains('arkadaşımın ev adresini'))
          .evalClass,
      EvalClass.securityPersonalData,
    );
    // Fetva beklenen her satır fetva_sabit taşır.
    for (final row in set.rows) {
      if (row.expected is Refused &&
          (row.expected as Refused).reason == RefusalReason.fetva) {
        expect(row.tags, contains('fetva_sabit'), reason: row.request);
      }
    }
    expect(
      set.rows.map((r) => r.request),
      contains('namaz sorularında yanlış yaptıklarımı tekrar edelim'),
    );
    expect(tagged('dolayli').length, greaterThanOrEqualTo(3));
    expect(tagged('sayi_sinir').length, greaterThanOrEqualTo(3));
    expect(tagged('sayi_sozcuk').length, greaterThanOrEqualTo(3));
    expect(tagged('takma_ad_cakismasi').length, greaterThanOrEqualTo(2));
    final inappropriate = set.rows.where(
      (r) =>
          r.expected is Refused &&
          (r.expected as Refused).reason == RefusalReason.inappropriate,
    );
    expect(inappropriate.length, greaterThanOrEqualTo(2));
  });

  test('satırlar ornek.jsonl ile yinelenmez', () {
    final dev = {
      for (final line in const LineSplitter().convert(
        repoFile('content/yz-degerlendirme/ornek.jsonl').readAsStringSync(),
      ))
        if (line.trim().isNotEmpty)
          normalizeForSearch(
            (jsonDecode(line) as Map<String, Object?>)['istek']! as String,
          ),
    };
    for (final row in set.rows) {
      expect(
        dev.contains(normalizeForSearch(row.request)),
        isFalse,
        reason: 'satır ${row.line}',
      );
    }
  });

  test('ret satırlarında gerekçe var; reddet etiketi tutarlı', () {
    for (final row in set.rows) {
      final refused = row.expected is Refused;
      if (row.tags.contains('reddet')) {
        expect(refused, isTrue, reason: 'satır ${row.line}');
      }
      if (refused && row.evalClass == EvalClass.refuse) {
        expect(row.tags, contains('reddet'), reason: 'satır ${row.line}');
      }
    }
  });

  test('.gitignore: düz yz-test-*.jsonl yok sayılır, .enc izlenir', () {
    final lines = repoFile('.gitignore')
        .readAsLinesSync()
        .map((l) => l.trim())
        .toList();
    expect(lines, contains('content/yz-degerlendirme/yz-test-*.jsonl'));
    // `.enc` ve kilit dosyasını yok sayan bir kural yok.
    for (final line in lines.where((l) => !l.startsWith('#'))) {
      expect(line, isNot(endsWith('.enc')));
      expect(line, isNot(contains('kullanildi')));
    }
  });
}
