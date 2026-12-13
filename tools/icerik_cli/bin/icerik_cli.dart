import 'dart:convert';
import 'dart:io';

import 'package:icerik_cli/icerik_cli.dart';

Future<void> main(List<String> args) async {
  // Windows konsolunda Türkçe harfler için.
  stdout.encoding = utf8;
  stderr.encoding = utf8;
  exitCode = await runIcerikCli(args, out: stdout, err: stderr);
}
