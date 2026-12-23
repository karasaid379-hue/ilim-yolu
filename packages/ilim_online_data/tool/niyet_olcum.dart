/// Akıllı Rehber niyet ölçüm aracı (B5 görev 43).
///
/// Kural, ham YZ ve birleşik sonucu değerlendirme setinde ölçer; şifreli
/// test setlerini (yz-test-a, yz-test-b) yalnız bellekte çözer ve onlar için
/// yalnız toplamları yazar. Kullanım ve dosya biçimi:
/// `content/yz-degerlendirme/README.md`.
///
/// ```text
/// cd packages/ilim_online_data
/// dart run tool/niyet_olcum.dart --help
/// ```
library;

import 'dart:io';

import 'src/niyet_olcum/cli.dart';

Future<void> main(List<String> arguments) async {
  exitCode = await runNiyetOlcum(arguments, out: stdout, err: stderr);
}
