import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Dal 2 özellik paketi Dal 1'e ilim_core arayüzleri, ilim_features'tan
/// yalnız `package:ilim_features/module_api.dart` (ADR 0006, ADR 0009) ve
/// tasarım sistemi ilim_ui ile bağlanır. Flutter eklentisi yoktur.
void main() {
  final sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  test('lib/ Dal 1\'den yalnız module_api.dart, ilim_ui ve ilim_core alır', () {
    expect(sources, isNotEmpty);
    // Tasarım sistemi (ilim_ui) yalnız genel giriş dosyasıyla; ilim_features
    // yalnız module_api ile. Veri, ses ve Dal 1 metin paketleri yasak
    // (Dal 2'nin kendi ARB dosyası var, ADR 0010).
    const allowed = {'ilim_features/module_api.dart', 'ilim_ui/ilim_ui.dart'};
    final dal1 = RegExp(
      r'''import\s+['"]package:(ilim_features|ilim_ui|'''
      r'''ilim_offline_data|ilim_audio|ilim_l10n)/([^'"]+)['"]''',
    );
    for (final file in sources) {
      for (final m in dal1.allMatches(file.readAsStringSync())) {
        expect(allowed, contains('${m[1]}/${m[2]}'), reason: file.path);
      }
    }
  });

  test('pubspec: Flutter eklentisi yok', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('plugin')));
  });
}
