/// Ekran testleri için bellek içi depolar.
library;

import 'dart:math';

import 'package:ilim_core/ilim_core.dart';

/// Bellek içi profil deposu.
final class FakeProfiles implements ProfileRepository {
  /// Depo.
  FakeProfiles({Iterable<Profile> profiles = const []}) {
    for (final p in profiles) {
      _profiles[p.id] = p;
      _nextId = p.id >= _nextId ? p.id + 1 : _nextId;
    }
  }

  final Map<int, Profile> _profiles = {};
  final Map<int, ProfileSettings> settings = {};
  int _nextId = 1;
  DateTime _now = DateTime.utc(2026, 12, 15, 12);

  /// `saveSettings` çağrıları (sırayla).
  final List<(int, ProfileSettings)> saved = [];

  /// `update` çağrıları (sırayla).
  final List<Profile> updates = [];

  DateTime _tick() => _now = _now.add(const Duration(minutes: 1));

  @override
  Future<List<Profile>> all() async => _profiles.values.toList();

  /// `byId`'den önce beklenen iş (yarış durumu testleri); yoksa beklenmez.
  Future<void> Function(int id)? beforeById;

  @override
  Future<Profile?> byId(int id) async {
    await beforeById?.call(id);
    return _profiles[id];
  }

  @override
  Future<Profile?> lastUsed() async {
    final list = _profiles.values.toList()
      ..sort((a, b) => b.lastUsedAt.compareTo(a.lastUsedAt));
    return list.firstOrNull;
  }

  @override
  Future<Profile> create({
    required String name,
    required int age,
    required String avatarId,
    ThemeChoice themeChoice = ThemeChoice.auto,
  }) async {
    if (failWrites) throw StateError('sahte yazma hatası');
    final now = _tick();
    final profile = Profile(
      id: _nextId++,
      name: name,
      age: age,
      avatarId: avatarId,
      createdAt: now,
      lastUsedAt: now,
      themeChoice: themeChoice,
    );
    _profiles[profile.id] = profile;
    return profile;
  }

  /// `true` iken `update` hata atar (yazma hatası testleri).
  bool failUpdates = false;

  /// `true` iken `create`, `saveSettings` ve `markUsed` hata atar.
  bool failWrites = false;

  @override
  Future<void> update(Profile profile) async {
    if (failUpdates) throw StateError('sahte yazma hatası');
    updates.add(profile);
    // Gerçek depo gibi: son kullanım anı yalnızca markUsed ile değişir ve
    // avatar sütunu yazılmaz (kayıttaki ham değer korunur).
    final old = _profiles[profile.id];
    _profiles[profile.id] = old == null
        ? profile
        : profile.copyWith(lastUsedAt: old.lastUsedAt, avatarId: old.avatarId);
  }

  /// `updateAvatarIfUnchanged` çağrıları (sırayla): (profil, expected, next).
  final List<(int, String, String)> avatarUpdates = [];

  /// `updateAvatarIfUnchanged`'den önce çalışan iş (çakışma testleri: başka
  /// bir yazanı taklit etmek için kayıt burada [setRawAvatar] ile değiştirilir).
  void Function(int id)? beforeAvatarUpdate;

  /// Testler için: kaydın ham avatar değerini doğrudan değiştirir (çağrı
  /// kaydı tutulmaz; "başka bir yazan" ya da bozuk kayıt taklidi).
  void setRawAvatar(int id, String raw) {
    final p = _profiles[id];
    if (p != null) _profiles[id] = p.copyWith(avatarId: raw);
  }

  /// Profil güncelleme, avatar güncelleme ve ayar kaydı çağrılarının toplamı:
  /// ekran açılışı ve gösterim hiçbir yazma yapmamalıdır.
  int get writeCalls => updates.length + avatarUpdates.length + saved.length;

