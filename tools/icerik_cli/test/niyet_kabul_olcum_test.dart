// Kural tabanlı Akıllı Rehber ayrıştırıcısının kabul setlerinde ölçümü.
//
// Klasör: content/yz-degerlendirme (ILIM_KABUL_DIZINI ile değiştirilebilir;
// klasörde kabul-*.jsonl ve durum tablosunu taşıyan README.md bulunur).
// Kabul dosyası yoksa test atlanır.
//
// Her set için toplam ve etiket bazında tam eşleşme, fetva_sabit satırlarında
// ret oranı (yalnız raporlanır) yazılır. Başarısız satırların METNİ yazılmaz;
// yalnızca satır numarası ve etiketi. README tablosunda "nihai" veya
// "kullanılmış" olan setlerde numaralar da yazılmaz (yalnız toplam ve etiket
// oranları). Eşik (≥ 60 satır, ≥ %90) "kullanılmış" olmayan en yeni sete
// uygulanır; set "nihai" ise eşik regresyon korumasıdır.
//
// Ölçüm: cd tools/icerik_cli && dart test test/niyet_kabul_olcum_test.dart
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'niyet_kabul.dart';
import 'support.dart';

void main() {
  final directory = Directory(
    Platform.environment['ILIM_KABUL_DIZINI'] ??
        p.join(repoRoot.path, 'content', 'yz-degerlendirme'),
  );
  final sets = findAcceptanceSets(directory);
  if (sets.isEmpty) {
    test('kabul setleri', () {}, skip: 'kabul-*.jsonl yok (${directory.path})');
    return;
  }

  final catalog = realTree().catalog;
  final parser = RuleBasedIntentParser();
  final target = thresholdTarget(sets);

  test('README tablosundaki durumlar tanınır', () {
    for (final set in sets) {
      if (set.status case final status?) {
        expect(knownStatuses, contains(status), reason: set.name);
      }
    }
  });

  for (final set in sets) {
    final role = set.used
        ? 'kullanılmış; yalnız rapor'
        : identical(set, target)
        ? set.finalized
              ? 'nihai; eşik regresyon koruması'
              : 'kullanılmamış en yeni set; eşik uygulanır'
        : 'kullanılmamış, daha yeni set var; yalnız rapor';
    test('kabul seti ${set.name} ($role)', () {
      final report = measureAcceptance(
        set.name,
        set.file.readAsStringSync(),
        (text) => parser.parseText(text, catalog),
      );
      // Ölçüm özeti test çıktısında görünür; satır metni içermez.
      // ignore: avoid_print
      print(report.format(role: role, showFailures: !set.hidesFailures));
      if (!identical(set, target)) return;
      expect(report.malformed, isEmpty, reason: 'okunamayan satır');
      expect(report.total, greaterThanOrEqualTo(acceptanceMinRows));
      expect(report.rate, greaterThanOrEqualTo(acceptanceMinRate));
    });
  }
}
