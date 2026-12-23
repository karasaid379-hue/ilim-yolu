import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:svg_kod/svg_kod.dart';
import 'package:test/test.dart';

/// Çizimi olan her parçanın lisans kaydı eksiksiz olmalı (plan §6).
void main() {
  final partsDir = p.join('..', '..', 'design', 'assets', 'avatar-parts');
  final licenses =
      (jsonDecode(File(p.join(partsDir, 'lisanslar.json')).readAsStringSync())!
              as Map<String, Object?>)['parcalar']!
          as Map<String, Object?>;
  final manifest = PartsManifest.parse(
    File(p.join(partsDir, 'parcalar.json')).readAsStringSync(),
  );
  final drawn = [
    for (final a in manifest.allArts)
      if (File(p.join(partsDir, a.path)).existsSync()) a.id,
  ];

  test('çizimi olan parçalar var', () {
    expect(drawn, isNotEmpty);
  });

  test('çizimi olan her parçanın kaydı var, çizimsiz parçanın kaydı yok', () {
    expect(licenses.keys.toSet(), drawn.toSet());
  });

  for (final id in drawn) {
    test('$id kaydı eksiksiz ve özgün çizim koşullarına uygun', () {
      final r = licenses[id]! as Map<String, Object?>;
      expect(r.keys.toSet(), {
        'eserSahibi',
        'lisans',
        'atifSarti',
        'atifMetni',
        'degistirmeIzni',
        'ticariKullanim',
        'kaynak',
      }, reason: 'alanlar tam ve fazlasız olmalı');
      expect(r['eserSahibi'], 'İlim Yolu projesi (özgün çizim)');
      expect(r['lisans'], 'Proje sahibine ait; tüm hakları saklıdır');
      expect(r['atifSarti'], isFalse);
      expect(r['atifMetni'], '');
      expect(r['degistirmeIzni'], isTrue);
      expect(r['ticariKullanim'], isTrue);
      expect(r['kaynak'], 'özgün');
    });

    test('$id çizimi dış kaynak atfı taşımaz', () {
      final art = manifest.allArts.firstWhere((a) => a.id == id);
      final svg = File(p.join(partsDir, art.path)).readAsStringSync();
      expect(svg.toLowerCase(), isNot(contains('avataaars')));
      expect(svg.toLowerCase(), isNot(contains('<metadata')));
      expect(svg, isNot(contains('http://purl.org')));
    });
  }

  test('LISANSLAR.md B6 bölümünü içerir', () {
    final md = File(p.join('..', '..', 'design', 'LISANSLAR.md'))
        .readAsStringSync();
    expect(md, contains('B6 avatar parçaları'));
    expect(md, contains('lisanslar.json'));
  });
}