  @override
  Future<AvatarUpdateResult> updateAvatarIfUnchanged(
    int profileId, {
    required String expected,
    required String next,
  }) async {
    avatarUpdates.add((profileId, expected, next));
    beforeAvatarUpdate?.call(profileId);
    // Gerçek depo gibi: var mı, değişmedi mi, yazılabilir mi; sonra yaz.
    final old = _profiles[profileId];
    if (old == null) return AvatarUpdateResult.notFound;
    if (old.avatarId != expected) return AvatarUpdateResult.conflict;
    if (!isWritableAvatarValue(next, replacing: expected)) {
      return AvatarUpdateResult.invalid;
    }
    _profiles[profileId] = old.copyWith(avatarId: next);
    return AvatarUpdateResult.updated;
  }

  @override
  Future<void> markUsed(int id) async {
    if (failWrites) throw StateError('sahte yazma hatası');
    final p = _profiles[id];
    if (p != null) _profiles[id] = p.copyWith(lastUsedAt: _tick());
  }

  @override
  Future<void> delete(int id) async {
    _profiles.remove(id);
    settings.remove(id);
  }

  @override
  Future<ProfileSettings?> settingsFor(int profileId) async =>
      settings[profileId];

  @override
  Future<void> saveSettings(int profileId, ProfileSettings value) async {
    if (failWrites) throw StateError('sahte yazma hatası');
    if (!_profiles.containsKey(profileId)) throw StateError('profil yok');
    settings[profileId] = value;
    saved.add((profileId, value));
  }
}

/// Bellek içi tur deposu: bitiş anları, kayıtlar ve son turların soruları.
///
/// Varsayılan kurucu eskisi gibi yalnızca [times] verir. Kayıt kipi gerçek
/// depoyu taklit eder: aynı `runId` ikinci kez yazılırsa tek kayıt kalır
/// (idempotent); [failSaves] kadar ilk çağrı hata atar ve hiçbir şey yazmaz.
final class FakeRounds implements RoundRepository, RoundStatsRepository {
  /// Depo.
  ///
  /// [failSaves] ilk kaç `saveFinished` çağrısının hata atacağıdır;
  /// [recent] kayıtlardan sonra gelen hazır tur geçmişidir (yeniden eskiye).
  FakeRounds({
    this.times = const [],
    this.failSaves = 0,
    Iterable<Set<String>> recent = const [],
  }) : seededRecent = [for (final round in recent) Set.unmodifiable(round)];

  /// Bitmiş turların anları (UTC).
  final List<DateTime> times;

  /// Hata atılacak kalan `saveFinished` çağrı sayısı; her hatada bir azalır.
  int failSaves;

  /// `saveFinished` çağrı sayısı (hata atanlar dahil).
  int saveCalls = 0;

  /// Kayıtlardan sonra `recentRoundQuestionIds`'e eklenen hazır geçmiş.
  final List<Set<String>> seededRecent;

  /// `recentRoundQuestionIds` çağrıları: (profil kimliği, istenen tur sayısı).
  final List<(int, int)> recentCalls = [];

  final Map<String, FinishedRound> _saved = {};

  /// Başarıyla yazılan turlar (her `runId` bir kez), ilk yazılma sırasıyla.
  List<FinishedRound> get saved => List.unmodifiable(_saved.values);

  List<FinishedRound> _newestFirst(int profileId) =>
      _saved.values.where((round) => round.profileId == profileId).toList()
        ..sort((a, b) {
          final byTime = b.finishedAt.compareTo(a.finishedAt);
          return byTime != 0 ? byTime : b.runId.compareTo(a.runId);
        });

  @override
  Future<List<DateTime>> finishedTimes(int profileId, {DateTime? since}) async {
    final own = [
      for (final round in _newestFirst(profileId))
        if (since == null || round.finishedAt.isAfter(since)) round.finishedAt,
    ];
    if (own.isEmpty) return times;
    return [...times, ...own]..sort((a, b) => b.compareTo(a));
  }

  @override
  Future<void> saveFinished(FinishedRound round) async {
    saveCalls++;
    if (failSaves > 0) {
      failSaves--;
      throw StateError('kukla kayıt hatası');
    }
    _saved[round.runId] = round;
  }

