/// Konu ağacının değer sınıfları.
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import 'levels.dart';

/// Konu grubu (İlmihal, İman …).
@immutable
final class TopicGroup {
  /// Bir konu grubu oluşturur.
  const TopicGroup({
    required this.id,
    required this.name,
    required this.order,
    this.icon,
  });

  /// Değişmeyen kimlik (`ilmihal`).
  final String id;

  /// Görünen ad.
  final String name;

  /// Sıralama numarası.
  final int order;

  /// Simge adı.
  final String? icon;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TopicGroup &&
          other.id == id &&
          other.name == name &&
          other.order == order &&
          other.icon == icon;

  @override
  int get hashCode => Object.hash(id, name, order, icon);

  @override
  String toString() => 'TopicGroup($id)';
}

/// Alt konu (`ilmihal.namaz`).
@immutable
final class Topic {
  /// Bir alt konu oluşturur.
  const Topic({
    required this.id,
    required this.groupId,
    required this.name,
    required this.order,
    required this.minLevel,
    this.icon,
  });

  /// Değişmeyen kimlik.
  final String id;

  /// Bağlı olduğu grubun kimliği.
  final String groupId;

  /// Görünen ad.
  final String name;

  /// Sıralama numarası.
  final int order;

  /// Bu konunun sorulabileceği en küçük seviye.
  final AgeLevel minLevel;

  /// Simge adı.
  final String? icon;

  /// Konu [level] seviyesine sorulabilir mi.
  bool isAvailableFor(AgeLevel level) => level.index >= minLevel.index;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Topic &&
          other.id == id &&
          other.groupId == groupId &&
          other.name == name &&
          other.order == order &&
          other.minLevel == minLevel &&
          other.icon == icon;

  @override
  int get hashCode => Object.hash(id, groupId, name, order, minLevel, icon);

  @override
  String toString() => 'Topic($id)';
}

/// Konu gruplarının, alt konuların ve takma adların değişmez kataloğu.
///
/// Bütün sorgular eşzamanlıdır; Akıllı Rehber bağlamı da bunu kullanır.
@immutable
final class TopicCatalog {
  /// Bir katalog oluşturur. Listeler kopyalanır ve sıralanır.
  ///
  /// [aliases] anahtarı grup veya alt konu kimliğidir.
  /// Yinelenen kimlik ya da bilinmeyen grup [ArgumentError] verir.
  factory TopicCatalog({
    required Iterable<TopicGroup> groups,
    required Iterable<Topic> topics,
    Map<String, Iterable<String>> aliases = const {},
  }) {
    final sortedGroups = groups.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final sortedTopics = topics.toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    final groupIds = <String>{};
    for (final group in sortedGroups) {
      if (!groupIds.add(group.id)) {
        throw ArgumentError.value(group.id, 'groups', 'yinelenen grup');
      }
    }
    final topicIds = <String>{};
    for (final topic in sortedTopics) {
      if (groupIds.contains(topic.id) || !topicIds.add(topic.id)) {
        throw ArgumentError.value(topic.id, 'topics', 'yinelenen konu');
      }
      if (!groupIds.contains(topic.groupId)) {
        throw ArgumentError.value(topic.groupId, 'topics', 'bilinmeyen grup');
      }
    }

    return TopicCatalog._(
      List.unmodifiable(sortedGroups),
      List.unmodifiable(sortedTopics),
      Map.unmodifiable({
        for (final entry in aliases.entries)
          entry.key: List<String>.unmodifiable(entry.value),
      }),
    );
  }

  const TopicCatalog._(this.groups, this.topics, this.aliases);

  /// Gruplar, sıralı.
  final List<TopicGroup> groups;

  /// Alt konular, sıralı.
  final List<Topic> topics;

  /// Grup veya alt konu kimliğinden takma adlara.
  final Map<String, List<String>> aliases;

  /// Kimliği verilen grup; yoksa null.
  TopicGroup? groupById(String id) =>
      groups.firstWhereOrNull((group) => group.id == id);

  /// Kimliği verilen alt konu; yoksa null.
  Topic? topicById(String id) =>
      topics.firstWhereOrNull((topic) => topic.id == id);

  /// Bir grubun alt konuları.
  List<Topic> topicsInGroup(String groupId) =>
      List.unmodifiable(topics.where((topic) => topic.groupId == groupId));

  /// [level] seviyesine sorulabilecek alt konular.
  List<Topic> topicsFor(AgeLevel level) =>
      List.unmodifiable(topics.where((topic) => topic.isAvailableFor(level)));

  /// Grup veya alt konu kimliğinin takma adları.
  List<String> aliasesOf(String id) => aliases[id] ?? const [];

  /// Grup kimliklerini alt konularına açar; alt konu kimlikleri aynen kalır.
  ///
  /// Bilinmeyen kimlik [ArgumentError] verir: sessizce atlanırsa boş küme
  /// "bütün konular" anlamına gelirdi.
  Set<String> expand(Iterable<String> ids) {
    final result = <String>{};
    for (final id in ids) {
      if (groupById(id) != null) {
        result.addAll(topicsInGroup(id).map((topic) => topic.id));
      } else if (topicById(id) != null) {
        result.add(id);
      } else {
        throw ArgumentError.value(id, 'ids', 'bilinmeyen konu');
      }
    }
    return Set.unmodifiable(result);
  }

  static const DeepCollectionEquality _equality = DeepCollectionEquality();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TopicCatalog &&
          _equality.equals(other.groups, groups) &&
          _equality.equals(other.topics, topics) &&
          _equality.equals(other.aliases, aliases);

  @override
  int get hashCode => Object.hash(
    _equality.hash(groups),
    _equality.hash(topics),
    _equality.hash(aliases),
  );
}
