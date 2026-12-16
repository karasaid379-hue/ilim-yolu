/// Tur için soru seçimi.
library;

import 'dart:math';

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import '../user/models.dart' show ProfileSettings;
import 'levels.dart';
import 'topic_selection.dart';

/// Bir turun soru seçim ölçütleri.
///
/// Turlar için tek giriş [QuestionCriteria.forRound]'dur: hem soru sayısı
/// (`QuestionRepository.count`) hem seçim (`QuestionRepository.pick`) aynı
/// ölçütle yapılır, böylece "kaç soru var" ile turda gelen soru sayısı
/// ayrışmaz.
@immutable
final class QuestionCriteria {
  /// Ölçüt oluşturur. Kümeler ve listeler kopyalanır, değiştirilemez.
  ///
  /// Negatif [count] [RangeError] verir.
  factory QuestionCriteria({
    required AgeLevel level,
    required int count,
    Difficulty difficulty = Difficulty.mixed,
    Iterable<String> topicIds = const [],
    Iterable<Set<String>> recentRounds = const [],
  }) {
    RangeError.checkNotNegative(count, 'count');
    return QuestionCriteria._(
      level: level,
      count: count,
      difficulty: difficulty,
      topicIds: Set.unmodifiable(topicIds),
      recentRounds: List.unmodifiable([
        for (final round in recentRounds) Set<String>.unmodifiable(round),
      ]),
    );
  }

  /// Bir tur için ölçüt: seviye, konu seçimi, zorluk, soru sayısı ve son
  /// turların soruları.
  ///
  /// [topics] `RoundConfig.topics` gibi alt konulara açılmış olmalıdır;
  /// Karışık boş kimlik kümesi olur. [recentRounds] tur başına sorulan soru
  /// kimlikleridir, yeniden eskiye (0. en yeni tur).
  ///
  /// [count] 0 ile [maxRoundCount] (50, `RoundConfig`'in üst sınırı) arasında
  /// olmalıdır ([RangeError]): seçim akışının maliyet ağırlıkları sözlük
  /// sırasını n ≤ 50 için kesin sağlar.
  factory QuestionCriteria.forRound({
    required AgeLevel level,
    required TopicSelection topics,
    required Difficulty difficulty,
    required int count,
    List<Set<String>> recentRounds = const [],
  }) {
    RangeError.checkValueInInterval(count, 0, maxRoundCount, 'count');
    return QuestionCriteria(
      level: level,
      count: count,
      difficulty: difficulty,
      topicIds: topics.ids,
      recentRounds: recentRounds,
    );
  }

  /// Bir turdaki en çok soru ([ProfileSettings.maxCount]).
  static const int maxRoundCount = ProfileSettings.maxCount;