  @override
  Future<FinishedRound?> byRunId(String runId) async => _saved[runId];

  @override
  Future<List<FinishedRound>> history(int profileId, {int limit = 50}) async =>
      _newestFirst(profileId).take(limit).toList();

  @override
  Future<List<Set<String>>> recentRoundQuestionIds(
    int profileId, {
    int rounds = 5,
  }) async {
    RangeError.checkNotNegative(rounds, 'rounds');
    recentCalls.add((profileId, rounds));
    return [
      for (final round in _newestFirst(profileId))
        {for (final answer in round.answers) answer.questionId},
      ...seededRecent,
    ].take(rounds).toList();
  }

  // İstatistikler: ilim_core'un saf kurallarıyla (gerçek depo SQL'dir).

  @override
  Future<List<FinishedRound>> page(
    int profileId, {
    RoundCursor? before,
    int limit = 30,
  }) async => _newestFirst(profileId)
      .where((round) {
        if (before == null) return true;
        final byTime = round.finishedAt.compareTo(before.finishedAt);
        return byTime < 0 ||
            (byTime == 0 && round.runId.compareTo(before.runId) < 0);
      })
      .take(limit)
      .toList();

  bool _within(FinishedRound round, DateTime? since, DateTime? until) =>
      (since == null || !round.finishedAt.isBefore(since)) &&
      (until == null || round.finishedAt.isBefore(until));

  @override
  Future<Map<int, int>> scoreTotals({
    Set<String>? topicIds,
    DifficultyFilter difficulty = DifficultyFilter.all,
    DateTime? since,
    DateTime? until,
  }) async => ScoreBoard.totals(
    _saved.values.where((round) => _within(round, since, until)),
    filter: BoardFilter(
      groupIds: topicIds == null ? const {} : const {'secili'},
      difficulty: difficulty,
    ),
    now: DateTime.utc(2026),
    groupOf: (topicId) =>
        (topicIds?.contains(topicId) ?? false) ? 'secili' : null,
  );

  @override
  Future<Map<String, TopicStat>> topicStats(
    int profileId, {
    DateTime? since,
  }) async => MistakeRules.topicStats(
    _saved.values,
    profileId: profileId,
    since: since,
  );

  @override
  Future<List<FinishedRound>> fastestRounds({
    Set<String>? topicIds,
    DifficultyFilter difficulty = DifficultyFilter.all,
    DateTime? since,
    DateTime? until,
  }) async => [
    for (final round in _saved.values)
      if (RoundRules.qualifiesForFastest(round) && _within(round, since, until))
        round,
  ];

  @override
  Future<int> standardUntimedCount(int profileId) async =>
      _newestFirst(profileId).where(RoundRules.isStandardUntimed).length;

  @override
  Future<List<LocalDay>> localDays(int profileId) async => [
    for (final time in times) LocalDay.of(time.toLocal()),
    for (final round in _newestFirst(profileId))
      LocalDay.of(round.finishedAt.toLocal()),
  ];

  /// Kaydı geçmişe doğrudan ekler (çağrı sayacı artmaz).
  void seed(Iterable<FinishedRound> rounds) {
    for (final round in rounds) {
      _saved[round.runId] = round;
    }
  }
}

/// Kayıtlı turlardan hesaplanan yanlış deposu.
final class FakeMistakes implements MistakeRepository {
  /// Depo.
  FakeMistakes(this.rounds);

  /// Turların okunduğu depo.
  final FakeRounds rounds;

  /// Verilirse her sorgu hata atar.
  Object? error;

  @override
  Future<List<String>> unresolvedQuestionIds(int profileId) async {
    if (error case final failure?) throw StateError('$failure');
    return MistakeRules.unresolved(rounds.saved, profileId: profileId);
  }

  @override
  Future<List<String>> weakTopicIds(
    int profileId, {
    required DateTime now,
  }) async =>
      MistakeRules.weakTopics(rounds.saved, profileId: profileId, now: now);
}

