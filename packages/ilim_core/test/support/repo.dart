import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/json_schema_lite.dart';

/// Depo kökü (testler paket klasöründen çalışır).
final Directory repoRoot = () {
  var dir = Directory.current.absolute;
  while (!File('${dir.path}/content/schema/niyet.schema.json').existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('Depo kökü bulunamadı: ${Directory.current.path}');
    }
    dir = parent;
  }
  return dir;
}();

/// Depo köküne göre dosyayı okur.
String repoFile(String path) =>
    File('${repoRoot.path}/$path').readAsStringSync();

/// `content/schema` altındaki gerçek şema.
JsonSchema schema(String name) => JsonSchema(
  jsonDecode(repoFile('content/schema/$name')) as Map<String, Object?>,
);
