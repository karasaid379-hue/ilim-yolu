import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('her aile için OFL.txt varlığı yüklenebilir ve OFL içerir', () async {
    for (final font in ilimUiFontLicenses) {
      final text = await rootBundle.loadString(font.assetKey);
      expect(
        text,
        contains('SIL OPEN FONT LICENSE Version 1.1'),
        reason: font.family,
      );
      expect(text, contains(font.family.split(' ').first));
    }
  });

  test(
    'yedi OFL ailesi ve avatar atfı LicenseRegistry içinde görünür',
    () async {
      registerIlimUiLicenses();
      registerIlimUiLicenses(); // ikinci çağrı yinelenen kayıt yapmaz
      final packages = <String>[];
      await for (final entry in LicenseRegistry.licenses) {
        packages.addAll(entry.packages);
      }
      for (final font in ilimUiFontLicenses) {
        expect(
          packages.where((p) => p == '${font.family} (yazı tipi)'),
          hasLength(1),
          reason: font.family,
        );
      }
      expect(ilimUiFontLicenses, hasLength(7));
      expect(packages, contains(ilimUiAvatarLicensePackage));
    },
  );

  group('yerel koda gömülü lisanslar', () {
    // Paket klasörleri çalışma alanının paket yapılandırmasından bulunur.
    Uri packageRoot(String name) {
      final config = File('../../.dart_tool/package_config.json');
      final json =
          jsonDecode(config.readAsStringSync()) as Map<String, Object?>;
      final entry = (json['packages']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .singleWhere((p) => p['name'] == name);
      return Uri.parse('${entry['rootUri']}/');
    }

    String normalize(String text) => text.replaceAll('\r\n', '\n').trim();

    test('denetlenen paket sürümleri değişmedi', () {
      // Yükseltmede gömülü kod yeniden taranır (a7-bagimlilik.md), sonra bu
      // sürümler güncellenir.
      for (final (name, version) in const [
        ('flutter_soloud', '5.6.0'),
        ('jni', '1.2.1'),
      ]) {
        expect(
          packageRoot(name).path,
          endsWith('/$name-$version/'),
          reason: '$name yükseltildi: gömülü lisansları yeniden denetleyin',
        );
      }
    });

    test('metinler paketteki kaynakla birebir aynı', () async {
      for (final license in ilimUiNativeLicenses) {
        final asset = normalize(await rootBundle.loadString(license.assetKey));
        final source = normalize(
          File.fromUri(packageRoot(license.package).resolve(license.source))
              .readAsStringSync(),
        );
        // Ayrı lisans dosyasının tamamı; kaynak kodda yalnız başlık yorumu.
        if (license.source.endsWith('LICENSE') ||
            license.source.endsWith('LICENSE.txt')) {
          expect(asset, source, reason: license.name);
        } else {
          expect(source, contains(asset), reason: license.name);
        }
        expect(asset, contains('Copyright'), reason: license.name);
      }
    });

    test('LicenseRegistry içinde her biri bir kez ve tam metinle', () async {
      registerIlimUiLicenses();
      final entries = await LicenseRegistry.licenses.toList();
      for (final license in ilimUiNativeLicenses) {
        final matches = entries.where((e) => e.packages.contains(license.name));
        expect(matches, hasLength(1), reason: license.name);
        final text = await rootBundle.loadString(license.assetKey);
        expect(
          matches.single.paragraphs.map((p) => p.text).toList(),
          LicenseEntryWithLineBreaks([
            license.name,
          ], text).paragraphs.map((p) => p.text).toList(),
          reason: license.name,
        );
      }
      expect(ilimUiNativeLicenses, hasLength(5));
    });

    test('design/LISANSLAR.md her birini listeler', () {
      final doc = File('../../design/LISANSLAR.md').readAsStringSync();
      for (final license in ilimUiNativeLicenses) {
        expect(doc, contains('| ${license.name} |'), reason: license.name);
      }
    });
  });

  group('Android bileşenleri kaydı', () {
    test('liste a7-bagimlilik.md Gradle tablosuyla eşleşir', () {
      final doc = File('../../docs/arastirma/a7-bagimlilik.md')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      final table = doc
          .split('<!-- android:basla -->')[1]
          .split('<!-- android:bitir -->')[0];
      final packed = <String>[];
      for (final line in table.split('\n').where((l) => l.startsWith('| '))) {
        final cells = line.split('|').map((c) => c.trim()).toList();
        final name = cells[1];
        // Başlık; Flutter (NOTICES) ve eklenti modülleri (Dart paketleri).
        if (name == 'Bileşen' ||
            name.startsWith('io.flutter') ||
            name.startsWith('eklenti modülleri')) {
          continue;
        }
        // Apache dışı bileşen çıkarsa ona ayrı lisans kaydı gerekir.
        expect(cells[6], startsWith('Apache-2.0'), reason: name);
        if (cells[7] == 'evet') packed.add('$name ${cells[2]}');
      }
      expect(packed, isNotEmpty);
      expect(ilimUiAndroidComponents, packed);
    });

    test('tek kayıtta bütün bileşenler ve Apache-2.0 tam metni', () async {
      registerIlimUiLicenses();
      final entries = await LicenseRegistry.licenses.toList();
      final entry = entries.singleWhere(
        (e) => e.packages.contains(ilimUiAndroidLicensePackage),
      );
      final text = entry.paragraphs.map((p) => p.text).join('\n');
      for (final component in ilimUiAndroidComponents) {
        expect(text, contains(component));
      }
      for (final part in const [
        'Version 2.0, January 2004',
        '1. Definitions.',
        '4. Redistribution.',
        '9. Accepting Warranty or Additional Liability.',
        'END OF TERMS AND CONDITIONS',
      ]) {
        expect(text, contains(part));
      }
    });
  });

  test('avatar künyesi özgün çizimdir; dış kaynak atfı kalmamıştır', () {
    expect(ilimUiAvatarLicenseText, contains('İlim Yolu projesine özgü'));
    for (final svg in Directory(
      '../../design/assets/avatars',
    ).listSync().whereType<File>()) {
      final text = svg.readAsStringSync().toLowerCase();
      expect(text, isNot(contains('avataaars')), reason: svg.path);
      expect(text, isNot(contains('<metadata')), reason: svg.path);
    }
  });

  test('design/LISANSLAR.md her yazı tipi ailesini listeler', () {
    final doc = File('../../design/LISANSLAR.md').readAsStringSync();
    for (final font in ilimUiFontLicenses) {
      expect(doc, contains('| ${font.family} |'), reason: font.family);
    }
  });
}
