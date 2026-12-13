/// Tur için soru seçimi.
library;

import 'dart:math';

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import 'levels.dart';

/// Bir turun soru seçim ölçütleri.
@immutable
final class QuestionCriteria {
  /// Ölçüt oluşturur. Kümeler kopyalanır.
  factory QuestionCriteria({
    required AgeLevel level,
    required int count,
    Difficulty difficulty = Difficulty.mixed,
    Iterable<String> topicIds = const [],
    Iterable<String> recentQuestionIds = const [],
  }) {
    RangeError.checkNotNegative(count, 'count');
    return QuestionCriteria._(
      level: level,
      count: count,
      difficulty: difficulty,
      topicIds: Set.unmodifiable(topicIds),
      recentQuestionIds: Set.unmodifiable(recentQuestionIds),
    );
  }

  const QuestionCriteria._({
    required this.level,
    required this.count,
    required this.difficulty,
    required this.topicIds,
    required this.recentQuestionIds,
  });

  /// Oyuncunun seviyesi.
  final AgeLevel level;

  /// İstenen soru sayısı.
  final int count;

  /// Zorluk; [Difficulty.mixed] dengeli dağılım demektir.
  final Difficulty difficulty;

  /// Alt konu kimlikleri; boş küme bütün konular (Karışık). Grup kimlikleri
  /// önceden `TopicCatalog.expand` ile açılmalıdır.
  final Set<String> topicIds;

  /// Son turlarda sorulanlar; yalnızca yeni soru yetmezse tekrar seçilir.
  final Set<String> recentQuestionIds;

  static const SetEquality<String> _equality = SetEquality<String>();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionCriteria &&
          other.level == level &&
          other.count == count &&
          other.difficulty == difficulty &&
          _equality.equals(other.topicIds, topicIds) &&
          _equality.equals(other.recentQuestionIds, recentQuestionIds);

  @override
  int get hashCode => Object.hash(
    level,
    count,
    difficulty,
    _equality.hash(topicIds),
    _equality.hash(recentQuestionIds),
  );
}

/// Seçime aday bir sorunun dengeleme için gereken bilgileri.
@immutable
final class QuestionCandidate {
  /// Bir aday oluşturur.
  const QuestionCandidate({
    required this.id,
    required this.topicId,
    required this.groupId,
    required this.difficulty,
  });

  /// Soru kimliği.
  final String id;

  /// Alt konu kimliği.
  final String topicId;

  /// Konu grubu kimliği.
  final String groupId;

  /// Zorluk.
  final Difficulty difficulty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionCandidate &&
          other.id == id &&
          other.topicId == topicId &&
          other.groupId == groupId &&
          other.difficulty == difficulty;

  @override
  int get hashCode => Object.hash(id, topicId, groupId, difficulty);
}

/// Adaylardan dengeli ve tekrarsız soru seçer. Aynı tohum aynı sonucu verir.
///
/// - Sorular gruplar arasında, adayların izin verdiği en dengeli biçimde
///   paylaştırılır; grup içinde alt konular arasında da aynı ölçüyle dağıtılır.
/// - Karışık zorlukta her zorluğa n/3 kota verilir (artan kolaydan başlayarak),
///   yetmeyen kota en yakın zorluğa aktarılır ve sonuç kolaydan zora sıralanır.
///   Grup ve alt konu dengesi zorluk sayılarını değiştirmez.
/// - Son turlarda sorulmamış sorular tükenmeden sorulmuş olanlar seçilmez.
final class QuestionSampler {
  /// [random] verilmezse her çağrıda farklı seçim yapılır.
  QuestionSampler({Random? random}) : _random = random ?? Random();

  final Random _random;

  // Açığı olan zorluğun sorularının alınacağı sıra: en yakından uzağa.
  static const Map<Difficulty, List<Difficulty>> _fallback = {
    Difficulty.easy: [Difficulty.medium, Difficulty.hard],
    Difficulty.medium: [Difficulty.easy, Difficulty.hard],
    Difficulty.hard: [Difficulty.medium, Difficulty.easy],
  };

  /// [criteria] için soru kimliklerini sorulacakları sırada döndürür.
  ///
  /// [candidates] seviyeye göre önceden süzülmüş olmalıdır; konu, zorluk ve
  /// yinelenen kimlik süzgeci burada da uygulanır. Yeterli soru yoksa olan
  /// kadarı döner.
  List<String> sample(
    Iterable<QuestionCandidate> candidates,
    QuestionCriteria criteria,
  ) {
    final seen = <String>{};
    final pool = [
      for (final candidate in candidates)
        if (_matches(candidate, criteria) && seen.add(candidate.id)) candidate,
    ];
    final count = min(criteria.count, pool.length);
    if (count == 0) return const [];

    final fresh = <QuestionCandidate>[];
    final recent = <QuestionCandidate>[];
    for (final candidate in pool) {
      (criteria.recentQuestionIds.contains(candidate.id) ? recent : fresh).add(
        candidate,
      );
    }

    final quotas = _quotas(criteria.difficulty, count);
    final balance = _Balance(pool, _random);
    final picked = <QuestionCandidate>[];
    for (final tier in [fresh, recent]) {
      _draw(tier, quotas, balance, picked, count);
    }

    return _ordered(picked, criteria.difficulty);
  }