/// Bellek içi rozet deposu; aynı (profil, rozet, ayrıntı) bir kez yazılır.
final class FakeBadges implements BadgeRepository {
  /// Yazılan rozetler.
  final List<EarnedBadge> all = [];

  /// Doğruyken yazım hata atar.
  bool failAwards = false;

  /// Geri tarama tamam mı.
  bool complete = true;

  @override
  Future<bool> historyComplete() async => complete;

  @override
  Future<void> markHistoryIncomplete() async => complete = false;

  @override
  Future<List<EarnedBadge>> earned(int profileId) async => [
    for (final badge in all)
      if (badge.profileId == profileId) badge,
  ];

  @override
  Future<List<EarnedBadge>> byRunId(String runId) async => [
    for (final badge in all)
      if (badge.runId == runId) badge,
  ];

  @override
  Future<void> award(
    Iterable<EarnedBadge> badges, {
    String? evaluatedRunId,
  }) async {
    if (failAwards) throw StateError('kukla rozet hatası');
    for (final badge in badges) {
      final exists = all.any(
        (b) =>
            b.profileId == badge.profileId &&
            b.id == badge.id &&
            b.detail == badge.detail,
      );
      if (!exists) all.add(badge);
    }
  }
}

/// Soru sayısını ölçüte göre veren ya da gerçek soru listesinden seçen banka.
///
/// Varsayılan kurucu yalnızca [available] ile sayar ve `pick` boş döner.
/// [FakeQuestions.fromList] kipinde `count` ile `pick` aynı süzgeci (seviye,
/// zorluk, konu) kullanır, böylece `pick(...).length == min(n, count(...))`.
final class FakeQuestions implements QuestionRepository {
  /// Banka; [available] verilmezse her seçimde 100 soru.
  FakeQuestions({int Function(QuestionCriteria criteria)? available})
    : available = available ?? ((_) => 100),
      questions = null,
      _sampler = null;

  /// Gerçek sorulardan oluşan banka. [sampler] verilmezse tohumu sabit bir
  /// `QuestionSampler` kullanılır.
  FakeQuestions.fromList(
    Iterable<Question> questions, {
    QuestionSampler? sampler,
  }) : this._list(
         List.unmodifiable(questions),
         sampler ?? QuestionSampler(random: Random(7)),
       );

  FakeQuestions._list(List<Question> list, QuestionSampler this._sampler)
    : questions = list,
      available = ((criteria) => _matching(list, criteria).length);

  /// Liste kipindeki sorular; sayı kipinde `null`.
  final List<Question>? questions;

  /// Seçimdeki soru sayısı.
  final int Function(QuestionCriteria criteria) available;

  final QuestionSampler? _sampler;

  /// `count` çağrılarının ölçütleri.
  final List<QuestionCriteria> countCalls = [];

  /// `pick` çağrılarının ölçütleri.
  final List<QuestionCriteria> pickCalls = [];

  static Iterable<Question> _matching(
    List<Question> list,
    QuestionCriteria criteria,
  ) => list.where(
    (q) =>
        q.levels.contains(criteria.level) &&
        (criteria.topicIds.isEmpty || criteria.topicIds.contains(q.topicId)) &&
        (criteria.difficulty == Difficulty.mixed ||
            criteria.difficulty == q.difficulty),
  );

  @override
  Future<int> count(QuestionCriteria criteria) async {
    countCalls.add(criteria);
    return available(criteria);
  }

  @override
  Future<List<Question>> pick(QuestionCriteria criteria) async {
    pickCalls.add(criteria);
    final list = questions;
    if (list == null) return const [];
    final candidates = [
      for (final q in _matching(list, criteria))
        QuestionCandidate(
          id: q.id,
          topicId: q.topicId,
          groupId: q.topicId.split('.').first,
          difficulty: q.difficulty,
        ),
    ];
    final ids = _sampler!.sample(candidates, criteria);
    final byId = {for (final q in list) q.id: q};
    return [for (final id in ids) byId[id]!];
  }

