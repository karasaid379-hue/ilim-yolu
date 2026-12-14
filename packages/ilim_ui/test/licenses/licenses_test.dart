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

  test('atıf metni Pablo Stanley ve Avataaars adlarını içerir', () {
    expect(ilimUiAvatarLicenseText, contains('Pablo Stanley'));
    expect(ilimUiAvatarLicenseText, contains('Avataaars'));
  });

  test('design/LISANSLAR.md her yazı tipi ailesini listeler', () {
    final doc = File('../../design/LISANSLAR.md').readAsStringSync();
    for (final font in ilimUiFontLicenses) {
      expect(doc, contains('| ${font.family} |'), reason: font.family);
    }
  });
}