  bool _matches(QuestionCandidate candidate, QuestionCriteria criteria) =>
      (criteria.topicIds.isEmpty ||
          criteria.topicIds.contains(candidate.topicId)) &&
      (criteria.difficulty == Difficulty.mixed ||
          criteria.difficulty == candidate.difficulty);

  Map<Difficulty, int> _quotas(Difficulty difficulty, int count) {
    if (difficulty != Difficulty.mixed) return {difficulty: count};
    final base = count ~/ Difficulty.concrete.length;
    final remainder = count % Difficulty.concrete.length;
    return {
      for (final (index, value) in Difficulty.concrete.indexed)
        value: base + (index < remainder ? 1 : 0),
    };
  }

  /// [tier] içinden kotalara göre seçer; [quotas] kalan miktara güncellenir.
  void _draw(
    List<QuestionCandidate> tier,
    Map<Difficulty, int> quotas,
    _Balance balance,
    List<QuestionCandidate> picked,
    int count,
  ) {
    final queues = <_Cell, List<QuestionCandidate>>{};
    final available = <Difficulty, int>{};
    for (final candidate in [...tier]..shuffle(_random)) {
      queues
          .putIfAbsent((candidate.topicId, candidate.difficulty), () => [])
          .add(candidate);
      available.update(candidate.difficulty, (n) => n + 1, ifAbsent: () => 1);
    }

    final demand = _demand(available, quotas, count - picked.length);
    final allocation = balance.allocate({
      for (final MapEntry(:key, :value) in queues.entries) key: value.length,
    }, demand);
    for (final MapEntry(key: cell, value: amount) in allocation.entries) {
      picked.addAll(queues[cell]!.take(amount));
    }
  }

  /// Bu aşamada her zorluktan kaç soru alınacağı. Hangi konudan alınacağı
  /// sonra belirlenir; böylece denge zorluk sayılarını etkilemez.
  Map<Difficulty, int> _demand(
    Map<Difficulty, int> available,
    Map<Difficulty, int> quotas,
    int room,
  ) {
    final demand = {for (final value in Difficulty.concrete) value: 0};
    var free = room;
    void take(Difficulty wanted, Difficulty from) {
      final amount = min(min(quotas[wanted]!, available[from] ?? 0), free);
      if (amount <= 0) return;
      quotas[wanted] = quotas[wanted]! - amount;
      available[from] = available[from]! - amount;
      demand[from] = demand[from]! + amount;
      free -= amount;
    }

    // Önce her zorluğun kendi kotası.
    for (final difficulty in quotas.keys.toList()) {
      take(difficulty, difficulty);
    }
    // Sonra karşılanamayan kota, yakın zorluklardan.
    for (final difficulty in quotas.keys.toList()) {
      for (final other in _fallback[difficulty]!) {
        take(difficulty, other);
      }
    }
    return demand;
  }

  List<String> _ordered(List<QuestionCandidate> picked, Difficulty difficulty) {
    final shuffled = [...picked]..shuffle(_random);
    if (difficulty != Difficulty.mixed) {
      return [for (final candidate in shuffled) candidate.id];
    }
    return [
      for (final value in Difficulty.concrete)
        for (final candidate in shuffled)
          if (candidate.difficulty == value) candidate.id,
    ];
  }
}

/// Alt konu ve zorluk kesişimi.
typedef _Cell = (String topicId, Difficulty difficulty);

/// Grup ve alt konu başına seçilen sayısını tur boyunca tutar.
final class _Balance {
  _Balance(List<QuestionCandidate> pool, Random random) {
    final groups = {for (final c in pool) c.groupId}.toList()..shuffle(random);
    final topics = {for (final c in pool) c.topicId}.toList()..shuffle(random);
    _groups = groups;
    _topics = topics;
    _groupOf = {for (final c in pool) c.topicId: c.groupId};
    // Bir yoldaki alt konu maliyetlerinin farkından büyük: grup dengesi her
    // zaman alt konu dengesinden önce gelir.
    _groupWeight = (topics.length + 1) * (2 * pool.length + 1) + 1;
  }

  // Karıştırılmış sıra: eşit maliyetli seçenekler arasında önce gelen seçilir.
  late final List<String> _groups;
  late final List<String> _topics;
  late final Map<String, String> _groupOf;
  late final int _groupWeight;
  final Map<String, int> _groupCount = {};
  final Map<String, int> _topicCount = {};

