import 'dart:io';

import 'package:test/test.dart';

/// Dal 2 veri paketi saf Dart'tır; Dal 1'e yalnız ilim_core arayüzleriyle
/// bağlanır (ADR 0006, ADR 0009). Flutter ve öteki Dal 1 paketleri yok.
void main() {
  final sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  test('lib/ ilim_core dışındaki Dal 1 paketlerini ve Flutter\'ı import '
      'etmez', () {
    expect(sources, isNotEmpty);
    final forbidden = RegExp(
      r'''import\s+['"]package:(ilim_features|ilim_ui|'''
      r'''ilim_offline_data|ilim_audio|ilim_l10n|flutter)/''',
    );
    for (final file in sources) {
      expect(
        forbidden.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  test('pubspec: çalışma zamanında Flutter ve ilim_core dışı Dal 1 yok', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final runtime = pubspec.split('dev_dependencies:').first;
    for (final name in ['ilim_features', 'flutter', 'ilim_offline_data']) {
      expect(
        RegExp('^  $name:', multiLine: true).hasMatch(runtime),
        isFalse,
        reason: name,
      );
    }
  });
}
