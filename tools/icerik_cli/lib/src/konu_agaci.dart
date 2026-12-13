/// `konu-agaci.yaml` okuma ve doğrulama.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:yaml/yaml.dart';

import 'diagnostic.dart';
import 'yaml_source.dart';

/// Okunmuş konu ağacı.
final class TopicTree {
  /// Bir ağaç oluşturur.
  const TopicTree({required this.catalog, required this.prefixes});

  /// Gruplar, konular ve anahtar kelimeler.
  final TopicCatalog catalog;

  /// Alt konu kimliğinden soru kimliği önekine.
  final Map<String, String> prefixes;
}

final RegExp _groupId = RegExp(r'^[a-z_]+$');
final RegExp _topicId = RegExp(r'^[a-z_]+\.[a-z_]+$');
final RegExp _prefix = RegExp(r'^[a-z]+(-[a-z]+)*$');

const Set<String> _rootKeys = {'surum', 'gruplar'};
const Set<String> _groupKeys = {'id', 'ad', 'ikon', 'anahtar', 'konular'};
const Set<String> _topicKeys = {
  'id',
  'ad',
  'ikon',
  'onek',
  'min_seviye',
  'anahtar',
};

/// Ağacı okur. Yapısal hata varsa `tree` null olur.
///
/// Aynı anahtar kelimenin birden çok grup veya konuda geçmesi uyarıdır.
({TopicTree? tree, List<Diagnostic> diagnostics}) parseTopicTree(
  String source,
  String file,
) {
  final parsed = parseYaml(source, file);
  if (parsed.error != null) return (tree: null, diagnostics: [parsed.error!]);

  final reader = _TreeReader(file);
  reader.read(parsed.node!);
  final diagnostics = reader.diagnostics;
  if (diagnostics.any((d) => d.isError)) {
    return (tree: null, diagnostics: diagnostics);
  }
  return (
    tree: TopicTree(
      catalog: TopicCatalog(
        groups: reader.groups,
        topics: reader.topics,
        aliases: reader.aliases,
      ),
      prefixes: Map.unmodifiable(reader.prefixes),
    ),
    diagnostics: diagnostics,
  );
}

final class _TreeReader {
  _TreeReader(this.file);

  final String file;
  final List<Diagnostic> diagnostics = [];
  final List<TopicGroup> groups = [];
  final List<Topic> topics = [];
  final Map<String, List<String>> aliases = {};
  final Map<String, String> prefixes = {};

  final Set<String> _ids = {};
  // Normalleştirilmiş anahtar kelime → geçtiği kimlikler ve ilk konumlar.
  final Map<String, Map<String, YamlNode>> _keywords = {};

  void _error(YamlNode node, String code, String message) => diagnostics.add(
    Diagnostic.at(file, node.span, code: code, message: message),
  );

  void read(YamlNode root) {
    if (root is! YamlMap) {
      _error(root, 'agac-yapi', 'kökte "surum" ve "gruplar" bekleniyor');
      return;
    }
    _checkKeys(root, _rootKeys);
    if (root['surum'] is! int) {
      _error(root, 'agac-yapi', '"surum" tam sayı olmalı');
    }
    final list = root.nodes['gruplar'];
    if (list is! YamlList || list.isEmpty) {
      _error(root, 'agac-yapi', '"gruplar" boş olmayan bir liste olmalı');
      return;
    }
    list.nodes.forEach(_readGroup);
    _reportConflicts();
  }

  void _checkKeys(YamlMap map, Set<String> allowed) {
    for (final key in map.nodes.keys.cast<YamlNode>()) {
      if (!allowed.contains(key.value)) {
        _error(key, 'agac-fazla-alan', 'tanımlanmayan alan: ${key.value}');
      }
    }
  }

  String? _string(YamlMap map, String key) {
    final value = map[key];
    if (value is String && value.trim().isNotEmpty) return value;
    _error(map, 'agac-zorunlu-alan', 'zorunlu metin alanı eksik: $key');
    return null;
  }

  String? _optionalString(YamlMap map, String key) {
    final value = map[key];
    if (value == null || value is String) return value as String?;
    _error(map.nodes[key]!, 'agac-yapi', '"$key" metin olmalı');
    return null;
  }

