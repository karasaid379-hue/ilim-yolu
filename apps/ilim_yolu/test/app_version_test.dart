import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_yolu/app_version.dart';

void main() {
  test('kAppVersion pubspec.yaml version ile aynı', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(kAppVersion, version);
  });
}
