import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A4 P5: `ilim_audio` yalnızca arayüzleri, sessiz servisi ve test sahtelerini
/// taşır. Gerçek ses motoru (flutter_soloud) ve titreşim uygulaması A6'da
/// gelir; o zamana kadar pakete yeni çalışma zamanı bağımlılığı girmez
/// (Dal 1: ağ, analitik, reklam yok).
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();

  bool declares(String name) =>
      RegExp('^\\s*$name\\s*:', multiLine: true).hasMatch(pubspec);

  test('pubspec ses motoru ve ağ paketleri içermez', () {
    for (final name in [
      'flutter_soloud',
      'audioplayers',
      'just_audio',
      'soundpool',
      'vibration',
      'http',
      'dio',
      'firebase_core',
      'firebase_analytics',
      'google_mobile_ads',
      'ilim_online_contracts',
      'ilim_online_data',
      'ilim_online_features',
    ]) {
      expect(declares(name), isFalse, reason: '$name eklenmemeli');
    }
  });

  test('doğrudan bağımlılıklar yalnızca flutter ve ilim_core', () {
    final lines = pubspec.split('\n');
    final start = lines.indexWhere((l) => l.trim() == 'dependencies:');
    expect(start, isNonNegative);
    final deps = <String>[];
    for (final line in lines.skip(start + 1)) {
      if (line.isNotEmpty && !line.startsWith(' ')) break; // sonraki bölüm
      final match = RegExp(r'^  (\w+):').firstMatch(line);
      if (match != null) deps.add(match.group(1)!);
    }
    expect(deps.toSet(), {'flutter', 'ilim_core'});
  });

  test('lib/ altında yasak içe aktarma yok', () {
    final forbidden = RegExp(
      r'''import\s+['"](package:(flutter_soloud|audioplayers|just_audio|http|dio|ilim_online\w*)/|dart:io|dart:html)''',
    );
    final offenders = <String>[];
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final text = file.readAsStringSync();
      if (forbidden.hasMatch(text)) offenders.add(file.path);
    }
    expect(offenders, isEmpty);
  });
}
