/// "Neden?" editör aracı (B5 görev 49): onaylı açıklamadan sade taslak
/// üretir, yan yana inceleme raporu yazar ve editör onayıyla içeriğe ve
/// onay defterine işler. Ayrıntı: `lib/src/neden/neden_cli.dart`.
///
/// Onay, düzeltme ve iptal etkileşimli terminal ister; etkileşimsiz onay
/// bayrağı yoktur.
library;

import 'dart:convert';
import 'dart:io';

import 'package:ilim_server/src/neden/neden_cli.dart';

Future<void> main(List<String> arguments) async {
  exitCode = await runNedenAraci(
    arguments,
    out: stdout,
    err: stderr,
    readLine: () => stdin.readLineSync(encoding: utf8),
    interactive: stdin.hasTerminal,
  );
}
