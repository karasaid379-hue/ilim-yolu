/// YAML okuma: sözdizimi hataları ve satır konumları.
library;

import 'package:source_span/source_span.dart';
import 'package:yaml/yaml.dart';

import 'diagnostic.dart';

/// [source] metnini çözümler.
///
/// Sözdizimi hatasında [Diagnostic] döner ve `node` null olur.
({YamlNode? node, Diagnostic? error}) parseYaml(String source, String file) {
  try {
    return (node: loadYamlNode(source), error: null);
  } on YamlException catch (e) {
    final duplicate = e.message.startsWith('Duplicate mapping key');
    return (
      node: null,
      error: Diagnostic.at(
        file,
        e.span,
        code: duplicate ? 'yinelenen-anahtar' : 'yaml-sozdizimi',
        message: duplicate
            ? 'aynı anahtar aynı kayıtta iki kez yazılmış'
            : 'YAML okunamadı; girinti, iki nokta veya tırnakları kontrol edin '
                  '(${e.message})',
      ),
    );
  }
}

/// YAML düğümünü düz Dart değerine (`Map<String, Object?>`, `List`) çevirir.
Object? yamlToPlain(YamlNode node) => switch (node) {
  YamlMap() => <String, Object?>{
    for (final MapEntry(:key, :value) in node.nodes.entries)
      '${(key as YamlNode).value}': yamlToPlain(value),
  },
  YamlList() => <Object?>[for (final item in node.nodes) yamlToPlain(item)],
  _ => node.value as Object?,
};

/// [path] ile gösterilen yerin konumu.
///
/// Yol sonuna kadar izlenemezse (eksik alan) bulunan son düğümün konumu döner.
/// [atKey] true ise son adımda değerin değil anahtarın konumu verilir.
SourceSpan spanAt(YamlNode root, List<Object> path, {bool atKey = false}) {
  var node = root;
  for (final (index, part) in path.indexed) {
    if (node is YamlMap) {
      YamlNode? keyNode;
      for (final key in node.nodes.keys.cast<YamlNode>()) {
        if ('${key.value}' == part) keyNode = key;
      }
      if (keyNode == null) break;
      if (atKey && index == path.length - 1) return keyNode.span;
      node = node.nodes[keyNode]!;
    } else if (node is YamlList && part is int && part < node.nodes.length) {
      node = node.nodes[part];
    } else {
      break;
    }
  }
  return node.span;
}