  @override
  Future<List<Question>> byIds(List<String> ids) async {
    final list = questions;
    if (list == null) return const [];
    final byId = {for (final q in list) q.id: q};
    return [for (final id in ids) ?byId[id]];
  }

  @override
  Future<List<Question>> search(String query, {int limit = 20}) async {
    final list = questions;
    if (list == null) return const [];
    return [
      for (final q in list)
        if (q.text.contains(query)) q,
    ].take(limit).toList();
  }
}

/// Sabit katalog.
final class FakeContent implements ContentRepository {
  /// Depo.
  FakeContent(this.catalog);

  /// Katalog.
  final TopicCatalog catalog;

  @override
  Future<TopicCatalog> topicCatalog() async => catalog;
}

/// Bellek içi cihaz ayarları.
class FakeDeviceSettings implements DeviceSettingsRepository {
  /// Kayıt yokken olduğu gibi Otomatik.
  VisualQualityPreference preference = VisualQualityPreference.auto;

  /// "Otomatik"in öğrendiği kademe; yoksa `null`.
  VisualQuality? autoQuality;

  /// "Otomatik"in kalıcı tavanı; yoksa `null`.
  AutoQualityCeiling? ceiling;
  ParentGateRecord gate = ParentGateRecord.initial;

  @override
  Future<VisualQualityPreference> visualQualityPreference() async => preference;

  @override
  Future<void> saveVisualQualityPreference(
    VisualQualityPreference value,
  ) async => preference = value;

  @override
  Future<VisualQuality?> autoVisualQuality() async => autoQuality;

  @override
  Future<void> saveAutoVisualQuality(VisualQuality value) async =>
      autoQuality = value;

  @override
  Future<AutoQualityCeiling?> autoQualityCeiling() async => ceiling;

  @override
  Future<void> saveAutoQualityCeiling(AutoQualityCeiling value) async =>
      ceiling = value;

  @override
  Future<ParentGateRecord> parentGate() async => gate;

  @override
  Future<void> saveParentGate(ParentGateRecord record) async => gate = record;
}

/// Konu ağacının ekranlarda görünen küçük bir kopyası (adlar gerçek ağaçtaki
/// gibi; content/schema/konu-agaci.yaml).
TopicCatalog sampleCatalog() => TopicCatalog(
  groups: const [
    TopicGroup(id: 'ilmihal', name: 'İlmihal', order: 1),
    TopicGroup(id: 'iman', name: 'İman', order: 2),
    TopicGroup(id: 'risale', name: 'Risale-i Nur', order: 3),
    TopicGroup(id: 'kuran_hadis', name: 'Kur’an-Hadis', order: 4),
    TopicGroup(id: 'siyer_ahlak', name: 'Siyer-Ahlak', order: 5),
  ],
  topics: const [
    Topic(
      id: 'ilmihal.namaz',
      groupId: 'ilmihal',
      name: 'Namaz',
      order: 1,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'ilmihal.oruc',
      groupId: 'ilmihal',
      name: 'Oruç',
      order: 2,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'ilmihal.abdest',
      groupId: 'ilmihal',
      name: 'Abdest ve temizlik',
      order: 3,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'ilmihal.zekat',
      groupId: 'ilmihal',
      name: 'Zekât ve sadaka',
      order: 4,
      minLevel: AgeLevel.filiz,
    ),
    Topic(
      id: 'ilmihal.hac',
      groupId: 'ilmihal',
      name: 'Hac ve umre',
      order: 5,
      minLevel: AgeLevel.filiz,
    ),
    Topic(
      id: 'iman.melekler',
      groupId: 'iman',
      name: 'Melekler',
      order: 6,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'iman.kader',
      groupId: 'iman',
      name: 'Kader ve kaza',
      order: 7,
      minLevel: AgeLevel.genc,
    ),
    Topic(
      id: 'risale.sozler',
      groupId: 'risale',
      name: 'Sözler',
      order: 8,
      minLevel: AgeLevel.genc,
    ),
    Topic(
      id: 'risale.hayat',
      groupId: 'risale',
      name: 'Bediüzzaman’ın hayatı',
      order: 9,
      minLevel: AgeLevel.filiz,
    ),
    Topic(
      id: 'kuran_hadis.kuran',
      groupId: 'kuran_hadis',
      name: 'Kur’an bilgisi',
      order: 10,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'siyer_ahlak.siyer',
      groupId: 'siyer_ahlak',
      name: 'Peygamberimizin hayatı',
      order: 11,
      minLevel: AgeLevel.fidan,
    ),
  ],
);