  const QuestionCriteria._({
    required this.level,
    required this.count,
    required this.difficulty,
    required this.topicIds,
    required this.recentRounds,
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

  /// Son turlarda sorulan sorular, tur başına bir küme, yeniden eskiye
  /// (0. en yeni). Bu sorular ancak hiç sorulmamış soru yetmezse seçilir;
  /// önce en eski turunkiler serbest kalır.
  final List<Set<String>> recentRounds;

  static const SetEquality<String> _setEquality = SetEquality<String>();
  static const ListEquality<Set<String>> _roundsEquality =
      ListEquality<Set<String>>(SetEquality<String>());

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionCriteria &&
          other.level == level &&
          other.count == count &&
          other.difficulty == difficulty &&
          _setEquality.equals(other.topicIds, topicIds) &&
          _roundsEquality.equals(other.recentRounds, recentRounds);

  @override
  int get hashCode => Object.hash(
    level,
    count,
    difficulty,
    _setEquality.hash(topicIds),
    _roundsEquality.hash(recentRounds),
  );

  @override
  String toString() =>
      'QuestionCriteria(${level.name}, ${difficulty.name}, $count, '
      'topics: ${topicIds.length}, recentRounds: ${recentRounds.length})';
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
/// Sayı her zaman `n = min(istenen, havuz)`dur; aşağıdaki kurallar yumuşaktır
/// ve yalnız n'e ulaşmayı bozmadıkları ölçüde uygulanır. Öncelik sırası
/// (`docs/02-oyun-akisi.md`, "Soru seçimi"):
///
/// 1. **Zorluk kotası:** Karışık zorlukta her zorluğa `⌊n/3⌋`, kalan kolaydan
///    başlayarak. Kota bütün havuza göre hesaplanır; eksik zorluğun açığı en
///    yakın zorluğa geçer (orta için önce kolay, sonra zor).
/// 2. **Tavan:** konu grubu ve alt konu ayrı ayrı. Uygun (süzgeç sonrası
///    adayı olan) birim sayısı 3 ve üstüyse birim başına `max(1, ⌊0,4n⌋)`
///    soru (önce grup, sonra alt konu); 2 birimde olabildiğince eşit (birim
///    başına en çok `⌈n/2⌉`; %40 tavanlarından sonra gelir); 1 birimde bütün
///    sorular o birimden.
/// 3. **Tazelik:** önce son turlarda hiç sorulmamış sorular, sonra en eski
///    turunkiler; en yeni turun soruları en son. Bir sorunun yaşı onu içeren
///    en yeni turdur.
/// 4. **Grup dengesi**, 5. **alt konu dengesi** (en küçük kareler toplamı).
///
/// Hepsi tek bir en küçük maliyetli akışla çözülür: her soru en ucuz artıran
/// yolla eklenir, gerekirse önceki sorular başka alt konuya ya da aynı
/// zorlukta başka hücreye kaydırılır. Maliyet üç bileşenli ve sözlük
/// sıralıdır (tavan, tazelik, denge); bileşen içi ağırlıklar n ≤ 50 için
/// sözlük sırasını kesin sağlar ve taşmaz. Sonuç kolaydan zora sıralanır.
final class QuestionSampler {
  /// [random] verilmezse her çağrıda farklı seçim yapılır.
  ///
  /// [debugBacktrackLimit] yalnız testler içindir: artıran yolun geri
  /// izlemesindeki adım sınırını düşürür (verilmezse ağın düğüm sayısından
  /// hesaplanır).
  QuestionSampler({Random? random, @visibleForTesting this.debugBacktrackLimit})
    : _random = random ?? Random();

  final Random _random;

  /// Geri izleme adım sınırı (testler için); `null` ise hesaplanır.
  final int? debugBacktrackLimit;

  // Açığı olan zorluğun sorularının alınacağı sıra: en yakından uzağa.
  static const Map<Difficulty, List<Difficulty>> _fallback = {
    Difficulty.easy: [Difficulty.medium, Difficulty.hard],
    Difficulty.medium: [Difficulty.easy, Difficulty.hard],
    Difficulty.hard: [Difficulty.medium, Difficulty.easy],
  };

  /// Tazelikte ayrı basamak sayılan en çok tur. Daha eski turlar en eski
  /// basamağa katılır (ağırlıklar taşmasın diye).
  static const int _maxTiers = 8;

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

    final demand = _demand(pool, criteria.difficulty, count);
    final freshness = _freshnessWeights(criteria.recentRounds);
    final picked = _Flow(
      pool: pool,
      demand: demand,
      count: count,
      freshness: (id) => freshness[id] ?? 0,
      random: _random,
      backtrackLimit: debugBacktrackLimit,
    ).run();
    return _ordered(picked, criteria.difficulty);
  }

  bool _matches(QuestionCandidate candidate, QuestionCriteria criteria) =>
      Difficulty.concrete.contains(candidate.difficulty) &&
      (criteria.topicIds.isEmpty ||
          criteria.topicIds.contains(candidate.topicId)) &&
      (criteria.difficulty == Difficulty.mixed ||
          criteria.difficulty == candidate.difficulty);

  /// Her zorluktan kaç soru alınacağı: kota, ardından açığın en yakın
  /// zorluklara aktarılması. Toplam her zaman [count]'tur.
  Map<Difficulty, int> _demand(
    List<QuestionCandidate> pool,
    Difficulty difficulty,
    int count,
  ) {
    if (difficulty != Difficulty.mixed) return {difficulty: count};
    final available = <Difficulty, int>{};
    for (final candidate in pool) {
      available.update(candidate.difficulty, (n) => n + 1, ifAbsent: () => 1);
    }
    final base = count ~/ Difficulty.concrete.length;
    final remainder = count % Difficulty.concrete.length;
    final quotas = {
      for (final (index, value) in Difficulty.concrete.indexed)
        value: base + (index < remainder ? 1 : 0),
    };
    final demand = {for (final value in Difficulty.concrete) value: 0};
    void take(Difficulty wanted, Difficulty from) {
      final amount = min(quotas[wanted]!, available[from] ?? 0);
      if (amount <= 0) return;
      quotas[wanted] = quotas[wanted]! - amount;
      available[from] = available[from]! - amount;
      demand[from] = demand[from]! + amount;
    }

    // Önce her zorluğun kendi kotası.
    for (final value in Difficulty.concrete) {
      take(value, value);
    }
    // Sonra karşılanamayan kota, yakın zorluklardan.
    for (final value in Difficulty.concrete) {
      for (final other in _fallback[value]!) {
        take(value, other);
      }
    }
    return demand;
  }

  /// Son turlardaki soruların tazelik ağırlığı; hiç sorulmamış soru 0.
  ///
  /// En eski basamak 1, her yeni basamak bir öncekinin [_radix] katıdır:
  /// en çok 50 soruluk bir seçimde daha yeni bir turdan tek soru, daha eski
  /// turlardan alınan bütün sorulardan pahalıdır.
  static Map<String, int> _freshnessWeights(List<Set<String>> rounds) {
    final depth = min(rounds.length, _maxTiers);
    final weights = <String, int>{};
    for (final (age, round) in rounds.indexed) {
      final steps = depth - 1 - min(age, depth - 1);
      var weight = 1;
      for (var i = 0; i < steps; i++) {
        weight *= _radix;
      }
      for (final id in round) {
        // Turlar yeniden eskiye geldiği için ilk yazılan en yeni turdur.
        weights.putIfAbsent(id, () => weight);
      }
    }
    return weights;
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

/// Sözlük sırasının kesin olduğu en büyük soru sayısı.
const int _maxExactCount = 50;

/// Bir bileşen içinde üst basamağın alt basamağa oranı: alt basamaktaki
/// toplam (en çok n ≤ 50 birim) üst basamağın tek biriminden küçük kalır.
const int _radix = _maxExactCount + 1;

/// Grup dengesinin alt konu dengesine oranı: alt konu kareler toplamı en çok
/// n² ≤ 2500'dür.
const int _balanceRadix = _maxExactCount * _maxExactCount + 1;

/// Sözlük sıralı maliyet: (tavan aşımı, tazelik, denge).
///
/// Tavan bileşeninde grup %40 aşımı [_radix]², alt konu %40 aşımı [_radix],
/// iki birimdeki eşitlik aşımı 1 ağırlık alır.
typedef _Cost = (int, int, int);

bool _less(_Cost a, _Cost b) {
  if (a.$1 != b.$1) return a.$1 < b.$1;
  if (a.$2 != b.$2) return a.$2 < b.$2;
  return a.$3 < b.$3;
}

_Cost _plus(_Cost a, _Cost b) => (a.$1 + b.$1, a.$2 + b.$2, a.$3 + b.$3);

_Cost _minus(_Cost a, _Cost b) => (a.$1 - b.$1, a.$2 - b.$2, a.$3 - b.$3);

/// Aynı alt konu, zorluk ve tazelik ağırlığındaki adaylar.
final class _Cell {
  _Cell(this.topic, this.difficulty, this.freshness);

  final int topic;
  final int difficulty;
  final int freshness;

  /// Karıştırılmış adaylar; ilk [used] tanesi seçilir.
  final List<QuestionCandidate> queue = [];
  int used = 0;
}

/// Alt konuya gelen yolda bir önceki düğüm: ya bir hücre (zorluktan ileri)
/// ya da bir grup (gruptan geri, o alt konudan bir soru çıkar).
typedef _TopicStep = ({_Cell? cell, int? group});

/// Zorluk talebini (alt konu, zorluk, tazelik) hücrelerine en küçük maliyetle
/// paylaştıran akış (ardışık en kısa yol, Bellman-Ford).
///
/// Ağ: kaynak → zorluk (talep kadar) → hücre (tazelik ağırlığı) → alt konu →
/// grup (alt konu tavanı ve dengesi, dışbükey) → hedef (grup tavanı ve
/// dengesi, dışbükey). Toplam talep havuzdaki arzı aşmadığı için akış her
/// zaman talebin tamamına ulaşır.
final class _Flow {
  _Flow({
    required List<QuestionCandidate> pool,
    required Map<Difficulty, int> demand,
    required int count,
    required int Function(String id) freshness,
    required Random random,
    this._backtrackLimit,
  }) : _cap = max(1, count * 4 ~/ 10),
       _half = (count + 1) ~/ 2,
       _remaining = [
         for (final difficulty in Difficulty.concrete) demand[difficulty] ?? 0,
       ] {
    final groups = <String, int>{};
    final topics = <String, int>{};
    final cells = <(int, int, int), _Cell>{};
    // Karıştırılmış sıra: eşit maliyetli seçenekler arasında önce gelen
    // seçilir, hücre içinde de önce gelen aday alınır.
    for (final candidate in [...pool]..shuffle(random)) {
      final group = groups.putIfAbsent(candidate.groupId, () => groups.length);
      final topic = topics.putIfAbsent(candidate.topicId, () {
        _topicGroup.add(group);
        return topics.length;
      });
      final difficulty = Difficulty.concrete.indexOf(candidate.difficulty);
      final weight = freshness(candidate.id);
      cells
          .putIfAbsent((
            topic,
            difficulty,
            weight,
          ), () => _Cell(topic, difficulty, weight))
          .queue
          .add(candidate);
    }
    _cells = cells.values.toList(growable: false);
    _topicCount = List.filled(topics.length, 0);
    _groupCount = List.filled(groups.length, 0);
    _topicWeight = _capWeight(topics.length, _radix);
    _groupWeight = _capWeight(groups.length, _radix * _radix);
  }

  /// %40 tavanı ([_cap]) 3 ve üstü birimde, eşitlik ([_half]) 2 birimde.
  static int _capWeight(int units, int weight) => switch (units) {
    >= 3 => weight,
    2 => 1,
    _ => 0,
  };

  /// 3 ve üstü birimde birim başına tavan.
  final int _cap;

  /// Geri izleme adım sınırı (testler için); `null` ise ağdan hesaplanır.
  final int? _backtrackLimit;

  /// 2 birimde birim başına tavan: olabildiğince eşit.
  final int _half;
  final List<int> _remaining;
  final List<int> _topicGroup = [];
  late final List<_Cell> _cells;
  late final List<int> _topicCount;
  late final List<int> _groupCount;
  late final int _topicWeight;
  late final int _groupWeight;

  /// Seçilen adaylar.
  List<QuestionCandidate> run() {
    var left = _remaining.sum;
    while (left > 0) {
      if (!_augment()) {
        // Talep arzı aşmadığı için olmamalı.
        throw StateError('soru seçiminde artıran yol bulunamadı');
      }
      left--;
    }
    return [for (final cell in _cells) ...cell.queue.take(cell.used)];
  }

  /// [weight] ağırlıklı birimde [count]. sorudan sonra eklenen sorunun
  /// tavan aşımı.
  int _excess(int weight, int count) => switch (weight) {
    0 => 0,
    1 => count + 1 > _half ? 1 : 0,
    _ => count + 1 > _cap ? weight : 0,
  };

  /// Alt konuya bir soru eklemenin maliyeti (o anki sayısı [count]).
  _Cost _topicAdd(int count) =>
      (_excess(_topicWeight, count), 0, 2 * count + 1);

  /// Gruba bir soru eklemenin maliyeti: grup tavanı alt konu tavanından,
  /// grup dengesi alt konu dengesinden önce gelir.
  _Cost _groupAdd(int count) =>
      (_excess(_groupWeight, count), 0, _balanceRadix * (2 * count + 1));

  /// Bir soru daha ekleyen en ucuz yolu bulup uygular.
  bool _augment() {
    const zero = (0, 0, 0);
    final difficulties = Difficulty.concrete.length;
    final toDifficulty = List<_Cost?>.filled(difficulties, null);
    final toTopic = List<_Cost?>.filled(_topicCount.length, null);
    final toGroup = List<_Cost?>.filled(_groupCount.length, null);
    // Yolda bir önceki düğüm. Zorluk için null: yolun başı.
    final beforeDifficulty = List<_Cell?>.filled(difficulties, null);
    final beforeTopic = List<_TopicStep?>.filled(_topicCount.length, null);
    final beforeGroup = List<int>.filled(_groupCount.length, -1);
    for (var d = 0; d < difficulties; d++) {
      if (_remaining[d] > 0) toDifficulty[d] = zero;
    }

    bool better(_Cost? current, _Cost candidate) =>
        current == null || _less(candidate, current);

    // Olumsuz döngü olmadığı sürece en çok düğüm sayısı kadar tur yeter.
    final limit = difficulties + toTopic.length + toGroup.length + 1;
    var changed = true;
    for (var pass = 0; changed; pass++) {
      if (pass > limit) throw StateError('soru seçiminde olumsuz döngü');
      changed = false;
      for (final cell in _cells) {
        final weight = (0, cell.freshness, 0);
        final from = toDifficulty[cell.difficulty];
        if (from != null && cell.used < cell.queue.length) {
          final distance = _plus(from, weight);
          if (better(toTopic[cell.topic], distance)) {
            toTopic[cell.topic] = distance;
            beforeTopic[cell.topic] = (cell: cell, group: null);
            changed = true;
          }
        }
        final back = toTopic[cell.topic];
        if (back != null && cell.used > 0) {
          final distance = _minus(back, weight);
          if (better(toDifficulty[cell.difficulty], distance)) {
            toDifficulty[cell.difficulty] = distance;
            beforeDifficulty[cell.difficulty] = cell;
            changed = true;
          }
        }
      }
      for (var topic = 0; topic < _topicCount.length; topic++) {
        final group = _topicGroup[topic];
        final count = _topicCount[topic];
        final here = toTopic[topic];
        if (here != null) {
          final distance = _plus(here, _topicAdd(count));
          if (better(toGroup[group], distance)) {
            toGroup[group] = distance;
            beforeGroup[group] = topic;
            changed = true;
          }
        }
        final there = toGroup[group];
        if (there != null && count > 0) {
          final distance = _minus(there, _topicAdd(count - 1));
          if (better(toTopic[topic], distance)) {
            toTopic[topic] = distance;
            beforeTopic[topic] = (cell: null, group: group);
            changed = true;
          }
        }
      }
    }

    var end = -1;
    _Cost? best;
    for (var group = 0; group < _groupCount.length; group++) {
      final distance = toGroup[group];
      if (distance == null) continue;
      final cost = _plus(distance, _groupAdd(_groupCount[group]));
      if (best == null || _less(cost, best)) {
        end = group;
        best = cost;
      }
    }
    if (end < 0) return false;

    _groupCount[end]++;
    var topic = beforeGroup[end];
    _topicCount[topic]++;
    // En kısa yol düğüm tekrarı içermez: her adım bir hücre ya da grup
    // geçer. Sınır, bozuk bir önceki-düğüm zincirinde sonsuz döngüyü önler.
    final maxSteps =
        _backtrackLimit ?? limit + _cells.length + _groupCount.length;
    var steps = 0;
    while (true) {
      if (++steps > maxSteps) {
        throw StateError('soru seçiminde geri izleme sınırı aşıldı');
      }
      final step = beforeTopic[topic]!;
      final cell = step.cell;
      if (cell == null) {
        // Grup içinde bir soru başka alt konudan bu alt konuya kayar.
        _topicCount[topic]--;
        topic = beforeGroup[step.group!];
        _topicCount[topic]++;
        continue;
      }
      cell.used++;
      final previous = beforeDifficulty[cell.difficulty];
      if (previous == null) {
        _remaining[cell.difficulty]--;
        return true;
      }
      // Aynı zorlukta bir soru başka hücreden bu hücreye kayar.
      previous.used--;
      topic = previous.topic;
    }
  }
}