  /// [demand] kadar soruyu (alt konu, zorluk) hücrelerine paylaştırır.
  /// [supply] hücredeki aday sayısıdır ve [demand] toplamını karşılamalıdır.
  ///
  /// Zorluk sayıları [demand] ile sabittir. Bunu bozmayan paylaştırmalar
  /// içinde önce grup toplamları, sonra alt konu toplamları olabildiğince eşit
  /// olur (en küçük kare toplamı). Her soru en ucuz artıran yolla eklenir:
  /// gerekirse önceki sorular başka alt konuya veya zorluğa kaydırılır.
  Map<_Cell, int> allocate(
    Map<_Cell, int> supply,
    Map<Difficulty, int> demand,
  ) {
    final allocation = <_Cell, int>{};
    final remaining = {...demand};
    // Bu çağrıda alt konuya verilenler; yalnızca bunlar geri alınabilir.
    final added = <String, int>{};
    var left = demand.values.sum;
    while (left > 0 && _augment(supply, allocation, remaining, added)) {
      left--;
    }
    return allocation;
  }

  /// Bir soru daha ekleyen en ucuz yolu (Bellman-Ford) bulup uygular.
  bool _augment(
    Map<_Cell, int> supply,
    Map<_Cell, int> allocation,
    Map<Difficulty, int> remaining,
    Map<String, int> added,
  ) {
    // Yol: kotası kalan zorluk → alt konu → … → alt konu → grup.
    final toDifficulty = <Difficulty, int>{
      for (final difficulty in Difficulty.concrete)
        if (remaining[difficulty]! > 0) difficulty: 0,
    };
    final toTopic = <String, int>{};
    final toGroup = <String, int>{};
    // Yolda bir önceki düğüm. Zorluk için null: yolun başı.
    final beforeDifficulty = <Difficulty, String>{};
    final beforeTopic = <String, ({Difficulty? difficulty, String? group})>{};
    final beforeGroup = <String, String>{};

    var changed = true;
    bool relax<K>(Map<K, int> distances, K node, int distance) {
      final current = distances[node];
      if (current != null && current <= distance) return false;
      distances[node] = distance;
      return changed = true;
    }

    while (changed) {
      changed = false;
      for (final topic in _topics) {
        for (final difficulty in Difficulty.concrete) {
          final cell = (topic, difficulty);
          final used = allocation[cell] ?? 0;
          final from = toDifficulty[difficulty];
          if (from != null &&
              used < (supply[cell] ?? 0) &&
              relax(toTopic, topic, from)) {
            beforeTopic[topic] = (difficulty: difficulty, group: null);
          }
          final back = toTopic[topic];
          if (back != null && used > 0) {
            if (relax(toDifficulty, difficulty, back)) {
              beforeDifficulty[difficulty] = topic;
            }
          }
        }
        final group = _groupOf[topic]!;
        final count = _topicCount[topic] ?? 0;
        final here = toTopic[topic];
        if (here != null && relax(toGroup, group, here + 2 * count + 1)) {
          beforeGroup[group] = topic;
        }
        final there = toGroup[group];
        if (there != null &&
            (added[topic] ?? 0) > 0 &&
            relax(toTopic, topic, there - (2 * count - 1))) {
          beforeTopic[topic] = (difficulty: null, group: group);
        }
      }
    }

    String? end;
    var best = 0;
    for (final group in _groups) {
      final distance = toGroup[group];
      if (distance == null) continue;
      final cost =
          distance + _groupWeight * (2 * (_groupCount[group] ?? 0) + 1);
      if (end == null || cost < best) {
        end = group;
        best = cost;
      }
    }
    if (end == null) return false;

    _groupCount.update(end, (n) => n + 1, ifAbsent: () => 1);
    var topic = beforeGroup[end]!;
    _count(topic, added, 1);
    while (true) {
      final (:difficulty, :group) = beforeTopic[topic]!;
      if (difficulty == null) {
        // Grup içinde bir soru başka alt konudan bu alt konuya kayar.
        _count(topic, added, -1);
        topic = beforeGroup[group]!;
        _count(topic, added, 1);
        continue;
      }
      allocation.update((topic, difficulty), (n) => n + 1, ifAbsent: () => 1);
      final previous = beforeDifficulty[difficulty];
      if (previous == null) {
        remaining[difficulty] = remaining[difficulty]! - 1;
        return true;
      }
      topic = previous;
      allocation[(topic, difficulty)] = allocation[(topic, difficulty)]! - 1;
    }
  }

  void _count(String topic, Map<String, int> added, int change) {
    _topicCount.update(topic, (n) => n + change, ifAbsent: () => change);
    added.update(topic, (n) => n + change, ifAbsent: () => change);
  }
}