/// Kukla profil (gerçek ad değil).
Profile sampleProfile({int id = 1, int age = 19, String name = 'Kukla'}) =>
    Profile(
      id: id,
      name: name,
      age: age,
      avatarId: AvatarId.kizBasortulu.slug,
      createdAt: DateTime.utc(2026, 12, 1),
      lastUsedAt: DateTime.utc(2026, 12, 1),
    );

/// Kukla cevap (`kukla-0000` biçimli soru kimliği).
RoundAnswerRecord kuklaAnswer(
  int index, {
  int? question,
  bool correct = true,
  int ms = 2000,
  String? topicId = 'ilmihal.namaz',
  Difficulty? difficulty = Difficulty.medium,
}) => RoundAnswerRecord(
  index: index,
  questionId: 'kukla-${(question ?? index).toString().padLeft(4, '0')}',
  choice: correct ? 0 : 1,
  correct: correct,
  readingMs: 0,
  answerMs: ms,
  points: correct ? 90 : 0,
  bonus: 0,
  topicId: topicId,
  difficulty: difficulty,
);

/// Sayaçları ve puanı [answers]'tan gelen bitmiş kukla tur. Varsayılan:
/// olağan, klasik, ara verilmemiş.
FinishedRound kuklaRound(
  String runId, {
  int profileId = 1,
  DateTime? finishedAt,
  List<RoundAnswerRecord> answers = const [],
  QuizMode mode = QuizMode.classic,
  RoundSource source = RoundSource.standard,
  Difficulty difficulty = Difficulty.medium,
  int? questionCount,
  int? barCapacity,
  bool penalty = false,
  int penaltyPoints = 0,
}) {
  final end = finishedAt ?? DateTime.utc(2026, 12, 14, 12);
  final count = questionCount ?? answers.length;
  final score = answers.fold(0, (sum, a) => sum + a.points + a.bonus);
  final correct = answers.where((a) => a.correct).length;
  final late = answers.where((a) => !a.correct && a.choice == null).length;
  return FinishedRound(
    runId: runId,
    profileId: profileId,
    topicIds: const {},
    difficulty: difficulty,
    questionCount: count,
    penaltyEnabled: penalty,
    mode: mode,
    source: source,
    packVersion: '9.9.9',
    startedAt: end.subtract(const Duration(minutes: 2)),
    finishedAt: end,
    paused: false,
    rawScore: score,
    streakBonus: 0,
    totalScore: score,
    barCapacity: barCapacity ?? count * 100,
    correctCount: correct,
    wrongCount: answers.length - correct - late,
    lateCount: late,
    bestStreak: correct,
    medianCorrectMs: null,
    scoringVersion: 2,
    penaltyPoints: penaltyPoints,
    averageResponseMs: null,
    guaranteePercent: 80,
    streakStep: 5,
    streakCap: 30,
    answers: answers,
  );
}

/// İlk [count] kukla soruyu yanlış cevaplamış bir turu olan depo.
FakeRounds mistakeRounds(int count, {int profileId = 1}) => FakeRounds()
  ..seed([
    kuklaRound(
      'yanlis-turu',
      profileId: profileId,
      answers: [for (var i = 0; i < count; i++) kuklaAnswer(i, correct: false)],
    ),
  ]);
