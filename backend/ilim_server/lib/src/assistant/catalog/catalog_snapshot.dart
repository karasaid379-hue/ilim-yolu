/// Konu kataloğu anlık görüntüsü ve parmak izi (ADR 0024 §3).
///
/// Parmak izi: grup ve konu kimliklerinin sözlük sırasına dizilmiş
/// listesinin (satır sonuyla birleştirilmiş) SHA-256 özeti, küçük harfli
/// onaltılık. Türkçe adlar parmak izine girmez. İstemci aynı formülü
/// kullanır; iki taraf aynı altın değeri test eder.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:ilim_core/ilim_core.dart';

/// [ids] (grup ve konu kimlikleri) için katalog parmak izi.
String catalogFingerprint(Iterable<String> ids) {
  final sorted = ids.toSet().toList()..sort();
  return sha256.convert(utf8.encode(sorted.join('\n'))).toString();
}

/// Bir katalog sürümünün sunucudaki anlık görüntüsü.
final class CatalogSnapshot {
  /// Bir anlık görüntü oluşturur; parmak izi içerikten hesaplanır.
  CatalogSnapshot({
    required Iterable<TopicGroup> groups,
    required Iterable<Topic> topics,
  }) : this._(List.unmodifiable(groups), List.unmodifiable(topics));

  CatalogSnapshot._(this.groups, this.topics)
    : fingerprint = catalogFingerprint([
        ...groups.map((g) => g.id),
        ...topics.map((t) => t.id),
      ]);

  /// `konu-agaci.yaml` ağacından (YAML çözülmüş hâli) üretir. Ad, sıra ve
  /// seviye bilgisi alınır; takma adlar ve önekler alınmaz.
  factory CatalogSnapshot.fromTree(Map<Object?, Object?> tree) {
    final groups = <TopicGroup>[];
    final topics = <Topic>[];
    final groupList = tree['gruplar'];
    if (groupList is! List) {
      throw const FormatException('konu ağacında "gruplar" listesi yok');
    }
    var topicOrder = 0;
    for (final (index, raw) in groupList.indexed) {
      if (raw is! Map) throw const FormatException('grup bir nesne değil');
      final groupId = raw['id'] as String;
      groups.add(
        TopicGroup(id: groupId, name: raw['ad'] as String, order: index),
      );
      final children = raw['konular'];
      if (children is! List) {
        throw FormatException('"$groupId" grubunda konular listesi yok');
      }
      for (final child in children) {
        if (child is! Map) throw const FormatException('konu bir nesne değil');
        topics.add(
          Topic(
            id: child['id'] as String,
            groupId: groupId,
            name: child['ad'] as String,
            order: topicOrder++,
            minLevel: AgeLevel.values.byName(child['min_seviye'] as String),
          ),
        );
      }
    }
    return CatalogSnapshot(groups: groups, topics: topics);
  }

  /// Anlık görüntü JSON'undan okur. Kayıtlı parmak izi içerikle
  /// uyuşmazsa [FormatException].
  factory CatalogSnapshot.fromJson(Map<String, Object?> json) {
    final snapshot = CatalogSnapshot(
      groups: [
        for (final g in (json['groups']! as List).cast<Map<String, Object?>>())
          TopicGroup(
            id: g['id']! as String,
            name: g['name']! as String,
            order: g['order']! as int,
          ),
      ],
      topics: [
        for (final t in (json['topics']! as List).cast<Map<String, Object?>>())
          Topic(
            id: t['id']! as String,
            groupId: t['groupId']! as String,
            name: t['name']! as String,
            order: t['order']! as int,
            minLevel: AgeLevel.values.byName(t['minLevel']! as String),
          ),
      ],
    );
    if (json['fingerprint'] != snapshot.fingerprint) {
      throw const FormatException('katalog parmak izi içerikle uyuşmuyor');
    }
    return snapshot;
  }

  /// Gruplar (sıralı).
  final List<TopicGroup> groups;

  /// Alt konular (sıralı).
  final List<Topic> topics;

  /// Parmak izi (katalog sürümü).
  final String fingerprint;

  /// Grup ve konu kimlikleri.
  List<String> get allIds => [
    ...groups.map((g) => g.id),
    ...topics.map((t) => t.id),
  ];

  /// `IntentValidator` için katalog (takma adsız).
  TopicCatalog toTopicCatalog() => TopicCatalog(groups: groups, topics: topics);

  /// Kararlı JSON (anahtar sırası sabit).
  Map<String, Object?> toJson() => {
    'fingerprint': fingerprint,
    'groups': [
      for (final g in groups) {'id': g.id, 'name': g.name, 'order': g.order},
    ],
    'topics': [
      for (final t in topics)
        {
          'id': t.id,
          'groupId': t.groupId,
          'name': t.name,
          'order': t.order,
          'minLevel': t.minLevel.name,
        },
    ],
  };

  /// Dosyaya yazılacak biçim (iki boşluk girintili, sonda satır sonu).
  String encode() =>
      '${const JsonEncoder.withIndent('  ').convert(toJson())}\n';
}