  bool _claimId(YamlMap map, String id) {
    if (_ids.add(id)) return true;
    _error(map.nodes['id']!, 'agac-ayni-id', 'kimlik yinelenmiş: $id');
    return false;
  }

  void _readKeywords(YamlMap map, String id) {
    final list = map.nodes['anahtar'];
    if (list is! YamlList) {
      _error(map, 'agac-zorunlu-alan', '"anahtar" listesi eksik: $id');
      return;
    }
    final values = <String>[];
    for (final node in list.nodes) {
      final value = node.value;
      if (value is! String || normalizeForSearch(value).isEmpty) {
        _error(node, 'agac-yapi', 'anahtar kelime boş olmayan metin olmalı');
        continue;
      }
      values.add(value);
      _keywords
          .putIfAbsent(normalizeForSearch(value), () => {})
          .putIfAbsent(id, () => node);
    }
    aliases[id] = values;
  }

  void _readGroup(YamlNode node) {
    if (node is! YamlMap) {
      _error(node, 'agac-yapi', 'grup bir eşleme olmalı');
      return;
    }
    _checkKeys(node, _groupKeys);
    final id = _string(node, 'id');
    final name = _string(node, 'ad');
    final icon = _optionalString(node, 'ikon');
    if (id == null || name == null) return;
    if (!_groupId.hasMatch(id)) {
      _error(node.nodes['id']!, 'agac-kimlik', 'geçersiz grup kimliği: $id');
      return;
    }
    if (!_claimId(node, id)) return;
    _readKeywords(node, id);
    groups.add(
      TopicGroup(id: id, name: name, order: groups.length, icon: icon),
    );

    final list = node.nodes['konular'];
    if (list is! YamlList || list.isEmpty) {
      _error(node, 'agac-zorunlu-alan', '"konular" listesi boş: $id');
      return;
    }
    for (final topic in list.nodes) {
      _readTopic(topic, id);
    }
  }

  void _readTopic(YamlNode node, String groupId) {
    if (node is! YamlMap) {
      _error(node, 'agac-yapi', 'konu bir eşleme olmalı');
      return;
    }
    _checkKeys(node, _topicKeys);
    final id = _string(node, 'id');
    final name = _string(node, 'ad');
    final prefix = _string(node, 'onek');
    final levelName = _string(node, 'min_seviye');
    final icon = _optionalString(node, 'ikon');
    if (id == null || name == null || prefix == null || levelName == null) {
      return;
    }
    if (!_topicId.hasMatch(id) || !id.startsWith('$groupId.')) {
      _error(
        node.nodes['id']!,
        'agac-kimlik',
        'konu kimliği "$groupId." ile başlamalı: $id',
      );
      return;
    }
    if (!_prefix.hasMatch(prefix)) {
      _error(node.nodes['onek']!, 'agac-onek', 'geçersiz önek: $prefix');
      return;
    }
    if (prefixes.containsValue(prefix)) {
      _error(node.nodes['onek']!, 'agac-onek', 'önek yinelenmiş: $prefix');
      return;
    }
    final level = AgeLevel.values.asNameMap()[levelName];
    if (level == null) {
      _error(
        node.nodes['min_seviye']!,
        'agac-seviye',
        'geçersiz seviye: $levelName',
      );
      return;
    }
    if (!_claimId(node, id)) return;
    prefixes[id] = prefix;
    _readKeywords(node, id);
    topics.add(
      Topic(
        id: id,
        groupId: groupId,
        name: name,
        order: topics.length,
        minLevel: level,
        icon: icon,
      ),
    );
  }

  void _reportConflicts() {
    for (final MapEntry(:key, value: owners) in _keywords.entries) {
      if (owners.length < 2) continue;
      diagnostics.add(
        Diagnostic.at(
          file,
          owners.values.elementAt(1).span,
          code: 'anahtar-cakismasi',
          severity: Severity.warning,
          message:
              "'$key' anahtar kelimesi birden çok yerde: "
              '${owners.keys.join(', ')}',
        ),
      );
    }
  }
}
