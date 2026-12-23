import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `ilim_audio` bağımlılık korumaları (A4 P5, A6 P3'te bilinçle güncellendi).
///
/// A4'te paket yalnız arayüzleri taşıyordu; ses motoru (flutter_soloud) ve
/// titreşim A6'ya bırakılmıştı. A6'da ses motoru, ses oturumu ve metin okuma
/// eklentileri bu pakete girer (ADR 0018), ama:
/// - beyaz liste dardır: flutter, ilim_core, flutter_soloud, audio_session,
///   flutter_tts (başka ses/ağ paketi yok);
/// - eklentilere yalnız `lib/src/platform/` dokunur (saf kısım dokunmaz);
/// - ağ ve Dal 2 yasağı aynen sürer. flutter_soloud'un `http` bağımlılığı
///   yalnız ağdan yükleme API'si içindir: bu pakette o API ve `http` hiç
///   kullanılmaz (aşağıdaki testler);
/// - `lib/` altında `dart:io` hâlâ yasaktır: platform tespiti
///   `defaultTargetPlatform` ile yapılır, dosya sistemine gerek yoktur.
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();

  bool declares(String name) =>
      RegExp('^\\s*$name\\s*:', multiLine: true).hasMatch(pubspec);

  List<File> dartFiles(String dir) =>
      Directory(dir)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

  String normalized(File file) => file.path.replaceAll(r'\', '/');

  test('pubspec başka ses motoru ve ağ paketleri içermez', () {
    for (final name in [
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

  test('doğrudan bağımlılıklar yalnızca beyaz listedeki paketler', () {
    final lines = pubspec.split('\n');
    final start = lines.indexWhere((l) => l.trim() == 'dependencies:');
    expect(start, isNonNegative);
    final deps = <String>[];
    for (final line in lines.skip(start + 1)) {
      if (line.isNotEmpty && !line.startsWith(' ')) break; // sonraki bölüm
      final match = RegExp(r'^  (\w+):').firstMatch(line);
      if (match != null) deps.add(match.group(1)!);
    }
    expect(deps.toSet(), {
      'flutter',
      'ilim_core',
      'flutter_soloud',
      'audio_session',
      'flutter_tts',
    });
  });

  test('lib/ altında yasak içe aktarma yok (dart:io dahil)', () {
    final forbidden = RegExp(
      r'''import\s+['"](package:(audioplayers|just_audio|http|dio|ilim_online\w*)/|dart:io|dart:html)''',
    );
    final offenders = <String>[
      for (final file in dartFiles('lib'))
        if (forbidden.hasMatch(file.readAsStringSync())) file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('eklentilere yalnız lib/src/platform/ dokunur', () {
    final plugin = RegExp(
      r'''import\s+['"]package:(flutter_soloud|audio_session|flutter_tts)/''',
    );
    final offenders = <String>[
      for (final file in dartFiles('lib'))
        if (!normalized(file).contains('lib/src/platform/') &&
            plugin.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offenders, isEmpty, reason: 'saf kısım eklentiye dokunmaz');
  });

  test('saf kütüphane platform.dart içe aktarmaz', () {
    final platformImport = RegExp(
      r'''(import|export)\s+['"][^'"]*platform\.dart['"]''',
    );
    for (final file in dartFiles('lib')) {
      final path = normalized(file);
      if (path.endsWith('lib/platform.dart') || path.contains('/platform/')) {
        continue;
      }
      expect(
        platformImport.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  test('ağdan yükleme ve flutter_soloud iç dosyaları kullanılmaz', () {
    // Desenler parçalı yazılır: bu dosyanın kendisi taramada eşleşmesin.
    final forbidden = <String, RegExp>{
      'ağdan yükleme API\'si': RegExp(
        'load'
        'Url',
      ),
      'package:http': RegExp(
        'package:'
        'http/',
      ),
      'flutter_soloud iç dosyası': RegExp(
        'flutter_soloud/'
        'src/',
      ),
    };
    for (final dir in ['lib', 'test']) {
      for (final file in dartFiles(dir)) {
        final text = file.readAsStringSync();
        forbidden.forEach((label, pattern) {
          expect(
            pattern.hasMatch(text),
            isFalse,
            reason: '${file.path}: $label yasak (ADR 0018)',
          );
        });
      }
    }
  });

  test('iOS oturum çağrıları yalnız merkezi politikadan geçer', () {
    // setSharedInstance iOS'ta oturumu etkinleştirir; kategori çağrısı da
    // oturumun tek sahibine (AudioSessionPolicy.applyToTts) aittir. Başka hiçbir
    // kaynak dosya bunları çağıramaz (tanımlar ve sahteler hariç).
    const allowed = {
      'lib/src/audio_session.dart', // applyToTts (çağıran)
      'lib/src/tts_port.dart', // port tanımı
      'lib/src/platform/flutter_tts_port.dart', // eklenti sarmalı
      'lib/audio_testing.dart', // sahte
    };
    final call = RegExp(r'\b(setSharedInstance|setIosAudioCategory)\(');
    final offenders = <String>[
      for (final file in dartFiles('lib'))
        if (!allowed.any(normalized(file).endsWith) &&
            call.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('ses oturumunu etkinleştirme yalnız oturum katmanında', () {
    const allowed = {
      'lib/src/audio_session.dart',
      'lib/src/platform/plugin_audio_session_backend.dart',
      'lib/audio_testing.dart',
    };
    final call = RegExp(r'\bsetActive\(');
    final offenders = <String>[
      for (final file in dartFiles('lib'))
        if (!allowed.any(normalized(file).endsWith) &&
            call.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offenders, isEmpty);
  });
}
