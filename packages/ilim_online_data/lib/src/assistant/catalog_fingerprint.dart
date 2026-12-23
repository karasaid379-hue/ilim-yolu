/// Konu kataloğu parmak izi (`catalogVersion`; ADR 0024 §3).
///
/// Grup ve alt konu kimliklerinin sözlük sırasına dizilmiş listesinin
/// (`\n` ile birleştirilmiş, UTF-8) SHA-256 özeti, küçük harfli onaltılık.
/// Türkçe adlar ve açıklamalar parmak izine girmez: ad düzeltmesi sürümü
/// değiştirmez. Sunucu (`catalog_snapshot.dart`) aynı yöntemi kullanır;
/// iki taraf aynı altın değeri test eder.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:ilim_core/ilim_core.dart' show TopicCatalog;

/// [ids] (grup ve alt konu kimlikleri) için parmak izi. Yinelenen kimlik
/// bir kez sayılır.
String catalogFingerprint(Iterable<String> ids) {
  final sorted = ids.toSet().toList()..sort();
  return sha256.convert(utf8.encode(sorted.join('\n'))).toString();
}

/// [catalog]un parmak izi: grup ve alt konu kimlikleri.
String catalogVersionOf(TopicCatalog catalog) => catalogFingerprint([
  for (final group in catalog.groups) group.id,
  for (final topic in catalog.topics) topic.id,
]);
