// Konu ağacından sunucunun katalog anlık görüntüsünü üretir (B5 görev 6).
//
// Kullanım (backend/ilim_server klasöründen):
//   dart run tool/katalog_uret.dart
//
// content/schema/konu-agaci.yaml okunur; assets/katalog/<parmak izi>.json
// yazılır ve assets/katalog/index.json güncel sürümü gösterir. Eski
// anlık görüntüler SİLİNMEZ: eski istemcilerin katalog sürümü desteklenir
// (ADR 0024 §3). Bayatlık testi: test/unit/assistant/catalog_test.dart.
import 'dart:convert';
import 'dart:io';

import 'package:ilim_server/src/assistant/catalog/catalog_snapshot.dart';
import 'package:yaml/yaml.dart';

void main() {
  final tree = File('../../content/schema/konu-agaci.yaml');
  if (!tree.existsSync()) {
    stderr.writeln(
      'konu-agaci.yaml bulunamadı; backend/ilim_server içinden çalıştırın.',
    );
    exitCode = 1;
    return;
  }
  final snapshot = CatalogSnapshot.fromTree(
    loadYaml(tree.readAsStringSync()) as Map<Object?, Object?>,
  );
  final dir = Directory('assets/katalog')..createSync(recursive: true);
  File('${dir.path}/${snapshot.fingerprint}.json')
      .writeAsStringSync(snapshot.encode());

  final indexFile = File('${dir.path}/index.json');
  final versions = <String>[];
  if (indexFile.existsSync()) {
    final index =
        jsonDecode(indexFile.readAsStringSync()) as Map<String, Object?>;
    versions.addAll((index['versions']! as List).cast<String>());
  }
  if (!versions.contains(snapshot.fingerprint)) {
    versions.add(snapshot.fingerprint);
  }
  indexFile.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert({
      'current': snapshot.fingerprint,
      'versions': versions,
    })}\n',
  );
  stdout.writeln('katalog: ${snapshot.fingerprint}');
}
