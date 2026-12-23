/// Profil deposu (user.db).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart';

// Üretilen tablo sınıfı ilim_core'daki ProfileSettings ile aynı adda.
import 'user_database.dart' hide ProfileSettings;

/// [ProfileRepository] uygulaması.
final class DriftProfileRepository implements ProfileRepository {
  /// Bir depo oluşturur.
  DriftProfileRepository(this._database, {this._clock = const SystemClock()});

  final UserDatabase _database;
  final Clock _clock;

  @override
  Future<List<Profile>> all() async {
    final query = _database.select(_database.profiles)
      ..orderBy([(p) => OrderingTerm(expression: p.id)]);
    return [for (final row in await query.get()) _toProfile(row)];
  }

  @override
  Future<Profile?> byId(int id) async {
    final query = _database.select(_database.profiles)
      ..where((p) => p.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toProfile(row);
  }

  @override
  Future<Profile?> lastUsed() async {
    final query = _database.select(_database.profiles)
      ..orderBy([
        (p) => OrderingTerm(expression: p.lastUsedAt, mode: OrderingMode.desc),
        (p) => OrderingTerm(expression: p.id, mode: OrderingMode.desc),
      ])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row == null ? null : _toProfile(row);
  }

  @override
  Future<Profile> create({
    required String name,
    required int age,
    required String avatarId,
    ThemeChoice themeChoice = ThemeChoice.auto,
  }) async {
    final now = toDbTime(_clock.now());
    final row = await _database
        .into(_database.profiles)
        .insertReturning(
          ProfilesCompanion.insert(
            name: name,
            age: age,
            level: AgeLevel.fromAge(age).name,
            themeMode: themeChoice.name,
            avatarId: avatarId,
            createdAt: now,
            lastUsedAt: now,
            // Sütun varsayılanı (kapalı) eski göçlerden kalır; yeni profil
            // güncel tercih varsayılanını alır.
            sfxTap: Value(const SoundPrefs().sfxTap),
          ),
        );
    return _toProfile(row);
  }

  @override
  Future<void> update(Profile profile) async {
    final query = _database.update(_database.profiles)
      ..where((p) => p.id.equals(profile.id));
    final sound = profile.sound;
    // Oluşturulma ve son kullanım anı değişmez: son kullanım yalnızca
    // [markUsed] ile yazılır (düzenleme ekranındaki eski kopya onu ezmez).
    // Avatar sütunu da bilinçli olarak yazılmaz: yalnız [create] ve
    // [updateAvatarIfUnchanged] değiştirir (ad değişince avatar ezilmez).
    await query.write(
      ProfilesCompanion(
        name: Value(profile.name),
        age: Value(profile.age),
        level: Value(profile.level.name),
        themeMode: Value(profile.themeChoice.name),
        camAppearance: Value(profile.appearance.camAppearance.name),
        textScale: Value(
          AppearanceRules.normalizeTextScale(profile.appearance.textScale),
        ),
        reduceMotion: Value(profile.appearance.reduceMotion),
        reduceTransparency: Value(profile.appearance.reduceTransparency),
        highContrast: Value(profile.appearance.highContrast),
        soundMuted: Value(sound.muted),
        sfxEnabled: Value(sound.sfxEnabled),
        sfxCorrect: Value(sound.sfxCorrect),
        sfxWrong: Value(sound.sfxWrong),
        sfxTap: Value(sound.sfxTap),
        sfxStreak: Value(sound.sfxStreak),
        sfxBadge: Value(sound.sfxBadge),
        sfxRoundEnd: Value(sound.sfxRoundEnd),
        sfxVolume: Value(SoundRules.normalizeSfxVolume(sound.sfxVolume)),
        backgroundSound: Value(sound.background.storageName),
        backgroundVolume: Value(
          SoundRules.normalizeBackgroundVolume(sound.backgroundVolume),
        ),
        // null = yaş varsayılanı: sütun NULL yazılır.
        readAloud: Value(sound.readAloud),
        haptics: Value(sound.haptics),
        instrumentFree: Value(sound.instrumentFree),
      ),
    );
  }

  @override
  Future<AvatarUpdateResult> updateAvatarIfUnchanged(
    int profileId, {
    required String expected,
    required String next,
  }) {
    // Oku, karşılaştır, doğrula, yaz: tek işlemde. Bağlantı işlemleri
    // sıraya koyar; eşzamanlı iki çağrıdan ikincisi ilkinin yazdığını görür
    // ve `conflict` alır.
    return _database.transaction(() async {
      final read = _database.select(_database.profiles)
        ..where((p) => p.id.equals(profileId));
      final row = await read.getSingleOrNull();
      if (row == null) return AvatarUpdateResult.notFound;
      if (row.avatarId != expected) return AvatarUpdateResult.conflict;
      if (!isWritableAvatarValue(next, replacing: expected)) {
        return AvatarUpdateResult.invalid;
      }
      final write = _database.update(_database.profiles)
        ..where((p) => p.id.equals(profileId) & p.avatarId.equals(expected));
      final changed = await write.write(
        ProfilesCompanion(avatarId: Value(next)),
      );
      return changed == 1
          ? AvatarUpdateResult.updated
          : AvatarUpdateResult.conflict;
    });
  }

  @override
  Future<void> markUsed(int id) async {
    final query = _database.update(_database.profiles)
      ..where((p) => p.id.equals(id));
    await query.write(
      ProfilesCompanion(lastUsedAt: Value(toDbTime(_clock.now()))),
    );
  }

  @override
  Future<void> delete(int id) async {
    // Ayar, tur, cevap, rozet ve giden kutusu satırları zincirleme silinir.
    // Bağlantıda `secure_delete` açıktır (UserDatabase): silinen baytların
    // üstüne sıfır yazılır. Ardından WAL dosyası ana dosyaya aktarılıp
    // kırpılır; böylece ad, WAL kipinde de eski sayfalarda kalmaz. Bu,
    // flash bellek ve işletim sistemi kopyaları için kesin garanti değildir
    // (docs/09-gizlilik-ve-magaza.md §1).
    final query = _database.delete(_database.profiles)
      ..where((p) => p.id.equals(id));
    await query.go();
    await _database.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
  }

  @override
  Future<ProfileSettings?> settingsFor(int profileId) async {
    final query = _database.select(_database.profileSettings)
      ..where((s) => s.profileId.equals(profileId));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    final topicIds = (jsonDecode(row.topicIdsJson) as List<Object?>)
        .cast<String>();
    return ProfileSettings(
      // Seçili kipte boş liste olamaz; bozuk satır Karışık sayılır.
      topics: row.mixed || topicIds.isEmpty
          ? TopicSelection.mixed
          : SelectedTopics(topicIds),
      difficulty: Difficulty.values.byName(row.difficulty),
      count: row.count,
      mode: QuizMode.values.byName(row.mode),
      penalty: row.penalty,
      remember: row.remember,
    );
  }

  @override
  Future<void> saveSettings(int profileId, ProfileSettings settings) async {
    await _database
        .into(_database.profileSettings)
        .insertOnConflictUpdate(
          ProfileSettingsCompanion.insert(
            profileId: Value(profileId),
            mixed: settings.topics is MixedTopics,
            topicIdsJson: jsonEncode(settings.topics.ids.toList()..sort()),
            difficulty: settings.difficulty.name,
            count: settings.count,
            mode: settings.mode.name,
            penalty: settings.penalty,
            remember: settings.remember,
          ),
        );
  }

  Profile _toProfile(ProfileRow row) => Profile(
    id: row.id,
    name: row.name,
    age: row.age,
    avatarId: row.avatarId,
    createdAt: fromDbTime(row.createdAt),
    lastUsedAt: fromDbTime(row.lastUsedAt),
    themeChoice: ThemeChoice.values.byName(row.themeMode),
    appearance: AppearancePrefs(
      // Bilinmeyen değer (ileri sürümden kalma) varsayılana düşer.
      camAppearance:
          CamAppearance.values.asNameMap()[row.camAppearance] ??
          CamAppearance.system,
      textScale: AppearanceRules.normalizeTextScale(row.textScale),
      reduceMotion: row.reduceMotion,
      reduceTransparency: row.reduceTransparency,
      highContrast: row.highContrast,
    ),
    sound: SoundPrefs(
      muted: row.soundMuted,
      sfxEnabled: row.sfxEnabled,
      sfxCorrect: row.sfxCorrect,
      sfxWrong: row.sfxWrong,
      sfxTap: row.sfxTap,
      sfxStreak: row.sfxStreak,
      sfxBadge: row.sfxBadge,
      sfxRoundEnd: row.sfxRoundEnd,
      sfxVolume: SoundRules.normalizeSfxVolume(row.sfxVolume),
      // Bilinmeyen değer (ileri sürümden kalma) kapalı sayılır.
      background: BackgroundSound.fromStorageName(row.backgroundSound),
      backgroundVolume: SoundRules.normalizeBackgroundVolume(
        row.backgroundVolume,
      ),
      readAloud: row.readAloud,
      haptics: row.haptics,
      instrumentFree: row.instrumentFree,
    ),
  );
}
