/// Yarışmanın konu seçimi: Karışık ya da seçili konular.
///
/// Konudaki "Karışık" zorluktaki karışıktan ([Difficulty.mixed]) ayrı bir
/// alandır; dört kombinasyon da geçerlidir.
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import 'levels.dart';
import 'topic.dart';

/// Konu seçimi.
@immutable
sealed class TopicSelection {
  const TopicSelection();

  /// Karışık (bütün konular).
  static const TopicSelection mixed = MixedTopics();

  /// Seçili konu kimlikleri (grup veya alt konu); Karışık'ta boş küme.
  Set<String> get ids;

  /// Soru seçiminde kullanılacak alt konu kimlikleri: Karışık'ta boş küme
  /// (bütün konular), seçili kipte gruplar alt konularına açılmış hâli.
  ///
  /// Bilinmeyen kimlik [ArgumentError] verir ([TopicCatalog.expand]).
  Set<String> expandWith(TopicCatalog catalog);
}

/// Karışık: bütün konular.
final class MixedTopics extends TopicSelection {
  /// Karışık seçim.
  const MixedTopics();

  @override
  Set<String> get ids => const {};

  @override
  Set<String> expandWith(TopicCatalog catalog) => const {};

  @override
  bool operator ==(Object other) => other is MixedTopics;

  @override
  int get hashCode => (MixedTopics).hashCode;

  @override
  String toString() => 'MixedTopics';
}

/// Seçili konular. Küme boş olamaz: boş seçim "Karışık" ile karışmasın.
final class SelectedTopics extends TopicSelection {
  /// [ids] grup veya alt konu kimlikleridir; kopyalanır. Boşsa ya da boş
  /// kimlik içeriyorsa [ArgumentError].
  factory SelectedTopics(Iterable<String> ids) {
    final set = Set<String>.unmodifiable(ids);
    if (set.isEmpty) {
      throw ArgumentError.value(ids, 'ids', 'en az bir konu seçilmeli');
    }
    if (set.any((id) => id.isEmpty)) {
      throw ArgumentError.value(ids, 'ids', 'boş konu kimliği');
    }
    return SelectedTopics._(set);
  }

  const SelectedTopics._(this.ids);

  @override
  final Set<String> ids;

  @override
  Set<String> expandWith(TopicCatalog catalog) => catalog.expand(ids);

  static const SetEquality<String> _equality = SetEquality<String>();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectedTopics && _equality.equals(other.ids, ids);

  @override
  int get hashCode => _equality.hash(ids);

  @override
  String toString() => 'SelectedTopics(${(ids.toList()..sort()).join(', ')})';
}
