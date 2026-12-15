/// Ekran testleri için bellek içi depolar.
library;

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

  @override
  Future<void> update(Profile profile) async {
    updates.add(profile);
    // Gerçek depo gibi: son kullanım anı yalnızca markUsed ile değişir.
    final old = _profiles[profile.id];
    _profiles[profile.id] = old == null
        ? profile
        : profile.copyWith(lastUsedAt: old.lastUsedAt);
  }

  @override
  Future<void> markUsed(int id) async {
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
    if (!_profiles.containsKey(profileId)) throw StateError('profil yok');
    settings[profileId] = value;
    saved.add((profileId, value));
  }
}

/// Yalnızca bitiş anlarını veren tur deposu.
final class FakeRounds implements RoundRepository {
  /// Depo.
  FakeRounds({this.times = const []});

  /// Bitmiş turların anları (UTC).
  final List<DateTime> times;

  @override
  Future<List<DateTime>> finishedTimes(
    int profileId, {
    DateTime? since,
  }) async => times;

  @override
  Future<void> saveFinished(FinishedRound round) async {}

  @override
  Future<FinishedRound?> byRunId(String runId) async => null;

  @override
  Future<List<FinishedRound>> history(int profileId, {int limit = 50}) async =>
      const [];

  @override
  Future<Set<String>> recentQuestionIds(
    int profileId, {
    int rounds = 3,
  }) async => const {};
}

/// Soru sayısını ölçüte göre veren banka.
final class FakeQuestions implements QuestionRepository {
  /// Banka; [available] verilmezse her seçimde 100 soru.
  FakeQuestions({int Function(QuestionCriteria criteria)? available})
    : available = available ?? ((_) => 100);

  /// Seçimdeki soru sayısı.
  final int Function(QuestionCriteria criteria) available;

  @override
  Future<int> count(QuestionCriteria criteria) async => available(criteria);

  @override
  Future<List<Question>> pick(QuestionCriteria criteria) async => const [];

  @override
  Future<List<Question>> byIds(List<String> ids) async => const [];

  @override
  Future<List<Question>> search(String query, {int limit = 20}) async =>
      const [];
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
final class FakeDeviceSettings implements DeviceSettingsRepository {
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
