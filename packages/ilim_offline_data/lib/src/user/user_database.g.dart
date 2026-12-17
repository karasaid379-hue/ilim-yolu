// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_database.dart';

// ignore_for_file: type=lint
class Profiles extends Table with TableInfo<Profiles, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Profiles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _avatarIdMeta = const VerificationMeta(
    'avatarId',
  );
  late final GeneratedColumn<String> avatarId = GeneratedColumn<String>(
    'avatar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  late final GeneratedColumn<int> lastUsedAt = GeneratedColumn<int>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _camAppearanceMeta = const VerificationMeta(
    'camAppearance',
  );
  late final GeneratedColumn<String> camAppearance = GeneratedColumn<String>(
    'cam_appearance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'system\'',
    defaultValue: const CustomExpression('\'system\''),
  );
  static const VerificationMeta _reduceMotionMeta = const VerificationMeta(
    'reduceMotion',
  );
  late final GeneratedColumn<bool> reduceMotion = GeneratedColumn<bool>(
    'reduce_motion',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _reduceTransparencyMeta =
      const VerificationMeta('reduceTransparency');
  late final GeneratedColumn<bool> reduceTransparency = GeneratedColumn<bool>(
    'reduce_transparency',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _textScaleMeta = const VerificationMeta(
    'textScale',
  );
  late final GeneratedColumn<double> textScale = GeneratedColumn<double>(
    'text_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1.0',
    defaultValue: const CustomExpression('1.0'),
  );
  static const VerificationMeta _soundMutedMeta = const VerificationMeta(
    'soundMuted',
  );
  late final GeneratedColumn<bool> soundMuted = GeneratedColumn<bool>(
    'sound_muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _sfxEnabledMeta = const VerificationMeta(
    'sfxEnabled',
  );
  late final GeneratedColumn<bool> sfxEnabled = GeneratedColumn<bool>(
    'sfx_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _sfxCorrectMeta = const VerificationMeta(
    'sfxCorrect',
  );
  late final GeneratedColumn<bool> sfxCorrect = GeneratedColumn<bool>(
    'sfx_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _sfxWrongMeta = const VerificationMeta(
    'sfxWrong',
  );
  late final GeneratedColumn<bool> sfxWrong = GeneratedColumn<bool>(
    'sfx_wrong',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _sfxTapMeta = const VerificationMeta('sfxTap');
  late final GeneratedColumn<bool> sfxTap = GeneratedColumn<bool>(
    'sfx_tap',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _sfxStreakMeta = const VerificationMeta(
    'sfxStreak',
  );
  late final GeneratedColumn<bool> sfxStreak = GeneratedColumn<bool>(
    'sfx_streak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _sfxBadgeMeta = const VerificationMeta(
    'sfxBadge',
  );
  late final GeneratedColumn<bool> sfxBadge = GeneratedColumn<bool>(
    'sfx_badge',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _sfxRoundEndMeta = const VerificationMeta(
    'sfxRoundEnd',
  );
  late final GeneratedColumn<bool> sfxRoundEnd = GeneratedColumn<bool>(
    'sfx_round_end',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _sfxVolumeMeta = const VerificationMeta(
    'sfxVolume',
  );
  late final GeneratedColumn<int> sfxVolume = GeneratedColumn<int>(
    'sfx_volume',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 80',
    defaultValue: const CustomExpression('80'),
  );
  static const VerificationMeta _backgroundSoundMeta = const VerificationMeta(
    'backgroundSound',
  );
  late final GeneratedColumn<String> backgroundSound = GeneratedColumn<String>(
    'background_sound',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'off\'',
    defaultValue: const CustomExpression('\'off\''),
  );
  static const VerificationMeta _backgroundVolumeMeta = const VerificationMeta(
    'backgroundVolume',
  );
  late final GeneratedColumn<int> backgroundVolume = GeneratedColumn<int>(
    'background_volume',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 35',
    defaultValue: const CustomExpression('35'),
  );
  static const VerificationMeta _readAloudMeta = const VerificationMeta(
    'readAloud',
  );
  late final GeneratedColumn<bool> readAloud = GeneratedColumn<bool>(
    'read_aloud',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _hapticsMeta = const VerificationMeta(
    'haptics',
  );
  late final GeneratedColumn<bool> haptics = GeneratedColumn<bool>(
    'haptics',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _instrumentFreeMeta = const VerificationMeta(
    'instrumentFree',
  );
  late final GeneratedColumn<bool> instrumentFree = GeneratedColumn<bool>(
    'instrument_free',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _highContrastMeta = const VerificationMeta(
    'highContrast',
  );
  late final GeneratedColumn<bool> highContrast = GeneratedColumn<bool>(
    'high_contrast',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    age,
    level,
    themeMode,
    avatarId,
    createdAt,
    lastUsedAt,
    camAppearance,
    reduceMotion,
    reduceTransparency,
    textScale,
    soundMuted,
    sfxEnabled,
    sfxCorrect,
    sfxWrong,
    sfxTap,
    sfxStreak,
    sfxBadge,
    sfxRoundEnd,
    sfxVolume,
    backgroundSound,
    backgroundVolume,
    readAloud,
    haptics,
    instrumentFree,
    highContrast,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    } else if (isInserting) {
      context.missing(_themeModeMeta);
    }
    if (data.containsKey('avatar_id')) {
      context.handle(
        _avatarIdMeta,
        avatarId.isAcceptableOrUnknown(data['avatar_id']!, _avatarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_avatarIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    if (data.containsKey('cam_appearance')) {
      context.handle(
        _camAppearanceMeta,
        camAppearance.isAcceptableOrUnknown(
          data['cam_appearance']!,
          _camAppearanceMeta,
        ),
      );
    }
    if (data.containsKey('reduce_motion')) {
      context.handle(
        _reduceMotionMeta,
        reduceMotion.isAcceptableOrUnknown(
          data['reduce_motion']!,
          _reduceMotionMeta,
        ),
      );
    }
    if (data.containsKey('reduce_transparency')) {
      context.handle(
        _reduceTransparencyMeta,
        reduceTransparency.isAcceptableOrUnknown(
          data['reduce_transparency']!,
          _reduceTransparencyMeta,
        ),
      );
    }
    if (data.containsKey('text_scale')) {
      context.handle(
        _textScaleMeta,
        textScale.isAcceptableOrUnknown(data['text_scale']!, _textScaleMeta),
      );
    }
    if (data.containsKey('sound_muted')) {
      context.handle(
        _soundMutedMeta,
        soundMuted.isAcceptableOrUnknown(data['sound_muted']!, _soundMutedMeta),
      );
    }
    if (data.containsKey('sfx_enabled')) {
      context.handle(
        _sfxEnabledMeta,
        sfxEnabled.isAcceptableOrUnknown(data['sfx_enabled']!, _sfxEnabledMeta),
      );
    }
    if (data.containsKey('sfx_correct')) {
      context.handle(
        _sfxCorrectMeta,
        sfxCorrect.isAcceptableOrUnknown(data['sfx_correct']!, _sfxCorrectMeta),
      );
    }
    if (data.containsKey('sfx_wrong')) {
      context.handle(
        _sfxWrongMeta,
        sfxWrong.isAcceptableOrUnknown(data['sfx_wrong']!, _sfxWrongMeta),
      );
    }
    if (data.containsKey('sfx_tap')) {
      context.handle(
        _sfxTapMeta,
        sfxTap.isAcceptableOrUnknown(data['sfx_tap']!, _sfxTapMeta),
      );
    }
    if (data.containsKey('sfx_streak')) {
      context.handle(
        _sfxStreakMeta,
        sfxStreak.isAcceptableOrUnknown(data['sfx_streak']!, _sfxStreakMeta),
      );
    }
    if (data.containsKey('sfx_badge')) {
      context.handle(
        _sfxBadgeMeta,
        sfxBadge.isAcceptableOrUnknown(data['sfx_badge']!, _sfxBadgeMeta),
      );
    }
    if (data.containsKey('sfx_round_end')) {
      context.handle(
        _sfxRoundEndMeta,
        sfxRoundEnd.isAcceptableOrUnknown(
          data['sfx_round_end']!,
          _sfxRoundEndMeta,
        ),
      );
    }
    if (data.containsKey('sfx_volume')) {
      context.handle(
        _sfxVolumeMeta,
        sfxVolume.isAcceptableOrUnknown(data['sfx_volume']!, _sfxVolumeMeta),
      );
    }
    if (data.containsKey('background_sound')) {
      context.handle(
        _backgroundSoundMeta,
        backgroundSound.isAcceptableOrUnknown(
          data['background_sound']!,
          _backgroundSoundMeta,
        ),
      );
    }
    if (data.containsKey('background_volume')) {
      context.handle(
        _backgroundVolumeMeta,
        backgroundVolume.isAcceptableOrUnknown(
          data['background_volume']!,
          _backgroundVolumeMeta,
        ),
      );
    }
    if (data.containsKey('read_aloud')) {
      context.handle(
        _readAloudMeta,
        readAloud.isAcceptableOrUnknown(data['read_aloud']!, _readAloudMeta),
      );
    }
    if (data.containsKey('haptics')) {
      context.handle(
        _hapticsMeta,
        haptics.isAcceptableOrUnknown(data['haptics']!, _hapticsMeta),
      );
    }
    if (data.containsKey('instrument_free')) {
      context.handle(
        _instrumentFreeMeta,
        instrumentFree.isAcceptableOrUnknown(
          data['instrument_free']!,
          _instrumentFreeMeta,
        ),
      );
    }
    if (data.containsKey('high_contrast')) {
      context.handle(
        _highContrastMeta,
        highContrast.isAcceptableOrUnknown(
          data['high_contrast']!,
          _highContrastMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      avatarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_used_at'],
      )!,
      camAppearance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cam_appearance'],
      )!,
      reduceMotion: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reduce_motion'],
      )!,
      reduceTransparency: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reduce_transparency'],
      )!,
      textScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}text_scale'],
      )!,
      soundMuted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sound_muted'],
      )!,
      sfxEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sfx_enabled'],
      )!,
      sfxCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sfx_correct'],
      )!,
      sfxWrong: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sfx_wrong'],
      )!,
      sfxTap: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sfx_tap'],
      )!,
      sfxStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sfx_streak'],
      )!,
      sfxBadge: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sfx_badge'],
      )!,
      sfxRoundEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sfx_round_end'],
      )!,
      sfxVolume: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sfx_volume'],
      )!,
      backgroundSound: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}background_sound'],
      )!,
      backgroundVolume: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}background_volume'],
      )!,
      readAloud: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}read_aloud'],
      ),
      haptics: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}haptics'],
      )!,
      instrumentFree: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}instrument_free'],
      )!,
      highContrast: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}high_contrast'],
      )!,
    );
  }

  @override
  Profiles createAlias(String alias) {
    return Profiles(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final int id;
  final String name;
  final int age;

  /// AgeLevel adı; yaştan türetilir.
  final String level;

  /// ThemeChoice adı.
  final String themeMode;
  final String avatarId;
  final int createdAt;
  final int lastUsedAt;

  /// Görünüm tercihleri (şema v2). CamAppearance adı; anahtarlar uygulama
  /// tercihidir, platform ayarıyla VEYA'lanır.
  final String camAppearance;
  final bool reduceMotion;
  final bool reduceTransparency;

  /// Yazı boyutu çarpanı 1.0–2.0, 0.1 adım (şema v3; v2'deki text_size
  /// adının yerine).
  final double textScale;

  /// Ses, sesli okuma ve titreşim tercihleri (şema v6, A6). Yalnız cihazda
  /// kalır, giden kutusuna girmez. Varsayılanlar göçte eski satırlara da
  /// uygulanır (ALTER TABLE ADD COLUMN) ve SoundPrefs varsayılanlarıdır.
  /// sound_muted: genel susturma; efekt ana anahtarından (sfx_enabled)
  /// ayrıdır ve alttaki tercihlerin hiçbirini silmez.
  final bool soundMuted;
  final bool sfxEnabled;
  final bool sfxCorrect;
  final bool sfxWrong;

  /// Düğme ve şık seçme sesi: varsayılan kapalı.
  final bool sfxTap;
  final bool sfxStreak;
  final bool sfxBadge;
  final bool sfxRoundEnd;

  /// Efekt ses düzeyi, 0–100.
  final int sfxVolume;

  /// BackgroundSound saklama adı: off / nature / soft_tone. Bilinmeyen
  /// değer okunurken off sayılır.
  final String backgroundSound;

  /// Arka plan ses düzeyi, 0–100.
  final int backgroundVolume;

  /// Otomatik sesli okuma; NULL = yaş varsayılanı (1–6 yaş açık).
  final bool? readAloud;
  final bool haptics;

  /// Enstrümansız mod: ertelenmiş özellik, yalnız veri alanı.
  final bool instrumentFree;

  /// "Yüksek kontrast" uygulama tercihi; platform ayarıyla VEYA'lanır.
  final bool highContrast;
  const ProfileRow({
    required this.id,
    required this.name,
    required this.age,
    required this.level,
    required this.themeMode,
    required this.avatarId,
    required this.createdAt,
    required this.lastUsedAt,
    required this.camAppearance,
    required this.reduceMotion,
    required this.reduceTransparency,
    required this.textScale,
    required this.soundMuted,
    required this.sfxEnabled,
    required this.sfxCorrect,
    required this.sfxWrong,
    required this.sfxTap,
    required this.sfxStreak,
    required this.sfxBadge,
    required this.sfxRoundEnd,
    required this.sfxVolume,
    required this.backgroundSound,
    required this.backgroundVolume,
    this.readAloud,
    required this.haptics,
    required this.instrumentFree,
    required this.highContrast,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['age'] = Variable<int>(age);
    map['level'] = Variable<String>(level);
    map['theme_mode'] = Variable<String>(themeMode);
    map['avatar_id'] = Variable<String>(avatarId);
    map['created_at'] = Variable<int>(createdAt);
    map['last_used_at'] = Variable<int>(lastUsedAt);
    map['cam_appearance'] = Variable<String>(camAppearance);
    map['reduce_motion'] = Variable<bool>(reduceMotion);
    map['reduce_transparency'] = Variable<bool>(reduceTransparency);
    map['text_scale'] = Variable<double>(textScale);
    map['sound_muted'] = Variable<bool>(soundMuted);
    map['sfx_enabled'] = Variable<bool>(sfxEnabled);
    map['sfx_correct'] = Variable<bool>(sfxCorrect);
    map['sfx_wrong'] = Variable<bool>(sfxWrong);
    map['sfx_tap'] = Variable<bool>(sfxTap);
    map['sfx_streak'] = Variable<bool>(sfxStreak);
    map['sfx_badge'] = Variable<bool>(sfxBadge);
    map['sfx_round_end'] = Variable<bool>(sfxRoundEnd);
    map['sfx_volume'] = Variable<int>(sfxVolume);
    map['background_sound'] = Variable<String>(backgroundSound);
    map['background_volume'] = Variable<int>(backgroundVolume);
    if (!nullToAbsent || readAloud != null) {
      map['read_aloud'] = Variable<bool>(readAloud);
    }
    map['haptics'] = Variable<bool>(haptics);
    map['instrument_free'] = Variable<bool>(instrumentFree);
    map['high_contrast'] = Variable<bool>(highContrast);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      name: Value(name),
      age: Value(age),
      level: Value(level),
      themeMode: Value(themeMode),
      avatarId: Value(avatarId),
      createdAt: Value(createdAt),
      lastUsedAt: Value(lastUsedAt),
      camAppearance: Value(camAppearance),
      reduceMotion: Value(reduceMotion),
      reduceTransparency: Value(reduceTransparency),
      textScale: Value(textScale),
      soundMuted: Value(soundMuted),
      sfxEnabled: Value(sfxEnabled),
      sfxCorrect: Value(sfxCorrect),
      sfxWrong: Value(sfxWrong),
      sfxTap: Value(sfxTap),
      sfxStreak: Value(sfxStreak),
      sfxBadge: Value(sfxBadge),
      sfxRoundEnd: Value(sfxRoundEnd),
      sfxVolume: Value(sfxVolume),
      backgroundSound: Value(backgroundSound),
      backgroundVolume: Value(backgroundVolume),
      readAloud: readAloud == null && nullToAbsent
          ? const Value.absent()
          : Value(readAloud),
      haptics: Value(haptics),
      instrumentFree: Value(instrumentFree),
      highContrast: Value(highContrast),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      age: serializer.fromJson<int>(json['age']),
      level: serializer.fromJson<String>(json['level']),
      themeMode: serializer.fromJson<String>(json['theme_mode']),
      avatarId: serializer.fromJson<String>(json['avatar_id']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      lastUsedAt: serializer.fromJson<int>(json['last_used_at']),
      camAppearance: serializer.fromJson<String>(json['cam_appearance']),
      reduceMotion: serializer.fromJson<bool>(json['reduce_motion']),
      reduceTransparency: serializer.fromJson<bool>(
        json['reduce_transparency'],
      ),
      textScale: serializer.fromJson<double>(json['text_scale']),
      soundMuted: serializer.fromJson<bool>(json['sound_muted']),
      sfxEnabled: serializer.fromJson<bool>(json['sfx_enabled']),
      sfxCorrect: serializer.fromJson<bool>(json['sfx_correct']),
      sfxWrong: serializer.fromJson<bool>(json['sfx_wrong']),
      sfxTap: serializer.fromJson<bool>(json['sfx_tap']),
      sfxStreak: serializer.fromJson<bool>(json['sfx_streak']),
      sfxBadge: serializer.fromJson<bool>(json['sfx_badge']),
      sfxRoundEnd: serializer.fromJson<bool>(json['sfx_round_end']),
      sfxVolume: serializer.fromJson<int>(json['sfx_volume']),
      backgroundSound: serializer.fromJson<String>(json['background_sound']),
      backgroundVolume: serializer.fromJson<int>(json['background_volume']),
      readAloud: serializer.fromJson<bool?>(json['read_aloud']),
      haptics: serializer.fromJson<bool>(json['haptics']),
      instrumentFree: serializer.fromJson<bool>(json['instrument_free']),
      highContrast: serializer.fromJson<bool>(json['high_contrast']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'age': serializer.toJson<int>(age),
      'level': serializer.toJson<String>(level),
      'theme_mode': serializer.toJson<String>(themeMode),
      'avatar_id': serializer.toJson<String>(avatarId),
      'created_at': serializer.toJson<int>(createdAt),
      'last_used_at': serializer.toJson<int>(lastUsedAt),
      'cam_appearance': serializer.toJson<String>(camAppearance),
      'reduce_motion': serializer.toJson<bool>(reduceMotion),
      'reduce_transparency': serializer.toJson<bool>(reduceTransparency),
      'text_scale': serializer.toJson<double>(textScale),
      'sound_muted': serializer.toJson<bool>(soundMuted),
      'sfx_enabled': serializer.toJson<bool>(sfxEnabled),
      'sfx_correct': serializer.toJson<bool>(sfxCorrect),
      'sfx_wrong': serializer.toJson<bool>(sfxWrong),
      'sfx_tap': serializer.toJson<bool>(sfxTap),
      'sfx_streak': serializer.toJson<bool>(sfxStreak),
      'sfx_badge': serializer.toJson<bool>(sfxBadge),
      'sfx_round_end': serializer.toJson<bool>(sfxRoundEnd),
      'sfx_volume': serializer.toJson<int>(sfxVolume),
      'background_sound': serializer.toJson<String>(backgroundSound),
      'background_volume': serializer.toJson<int>(backgroundVolume),
      'read_aloud': serializer.toJson<bool?>(readAloud),
      'haptics': serializer.toJson<bool>(haptics),
      'instrument_free': serializer.toJson<bool>(instrumentFree),
      'high_contrast': serializer.toJson<bool>(highContrast),
    };
  }

  ProfileRow copyWith({
    int? id,
    String? name,
    int? age,
    String? level,
    String? themeMode,
    String? avatarId,
    int? createdAt,
    int? lastUsedAt,
    String? camAppearance,
    bool? reduceMotion,
    bool? reduceTransparency,
    double? textScale,
    bool? soundMuted,
    bool? sfxEnabled,
    bool? sfxCorrect,
    bool? sfxWrong,
    bool? sfxTap,
    bool? sfxStreak,
    bool? sfxBadge,
    bool? sfxRoundEnd,
    int? sfxVolume,
    String? backgroundSound,
    int? backgroundVolume,
    Value<bool?> readAloud = const Value.absent(),
    bool? haptics,
    bool? instrumentFree,
    bool? highContrast,
  }) => ProfileRow(
    id: id ?? this.id,
    name: name ?? this.name,
    age: age ?? this.age,
    level: level ?? this.level,
    themeMode: themeMode ?? this.themeMode,
    avatarId: avatarId ?? this.avatarId,
    createdAt: createdAt ?? this.createdAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    camAppearance: camAppearance ?? this.camAppearance,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    reduceTransparency: reduceTransparency ?? this.reduceTransparency,
    textScale: textScale ?? this.textScale,
    soundMuted: soundMuted ?? this.soundMuted,
    sfxEnabled: sfxEnabled ?? this.sfxEnabled,
    sfxCorrect: sfxCorrect ?? this.sfxCorrect,
    sfxWrong: sfxWrong ?? this.sfxWrong,
    sfxTap: sfxTap ?? this.sfxTap,
    sfxStreak: sfxStreak ?? this.sfxStreak,
    sfxBadge: sfxBadge ?? this.sfxBadge,
    sfxRoundEnd: sfxRoundEnd ?? this.sfxRoundEnd,
    sfxVolume: sfxVolume ?? this.sfxVolume,
    backgroundSound: backgroundSound ?? this.backgroundSound,
    backgroundVolume: backgroundVolume ?? this.backgroundVolume,
    readAloud: readAloud.present ? readAloud.value : this.readAloud,
    haptics: haptics ?? this.haptics,
    instrumentFree: instrumentFree ?? this.instrumentFree,
    highContrast: highContrast ?? this.highContrast,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      age: data.age.present ? data.age.value : this.age,
      level: data.level.present ? data.level.value : this.level,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      avatarId: data.avatarId.present ? data.avatarId.value : this.avatarId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      camAppearance: data.camAppearance.present
          ? data.camAppearance.value
          : this.camAppearance,
      reduceMotion: data.reduceMotion.present
          ? data.reduceMotion.value
          : this.reduceMotion,
      reduceTransparency: data.reduceTransparency.present
          ? data.reduceTransparency.value
          : this.reduceTransparency,
      textScale: data.textScale.present ? data.textScale.value : this.textScale,
      soundMuted: data.soundMuted.present
          ? data.soundMuted.value
          : this.soundMuted,
      sfxEnabled: data.sfxEnabled.present
          ? data.sfxEnabled.value
          : this.sfxEnabled,
      sfxCorrect: data.sfxCorrect.present
          ? data.sfxCorrect.value
          : this.sfxCorrect,
      sfxWrong: data.sfxWrong.present ? data.sfxWrong.value : this.sfxWrong,
      sfxTap: data.sfxTap.present ? data.sfxTap.value : this.sfxTap,
      sfxStreak: data.sfxStreak.present ? data.sfxStreak.value : this.sfxStreak,
      sfxBadge: data.sfxBadge.present ? data.sfxBadge.value : this.sfxBadge,
      sfxRoundEnd: data.sfxRoundEnd.present
          ? data.sfxRoundEnd.value
          : this.sfxRoundEnd,
      sfxVolume: data.sfxVolume.present ? data.sfxVolume.value : this.sfxVolume,
      backgroundSound: data.backgroundSound.present
          ? data.backgroundSound.value
          : this.backgroundSound,
      backgroundVolume: data.backgroundVolume.present
          ? data.backgroundVolume.value
          : this.backgroundVolume,
      readAloud: data.readAloud.present ? data.readAloud.value : this.readAloud,
      haptics: data.haptics.present ? data.haptics.value : this.haptics,
      instrumentFree: data.instrumentFree.present
          ? data.instrumentFree.value
          : this.instrumentFree,
      highContrast: data.highContrast.present
          ? data.highContrast.value
          : this.highContrast,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('level: $level, ')
          ..write('themeMode: $themeMode, ')
          ..write('avatarId: $avatarId, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('camAppearance: $camAppearance, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('reduceTransparency: $reduceTransparency, ')
          ..write('textScale: $textScale, ')
          ..write('soundMuted: $soundMuted, ')
          ..write('sfxEnabled: $sfxEnabled, ')
          ..write('sfxCorrect: $sfxCorrect, ')
          ..write('sfxWrong: $sfxWrong, ')
          ..write('sfxTap: $sfxTap, ')
          ..write('sfxStreak: $sfxStreak, ')
          ..write('sfxBadge: $sfxBadge, ')
          ..write('sfxRoundEnd: $sfxRoundEnd, ')
          ..write('sfxVolume: $sfxVolume, ')
          ..write('backgroundSound: $backgroundSound, ')
          ..write('backgroundVolume: $backgroundVolume, ')
          ..write('readAloud: $readAloud, ')
          ..write('haptics: $haptics, ')
          ..write('instrumentFree: $instrumentFree, ')
          ..write('highContrast: $highContrast')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    age,
    level,
    themeMode,
    avatarId,
    createdAt,
    lastUsedAt,
    camAppearance,
    reduceMotion,
    reduceTransparency,
    textScale,
    soundMuted,
    sfxEnabled,
    sfxCorrect,
    sfxWrong,
    sfxTap,
    sfxStreak,
    sfxBadge,
    sfxRoundEnd,
    sfxVolume,
    backgroundSound,
    backgroundVolume,
    readAloud,
    haptics,
    instrumentFree,
    highContrast,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.age == this.age &&
          other.level == this.level &&
          other.themeMode == this.themeMode &&
          other.avatarId == this.avatarId &&
          other.createdAt == this.createdAt &&
          other.lastUsedAt == this.lastUsedAt &&
          other.camAppearance == this.camAppearance &&
          other.reduceMotion == this.reduceMotion &&
          other.reduceTransparency == this.reduceTransparency &&
          other.textScale == this.textScale &&
          other.soundMuted == this.soundMuted &&
          other.sfxEnabled == this.sfxEnabled &&
          other.sfxCorrect == this.sfxCorrect &&
          other.sfxWrong == this.sfxWrong &&
          other.sfxTap == this.sfxTap &&
          other.sfxStreak == this.sfxStreak &&
          other.sfxBadge == this.sfxBadge &&
          other.sfxRoundEnd == this.sfxRoundEnd &&
          other.sfxVolume == this.sfxVolume &&
          other.backgroundSound == this.backgroundSound &&
          other.backgroundVolume == this.backgroundVolume &&
          other.readAloud == this.readAloud &&
          other.haptics == this.haptics &&
          other.instrumentFree == this.instrumentFree &&
          other.highContrast == this.highContrast);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> age;
  final Value<String> level;
  final Value<String> themeMode;
  final Value<String> avatarId;
  final Value<int> createdAt;
  final Value<int> lastUsedAt;
  final Value<String> camAppearance;
  final Value<bool> reduceMotion;
  final Value<bool> reduceTransparency;
  final Value<double> textScale;
  final Value<bool> soundMuted;
  final Value<bool> sfxEnabled;
  final Value<bool> sfxCorrect;
  final Value<bool> sfxWrong;
  final Value<bool> sfxTap;
  final Value<bool> sfxStreak;
  final Value<bool> sfxBadge;
  final Value<bool> sfxRoundEnd;
  final Value<int> sfxVolume;
  final Value<String> backgroundSound;
  final Value<int> backgroundVolume;
  final Value<bool?> readAloud;
  final Value<bool> haptics;
  final Value<bool> instrumentFree;
  final Value<bool> highContrast;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.age = const Value.absent(),
    this.level = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.avatarId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.camAppearance = const Value.absent(),
    this.reduceMotion = const Value.absent(),
    this.reduceTransparency = const Value.absent(),
    this.textScale = const Value.absent(),
    this.soundMuted = const Value.absent(),
    this.sfxEnabled = const Value.absent(),
    this.sfxCorrect = const Value.absent(),
    this.sfxWrong = const Value.absent(),
    this.sfxTap = const Value.absent(),
    this.sfxStreak = const Value.absent(),
    this.sfxBadge = const Value.absent(),
    this.sfxRoundEnd = const Value.absent(),
    this.sfxVolume = const Value.absent(),
    this.backgroundSound = const Value.absent(),
    this.backgroundVolume = const Value.absent(),
    this.readAloud = const Value.absent(),
    this.haptics = const Value.absent(),
    this.instrumentFree = const Value.absent(),
    this.highContrast = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int age,
    required String level,
    required String themeMode,
    required String avatarId,
    required int createdAt,
    required int lastUsedAt,
    this.camAppearance = const Value.absent(),
    this.reduceMotion = const Value.absent(),
    this.reduceTransparency = const Value.absent(),
    this.textScale = const Value.absent(),
    this.soundMuted = const Value.absent(),
    this.sfxEnabled = const Value.absent(),
    this.sfxCorrect = const Value.absent(),
    this.sfxWrong = const Value.absent(),
    this.sfxTap = const Value.absent(),
    this.sfxStreak = const Value.absent(),
    this.sfxBadge = const Value.absent(),
    this.sfxRoundEnd = const Value.absent(),
    this.sfxVolume = const Value.absent(),
    this.backgroundSound = const Value.absent(),
    this.backgroundVolume = const Value.absent(),
    this.readAloud = const Value.absent(),
    this.haptics = const Value.absent(),
    this.instrumentFree = const Value.absent(),
    this.highContrast = const Value.absent(),
  }) : name = Value(name),
       age = Value(age),
       level = Value(level),
       themeMode = Value(themeMode),
       avatarId = Value(avatarId),
       createdAt = Value(createdAt),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<ProfileRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? age,
    Expression<String>? level,
    Expression<String>? themeMode,
    Expression<String>? avatarId,
    Expression<int>? createdAt,
    Expression<int>? lastUsedAt,
    Expression<String>? camAppearance,
    Expression<bool>? reduceMotion,
    Expression<bool>? reduceTransparency,
    Expression<double>? textScale,
    Expression<bool>? soundMuted,
    Expression<bool>? sfxEnabled,
    Expression<bool>? sfxCorrect,
    Expression<bool>? sfxWrong,
    Expression<bool>? sfxTap,
    Expression<bool>? sfxStreak,
    Expression<bool>? sfxBadge,
    Expression<bool>? sfxRoundEnd,
    Expression<int>? sfxVolume,
    Expression<String>? backgroundSound,
    Expression<int>? backgroundVolume,
    Expression<bool>? readAloud,
    Expression<bool>? haptics,
    Expression<bool>? instrumentFree,
    Expression<bool>? highContrast,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (age != null) 'age': age,
      if (level != null) 'level': level,
      if (themeMode != null) 'theme_mode': themeMode,
      if (avatarId != null) 'avatar_id': avatarId,
      if (createdAt != null) 'created_at': createdAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (camAppearance != null) 'cam_appearance': camAppearance,
      if (reduceMotion != null) 'reduce_motion': reduceMotion,
      if (reduceTransparency != null) 'reduce_transparency': reduceTransparency,
      if (textScale != null) 'text_scale': textScale,
      if (soundMuted != null) 'sound_muted': soundMuted,
      if (sfxEnabled != null) 'sfx_enabled': sfxEnabled,
      if (sfxCorrect != null) 'sfx_correct': sfxCorrect,
      if (sfxWrong != null) 'sfx_wrong': sfxWrong,
      if (sfxTap != null) 'sfx_tap': sfxTap,
      if (sfxStreak != null) 'sfx_streak': sfxStreak,
      if (sfxBadge != null) 'sfx_badge': sfxBadge,
      if (sfxRoundEnd != null) 'sfx_round_end': sfxRoundEnd,
      if (sfxVolume != null) 'sfx_volume': sfxVolume,
      if (backgroundSound != null) 'background_sound': backgroundSound,
      if (backgroundVolume != null) 'background_volume': backgroundVolume,
      if (readAloud != null) 'read_aloud': readAloud,
      if (haptics != null) 'haptics': haptics,
      if (instrumentFree != null) 'instrument_free': instrumentFree,
      if (highContrast != null) 'high_contrast': highContrast,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? age,
    Value<String>? level,
    Value<String>? themeMode,
    Value<String>? avatarId,
    Value<int>? createdAt,
    Value<int>? lastUsedAt,
    Value<String>? camAppearance,
    Value<bool>? reduceMotion,
    Value<bool>? reduceTransparency,
    Value<double>? textScale,
    Value<bool>? soundMuted,
    Value<bool>? sfxEnabled,
    Value<bool>? sfxCorrect,
    Value<bool>? sfxWrong,
    Value<bool>? sfxTap,
    Value<bool>? sfxStreak,
    Value<bool>? sfxBadge,
    Value<bool>? sfxRoundEnd,
    Value<int>? sfxVolume,
    Value<String>? backgroundSound,
    Value<int>? backgroundVolume,
    Value<bool?>? readAloud,
    Value<bool>? haptics,
    Value<bool>? instrumentFree,
    Value<bool>? highContrast,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      level: level ?? this.level,
      themeMode: themeMode ?? this.themeMode,
      avatarId: avatarId ?? this.avatarId,
      createdAt: createdAt ?? this.createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      camAppearance: camAppearance ?? this.camAppearance,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      reduceTransparency: reduceTransparency ?? this.reduceTransparency,
      textScale: textScale ?? this.textScale,
      soundMuted: soundMuted ?? this.soundMuted,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      sfxCorrect: sfxCorrect ?? this.sfxCorrect,
      sfxWrong: sfxWrong ?? this.sfxWrong,
      sfxTap: sfxTap ?? this.sfxTap,
      sfxStreak: sfxStreak ?? this.sfxStreak,
      sfxBadge: sfxBadge ?? this.sfxBadge,
      sfxRoundEnd: sfxRoundEnd ?? this.sfxRoundEnd,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      backgroundSound: backgroundSound ?? this.backgroundSound,
      backgroundVolume: backgroundVolume ?? this.backgroundVolume,
      readAloud: readAloud ?? this.readAloud,
      haptics: haptics ?? this.haptics,
      instrumentFree: instrumentFree ?? this.instrumentFree,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (avatarId.present) {
      map['avatar_id'] = Variable<String>(avatarId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<int>(lastUsedAt.value);
    }
    if (camAppearance.present) {
      map['cam_appearance'] = Variable<String>(camAppearance.value);
    }
    if (reduceMotion.present) {
      map['reduce_motion'] = Variable<bool>(reduceMotion.value);
    }
    if (reduceTransparency.present) {
      map['reduce_transparency'] = Variable<bool>(reduceTransparency.value);
    }
    if (textScale.present) {
      map['text_scale'] = Variable<double>(textScale.value);
    }
    if (soundMuted.present) {
      map['sound_muted'] = Variable<bool>(soundMuted.value);
    }
    if (sfxEnabled.present) {
      map['sfx_enabled'] = Variable<bool>(sfxEnabled.value);
    }
    if (sfxCorrect.present) {
      map['sfx_correct'] = Variable<bool>(sfxCorrect.value);
    }
    if (sfxWrong.present) {
      map['sfx_wrong'] = Variable<bool>(sfxWrong.value);
    }
    if (sfxTap.present) {
      map['sfx_tap'] = Variable<bool>(sfxTap.value);
    }
    if (sfxStreak.present) {
      map['sfx_streak'] = Variable<bool>(sfxStreak.value);
    }
    if (sfxBadge.present) {
      map['sfx_badge'] = Variable<bool>(sfxBadge.value);
    }
    if (sfxRoundEnd.present) {
      map['sfx_round_end'] = Variable<bool>(sfxRoundEnd.value);
    }
    if (sfxVolume.present) {
      map['sfx_volume'] = Variable<int>(sfxVolume.value);
    }
    if (backgroundSound.present) {
      map['background_sound'] = Variable<String>(backgroundSound.value);
    }
    if (backgroundVolume.present) {
      map['background_volume'] = Variable<int>(backgroundVolume.value);
    }
    if (readAloud.present) {
      map['read_aloud'] = Variable<bool>(readAloud.value);
    }
    if (haptics.present) {
      map['haptics'] = Variable<bool>(haptics.value);
    }
    if (instrumentFree.present) {
      map['instrument_free'] = Variable<bool>(instrumentFree.value);
    }
    if (highContrast.present) {
      map['high_contrast'] = Variable<bool>(highContrast.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('level: $level, ')
          ..write('themeMode: $themeMode, ')
          ..write('avatarId: $avatarId, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('camAppearance: $camAppearance, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('reduceTransparency: $reduceTransparency, ')
          ..write('textScale: $textScale, ')
          ..write('soundMuted: $soundMuted, ')
          ..write('sfxEnabled: $sfxEnabled, ')
          ..write('sfxCorrect: $sfxCorrect, ')
          ..write('sfxWrong: $sfxWrong, ')
          ..write('sfxTap: $sfxTap, ')
          ..write('sfxStreak: $sfxStreak, ')
          ..write('sfxBadge: $sfxBadge, ')
          ..write('sfxRoundEnd: $sfxRoundEnd, ')
          ..write('sfxVolume: $sfxVolume, ')
          ..write('backgroundSound: $backgroundSound, ')
          ..write('backgroundVolume: $backgroundVolume, ')
          ..write('readAloud: $readAloud, ')
          ..write('haptics: $haptics, ')
          ..write('instrumentFree: $instrumentFree, ')
          ..write('highContrast: $highContrast')
          ..write(')'))
        .toString();
  }
}

class ProfileSettings extends Table
    with TableInfo<ProfileSettings, ProfileSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ProfileSettings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _mixedMeta = const VerificationMeta('mixed');
  late final GeneratedColumn<bool> mixed = GeneratedColumn<bool>(
    'mixed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _topicIdsJsonMeta = const VerificationMeta(
    'topicIdsJson',
  );
  late final GeneratedColumn<String> topicIdsJson = GeneratedColumn<String>(
    'topic_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _penaltyMeta = const VerificationMeta(
    'penalty',
  );
  late final GeneratedColumn<bool> penalty = GeneratedColumn<bool>(
    'penalty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rememberMeta = const VerificationMeta(
    'remember',
  );
  late final GeneratedColumn<bool> remember = GeneratedColumn<bool>(
    'remember',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    mixed,
    topicIdsJson,
    difficulty,
    count,
    mode,
    penalty,
    remember,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('mixed')) {
      context.handle(
        _mixedMeta,
        mixed.isAcceptableOrUnknown(data['mixed']!, _mixedMeta),
      );
    } else if (isInserting) {
      context.missing(_mixedMeta);
    }
    if (data.containsKey('topic_ids_json')) {
      context.handle(
        _topicIdsJsonMeta,
        topicIdsJson.isAcceptableOrUnknown(
          data['topic_ids_json']!,
          _topicIdsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_topicIdsJsonMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('penalty')) {
      context.handle(
        _penaltyMeta,
        penalty.isAcceptableOrUnknown(data['penalty']!, _penaltyMeta),
      );
    } else if (isInserting) {
      context.missing(_penaltyMeta);
    }
    if (data.containsKey('remember')) {
      context.handle(
        _rememberMeta,
        remember.isAcceptableOrUnknown(data['remember']!, _rememberMeta),
      );
    } else if (isInserting) {
      context.missing(_rememberMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId};
  @override
  ProfileSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileSettingsRow(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      mixed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}mixed'],
      )!,
      topicIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_ids_json'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      penalty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}penalty'],
      )!,
      remember: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}remember'],
      )!,
    );
  }

  @override
  ProfileSettings createAlias(String alias) {
    return ProfileSettings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class ProfileSettingsRow extends DataClass
    implements Insertable<ProfileSettingsRow> {
  final int profileId;
  final bool mixed;
  final String topicIdsJson;
  final String difficulty;
  final int count;
  final String mode;
  final bool penalty;
  final bool remember;
  const ProfileSettingsRow({
    required this.profileId,
    required this.mixed,
    required this.topicIdsJson,
    required this.difficulty,
    required this.count,
    required this.mode,
    required this.penalty,
    required this.remember,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['mixed'] = Variable<bool>(mixed);
    map['topic_ids_json'] = Variable<String>(topicIdsJson);
    map['difficulty'] = Variable<String>(difficulty);
    map['count'] = Variable<int>(count);
    map['mode'] = Variable<String>(mode);
    map['penalty'] = Variable<bool>(penalty);
    map['remember'] = Variable<bool>(remember);
    return map;
  }

  ProfileSettingsCompanion toCompanion(bool nullToAbsent) {
    return ProfileSettingsCompanion(
      profileId: Value(profileId),
      mixed: Value(mixed),
      topicIdsJson: Value(topicIdsJson),
      difficulty: Value(difficulty),
      count: Value(count),
      mode: Value(mode),
      penalty: Value(penalty),
      remember: Value(remember),
    );
  }

  factory ProfileSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileSettingsRow(
      profileId: serializer.fromJson<int>(json['profile_id']),
      mixed: serializer.fromJson<bool>(json['mixed']),
      topicIdsJson: serializer.fromJson<String>(json['topic_ids_json']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      count: serializer.fromJson<int>(json['count']),
      mode: serializer.fromJson<String>(json['mode']),
      penalty: serializer.fromJson<bool>(json['penalty']),
      remember: serializer.fromJson<bool>(json['remember']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profile_id': serializer.toJson<int>(profileId),
      'mixed': serializer.toJson<bool>(mixed),
      'topic_ids_json': serializer.toJson<String>(topicIdsJson),
      'difficulty': serializer.toJson<String>(difficulty),
      'count': serializer.toJson<int>(count),
      'mode': serializer.toJson<String>(mode),
      'penalty': serializer.toJson<bool>(penalty),
      'remember': serializer.toJson<bool>(remember),
    };
  }

  ProfileSettingsRow copyWith({
    int? profileId,
    bool? mixed,
    String? topicIdsJson,
    String? difficulty,
    int? count,
    String? mode,
    bool? penalty,
    bool? remember,
  }) => ProfileSettingsRow(
    profileId: profileId ?? this.profileId,
    mixed: mixed ?? this.mixed,
    topicIdsJson: topicIdsJson ?? this.topicIdsJson,
    difficulty: difficulty ?? this.difficulty,
    count: count ?? this.count,
    mode: mode ?? this.mode,
    penalty: penalty ?? this.penalty,
    remember: remember ?? this.remember,
  );
  ProfileSettingsRow copyWithCompanion(ProfileSettingsCompanion data) {
    return ProfileSettingsRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      mixed: data.mixed.present ? data.mixed.value : this.mixed,
      topicIdsJson: data.topicIdsJson.present
          ? data.topicIdsJson.value
          : this.topicIdsJson,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      count: data.count.present ? data.count.value : this.count,
      mode: data.mode.present ? data.mode.value : this.mode,
      penalty: data.penalty.present ? data.penalty.value : this.penalty,
      remember: data.remember.present ? data.remember.value : this.remember,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileSettingsRow(')
          ..write('profileId: $profileId, ')
          ..write('mixed: $mixed, ')
          ..write('topicIdsJson: $topicIdsJson, ')
          ..write('difficulty: $difficulty, ')
          ..write('count: $count, ')
          ..write('mode: $mode, ')
          ..write('penalty: $penalty, ')
          ..write('remember: $remember')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    mixed,
    topicIdsJson,
    difficulty,
    count,
    mode,
    penalty,
    remember,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileSettingsRow &&
          other.profileId == this.profileId &&
          other.mixed == this.mixed &&
          other.topicIdsJson == this.topicIdsJson &&
          other.difficulty == this.difficulty &&
          other.count == this.count &&
          other.mode == this.mode &&
          other.penalty == this.penalty &&
          other.remember == this.remember);
}

class ProfileSettingsCompanion extends UpdateCompanion<ProfileSettingsRow> {
  final Value<int> profileId;
  final Value<bool> mixed;
  final Value<String> topicIdsJson;
  final Value<String> difficulty;
  final Value<int> count;
  final Value<String> mode;
  final Value<bool> penalty;
  final Value<bool> remember;
  const ProfileSettingsCompanion({
    this.profileId = const Value.absent(),
    this.mixed = const Value.absent(),
    this.topicIdsJson = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.count = const Value.absent(),
    this.mode = const Value.absent(),
    this.penalty = const Value.absent(),
    this.remember = const Value.absent(),
  });
  ProfileSettingsCompanion.insert({
    this.profileId = const Value.absent(),
    required bool mixed,
    required String topicIdsJson,
    required String difficulty,
    required int count,
    required String mode,
    required bool penalty,
    required bool remember,
  }) : mixed = Value(mixed),
       topicIdsJson = Value(topicIdsJson),
       difficulty = Value(difficulty),
       count = Value(count),
       mode = Value(mode),
       penalty = Value(penalty),
       remember = Value(remember);
  static Insertable<ProfileSettingsRow> custom({
    Expression<int>? profileId,
    Expression<bool>? mixed,
    Expression<String>? topicIdsJson,
    Expression<String>? difficulty,
    Expression<int>? count,
    Expression<String>? mode,
    Expression<bool>? penalty,
    Expression<bool>? remember,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (mixed != null) 'mixed': mixed,
      if (topicIdsJson != null) 'topic_ids_json': topicIdsJson,
      if (difficulty != null) 'difficulty': difficulty,
      if (count != null) 'count': count,
      if (mode != null) 'mode': mode,
      if (penalty != null) 'penalty': penalty,
      if (remember != null) 'remember': remember,
    });
  }

  ProfileSettingsCompanion copyWith({
    Value<int>? profileId,
    Value<bool>? mixed,
    Value<String>? topicIdsJson,
    Value<String>? difficulty,
    Value<int>? count,
    Value<String>? mode,
    Value<bool>? penalty,
    Value<bool>? remember,
  }) {
    return ProfileSettingsCompanion(
      profileId: profileId ?? this.profileId,
      mixed: mixed ?? this.mixed,
      topicIdsJson: topicIdsJson ?? this.topicIdsJson,
      difficulty: difficulty ?? this.difficulty,
      count: count ?? this.count,
      mode: mode ?? this.mode,
      penalty: penalty ?? this.penalty,
      remember: remember ?? this.remember,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (mixed.present) {
      map['mixed'] = Variable<bool>(mixed.value);
    }
    if (topicIdsJson.present) {
      map['topic_ids_json'] = Variable<String>(topicIdsJson.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (penalty.present) {
      map['penalty'] = Variable<bool>(penalty.value);
    }
    if (remember.present) {
      map['remember'] = Variable<bool>(remember.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfileSettingsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('mixed: $mixed, ')
          ..write('topicIdsJson: $topicIdsJson, ')
          ..write('difficulty: $difficulty, ')
          ..write('count: $count, ')
          ..write('mode: $mode, ')
          ..write('penalty: $penalty, ')
          ..write('remember: $remember')
          ..write(')'))
        .toString();
  }
}

class Rounds extends Table with TableInfo<Rounds, RoundRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Rounds(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES profiles(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _packVersionMeta = const VerificationMeta(
    'packVersion',
  );
  late final GeneratedColumn<String> packVersion = GeneratedColumn<String>(
    'pack_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  late final GeneratedColumn<int> finishedAt = GeneratedColumn<int>(
    'finished_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pausedMeta = const VerificationMeta('paused');
  late final GeneratedColumn<bool> paused = GeneratedColumn<bool>(
    'paused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rawScoreMeta = const VerificationMeta(
    'rawScore',
  );
  late final GeneratedColumn<int> rawScore = GeneratedColumn<int>(
    'raw_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _streakBonusMeta = const VerificationMeta(
    'streakBonus',
  );
  late final GeneratedColumn<int> streakBonus = GeneratedColumn<int>(
    'streak_bonus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _barCapacityMeta = const VerificationMeta(
    'barCapacity',
  );
  late final GeneratedColumn<int> barCapacity = GeneratedColumn<int>(
    'bar_capacity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _wrongCountMeta = const VerificationMeta(
    'wrongCount',
  );
  late final GeneratedColumn<int> wrongCount = GeneratedColumn<int>(
    'wrong_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lateCountMeta = const VerificationMeta(
    'lateCount',
  );
  late final GeneratedColumn<int> lateCount = GeneratedColumn<int>(
    'late_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bestStreakMeta = const VerificationMeta(
    'bestStreak',
  );
  late final GeneratedColumn<int> bestStreak = GeneratedColumn<int>(
    'best_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _medianCorrectMsMeta = const VerificationMeta(
    'medianCorrectMs',
  );
  late final GeneratedColumn<int> medianCorrectMs = GeneratedColumn<int>(
    'median_correct_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _scoringVersionMeta = const VerificationMeta(
    'scoringVersion',
  );
  late final GeneratedColumn<int> scoringVersion = GeneratedColumn<int>(
    'scoring_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 2',
    defaultValue: const CustomExpression('2'),
  );
  static const VerificationMeta _penaltyPointsMeta = const VerificationMeta(
    'penaltyPoints',
  );
  late final GeneratedColumn<int> penaltyPoints = GeneratedColumn<int>(
    'penalty_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _averageResponseMsMeta = const VerificationMeta(
    'averageResponseMs',
  );
  late final GeneratedColumn<int> averageResponseMs = GeneratedColumn<int>(
    'average_response_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _guaranteePercentMeta = const VerificationMeta(
    'guaranteePercent',
  );
  late final GeneratedColumn<int> guaranteePercent = GeneratedColumn<int>(
    'guarantee_percent',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _penaltyEnabledMeta = const VerificationMeta(
    'penaltyEnabled',
  );
  late final GeneratedColumn<bool> penaltyEnabled = GeneratedColumn<bool>(
    'penalty_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _streakStepMeta = const VerificationMeta(
    'streakStep',
  );
  late final GeneratedColumn<int> streakStep = GeneratedColumn<int>(
    'streak_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 3',
    defaultValue: const CustomExpression('3'),
  );
  static const VerificationMeta _streakCapMeta = const VerificationMeta(
    'streakCap',
  );
  late final GeneratedColumn<int> streakCap = GeneratedColumn<int>(
    'streak_cap',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 5',
    defaultValue: const CustomExpression('5'),
  );
  static const VerificationMeta _countsTowardScoreMeta = const VerificationMeta(
    'countsTowardScore',
  );
  late final GeneratedColumn<bool> countsTowardScore = GeneratedColumn<bool>(
    'counts_toward_score',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _speedEligibleMeta = const VerificationMeta(
    'speedEligible',
  );
  late final GeneratedColumn<bool> speedEligible = GeneratedColumn<bool>(
    'speed_eligible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _localDayMeta = const VerificationMeta(
    'localDay',
  );
  late final GeneratedColumn<String> localDay = GeneratedColumn<String>(
    'local_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    runId,
    profileId,
    configJson,
    source,
    mode,
    packVersion,
    startedAt,
    finishedAt,
    paused,
    rawScore,
    streakBonus,
    score,
    barCapacity,
    correctCount,
    wrongCount,
    lateCount,
    bestStreak,
    medianCorrectMs,
    scoringVersion,
    penaltyPoints,
    averageResponseMs,
    guaranteePercent,
    penaltyEnabled,
    streakStep,
    streakCap,
    countsTowardScore,
    speedEligible,
    localDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoundRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_configJsonMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('pack_version')) {
      context.handle(
        _packVersionMeta,
        packVersion.isAcceptableOrUnknown(
          data['pack_version']!,
          _packVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packVersionMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedAtMeta);
    }
    if (data.containsKey('paused')) {
      context.handle(
        _pausedMeta,
        paused.isAcceptableOrUnknown(data['paused']!, _pausedMeta),
      );
    } else if (isInserting) {
      context.missing(_pausedMeta);
    }
    if (data.containsKey('raw_score')) {
      context.handle(
        _rawScoreMeta,
        rawScore.isAcceptableOrUnknown(data['raw_score']!, _rawScoreMeta),
      );
    } else if (isInserting) {
      context.missing(_rawScoreMeta);
    }
    if (data.containsKey('streak_bonus')) {
      context.handle(
        _streakBonusMeta,
        streakBonus.isAcceptableOrUnknown(
          data['streak_bonus']!,
          _streakBonusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_streakBonusMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('bar_capacity')) {
      context.handle(
        _barCapacityMeta,
        barCapacity.isAcceptableOrUnknown(
          data['bar_capacity']!,
          _barCapacityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_barCapacityMeta);
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctCountMeta);
    }
    if (data.containsKey('wrong_count')) {
      context.handle(
        _wrongCountMeta,
        wrongCount.isAcceptableOrUnknown(data['wrong_count']!, _wrongCountMeta),
      );
    } else if (isInserting) {
      context.missing(_wrongCountMeta);
    }
    if (data.containsKey('late_count')) {
      context.handle(
        _lateCountMeta,
        lateCount.isAcceptableOrUnknown(data['late_count']!, _lateCountMeta),
      );
    } else if (isInserting) {
      context.missing(_lateCountMeta);
    }
    if (data.containsKey('best_streak')) {
      context.handle(
        _bestStreakMeta,
        bestStreak.isAcceptableOrUnknown(data['best_streak']!, _bestStreakMeta),
      );
    } else if (isInserting) {
      context.missing(_bestStreakMeta);
    }
    if (data.containsKey('median_correct_ms')) {
      context.handle(
        _medianCorrectMsMeta,
        medianCorrectMs.isAcceptableOrUnknown(
          data['median_correct_ms']!,
          _medianCorrectMsMeta,
        ),
      );
    }
    if (data.containsKey('scoring_version')) {
      context.handle(
        _scoringVersionMeta,
        scoringVersion.isAcceptableOrUnknown(
          data['scoring_version']!,
          _scoringVersionMeta,
        ),
      );
    }
    if (data.containsKey('penalty_points')) {
      context.handle(
        _penaltyPointsMeta,
        penaltyPoints.isAcceptableOrUnknown(
          data['penalty_points']!,
          _penaltyPointsMeta,
        ),
      );
    }
    if (data.containsKey('average_response_ms')) {
      context.handle(
        _averageResponseMsMeta,
        averageResponseMs.isAcceptableOrUnknown(
          data['average_response_ms']!,
          _averageResponseMsMeta,
        ),
      );
    }
    if (data.containsKey('guarantee_percent')) {
      context.handle(
        _guaranteePercentMeta,
        guaranteePercent.isAcceptableOrUnknown(
          data['guarantee_percent']!,
          _guaranteePercentMeta,
        ),
      );
    }
    if (data.containsKey('penalty_enabled')) {
      context.handle(
        _penaltyEnabledMeta,
        penaltyEnabled.isAcceptableOrUnknown(
          data['penalty_enabled']!,
          _penaltyEnabledMeta,
        ),
      );
    }
    if (data.containsKey('streak_step')) {
      context.handle(
        _streakStepMeta,
        streakStep.isAcceptableOrUnknown(data['streak_step']!, _streakStepMeta),
      );
    }
    if (data.containsKey('streak_cap')) {
      context.handle(
        _streakCapMeta,
        streakCap.isAcceptableOrUnknown(data['streak_cap']!, _streakCapMeta),
      );
    }
    if (data.containsKey('counts_toward_score')) {
      context.handle(
        _countsTowardScoreMeta,
        countsTowardScore.isAcceptableOrUnknown(
          data['counts_toward_score']!,
          _countsTowardScoreMeta,
        ),
      );
    }
    if (data.containsKey('speed_eligible')) {
      context.handle(
        _speedEligibleMeta,
        speedEligible.isAcceptableOrUnknown(
          data['speed_eligible']!,
          _speedEligibleMeta,
        ),
      );
    }
    if (data.containsKey('local_day')) {
      context.handle(
        _localDayMeta,
        localDay.isAcceptableOrUnknown(data['local_day']!, _localDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {runId};
  @override
  RoundRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoundRow(
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      packVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_version'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finished_at'],
      )!,
      paused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}paused'],
      )!,
      rawScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}raw_score'],
      )!,
      streakBonus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_bonus'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      barCapacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bar_capacity'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      wrongCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong_count'],
      )!,
      lateCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}late_count'],
      )!,
      bestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_streak'],
      )!,
      medianCorrectMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}median_correct_ms'],
      ),
      scoringVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scoring_version'],
      )!,
      penaltyPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}penalty_points'],
      )!,
      averageResponseMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_response_ms'],
      ),
      guaranteePercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}guarantee_percent'],
      ),
      penaltyEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}penalty_enabled'],
      )!,
      streakStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_step'],
      )!,
      streakCap: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_cap'],
      )!,
      countsTowardScore: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}counts_toward_score'],
      )!,
      speedEligible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}speed_eligible'],
      )!,
      localDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_day'],
      ),
    );
  }

  @override
  Rounds createAlias(String alias) {
    return Rounds(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class RoundRow extends DataClass implements Insertable<RoundRow> {
  final String runId;
  final int profileId;
  final String configJson;
  final String source;
  final String mode;
  final String packVersion;
  final int startedAt;
  final int finishedAt;
  final bool paused;
  final int rawScore;
  final int streakBonus;
  final int score;
  final int barCapacity;
  final int correctCount;
  final int wrongCount;
  final int lateCount;
  final int bestStreak;
  final int? medianCorrectMs;

  /// Turun puanlama ayarı (şema v4, karar 15). Dal 2 sunucusu puanı yaş
  /// bandından değil bu alanlardan yeniden hesaplar; yaş ve seviye yazılmaz.
  /// Varsayılanlar yalnız göç içindir (ALTER TABLE ADD COLUMN, NOT NULL
  /// sütuna varsayılan ister): v4'ten önceki satırlar puanlama v2 ile
  /// yazılmıştır. Depo her sütunu açıkça yazar.
  final int scoringVersion;

  /// Cezaların toplamı (pozitif, bilgi amaçlı; raw_score'dan zaten düşülmüş).
  final int penaltyPoints;

  /// Doğru ve yanlış cevapların ortalama süresi (ms); cevap yoksa NULL.
  final int? averageResponseMs;

  /// Garanti payı c (yüzde); v4'ten önceki satırlarda NULL.
  final int? guaranteePercent;

  /// Göçte config_json'daki "penalty" değerinden doldurulur.
  final bool penaltyEnabled;
  final int streakStep;
  final int streakCap;

  /// Şema v5 (A5). Bayrakların kuralı ilim_core RoundRules'tadır; kayıt
  /// anında yazılır, SQL yalnız okur. Varsayılanlar yalnız göç içindir.
  /// RoundRules.countsTowardScore: genel ve haftalık puana girer.
  final bool countsTowardScore;

  /// RoundRules.qualifiesForFastest: "En hızlı" adayı.
  final bool speedEligible;

  /// Turun bittiği andaki cihaz yerel günü (YYYY-MM-DD). Saat dilimi sonradan
  /// değişse de sabit kalır. v4'ten kalan satırlarda a5 doldurmasına kadar
  /// NULL.
  final String? localDay;
  const RoundRow({
    required this.runId,
    required this.profileId,
    required this.configJson,
    required this.source,
    required this.mode,
    required this.packVersion,
    required this.startedAt,
    required this.finishedAt,
    required this.paused,
    required this.rawScore,
    required this.streakBonus,
    required this.score,
    required this.barCapacity,
    required this.correctCount,
    required this.wrongCount,
    required this.lateCount,
    required this.bestStreak,
    this.medianCorrectMs,
    required this.scoringVersion,
    required this.penaltyPoints,
    this.averageResponseMs,
    this.guaranteePercent,
    required this.penaltyEnabled,
    required this.streakStep,
    required this.streakCap,
    required this.countsTowardScore,
    required this.speedEligible,
    this.localDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['run_id'] = Variable<String>(runId);
    map['profile_id'] = Variable<int>(profileId);
    map['config_json'] = Variable<String>(configJson);
    map['source'] = Variable<String>(source);
    map['mode'] = Variable<String>(mode);
    map['pack_version'] = Variable<String>(packVersion);
    map['started_at'] = Variable<int>(startedAt);
    map['finished_at'] = Variable<int>(finishedAt);
    map['paused'] = Variable<bool>(paused);
    map['raw_score'] = Variable<int>(rawScore);
    map['streak_bonus'] = Variable<int>(streakBonus);
    map['score'] = Variable<int>(score);
    map['bar_capacity'] = Variable<int>(barCapacity);
    map['correct_count'] = Variable<int>(correctCount);
    map['wrong_count'] = Variable<int>(wrongCount);
    map['late_count'] = Variable<int>(lateCount);
    map['best_streak'] = Variable<int>(bestStreak);
    if (!nullToAbsent || medianCorrectMs != null) {
      map['median_correct_ms'] = Variable<int>(medianCorrectMs);
    }
    map['scoring_version'] = Variable<int>(scoringVersion);
    map['penalty_points'] = Variable<int>(penaltyPoints);
    if (!nullToAbsent || averageResponseMs != null) {
      map['average_response_ms'] = Variable<int>(averageResponseMs);
    }
    if (!nullToAbsent || guaranteePercent != null) {
      map['guarantee_percent'] = Variable<int>(guaranteePercent);
    }
    map['penalty_enabled'] = Variable<bool>(penaltyEnabled);
    map['streak_step'] = Variable<int>(streakStep);
    map['streak_cap'] = Variable<int>(streakCap);
    map['counts_toward_score'] = Variable<bool>(countsTowardScore);
    map['speed_eligible'] = Variable<bool>(speedEligible);
    if (!nullToAbsent || localDay != null) {
      map['local_day'] = Variable<String>(localDay);
    }
    return map;
  }

  RoundsCompanion toCompanion(bool nullToAbsent) {
    return RoundsCompanion(
      runId: Value(runId),
      profileId: Value(profileId),
      configJson: Value(configJson),
      source: Value(source),
      mode: Value(mode),
      packVersion: Value(packVersion),
      startedAt: Value(startedAt),
      finishedAt: Value(finishedAt),
      paused: Value(paused),
      rawScore: Value(rawScore),
      streakBonus: Value(streakBonus),
      score: Value(score),
      barCapacity: Value(barCapacity),
      correctCount: Value(correctCount),
      wrongCount: Value(wrongCount),
      lateCount: Value(lateCount),
      bestStreak: Value(bestStreak),
      medianCorrectMs: medianCorrectMs == null && nullToAbsent
          ? const Value.absent()
          : Value(medianCorrectMs),
      scoringVersion: Value(scoringVersion),
      penaltyPoints: Value(penaltyPoints),
      averageResponseMs: averageResponseMs == null && nullToAbsent
          ? const Value.absent()
          : Value(averageResponseMs),
      guaranteePercent: guaranteePercent == null && nullToAbsent
          ? const Value.absent()
          : Value(guaranteePercent),
      penaltyEnabled: Value(penaltyEnabled),
      streakStep: Value(streakStep),
      streakCap: Value(streakCap),
      countsTowardScore: Value(countsTowardScore),
      speedEligible: Value(speedEligible),
      localDay: localDay == null && nullToAbsent
          ? const Value.absent()
          : Value(localDay),
    );
  }

  factory RoundRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoundRow(
      runId: serializer.fromJson<String>(json['run_id']),
      profileId: serializer.fromJson<int>(json['profile_id']),
      configJson: serializer.fromJson<String>(json['config_json']),
      source: serializer.fromJson<String>(json['source']),
      mode: serializer.fromJson<String>(json['mode']),
      packVersion: serializer.fromJson<String>(json['pack_version']),
      startedAt: serializer.fromJson<int>(json['started_at']),
      finishedAt: serializer.fromJson<int>(json['finished_at']),
      paused: serializer.fromJson<bool>(json['paused']),
      rawScore: serializer.fromJson<int>(json['raw_score']),
      streakBonus: serializer.fromJson<int>(json['streak_bonus']),
      score: serializer.fromJson<int>(json['score']),
      barCapacity: serializer.fromJson<int>(json['bar_capacity']),
      correctCount: serializer.fromJson<int>(json['correct_count']),
      wrongCount: serializer.fromJson<int>(json['wrong_count']),
      lateCount: serializer.fromJson<int>(json['late_count']),
      bestStreak: serializer.fromJson<int>(json['best_streak']),
      medianCorrectMs: serializer.fromJson<int?>(json['median_correct_ms']),
      scoringVersion: serializer.fromJson<int>(json['scoring_version']),
      penaltyPoints: serializer.fromJson<int>(json['penalty_points']),
      averageResponseMs: serializer.fromJson<int?>(json['average_response_ms']),
      guaranteePercent: serializer.fromJson<int?>(json['guarantee_percent']),
      penaltyEnabled: serializer.fromJson<bool>(json['penalty_enabled']),
      streakStep: serializer.fromJson<int>(json['streak_step']),
      streakCap: serializer.fromJson<int>(json['streak_cap']),
      countsTowardScore: serializer.fromJson<bool>(json['counts_toward_score']),
      speedEligible: serializer.fromJson<bool>(json['speed_eligible']),
      localDay: serializer.fromJson<String?>(json['local_day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'run_id': serializer.toJson<String>(runId),
      'profile_id': serializer.toJson<int>(profileId),
      'config_json': serializer.toJson<String>(configJson),
      'source': serializer.toJson<String>(source),
      'mode': serializer.toJson<String>(mode),
      'pack_version': serializer.toJson<String>(packVersion),
      'started_at': serializer.toJson<int>(startedAt),
      'finished_at': serializer.toJson<int>(finishedAt),
      'paused': serializer.toJson<bool>(paused),
      'raw_score': serializer.toJson<int>(rawScore),
      'streak_bonus': serializer.toJson<int>(streakBonus),
      'score': serializer.toJson<int>(score),
      'bar_capacity': serializer.toJson<int>(barCapacity),
      'correct_count': serializer.toJson<int>(correctCount),
      'wrong_count': serializer.toJson<int>(wrongCount),
      'late_count': serializer.toJson<int>(lateCount),
      'best_streak': serializer.toJson<int>(bestStreak),
      'median_correct_ms': serializer.toJson<int?>(medianCorrectMs),
      'scoring_version': serializer.toJson<int>(scoringVersion),
      'penalty_points': serializer.toJson<int>(penaltyPoints),
      'average_response_ms': serializer.toJson<int?>(averageResponseMs),
      'guarantee_percent': serializer.toJson<int?>(guaranteePercent),
      'penalty_enabled': serializer.toJson<bool>(penaltyEnabled),
      'streak_step': serializer.toJson<int>(streakStep),
      'streak_cap': serializer.toJson<int>(streakCap),
      'counts_toward_score': serializer.toJson<bool>(countsTowardScore),
      'speed_eligible': serializer.toJson<bool>(speedEligible),
      'local_day': serializer.toJson<String?>(localDay),
    };
  }

  RoundRow copyWith({
    String? runId,
    int? profileId,
    String? configJson,
    String? source,
    String? mode,
    String? packVersion,
    int? startedAt,
    int? finishedAt,
    bool? paused,
    int? rawScore,
    int? streakBonus,
    int? score,
    int? barCapacity,
    int? correctCount,
    int? wrongCount,
    int? lateCount,
    int? bestStreak,
    Value<int?> medianCorrectMs = const Value.absent(),
    int? scoringVersion,
    int? penaltyPoints,
    Value<int?> averageResponseMs = const Value.absent(),
    Value<int?> guaranteePercent = const Value.absent(),
    bool? penaltyEnabled,
    int? streakStep,
    int? streakCap,
    bool? countsTowardScore,
    bool? speedEligible,
    Value<String?> localDay = const Value.absent(),
  }) => RoundRow(
    runId: runId ?? this.runId,
    profileId: profileId ?? this.profileId,
    configJson: configJson ?? this.configJson,
    source: source ?? this.source,
    mode: mode ?? this.mode,
    packVersion: packVersion ?? this.packVersion,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    paused: paused ?? this.paused,
    rawScore: rawScore ?? this.rawScore,
    streakBonus: streakBonus ?? this.streakBonus,
    score: score ?? this.score,
    barCapacity: barCapacity ?? this.barCapacity,
    correctCount: correctCount ?? this.correctCount,
    wrongCount: wrongCount ?? this.wrongCount,
    lateCount: lateCount ?? this.lateCount,
    bestStreak: bestStreak ?? this.bestStreak,
    medianCorrectMs: medianCorrectMs.present
        ? medianCorrectMs.value
        : this.medianCorrectMs,
    scoringVersion: scoringVersion ?? this.scoringVersion,
    penaltyPoints: penaltyPoints ?? this.penaltyPoints,
    averageResponseMs: averageResponseMs.present
        ? averageResponseMs.value
        : this.averageResponseMs,
    guaranteePercent: guaranteePercent.present
        ? guaranteePercent.value
        : this.guaranteePercent,
    penaltyEnabled: penaltyEnabled ?? this.penaltyEnabled,
    streakStep: streakStep ?? this.streakStep,
    streakCap: streakCap ?? this.streakCap,
    countsTowardScore: countsTowardScore ?? this.countsTowardScore,
    speedEligible: speedEligible ?? this.speedEligible,
    localDay: localDay.present ? localDay.value : this.localDay,
  );
  RoundRow copyWithCompanion(RoundsCompanion data) {
    return RoundRow(
      runId: data.runId.present ? data.runId.value : this.runId,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      source: data.source.present ? data.source.value : this.source,
      mode: data.mode.present ? data.mode.value : this.mode,
      packVersion: data.packVersion.present
          ? data.packVersion.value
          : this.packVersion,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      paused: data.paused.present ? data.paused.value : this.paused,
      rawScore: data.rawScore.present ? data.rawScore.value : this.rawScore,
      streakBonus: data.streakBonus.present
          ? data.streakBonus.value
          : this.streakBonus,
      score: data.score.present ? data.score.value : this.score,
      barCapacity: data.barCapacity.present
          ? data.barCapacity.value
          : this.barCapacity,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      wrongCount: data.wrongCount.present
          ? data.wrongCount.value
          : this.wrongCount,
      lateCount: data.lateCount.present ? data.lateCount.value : this.lateCount,
      bestStreak: data.bestStreak.present
          ? data.bestStreak.value
          : this.bestStreak,
      medianCorrectMs: data.medianCorrectMs.present
          ? data.medianCorrectMs.value
          : this.medianCorrectMs,
      scoringVersion: data.scoringVersion.present
          ? data.scoringVersion.value
          : this.scoringVersion,
      penaltyPoints: data.penaltyPoints.present
          ? data.penaltyPoints.value
          : this.penaltyPoints,
      averageResponseMs: data.averageResponseMs.present
          ? data.averageResponseMs.value
          : this.averageResponseMs,
      guaranteePercent: data.guaranteePercent.present
          ? data.guaranteePercent.value
          : this.guaranteePercent,
      penaltyEnabled: data.penaltyEnabled.present
          ? data.penaltyEnabled.value
          : this.penaltyEnabled,
      streakStep: data.streakStep.present
          ? data.streakStep.value
          : this.streakStep,
      streakCap: data.streakCap.present ? data.streakCap.value : this.streakCap,
      countsTowardScore: data.countsTowardScore.present
          ? data.countsTowardScore.value
          : this.countsTowardScore,
      speedEligible: data.speedEligible.present
          ? data.speedEligible.value
          : this.speedEligible,
      localDay: data.localDay.present ? data.localDay.value : this.localDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoundRow(')
          ..write('runId: $runId, ')
          ..write('profileId: $profileId, ')
          ..write('configJson: $configJson, ')
          ..write('source: $source, ')
          ..write('mode: $mode, ')
          ..write('packVersion: $packVersion, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('paused: $paused, ')
          ..write('rawScore: $rawScore, ')
          ..write('streakBonus: $streakBonus, ')
          ..write('score: $score, ')
          ..write('barCapacity: $barCapacity, ')
          ..write('correctCount: $correctCount, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('lateCount: $lateCount, ')
          ..write('bestStreak: $bestStreak, ')
          ..write('medianCorrectMs: $medianCorrectMs, ')
          ..write('scoringVersion: $scoringVersion, ')
          ..write('penaltyPoints: $penaltyPoints, ')
          ..write('averageResponseMs: $averageResponseMs, ')
          ..write('guaranteePercent: $guaranteePercent, ')
          ..write('penaltyEnabled: $penaltyEnabled, ')
          ..write('streakStep: $streakStep, ')
          ..write('streakCap: $streakCap, ')
          ..write('countsTowardScore: $countsTowardScore, ')
          ..write('speedEligible: $speedEligible, ')
          ..write('localDay: $localDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    runId,
    profileId,
    configJson,
    source,
    mode,
    packVersion,
    startedAt,
    finishedAt,
    paused,
    rawScore,
    streakBonus,
    score,
    barCapacity,
    correctCount,
    wrongCount,
    lateCount,
    bestStreak,
    medianCorrectMs,
    scoringVersion,
    penaltyPoints,
    averageResponseMs,
    guaranteePercent,
    penaltyEnabled,
    streakStep,
    streakCap,
    countsTowardScore,
    speedEligible,
    localDay,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoundRow &&
          other.runId == this.runId &&
          other.profileId == this.profileId &&
          other.configJson == this.configJson &&
          other.source == this.source &&
          other.mode == this.mode &&
          other.packVersion == this.packVersion &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.paused == this.paused &&
          other.rawScore == this.rawScore &&
          other.streakBonus == this.streakBonus &&
          other.score == this.score &&
          other.barCapacity == this.barCapacity &&
          other.correctCount == this.correctCount &&
          other.wrongCount == this.wrongCount &&
          other.lateCount == this.lateCount &&
          other.bestStreak == this.bestStreak &&
          other.medianCorrectMs == this.medianCorrectMs &&
          other.scoringVersion == this.scoringVersion &&
          other.penaltyPoints == this.penaltyPoints &&
          other.averageResponseMs == this.averageResponseMs &&
          other.guaranteePercent == this.guaranteePercent &&
          other.penaltyEnabled == this.penaltyEnabled &&
          other.streakStep == this.streakStep &&
          other.streakCap == this.streakCap &&
          other.countsTowardScore == this.countsTowardScore &&
          other.speedEligible == this.speedEligible &&
          other.localDay == this.localDay);
}

class RoundsCompanion extends UpdateCompanion<RoundRow> {
  final Value<String> runId;
  final Value<int> profileId;
  final Value<String> configJson;
  final Value<String> source;
  final Value<String> mode;
  final Value<String> packVersion;
  final Value<int> startedAt;
  final Value<int> finishedAt;
  final Value<bool> paused;
  final Value<int> rawScore;
  final Value<int> streakBonus;
  final Value<int> score;
  final Value<int> barCapacity;
  final Value<int> correctCount;
  final Value<int> wrongCount;
  final Value<int> lateCount;
  final Value<int> bestStreak;
  final Value<int?> medianCorrectMs;
  final Value<int> scoringVersion;
  final Value<int> penaltyPoints;
  final Value<int?> averageResponseMs;
  final Value<int?> guaranteePercent;
  final Value<bool> penaltyEnabled;
  final Value<int> streakStep;
  final Value<int> streakCap;
  final Value<bool> countsTowardScore;
  final Value<bool> speedEligible;
  final Value<String?> localDay;
  final Value<int> rowid;
  const RoundsCompanion({
    this.runId = const Value.absent(),
    this.profileId = const Value.absent(),
    this.configJson = const Value.absent(),
    this.source = const Value.absent(),
    this.mode = const Value.absent(),
    this.packVersion = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.paused = const Value.absent(),
    this.rawScore = const Value.absent(),
    this.streakBonus = const Value.absent(),
    this.score = const Value.absent(),
    this.barCapacity = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.wrongCount = const Value.absent(),
    this.lateCount = const Value.absent(),
    this.bestStreak = const Value.absent(),
    this.medianCorrectMs = const Value.absent(),
    this.scoringVersion = const Value.absent(),
    this.penaltyPoints = const Value.absent(),
    this.averageResponseMs = const Value.absent(),
    this.guaranteePercent = const Value.absent(),
    this.penaltyEnabled = const Value.absent(),
    this.streakStep = const Value.absent(),
    this.streakCap = const Value.absent(),
    this.countsTowardScore = const Value.absent(),
    this.speedEligible = const Value.absent(),
    this.localDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoundsCompanion.insert({
    required String runId,
    required int profileId,
    required String configJson,
    required String source,
    required String mode,
    required String packVersion,
    required int startedAt,
    required int finishedAt,
    required bool paused,
    required int rawScore,
    required int streakBonus,
    required int score,
    required int barCapacity,
    required int correctCount,
    required int wrongCount,
    required int lateCount,
    required int bestStreak,
    this.medianCorrectMs = const Value.absent(),
    this.scoringVersion = const Value.absent(),
    this.penaltyPoints = const Value.absent(),
    this.averageResponseMs = const Value.absent(),
    this.guaranteePercent = const Value.absent(),
    this.penaltyEnabled = const Value.absent(),
    this.streakStep = const Value.absent(),
    this.streakCap = const Value.absent(),
    this.countsTowardScore = const Value.absent(),
    this.speedEligible = const Value.absent(),
    this.localDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : runId = Value(runId),
       profileId = Value(profileId),
       configJson = Value(configJson),
       source = Value(source),
       mode = Value(mode),
       packVersion = Value(packVersion),
       startedAt = Value(startedAt),
       finishedAt = Value(finishedAt),
       paused = Value(paused),
       rawScore = Value(rawScore),
       streakBonus = Value(streakBonus),
       score = Value(score),
       barCapacity = Value(barCapacity),
       correctCount = Value(correctCount),
       wrongCount = Value(wrongCount),
       lateCount = Value(lateCount),
       bestStreak = Value(bestStreak);
  static Insertable<RoundRow> custom({
    Expression<String>? runId,
    Expression<int>? profileId,
    Expression<String>? configJson,
    Expression<String>? source,
    Expression<String>? mode,
    Expression<String>? packVersion,
    Expression<int>? startedAt,
    Expression<int>? finishedAt,
    Expression<bool>? paused,
    Expression<int>? rawScore,
    Expression<int>? streakBonus,
    Expression<int>? score,
    Expression<int>? barCapacity,
    Expression<int>? correctCount,
    Expression<int>? wrongCount,
    Expression<int>? lateCount,
    Expression<int>? bestStreak,
    Expression<int>? medianCorrectMs,
    Expression<int>? scoringVersion,
    Expression<int>? penaltyPoints,
    Expression<int>? averageResponseMs,
    Expression<int>? guaranteePercent,
    Expression<bool>? penaltyEnabled,
    Expression<int>? streakStep,
    Expression<int>? streakCap,
    Expression<bool>? countsTowardScore,
    Expression<bool>? speedEligible,
    Expression<String>? localDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (runId != null) 'run_id': runId,
      if (profileId != null) 'profile_id': profileId,
      if (configJson != null) 'config_json': configJson,
      if (source != null) 'source': source,
      if (mode != null) 'mode': mode,
      if (packVersion != null) 'pack_version': packVersion,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (paused != null) 'paused': paused,
      if (rawScore != null) 'raw_score': rawScore,
      if (streakBonus != null) 'streak_bonus': streakBonus,
      if (score != null) 'score': score,
      if (barCapacity != null) 'bar_capacity': barCapacity,
      if (correctCount != null) 'correct_count': correctCount,
      if (wrongCount != null) 'wrong_count': wrongCount,
      if (lateCount != null) 'late_count': lateCount,
      if (bestStreak != null) 'best_streak': bestStreak,
      if (medianCorrectMs != null) 'median_correct_ms': medianCorrectMs,
      if (scoringVersion != null) 'scoring_version': scoringVersion,
      if (penaltyPoints != null) 'penalty_points': penaltyPoints,
      if (averageResponseMs != null) 'average_response_ms': averageResponseMs,
      if (guaranteePercent != null) 'guarantee_percent': guaranteePercent,
      if (penaltyEnabled != null) 'penalty_enabled': penaltyEnabled,
      if (streakStep != null) 'streak_step': streakStep,
      if (streakCap != null) 'streak_cap': streakCap,
      if (countsTowardScore != null) 'counts_toward_score': countsTowardScore,
      if (speedEligible != null) 'speed_eligible': speedEligible,
      if (localDay != null) 'local_day': localDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoundsCompanion copyWith({
    Value<String>? runId,
    Value<int>? profileId,
    Value<String>? configJson,
    Value<String>? source,
    Value<String>? mode,
    Value<String>? packVersion,
    Value<int>? startedAt,
    Value<int>? finishedAt,
    Value<bool>? paused,
    Value<int>? rawScore,
    Value<int>? streakBonus,
    Value<int>? score,
    Value<int>? barCapacity,
    Value<int>? correctCount,
    Value<int>? wrongCount,
    Value<int>? lateCount,
    Value<int>? bestStreak,
    Value<int?>? medianCorrectMs,
    Value<int>? scoringVersion,
    Value<int>? penaltyPoints,
    Value<int?>? averageResponseMs,
    Value<int?>? guaranteePercent,
    Value<bool>? penaltyEnabled,
    Value<int>? streakStep,
    Value<int>? streakCap,
    Value<bool>? countsTowardScore,
    Value<bool>? speedEligible,
    Value<String?>? localDay,
    Value<int>? rowid,
  }) {
    return RoundsCompanion(
      runId: runId ?? this.runId,
      profileId: profileId ?? this.profileId,
      configJson: configJson ?? this.configJson,
      source: source ?? this.source,
      mode: mode ?? this.mode,
      packVersion: packVersion ?? this.packVersion,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      paused: paused ?? this.paused,
      rawScore: rawScore ?? this.rawScore,
      streakBonus: streakBonus ?? this.streakBonus,
      score: score ?? this.score,
      barCapacity: barCapacity ?? this.barCapacity,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      lateCount: lateCount ?? this.lateCount,
      bestStreak: bestStreak ?? this.bestStreak,
      medianCorrectMs: medianCorrectMs ?? this.medianCorrectMs,
      scoringVersion: scoringVersion ?? this.scoringVersion,
      penaltyPoints: penaltyPoints ?? this.penaltyPoints,
      averageResponseMs: averageResponseMs ?? this.averageResponseMs,
      guaranteePercent: guaranteePercent ?? this.guaranteePercent,
      penaltyEnabled: penaltyEnabled ?? this.penaltyEnabled,
      streakStep: streakStep ?? this.streakStep,
      streakCap: streakCap ?? this.streakCap,
      countsTowardScore: countsTowardScore ?? this.countsTowardScore,
      speedEligible: speedEligible ?? this.speedEligible,
      localDay: localDay ?? this.localDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (packVersion.present) {
      map['pack_version'] = Variable<String>(packVersion.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<int>(finishedAt.value);
    }
    if (paused.present) {
      map['paused'] = Variable<bool>(paused.value);
    }
    if (rawScore.present) {
      map['raw_score'] = Variable<int>(rawScore.value);
    }
    if (streakBonus.present) {
      map['streak_bonus'] = Variable<int>(streakBonus.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (barCapacity.present) {
      map['bar_capacity'] = Variable<int>(barCapacity.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (wrongCount.present) {
      map['wrong_count'] = Variable<int>(wrongCount.value);
    }
    if (lateCount.present) {
      map['late_count'] = Variable<int>(lateCount.value);
    }
    if (bestStreak.present) {
      map['best_streak'] = Variable<int>(bestStreak.value);
    }
    if (medianCorrectMs.present) {
      map['median_correct_ms'] = Variable<int>(medianCorrectMs.value);
    }
    if (scoringVersion.present) {
      map['scoring_version'] = Variable<int>(scoringVersion.value);
    }
    if (penaltyPoints.present) {
      map['penalty_points'] = Variable<int>(penaltyPoints.value);
    }
    if (averageResponseMs.present) {
      map['average_response_ms'] = Variable<int>(averageResponseMs.value);
    }
    if (guaranteePercent.present) {
      map['guarantee_percent'] = Variable<int>(guaranteePercent.value);
    }
    if (penaltyEnabled.present) {
      map['penalty_enabled'] = Variable<bool>(penaltyEnabled.value);
    }
    if (streakStep.present) {
      map['streak_step'] = Variable<int>(streakStep.value);
    }
    if (streakCap.present) {
      map['streak_cap'] = Variable<int>(streakCap.value);
    }
    if (countsTowardScore.present) {
      map['counts_toward_score'] = Variable<bool>(countsTowardScore.value);
    }
    if (speedEligible.present) {
      map['speed_eligible'] = Variable<bool>(speedEligible.value);
    }
    if (localDay.present) {
      map['local_day'] = Variable<String>(localDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoundsCompanion(')
          ..write('runId: $runId, ')
          ..write('profileId: $profileId, ')
          ..write('configJson: $configJson, ')
          ..write('source: $source, ')
          ..write('mode: $mode, ')
          ..write('packVersion: $packVersion, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('paused: $paused, ')
          ..write('rawScore: $rawScore, ')
          ..write('streakBonus: $streakBonus, ')
          ..write('score: $score, ')
          ..write('barCapacity: $barCapacity, ')
          ..write('correctCount: $correctCount, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('lateCount: $lateCount, ')
          ..write('bestStreak: $bestStreak, ')
          ..write('medianCorrectMs: $medianCorrectMs, ')
          ..write('scoringVersion: $scoringVersion, ')
          ..write('penaltyPoints: $penaltyPoints, ')
          ..write('averageResponseMs: $averageResponseMs, ')
          ..write('guaranteePercent: $guaranteePercent, ')
          ..write('penaltyEnabled: $penaltyEnabled, ')
          ..write('streakStep: $streakStep, ')
          ..write('streakCap: $streakCap, ')
          ..write('countsTowardScore: $countsTowardScore, ')
          ..write('speedEligible: $speedEligible, ')
          ..write('localDay: $localDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class RoundAnswers extends Table with TableInfo<RoundAnswers, RoundAnswerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  RoundAnswers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES rounds(run_id) ON DELETE CASCADE',
  );
  static const VerificationMeta _idxMeta = const VerificationMeta('idx');
  late final GeneratedColumn<int> idx = GeneratedColumn<int>(
    'idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _choiceMeta = const VerificationMeta('choice');
  late final GeneratedColumn<int> choice = GeneratedColumn<int>(
    'choice',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _readingMsMeta = const VerificationMeta(
    'readingMs',
  );
  late final GeneratedColumn<int> readingMs = GeneratedColumn<int>(
    'reading_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _answerMsMeta = const VerificationMeta(
    'answerMs',
  );
  late final GeneratedColumn<int> answerMs = GeneratedColumn<int>(
    'answer_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bonusMeta = const VerificationMeta('bonus');
  late final GeneratedColumn<int> bonus = GeneratedColumn<int>(
    'bonus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  late final GeneratedColumn<int> answeredAt = GeneratedColumn<int>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    runId,
    idx,
    questionId,
    choice,
    correct,
    readingMs,
    answerMs,
    points,
    bonus,
    topicId,
    difficulty,
    answeredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'round_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoundAnswerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('idx')) {
      context.handle(
        _idxMeta,
        idx.isAcceptableOrUnknown(data['idx']!, _idxMeta),
      );
    } else if (isInserting) {
      context.missing(_idxMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('choice')) {
      context.handle(
        _choiceMeta,
        choice.isAcceptableOrUnknown(data['choice']!, _choiceMeta),
      );
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('reading_ms')) {
      context.handle(
        _readingMsMeta,
        readingMs.isAcceptableOrUnknown(data['reading_ms']!, _readingMsMeta),
      );
    } else if (isInserting) {
      context.missing(_readingMsMeta);
    }
    if (data.containsKey('answer_ms')) {
      context.handle(
        _answerMsMeta,
        answerMs.isAcceptableOrUnknown(data['answer_ms']!, _answerMsMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMsMeta);
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('bonus')) {
      context.handle(
        _bonusMeta,
        bonus.isAcceptableOrUnknown(data['bonus']!, _bonusMeta),
      );
    } else if (isInserting) {
      context.missing(_bonusMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {runId, idx};
  @override
  RoundAnswerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoundAnswerRow(
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_id'],
      )!,
      idx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}idx'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      choice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}choice'],
      ),
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct'],
      )!,
      readingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reading_ms'],
      )!,
      answerMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answer_ms'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points'],
      )!,
      bonus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bonus'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      ),
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answered_at'],
      )!,
    );
  }

  @override
  RoundAnswers createAlias(String alias) {
    return RoundAnswers(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY (run_id, idx)'];
  @override
  bool get dontWriteConstraints => true;
}

class RoundAnswerRow extends DataClass implements Insertable<RoundAnswerRow> {
  final String runId;
  final int idx;
  final String questionId;
  final int? choice;
  final bool correct;
  final int readingMs;
  final int answerMs;
  final int points;
  final int bonus;

  /// Şema v5. Konu ve zorluk (Difficulty adı) bilinmiyorsa NULL: cevap,
  /// filtreli tablolara ve konu sayımlarına girmez.
  final String? topicId;
  final String? difficulty;

  /// Turun finished_at değeri. Cevap sırasının tek tanımı:
  /// answered_at, run_id, idx (profil ayrımlı).
  final int answeredAt;
  const RoundAnswerRow({
    required this.runId,
    required this.idx,
    required this.questionId,
    this.choice,
    required this.correct,
    required this.readingMs,
    required this.answerMs,
    required this.points,
    required this.bonus,
    this.topicId,
    this.difficulty,
    required this.answeredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['run_id'] = Variable<String>(runId);
    map['idx'] = Variable<int>(idx);
    map['question_id'] = Variable<String>(questionId);
    if (!nullToAbsent || choice != null) {
      map['choice'] = Variable<int>(choice);
    }
    map['correct'] = Variable<bool>(correct);
    map['reading_ms'] = Variable<int>(readingMs);
    map['answer_ms'] = Variable<int>(answerMs);
    map['points'] = Variable<int>(points);
    map['bonus'] = Variable<int>(bonus);
    if (!nullToAbsent || topicId != null) {
      map['topic_id'] = Variable<String>(topicId);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<String>(difficulty);
    }
    map['answered_at'] = Variable<int>(answeredAt);
    return map;
  }

  RoundAnswersCompanion toCompanion(bool nullToAbsent) {
    return RoundAnswersCompanion(
      runId: Value(runId),
      idx: Value(idx),
      questionId: Value(questionId),
      choice: choice == null && nullToAbsent
          ? const Value.absent()
          : Value(choice),
      correct: Value(correct),
      readingMs: Value(readingMs),
      answerMs: Value(answerMs),
      points: Value(points),
      bonus: Value(bonus),
      topicId: topicId == null && nullToAbsent
          ? const Value.absent()
          : Value(topicId),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      answeredAt: Value(answeredAt),
    );
  }

  factory RoundAnswerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoundAnswerRow(
      runId: serializer.fromJson<String>(json['run_id']),
      idx: serializer.fromJson<int>(json['idx']),
      questionId: serializer.fromJson<String>(json['question_id']),
      choice: serializer.fromJson<int?>(json['choice']),
      correct: serializer.fromJson<bool>(json['correct']),
      readingMs: serializer.fromJson<int>(json['reading_ms']),
      answerMs: serializer.fromJson<int>(json['answer_ms']),
      points: serializer.fromJson<int>(json['points']),
      bonus: serializer.fromJson<int>(json['bonus']),
      topicId: serializer.fromJson<String?>(json['topic_id']),
      difficulty: serializer.fromJson<String?>(json['difficulty']),
      answeredAt: serializer.fromJson<int>(json['answered_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'run_id': serializer.toJson<String>(runId),
      'idx': serializer.toJson<int>(idx),
      'question_id': serializer.toJson<String>(questionId),
      'choice': serializer.toJson<int?>(choice),
      'correct': serializer.toJson<bool>(correct),
      'reading_ms': serializer.toJson<int>(readingMs),
      'answer_ms': serializer.toJson<int>(answerMs),
      'points': serializer.toJson<int>(points),
      'bonus': serializer.toJson<int>(bonus),
      'topic_id': serializer.toJson<String?>(topicId),
      'difficulty': serializer.toJson<String?>(difficulty),
      'answered_at': serializer.toJson<int>(answeredAt),
    };
  }

  RoundAnswerRow copyWith({
    String? runId,
    int? idx,
    String? questionId,
    Value<int?> choice = const Value.absent(),
    bool? correct,
    int? readingMs,
    int? answerMs,
    int? points,
    int? bonus,
    Value<String?> topicId = const Value.absent(),
    Value<String?> difficulty = const Value.absent(),
    int? answeredAt,
  }) => RoundAnswerRow(
    runId: runId ?? this.runId,
    idx: idx ?? this.idx,
    questionId: questionId ?? this.questionId,
    choice: choice.present ? choice.value : this.choice,
    correct: correct ?? this.correct,
    readingMs: readingMs ?? this.readingMs,
    answerMs: answerMs ?? this.answerMs,
    points: points ?? this.points,
    bonus: bonus ?? this.bonus,
    topicId: topicId.present ? topicId.value : this.topicId,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    answeredAt: answeredAt ?? this.answeredAt,
  );
  RoundAnswerRow copyWithCompanion(RoundAnswersCompanion data) {
    return RoundAnswerRow(
      runId: data.runId.present ? data.runId.value : this.runId,
      idx: data.idx.present ? data.idx.value : this.idx,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      choice: data.choice.present ? data.choice.value : this.choice,
      correct: data.correct.present ? data.correct.value : this.correct,
      readingMs: data.readingMs.present ? data.readingMs.value : this.readingMs,
      answerMs: data.answerMs.present ? data.answerMs.value : this.answerMs,
      points: data.points.present ? data.points.value : this.points,
      bonus: data.bonus.present ? data.bonus.value : this.bonus,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoundAnswerRow(')
          ..write('runId: $runId, ')
          ..write('idx: $idx, ')
          ..write('questionId: $questionId, ')
          ..write('choice: $choice, ')
          ..write('correct: $correct, ')
          ..write('readingMs: $readingMs, ')
          ..write('answerMs: $answerMs, ')
          ..write('points: $points, ')
          ..write('bonus: $bonus, ')
          ..write('topicId: $topicId, ')
          ..write('difficulty: $difficulty, ')
          ..write('answeredAt: $answeredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    runId,
    idx,
    questionId,
    choice,
    correct,
    readingMs,
    answerMs,
    points,
    bonus,
    topicId,
    difficulty,
    answeredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoundAnswerRow &&
          other.runId == this.runId &&
          other.idx == this.idx &&
          other.questionId == this.questionId &&
          other.choice == this.choice &&
          other.correct == this.correct &&
          other.readingMs == this.readingMs &&
          other.answerMs == this.answerMs &&
          other.points == this.points &&
          other.bonus == this.bonus &&
          other.topicId == this.topicId &&
          other.difficulty == this.difficulty &&
          other.answeredAt == this.answeredAt);
}

class RoundAnswersCompanion extends UpdateCompanion<RoundAnswerRow> {
  final Value<String> runId;
  final Value<int> idx;
  final Value<String> questionId;
  final Value<int?> choice;
  final Value<bool> correct;
  final Value<int> readingMs;
  final Value<int> answerMs;
  final Value<int> points;
  final Value<int> bonus;
  final Value<String?> topicId;
  final Value<String?> difficulty;
  final Value<int> answeredAt;
  final Value<int> rowid;
  const RoundAnswersCompanion({
    this.runId = const Value.absent(),
    this.idx = const Value.absent(),
    this.questionId = const Value.absent(),
    this.choice = const Value.absent(),
    this.correct = const Value.absent(),
    this.readingMs = const Value.absent(),
    this.answerMs = const Value.absent(),
    this.points = const Value.absent(),
    this.bonus = const Value.absent(),
    this.topicId = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoundAnswersCompanion.insert({
    required String runId,
    required int idx,
    required String questionId,
    this.choice = const Value.absent(),
    required bool correct,
    required int readingMs,
    required int answerMs,
    required int points,
    required int bonus,
    this.topicId = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : runId = Value(runId),
       idx = Value(idx),
       questionId = Value(questionId),
       correct = Value(correct),
       readingMs = Value(readingMs),
       answerMs = Value(answerMs),
       points = Value(points),
       bonus = Value(bonus);
  static Insertable<RoundAnswerRow> custom({
    Expression<String>? runId,
    Expression<int>? idx,
    Expression<String>? questionId,
    Expression<int>? choice,
    Expression<bool>? correct,
    Expression<int>? readingMs,
    Expression<int>? answerMs,
    Expression<int>? points,
    Expression<int>? bonus,
    Expression<String>? topicId,
    Expression<String>? difficulty,
    Expression<int>? answeredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (runId != null) 'run_id': runId,
      if (idx != null) 'idx': idx,
      if (questionId != null) 'question_id': questionId,
      if (choice != null) 'choice': choice,
      if (correct != null) 'correct': correct,
      if (readingMs != null) 'reading_ms': readingMs,
      if (answerMs != null) 'answer_ms': answerMs,
      if (points != null) 'points': points,
      if (bonus != null) 'bonus': bonus,
      if (topicId != null) 'topic_id': topicId,
      if (difficulty != null) 'difficulty': difficulty,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoundAnswersCompanion copyWith({
    Value<String>? runId,
    Value<int>? idx,
    Value<String>? questionId,
    Value<int?>? choice,
    Value<bool>? correct,
    Value<int>? readingMs,
    Value<int>? answerMs,
    Value<int>? points,
    Value<int>? bonus,
    Value<String?>? topicId,
    Value<String?>? difficulty,
    Value<int>? answeredAt,
    Value<int>? rowid,
  }) {
    return RoundAnswersCompanion(
      runId: runId ?? this.runId,
      idx: idx ?? this.idx,
      questionId: questionId ?? this.questionId,
      choice: choice ?? this.choice,
      correct: correct ?? this.correct,
      readingMs: readingMs ?? this.readingMs,
      answerMs: answerMs ?? this.answerMs,
      points: points ?? this.points,
      bonus: bonus ?? this.bonus,
      topicId: topicId ?? this.topicId,
      difficulty: difficulty ?? this.difficulty,
      answeredAt: answeredAt ?? this.answeredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (idx.present) {
      map['idx'] = Variable<int>(idx.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (choice.present) {
      map['choice'] = Variable<int>(choice.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (readingMs.present) {
      map['reading_ms'] = Variable<int>(readingMs.value);
    }
    if (answerMs.present) {
      map['answer_ms'] = Variable<int>(answerMs.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (bonus.present) {
      map['bonus'] = Variable<int>(bonus.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<int>(answeredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoundAnswersCompanion(')
          ..write('runId: $runId, ')
          ..write('idx: $idx, ')
          ..write('questionId: $questionId, ')
          ..write('choice: $choice, ')
          ..write('correct: $correct, ')
          ..write('readingMs: $readingMs, ')
          ..write('answerMs: $answerMs, ')
          ..write('points: $points, ')
          ..write('bonus: $bonus, ')
          ..write('topicId: $topicId, ')
          ..write('difficulty: $difficulty, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Outbox extends Table with TableInfo<Outbox, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Outbox(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES profiles(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  late final GeneratedColumn<int> sentAt = GeneratedColumn<int>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    kind,
    payloadJson,
    createdAt,
    sentAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sent_at'],
      ),
    );
  }

  @override
  Outbox createAlias(String alias) {
    return Outbox(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int id;
  final int profileId;
  final String kind;
  final String payloadJson;
  final int createdAt;
  final int? sentAt;
  const OutboxRow({
    required this.id,
    required this.profileId,
    required this.kind,
    required this.payloadJson,
    required this.createdAt,
    this.sentAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    map['kind'] = Variable<String>(kind);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<int>(sentAt);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      profileId: Value(profileId),
      kind: Value(kind),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      sentAt: sentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAt),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profile_id']),
      kind: serializer.fromJson<String>(json['kind']),
      payloadJson: serializer.fromJson<String>(json['payload_json']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      sentAt: serializer.fromJson<int?>(json['sent_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profile_id': serializer.toJson<int>(profileId),
      'kind': serializer.toJson<String>(kind),
      'payload_json': serializer.toJson<String>(payloadJson),
      'created_at': serializer.toJson<int>(createdAt),
      'sent_at': serializer.toJson<int?>(sentAt),
    };
  }

  OutboxRow copyWith({
    int? id,
    int? profileId,
    String? kind,
    String? payloadJson,
    int? createdAt,
    Value<int?> sentAt = const Value.absent(),
  }) => OutboxRow(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    kind: kind ?? this.kind,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      kind: data.kind.present ? data.kind.value : this.kind,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('kind: $kind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('sentAt: $sentAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, profileId, kind, payloadJson, createdAt, sentAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.kind == this.kind &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.sentAt == this.sentAt);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<String> kind;
  final Value<String> payloadJson;
  final Value<int> createdAt;
  final Value<int?> sentAt;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.kind = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.sentAt = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    required String kind,
    required String payloadJson,
    required int createdAt,
    this.sentAt = const Value.absent(),
  }) : profileId = Value(profileId),
       kind = Value(kind),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<OutboxRow> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<String>? kind,
    Expression<String>? payloadJson,
    Expression<int>? createdAt,
    Expression<int>? sentAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (kind != null) 'kind': kind,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (sentAt != null) 'sent_at': sentAt,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<String>? kind,
    Value<String>? payloadJson,
    Value<int>? createdAt,
    Value<int?>? sentAt,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      kind: kind ?? this.kind,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      sentAt: sentAt ?? this.sentAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<int>(sentAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('kind: $kind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('sentAt: $sentAt')
          ..write(')'))
        .toString();
  }
}

class Badges extends Table with TableInfo<Badges, BadgeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Badges(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES profiles(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _badgeIdMeta = const VerificationMeta(
    'badgeId',
  );
  late final GeneratedColumn<String> badgeId = GeneratedColumn<String>(
    'badge_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _earnedAtMeta = const VerificationMeta(
    'earnedAt',
  );
  late final GeneratedColumn<int> earnedAt = GeneratedColumn<int>(
    'earned_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    badgeId,
    earnedAt,
    runId,
    detail,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'badges';
  @override
  VerificationContext validateIntegrity(
    Insertable<BadgeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('badge_id')) {
      context.handle(
        _badgeIdMeta,
        badgeId.isAcceptableOrUnknown(data['badge_id']!, _badgeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_badgeIdMeta);
    }
    if (data.containsKey('earned_at')) {
      context.handle(
        _earnedAtMeta,
        earnedAt.isAcceptableOrUnknown(data['earned_at']!, _earnedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_earnedAtMeta);
    }
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, badgeId, detail};
  @override
  BadgeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BadgeRow(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      badgeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}badge_id'],
      )!,
      earnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}earned_at'],
      )!,
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_id'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
    );
  }

  @override
  Badges createAlias(String alias) {
    return Badges(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (profile_id, badge_id, detail)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class BadgeRow extends DataClass implements Insertable<BadgeRow> {
  final int profileId;
  final String badgeId;
  final int earnedAt;

  /// Kazandıran tur (şema v5); v4'ten kalan satırda boş.
  final String runId;

  /// Konu Ustası'nda konu grubu kimliği, öteki rozetlerde boş (şema v5).
  /// NULL değil: SQLite'ta NULL'lar benzersizlik kısıtında eşit sayılmaz.
  final String detail;
  const BadgeRow({
    required this.profileId,
    required this.badgeId,
    required this.earnedAt,
    required this.runId,
    required this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['badge_id'] = Variable<String>(badgeId);
    map['earned_at'] = Variable<int>(earnedAt);
    map['run_id'] = Variable<String>(runId);
    map['detail'] = Variable<String>(detail);
    return map;
  }

  BadgesCompanion toCompanion(bool nullToAbsent) {
    return BadgesCompanion(
      profileId: Value(profileId),
      badgeId: Value(badgeId),
      earnedAt: Value(earnedAt),
      runId: Value(runId),
      detail: Value(detail),
    );
  }

  factory BadgeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BadgeRow(
      profileId: serializer.fromJson<int>(json['profile_id']),
      badgeId: serializer.fromJson<String>(json['badge_id']),
      earnedAt: serializer.fromJson<int>(json['earned_at']),
      runId: serializer.fromJson<String>(json['run_id']),
      detail: serializer.fromJson<String>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profile_id': serializer.toJson<int>(profileId),
      'badge_id': serializer.toJson<String>(badgeId),
      'earned_at': serializer.toJson<int>(earnedAt),
      'run_id': serializer.toJson<String>(runId),
      'detail': serializer.toJson<String>(detail),
    };
  }

  BadgeRow copyWith({
    int? profileId,
    String? badgeId,
    int? earnedAt,
    String? runId,
    String? detail,
  }) => BadgeRow(
    profileId: profileId ?? this.profileId,
    badgeId: badgeId ?? this.badgeId,
    earnedAt: earnedAt ?? this.earnedAt,
    runId: runId ?? this.runId,
    detail: detail ?? this.detail,
  );
  BadgeRow copyWithCompanion(BadgesCompanion data) {
    return BadgeRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      badgeId: data.badgeId.present ? data.badgeId.value : this.badgeId,
      earnedAt: data.earnedAt.present ? data.earnedAt.value : this.earnedAt,
      runId: data.runId.present ? data.runId.value : this.runId,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BadgeRow(')
          ..write('profileId: $profileId, ')
          ..write('badgeId: $badgeId, ')
          ..write('earnedAt: $earnedAt, ')
          ..write('runId: $runId, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, badgeId, earnedAt, runId, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BadgeRow &&
          other.profileId == this.profileId &&
          other.badgeId == this.badgeId &&
          other.earnedAt == this.earnedAt &&
          other.runId == this.runId &&
          other.detail == this.detail);
}

class BadgesCompanion extends UpdateCompanion<BadgeRow> {
  final Value<int> profileId;
  final Value<String> badgeId;
  final Value<int> earnedAt;
  final Value<String> runId;
  final Value<String> detail;
  final Value<int> rowid;
  const BadgesCompanion({
    this.profileId = const Value.absent(),
    this.badgeId = const Value.absent(),
    this.earnedAt = const Value.absent(),
    this.runId = const Value.absent(),
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BadgesCompanion.insert({
    required int profileId,
    required String badgeId,
    required int earnedAt,
    this.runId = const Value.absent(),
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       badgeId = Value(badgeId),
       earnedAt = Value(earnedAt);
  static Insertable<BadgeRow> custom({
    Expression<int>? profileId,
    Expression<String>? badgeId,
    Expression<int>? earnedAt,
    Expression<String>? runId,
    Expression<String>? detail,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (badgeId != null) 'badge_id': badgeId,
      if (earnedAt != null) 'earned_at': earnedAt,
      if (runId != null) 'run_id': runId,
      if (detail != null) 'detail': detail,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BadgesCompanion copyWith({
    Value<int>? profileId,
    Value<String>? badgeId,
    Value<int>? earnedAt,
    Value<String>? runId,
    Value<String>? detail,
    Value<int>? rowid,
  }) {
    return BadgesCompanion(
      profileId: profileId ?? this.profileId,
      badgeId: badgeId ?? this.badgeId,
      earnedAt: earnedAt ?? this.earnedAt,
      runId: runId ?? this.runId,
      detail: detail ?? this.detail,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (badgeId.present) {
      map['badge_id'] = Variable<String>(badgeId.value);
    }
    if (earnedAt.present) {
      map['earned_at'] = Variable<int>(earnedAt.value);
    }
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BadgesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('badgeId: $badgeId, ')
          ..write('earnedAt: $earnedAt, ')
          ..write('runId: $runId, ')
          ..write('detail: $detail, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AppMeta extends Table with TableInfo<AppMeta, AppMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AppMeta(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  AppMeta createAlias(String alias) {
    return AppMeta(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AppMetaRow extends DataClass implements Insertable<AppMetaRow> {
  final String key;
  final String value;
  const AppMetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaRow copyWith({String? key, String? value}) =>
      AppMetaRow(key: key ?? this.key, value: value ?? this.value);
  AppMetaRow copyWithCompanion(AppMetaCompanion data) {
    return AppMetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$UserDatabase extends GeneratedDatabase {
  _$UserDatabase(QueryExecutor e) : super(e);
  $UserDatabaseManager get managers => $UserDatabaseManager(this);
  late final Profiles profiles = Profiles(this);
  late final ProfileSettings profileSettings = ProfileSettings(this);
  late final Rounds rounds = Rounds(this);
  late final Index roundsProfileHistory = Index(
    'rounds_profile_history',
    'CREATE INDEX rounds_profile_history ON rounds (profile_id, finished_at DESC, run_id DESC)',
  );
  late final Index roundsFinished = Index(
    'rounds_finished',
    'CREATE INDEX rounds_finished ON rounds (finished_at)',
  );
  late final Index roundsProfileScore = Index(
    'rounds_profile_score',
    'CREATE INDEX rounds_profile_score ON rounds (profile_id, counts_toward_score, finished_at)',
  );
  late final RoundAnswers roundAnswers = RoundAnswers(this);
  late final Index answersQuestionTime = Index(
    'answers_question_time',
    'CREATE INDEX answers_question_time ON round_answers (question_id, answered_at, run_id, idx)',
  );
  late final Outbox outbox = Outbox(this);
  late final Index outboxPending = Index(
    'outbox_pending',
    'CREATE INDEX outbox_pending ON outbox (sent_at, id)',
  );
  late final Index outboxProfile = Index(
    'outbox_profile',
    'CREATE INDEX outbox_profile ON outbox (profile_id)',
  );
  late final Badges badges = Badges(this);
  late final AppMeta appMeta = AppMeta(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    profileSettings,
    rounds,
    roundsProfileHistory,
    roundsFinished,
    roundsProfileScore,
    roundAnswers,
    answersQuestionTime,
    outbox,
    outboxPending,
    outboxProfile,
    badges,
    appMeta,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('profile_settings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rounds', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'rounds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('round_answers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outbox', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('badges', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $ProfilesCreateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  required String name,
  required int age,
  required String level,
  required String themeMode,
  required String avatarId,
  required int createdAt,
  required int lastUsedAt,
  Value<String> camAppearance,
  Value<bool> reduceMotion,
  Value<bool> reduceTransparency,
  Value<double> textScale,
  Value<bool> soundMuted,
  Value<bool> sfxEnabled,
  Value<bool> sfxCorrect,
  Value<bool> sfxWrong,
  Value<bool> sfxTap,
  Value<bool> sfxStreak,
  Value<bool> sfxBadge,
  Value<bool> sfxRoundEnd,
  Value<int> sfxVolume,
  Value<String> backgroundSound,
  Value<int> backgroundVolume,
  Value<bool?> readAloud,
  Value<bool> haptics,
  Value<bool> instrumentFree,
  Value<bool> highContrast,
});
typedef $ProfilesUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> age,
  Value<String> level,
  Value<String> themeMode,
  Value<String> avatarId,
  Value<int> createdAt,
  Value<int> lastUsedAt,
  Value<String> camAppearance,
  Value<bool> reduceMotion,
  Value<bool> reduceTransparency,
  Value<double> textScale,
  Value<bool> soundMuted,
  Value<bool> sfxEnabled,
  Value<bool> sfxCorrect,
  Value<bool> sfxWrong,
  Value<bool> sfxTap,
  Value<bool> sfxStreak,
  Value<bool> sfxBadge,
  Value<bool> sfxRoundEnd,
  Value<int> sfxVolume,
  Value<String> backgroundSound,
  Value<int> backgroundVolume,
  Value<bool?> readAloud,
  Value<bool> haptics,
  Value<bool> instrumentFree,
  Value<bool> highContrast,
});

final class $ProfilesReferences
    extends BaseReferences<_$UserDatabase, Profiles, ProfileRow> {
  $ProfilesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<ProfileSettings, List<ProfileSettingsRow>>
  _profileSettingsRefsTable(_$UserDatabase db) => MultiTypedResultKey.fromTable(
    db.profileSettings,
    aliasName: 'profiles__id__profile_settings__profile_id',
  );

  $ProfileSettingsProcessedTableManager get profileSettingsRefs {
    final manager = $ProfileSettingsTableManager(
      $_db,
      $_db.profileSettings,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _profileSettingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Rounds, List<RoundRow>> _roundsRefsTable(
    _$UserDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.rounds,
    aliasName: 'profiles__id__rounds__profile_id',
  );

  $RoundsProcessedTableManager get roundsRefs {
    final manager = $RoundsTableManager(
      $_db,
      $_db.rounds,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_roundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Outbox, List<OutboxRow>> _outboxRefsTable(
    _$UserDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.outbox,
    aliasName: 'profiles__id__outbox__profile_id',
  );

  $OutboxProcessedTableManager get outboxRefs {
    final manager = $OutboxTableManager(
      $_db,
      $_db.outbox,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outboxRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Badges, List<BadgeRow>> _badgesRefsTable(
    _$UserDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.badges,
    aliasName: 'profiles__id__badges__profile_id',
  );

  $BadgesProcessedTableManager get badgesRefs {
    final manager = $BadgesTableManager(
      $_db,
      $_db.badges,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_badgesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ProfilesFilterComposer extends Composer<_$UserDatabase, Profiles> {
  $ProfilesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarId => $composableBuilder(
    column: $table.avatarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get camAppearance => $composableBuilder(
    column: $table.camAppearance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reduceTransparency => $composableBuilder(
    column: $table.reduceTransparency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get textScale => $composableBuilder(
    column: $table.textScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get soundMuted => $composableBuilder(
    column: $table.soundMuted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sfxEnabled => $composableBuilder(
    column: $table.sfxEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sfxCorrect => $composableBuilder(
    column: $table.sfxCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sfxWrong => $composableBuilder(
    column: $table.sfxWrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sfxTap => $composableBuilder(
    column: $table.sfxTap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sfxStreak => $composableBuilder(
    column: $table.sfxStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sfxBadge => $composableBuilder(
    column: $table.sfxBadge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sfxRoundEnd => $composableBuilder(
    column: $table.sfxRoundEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sfxVolume => $composableBuilder(
    column: $table.sfxVolume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backgroundSound => $composableBuilder(
    column: $table.backgroundSound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get backgroundVolume => $composableBuilder(
    column: $table.backgroundVolume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get readAloud => $composableBuilder(
    column: $table.readAloud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get haptics => $composableBuilder(
    column: $table.haptics,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get instrumentFree => $composableBuilder(
    column: $table.instrumentFree,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> profileSettingsRefs(
    Expression<bool> Function($ProfileSettingsFilterComposer f) f,
  ) {
    final $ProfileSettingsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profileSettings,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfileSettingsFilterComposer(
            $db: $db,
            $table: $db.profileSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> roundsRefs(
    Expression<bool> Function($RoundsFilterComposer f) f,
  ) {
    final $RoundsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoundsFilterComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outboxRefs(
    Expression<bool> Function($OutboxFilterComposer f) f,
  ) {
    final $OutboxFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outbox,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutboxFilterComposer(
            $db: $db,
            $table: $db.outbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> badgesRefs(
    Expression<bool> Function($BadgesFilterComposer f) f,
  ) {
    final $BadgesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.badges,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BadgesFilterComposer(
            $db: $db,
            $table: $db.badges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProfilesOrderingComposer extends Composer<_$UserDatabase, Profiles> {
  $ProfilesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarId => $composableBuilder(
    column: $table.avatarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get camAppearance => $composableBuilder(
    column: $table.camAppearance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reduceTransparency => $composableBuilder(
    column: $table.reduceTransparency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get textScale => $composableBuilder(
    column: $table.textScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get soundMuted => $composableBuilder(
    column: $table.soundMuted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sfxEnabled => $composableBuilder(
    column: $table.sfxEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sfxCorrect => $composableBuilder(
    column: $table.sfxCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sfxWrong => $composableBuilder(
    column: $table.sfxWrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sfxTap => $composableBuilder(
    column: $table.sfxTap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sfxStreak => $composableBuilder(
    column: $table.sfxStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sfxBadge => $composableBuilder(
    column: $table.sfxBadge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sfxRoundEnd => $composableBuilder(
    column: $table.sfxRoundEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sfxVolume => $composableBuilder(
    column: $table.sfxVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backgroundSound => $composableBuilder(
    column: $table.backgroundSound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get backgroundVolume => $composableBuilder(
    column: $table.backgroundVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get readAloud => $composableBuilder(
    column: $table.readAloud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get haptics => $composableBuilder(
    column: $table.haptics,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get instrumentFree => $composableBuilder(
    column: $table.instrumentFree,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ProfilesAnnotationComposer extends Composer<_$UserDatabase, Profiles> {
  $ProfilesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get avatarId =>
      $composableBuilder(column: $table.avatarId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get camAppearance => $composableBuilder(
    column: $table.camAppearance,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reduceTransparency => $composableBuilder(
    column: $table.reduceTransparency,
    builder: (column) => column,
  );

  GeneratedColumn<double> get textScale =>
      $composableBuilder(column: $table.textScale, builder: (column) => column);

  GeneratedColumn<bool> get soundMuted => $composableBuilder(
    column: $table.soundMuted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sfxEnabled => $composableBuilder(
    column: $table.sfxEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sfxCorrect => $composableBuilder(
    column: $table.sfxCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sfxWrong =>
      $composableBuilder(column: $table.sfxWrong, builder: (column) => column);

  GeneratedColumn<bool> get sfxTap =>
      $composableBuilder(column: $table.sfxTap, builder: (column) => column);

  GeneratedColumn<bool> get sfxStreak =>
      $composableBuilder(column: $table.sfxStreak, builder: (column) => column);

  GeneratedColumn<bool> get sfxBadge =>
      $composableBuilder(column: $table.sfxBadge, builder: (column) => column);

  GeneratedColumn<bool> get sfxRoundEnd => $composableBuilder(
    column: $table.sfxRoundEnd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sfxVolume =>
      $composableBuilder(column: $table.sfxVolume, builder: (column) => column);

  GeneratedColumn<String> get backgroundSound => $composableBuilder(
    column: $table.backgroundSound,
    builder: (column) => column,
  );

  GeneratedColumn<int> get backgroundVolume => $composableBuilder(
    column: $table.backgroundVolume,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get readAloud =>
      $composableBuilder(column: $table.readAloud, builder: (column) => column);

  GeneratedColumn<bool> get haptics =>
      $composableBuilder(column: $table.haptics, builder: (column) => column);

  GeneratedColumn<bool> get instrumentFree => $composableBuilder(
    column: $table.instrumentFree,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => column,
  );

  Expression<T> profileSettingsRefs<T extends Object>(
    Expression<T> Function($ProfileSettingsAnnotationComposer a) f,
  ) {
    final $ProfileSettingsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profileSettings,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfileSettingsAnnotationComposer(
            $db: $db,
            $table: $db.profileSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> roundsRefs<T extends Object>(
    Expression<T> Function($RoundsAnnotationComposer a) f,
  ) {
    final $RoundsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoundsAnnotationComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outboxRefs<T extends Object>(
    Expression<T> Function($OutboxAnnotationComposer a) f,
  ) {
    final $OutboxAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outbox,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutboxAnnotationComposer(
            $db: $db,
            $table: $db.outbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> badgesRefs<T extends Object>(
    Expression<T> Function($BadgesAnnotationComposer a) f,
  ) {
    final $BadgesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.badges,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BadgesAnnotationComposer(
            $db: $db,
            $table: $db.badges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProfilesTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          Profiles,
          ProfileRow,
          $ProfilesFilterComposer,
          $ProfilesOrderingComposer,
          $ProfilesAnnotationComposer,
          $ProfilesCreateCompanionBuilder,
          $ProfilesUpdateCompanionBuilder,
          (ProfileRow, $ProfilesReferences),
          ProfileRow,
          PrefetchHooks Function({
            bool profileSettingsRefs,
            bool roundsRefs,
            bool outboxRefs,
            bool badgesRefs,
          })
        > {
  $ProfilesTableManager(_$UserDatabase db, Profiles table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ProfilesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ProfilesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ProfilesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> age = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> avatarId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> lastUsedAt = const Value.absent(),
                Value<String> camAppearance = const Value.absent(),
                Value<bool> reduceMotion = const Value.absent(),
                Value<bool> reduceTransparency = const Value.absent(),
                Value<double> textScale = const Value.absent(),
                Value<bool> soundMuted = const Value.absent(),
                Value<bool> sfxEnabled = const Value.absent(),
                Value<bool> sfxCorrect = const Value.absent(),
                Value<bool> sfxWrong = const Value.absent(),
                Value<bool> sfxTap = const Value.absent(),
                Value<bool> sfxStreak = const Value.absent(),
                Value<bool> sfxBadge = const Value.absent(),
                Value<bool> sfxRoundEnd = const Value.absent(),
                Value<int> sfxVolume = const Value.absent(),
                Value<String> backgroundSound = const Value.absent(),
                Value<int> backgroundVolume = const Value.absent(),
                Value<bool?> readAloud = const Value.absent(),
                Value<bool> haptics = const Value.absent(),
                Value<bool> instrumentFree = const Value.absent(),
                Value<bool> highContrast = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                name: name,
                age: age,
                level: level,
                themeMode: themeMode,
                avatarId: avatarId,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
                camAppearance: camAppearance,
                reduceMotion: reduceMotion,
                reduceTransparency: reduceTransparency,
                textScale: textScale,
                soundMuted: soundMuted,
                sfxEnabled: sfxEnabled,
                sfxCorrect: sfxCorrect,
                sfxWrong: sfxWrong,
                sfxTap: sfxTap,
                sfxStreak: sfxStreak,
                sfxBadge: sfxBadge,
                sfxRoundEnd: sfxRoundEnd,
                sfxVolume: sfxVolume,
                backgroundSound: backgroundSound,
                backgroundVolume: backgroundVolume,
                readAloud: readAloud,
                haptics: haptics,
                instrumentFree: instrumentFree,
                highContrast: highContrast,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int age,
                required String level,
                required String themeMode,
                required String avatarId,
                required int createdAt,
                required int lastUsedAt,
                Value<String> camAppearance = const Value.absent(),
                Value<bool> reduceMotion = const Value.absent(),
                Value<bool> reduceTransparency = const Value.absent(),
                Value<double> textScale = const Value.absent(),
                Value<bool> soundMuted = const Value.absent(),
                Value<bool> sfxEnabled = const Value.absent(),
                Value<bool> sfxCorrect = const Value.absent(),
                Value<bool> sfxWrong = const Value.absent(),
                Value<bool> sfxTap = const Value.absent(),
                Value<bool> sfxStreak = const Value.absent(),
                Value<bool> sfxBadge = const Value.absent(),
                Value<bool> sfxRoundEnd = const Value.absent(),
                Value<int> sfxVolume = const Value.absent(),
                Value<String> backgroundSound = const Value.absent(),
                Value<int> backgroundVolume = const Value.absent(),
                Value<bool?> readAloud = const Value.absent(),
                Value<bool> haptics = const Value.absent(),
                Value<bool> instrumentFree = const Value.absent(),
                Value<bool> highContrast = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                name: name,
                age: age,
                level: level,
                themeMode: themeMode,
                avatarId: avatarId,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
                camAppearance: camAppearance,
                reduceMotion: reduceMotion,
                reduceTransparency: reduceTransparency,
                textScale: textScale,
                soundMuted: soundMuted,
                sfxEnabled: sfxEnabled,
                sfxCorrect: sfxCorrect,
                sfxWrong: sfxWrong,
                sfxTap: sfxTap,
                sfxStreak: sfxStreak,
                sfxBadge: sfxBadge,
                sfxRoundEnd: sfxRoundEnd,
                sfxVolume: sfxVolume,
                backgroundSound: backgroundSound,
                backgroundVolume: backgroundVolume,
                readAloud: readAloud,
                haptics: haptics,
                instrumentFree: instrumentFree,
                highContrast: highContrast,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Profiles, ProfileRow>(table),
                  $ProfilesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileSettingsRefs = false,
                roundsRefs = false,
                outboxRefs = false,
                badgesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (profileSettingsRefs) db.profileSettings,
                    if (roundsRefs) db.rounds,
                    if (outboxRefs) db.outbox,
                    if (badgesRefs) db.badges,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (profileSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          Profiles,
                          ProfileSettingsRow,
                          ProfileSettings
                        >(
                          currentTable: table,
                          referencedTable: $ProfilesReferences
                              ._profileSettingsRefsTable(db),
                          managerFromTypedResult: (p0) => $ProfilesReferences(
                            db,
                            table,
                            p0,
                          ).profileSettingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (roundsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          Profiles,
                          RoundRow,
                          Rounds
                        >(
                          currentTable: table,
                          referencedTable: $ProfilesReferences._roundsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $ProfilesReferences(db, table, p0).roundsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (outboxRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          Profiles,
                          OutboxRow,
                          Outbox
                        >(
                          currentTable: table,
                          referencedTable: $ProfilesReferences._outboxRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $ProfilesReferences(db, table, p0).outboxRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (badgesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          Profiles,
                          BadgeRow,
                          Badges
                        >(
                          currentTable: table,
                          referencedTable: $ProfilesReferences._badgesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $ProfilesReferences(db, table, p0).badgesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $ProfilesProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      Profiles,
      ProfileRow,
      $ProfilesFilterComposer,
      $ProfilesOrderingComposer,
      $ProfilesAnnotationComposer,
      $ProfilesCreateCompanionBuilder,
      $ProfilesUpdateCompanionBuilder,
      (ProfileRow, $ProfilesReferences),
      ProfileRow,
      PrefetchHooks Function({
        bool profileSettingsRefs,
        bool roundsRefs,
        bool outboxRefs,
        bool badgesRefs,
      })
    >;
typedef $ProfileSettingsCreateCompanionBuilder =
    ProfileSettingsCompanion Function({
      Value<int> profileId,
      required bool mixed,
      required String topicIdsJson,
      required String difficulty,
      required int count,
      required String mode,
      required bool penalty,
      required bool remember,
    });
typedef $ProfileSettingsUpdateCompanionBuilder =
    ProfileSettingsCompanion Function({
      Value<int> profileId,
      Value<bool> mixed,
      Value<String> topicIdsJson,
      Value<String> difficulty,
      Value<int> count,
      Value<String> mode,
      Value<bool> penalty,
      Value<bool> remember,
    });

final class $ProfileSettingsReferences
    extends
        BaseReferences<_$UserDatabase, ProfileSettings, ProfileSettingsRow> {
  $ProfileSettingsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Profiles _profileIdTable(_$UserDatabase db) =>
      db.profiles.createAlias('profile_settings__profile_id__profiles__id');

  $ProfilesProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $ProfilesTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ProfileSettingsFilterComposer
    extends Composer<_$UserDatabase, ProfileSettings> {
  $ProfileSettingsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get mixed => $composableBuilder(
    column: $table.mixed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicIdsJson => $composableBuilder(
    column: $table.topicIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get penalty => $composableBuilder(
    column: $table.penalty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remember => $composableBuilder(
    column: $table.remember,
    builder: (column) => ColumnFilters(column),
  );

  $ProfilesFilterComposer get profileId {
    final $ProfilesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProfileSettingsOrderingComposer
    extends Composer<_$UserDatabase, ProfileSettings> {
  $ProfileSettingsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get mixed => $composableBuilder(
    column: $table.mixed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicIdsJson => $composableBuilder(
    column: $table.topicIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get penalty => $composableBuilder(
    column: $table.penalty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remember => $composableBuilder(
    column: $table.remember,
    builder: (column) => ColumnOrderings(column),
  );

  $ProfilesOrderingComposer get profileId {
    final $ProfilesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProfileSettingsAnnotationComposer
    extends Composer<_$UserDatabase, ProfileSettings> {
  $ProfileSettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get mixed =>
      $composableBuilder(column: $table.mixed, builder: (column) => column);

  GeneratedColumn<String> get topicIdsJson => $composableBuilder(
    column: $table.topicIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<bool> get penalty =>
      $composableBuilder(column: $table.penalty, builder: (column) => column);

  GeneratedColumn<bool> get remember =>
      $composableBuilder(column: $table.remember, builder: (column) => column);

  $ProfilesAnnotationComposer get profileId {
    final $ProfilesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProfileSettingsTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          ProfileSettings,
          ProfileSettingsRow,
          $ProfileSettingsFilterComposer,
          $ProfileSettingsOrderingComposer,
          $ProfileSettingsAnnotationComposer,
          $ProfileSettingsCreateCompanionBuilder,
          $ProfileSettingsUpdateCompanionBuilder,
          (ProfileSettingsRow, $ProfileSettingsReferences),
          ProfileSettingsRow,
          PrefetchHooks Function({bool profileId})
        > {
  $ProfileSettingsTableManager(_$UserDatabase db, ProfileSettings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ProfileSettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ProfileSettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ProfileSettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<bool> mixed = const Value.absent(),
                Value<String> topicIdsJson = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<bool> penalty = const Value.absent(),
                Value<bool> remember = const Value.absent(),
              }) => ProfileSettingsCompanion(
                profileId: profileId,
                mixed: mixed,
                topicIdsJson: topicIdsJson,
                difficulty: difficulty,
                count: count,
                mode: mode,
                penalty: penalty,
                remember: remember,
              ),
          createCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                required bool mixed,
                required String topicIdsJson,
                required String difficulty,
                required int count,
                required String mode,
                required bool penalty,
                required bool remember,
              }) => ProfileSettingsCompanion.insert(
                profileId: profileId,
                mixed: mixed,
                topicIdsJson: topicIdsJson,
                difficulty: difficulty,
                count: count,
                mode: mode,
                penalty: penalty,
                remember: remember,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ProfileSettings, ProfileSettingsRow>(table),
                  $ProfileSettingsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $ProfileSettingsReferences
                            ._profileIdTable(db),
                        referencedColumn: $ProfileSettingsReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $ProfileSettingsProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      ProfileSettings,
      ProfileSettingsRow,
      $ProfileSettingsFilterComposer,
      $ProfileSettingsOrderingComposer,
      $ProfileSettingsAnnotationComposer,
      $ProfileSettingsCreateCompanionBuilder,
      $ProfileSettingsUpdateCompanionBuilder,
      (ProfileSettingsRow, $ProfileSettingsReferences),
      ProfileSettingsRow,
      PrefetchHooks Function({bool profileId})
    >;
typedef $RoundsCreateCompanionBuilder = RoundsCompanion Function({
  required String runId,
  required int profileId,
  required String configJson,
  required String source,
  required String mode,
  required String packVersion,
  required int startedAt,
  required int finishedAt,
  required bool paused,
  required int rawScore,
  required int streakBonus,
  required int score,
  required int barCapacity,
  required int correctCount,
  required int wrongCount,
  required int lateCount,
  required int bestStreak,
  Value<int?> medianCorrectMs,
  Value<int> scoringVersion,
  Value<int> penaltyPoints,
  Value<int?> averageResponseMs,
  Value<int?> guaranteePercent,
  Value<bool> penaltyEnabled,
  Value<int> streakStep,
  Value<int> streakCap,
  Value<bool> countsTowardScore,
  Value<bool> speedEligible,
  Value<String?> localDay,
  Value<int> rowid,
});
typedef $RoundsUpdateCompanionBuilder = RoundsCompanion Function({
  Value<String> runId,
  Value<int> profileId,
  Value<String> configJson,
  Value<String> source,
  Value<String> mode,
  Value<String> packVersion,
  Value<int> startedAt,
  Value<int> finishedAt,
  Value<bool> paused,
  Value<int> rawScore,
  Value<int> streakBonus,
  Value<int> score,
  Value<int> barCapacity,
  Value<int> correctCount,
  Value<int> wrongCount,
  Value<int> lateCount,
  Value<int> bestStreak,
  Value<int?> medianCorrectMs,
  Value<int> scoringVersion,
  Value<int> penaltyPoints,
  Value<int?> averageResponseMs,
  Value<int?> guaranteePercent,
  Value<bool> penaltyEnabled,
  Value<int> streakStep,
  Value<int> streakCap,
  Value<bool> countsTowardScore,
  Value<bool> speedEligible,
  Value<String?> localDay,
  Value<int> rowid,
});

final class $RoundsReferences
    extends BaseReferences<_$UserDatabase, Rounds, RoundRow> {
  $RoundsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Profiles _profileIdTable(_$UserDatabase db) =>
      db.profiles.createAlias('rounds__profile_id__profiles__id');

  $ProfilesProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $ProfilesTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<RoundAnswers, List<RoundAnswerRow>>
  _roundAnswersRefsTable(_$UserDatabase db) => MultiTypedResultKey.fromTable(
    db.roundAnswers,
    aliasName: 'rounds__run_id__round_answers__run_id',
  );

  $RoundAnswersProcessedTableManager get roundAnswersRefs {
    final manager = $RoundAnswersTableManager(
      $_db,
      $_db.roundAnswers,
    ).filter((f) => f.runId.runId.sqlEquals($_itemColumn<String>('run_id')!));

    final cache = $_typedResult.readTableOrNull(_roundAnswersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $RoundsFilterComposer extends Composer<_$UserDatabase, Rounds> {
  $RoundsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get runId => $composableBuilder(
    column: $table.runId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rawScore => $composableBuilder(
    column: $table.rawScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakBonus => $composableBuilder(
    column: $table.streakBonus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get barCapacity => $composableBuilder(
    column: $table.barCapacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lateCount => $composableBuilder(
    column: $table.lateCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get medianCorrectMs => $composableBuilder(
    column: $table.medianCorrectMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoringVersion => $composableBuilder(
    column: $table.scoringVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get penaltyPoints => $composableBuilder(
    column: $table.penaltyPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get averageResponseMs => $composableBuilder(
    column: $table.averageResponseMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get guaranteePercent => $composableBuilder(
    column: $table.guaranteePercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get penaltyEnabled => $composableBuilder(
    column: $table.penaltyEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakStep => $composableBuilder(
    column: $table.streakStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakCap => $composableBuilder(
    column: $table.streakCap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get countsTowardScore => $composableBuilder(
    column: $table.countsTowardScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get speedEligible => $composableBuilder(
    column: $table.speedEligible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDay => $composableBuilder(
    column: $table.localDay,
    builder: (column) => ColumnFilters(column),
  );

  $ProfilesFilterComposer get profileId {
    final $ProfilesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> roundAnswersRefs(
    Expression<bool> Function($RoundAnswersFilterComposer f) f,
  ) {
    final $RoundAnswersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.roundAnswers,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoundAnswersFilterComposer(
            $db: $db,
            $table: $db.roundAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $RoundsOrderingComposer extends Composer<_$UserDatabase, Rounds> {
  $RoundsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get runId => $composableBuilder(
    column: $table.runId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rawScore => $composableBuilder(
    column: $table.rawScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakBonus => $composableBuilder(
    column: $table.streakBonus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get barCapacity => $composableBuilder(
    column: $table.barCapacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lateCount => $composableBuilder(
    column: $table.lateCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get medianCorrectMs => $composableBuilder(
    column: $table.medianCorrectMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoringVersion => $composableBuilder(
    column: $table.scoringVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get penaltyPoints => $composableBuilder(
    column: $table.penaltyPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averageResponseMs => $composableBuilder(
    column: $table.averageResponseMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get guaranteePercent => $composableBuilder(
    column: $table.guaranteePercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get penaltyEnabled => $composableBuilder(
    column: $table.penaltyEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakStep => $composableBuilder(
    column: $table.streakStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakCap => $composableBuilder(
    column: $table.streakCap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get countsTowardScore => $composableBuilder(
    column: $table.countsTowardScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get speedEligible => $composableBuilder(
    column: $table.speedEligible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDay => $composableBuilder(
    column: $table.localDay,
    builder: (column) => ColumnOrderings(column),
  );

  $ProfilesOrderingComposer get profileId {
    final $ProfilesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RoundsAnnotationComposer extends Composer<_$UserDatabase, Rounds> {
  $RoundsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get runId =>
      $composableBuilder(column: $table.runId, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get paused =>
      $composableBuilder(column: $table.paused, builder: (column) => column);

  GeneratedColumn<int> get rawScore =>
      $composableBuilder(column: $table.rawScore, builder: (column) => column);

  GeneratedColumn<int> get streakBonus => $composableBuilder(
    column: $table.streakBonus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get barCapacity => $composableBuilder(
    column: $table.barCapacity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lateCount =>
      $composableBuilder(column: $table.lateCount, builder: (column) => column);

  GeneratedColumn<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get medianCorrectMs => $composableBuilder(
    column: $table.medianCorrectMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scoringVersion => $composableBuilder(
    column: $table.scoringVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get penaltyPoints => $composableBuilder(
    column: $table.penaltyPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get averageResponseMs => $composableBuilder(
    column: $table.averageResponseMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get guaranteePercent => $composableBuilder(
    column: $table.guaranteePercent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get penaltyEnabled => $composableBuilder(
    column: $table.penaltyEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakStep => $composableBuilder(
    column: $table.streakStep,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakCap =>
      $composableBuilder(column: $table.streakCap, builder: (column) => column);

  GeneratedColumn<bool> get countsTowardScore => $composableBuilder(
    column: $table.countsTowardScore,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get speedEligible => $composableBuilder(
    column: $table.speedEligible,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDay =>
      $composableBuilder(column: $table.localDay, builder: (column) => column);

  $ProfilesAnnotationComposer get profileId {
    final $ProfilesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> roundAnswersRefs<T extends Object>(
    Expression<T> Function($RoundAnswersAnnotationComposer a) f,
  ) {
    final $RoundAnswersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.roundAnswers,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoundAnswersAnnotationComposer(
            $db: $db,
            $table: $db.roundAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $RoundsTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          Rounds,
          RoundRow,
          $RoundsFilterComposer,
          $RoundsOrderingComposer,
          $RoundsAnnotationComposer,
          $RoundsCreateCompanionBuilder,
          $RoundsUpdateCompanionBuilder,
          (RoundRow, $RoundsReferences),
          RoundRow,
          PrefetchHooks Function({bool profileId, bool roundAnswersRefs})
        > {
  $RoundsTableManager(_$UserDatabase db, Rounds table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RoundsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RoundsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RoundsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> runId = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> packVersion = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int> finishedAt = const Value.absent(),
                Value<bool> paused = const Value.absent(),
                Value<int> rawScore = const Value.absent(),
                Value<int> streakBonus = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> barCapacity = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> wrongCount = const Value.absent(),
                Value<int> lateCount = const Value.absent(),
                Value<int> bestStreak = const Value.absent(),
                Value<int?> medianCorrectMs = const Value.absent(),
                Value<int> scoringVersion = const Value.absent(),
                Value<int> penaltyPoints = const Value.absent(),
                Value<int?> averageResponseMs = const Value.absent(),
                Value<int?> guaranteePercent = const Value.absent(),
                Value<bool> penaltyEnabled = const Value.absent(),
                Value<int> streakStep = const Value.absent(),
                Value<int> streakCap = const Value.absent(),
                Value<bool> countsTowardScore = const Value.absent(),
                Value<bool> speedEligible = const Value.absent(),
                Value<String?> localDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoundsCompanion(
                runId: runId,
                profileId: profileId,
                configJson: configJson,
                source: source,
                mode: mode,
                packVersion: packVersion,
                startedAt: startedAt,
                finishedAt: finishedAt,
                paused: paused,
                rawScore: rawScore,
                streakBonus: streakBonus,
                score: score,
                barCapacity: barCapacity,
                correctCount: correctCount,
                wrongCount: wrongCount,
                lateCount: lateCount,
                bestStreak: bestStreak,
                medianCorrectMs: medianCorrectMs,
                scoringVersion: scoringVersion,
                penaltyPoints: penaltyPoints,
                averageResponseMs: averageResponseMs,
                guaranteePercent: guaranteePercent,
                penaltyEnabled: penaltyEnabled,
                streakStep: streakStep,
                streakCap: streakCap,
                countsTowardScore: countsTowardScore,
                speedEligible: speedEligible,
                localDay: localDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String runId,
                required int profileId,
                required String configJson,
                required String source,
                required String mode,
                required String packVersion,
                required int startedAt,
                required int finishedAt,
                required bool paused,
                required int rawScore,
                required int streakBonus,
                required int score,
                required int barCapacity,
                required int correctCount,
                required int wrongCount,
                required int lateCount,
                required int bestStreak,
                Value<int?> medianCorrectMs = const Value.absent(),
                Value<int> scoringVersion = const Value.absent(),
                Value<int> penaltyPoints = const Value.absent(),
                Value<int?> averageResponseMs = const Value.absent(),
                Value<int?> guaranteePercent = const Value.absent(),
                Value<bool> penaltyEnabled = const Value.absent(),
                Value<int> streakStep = const Value.absent(),
                Value<int> streakCap = const Value.absent(),
                Value<bool> countsTowardScore = const Value.absent(),
                Value<bool> speedEligible = const Value.absent(),
                Value<String?> localDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoundsCompanion.insert(
                runId: runId,
                profileId: profileId,
                configJson: configJson,
                source: source,
                mode: mode,
                packVersion: packVersion,
                startedAt: startedAt,
                finishedAt: finishedAt,
                paused: paused,
                rawScore: rawScore,
                streakBonus: streakBonus,
                score: score,
                barCapacity: barCapacity,
                correctCount: correctCount,
                wrongCount: wrongCount,
                lateCount: lateCount,
                bestStreak: bestStreak,
                medianCorrectMs: medianCorrectMs,
                scoringVersion: scoringVersion,
                penaltyPoints: penaltyPoints,
                averageResponseMs: averageResponseMs,
                guaranteePercent: guaranteePercent,
                penaltyEnabled: penaltyEnabled,
                streakStep: streakStep,
                streakCap: streakCap,
                countsTowardScore: countsTowardScore,
                speedEligible: speedEligible,
                localDay: localDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Rounds, RoundRow>(table),
                  $RoundsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, roundAnswersRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (roundAnswersRefs) db.roundAnswers,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $RoundsReferences._profileIdTable(
                              db,
                            ),
                            referencedColumn: $RoundsReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (roundAnswersRefs)
                        await $_getPrefetchedDataByColumns<
                          RoundRow,
                          Rounds,
                          RoundAnswerRow,
                          RoundAnswers
                        >(
                          currentTable: table,
                          referencedTable: $RoundsReferences
                              ._roundAnswersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $RoundsReferences(db, table, p0).roundAnswersRefs,
                          currentColumn: 'run_id',
                          referencedColumn: 'run_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $RoundsProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      Rounds,
      RoundRow,
      $RoundsFilterComposer,
      $RoundsOrderingComposer,
      $RoundsAnnotationComposer,
      $RoundsCreateCompanionBuilder,
      $RoundsUpdateCompanionBuilder,
      (RoundRow, $RoundsReferences),
      RoundRow,
      PrefetchHooks Function({bool profileId, bool roundAnswersRefs})
    >;
typedef $RoundAnswersCreateCompanionBuilder = RoundAnswersCompanion Function({
  required String runId,
  required int idx,
  required String questionId,
  Value<int?> choice,
  required bool correct,
  required int readingMs,
  required int answerMs,
  required int points,
  required int bonus,
  Value<String?> topicId,
  Value<String?> difficulty,
  Value<int> answeredAt,
  Value<int> rowid,
});
typedef $RoundAnswersUpdateCompanionBuilder = RoundAnswersCompanion Function({
  Value<String> runId,
  Value<int> idx,
  Value<String> questionId,
  Value<int?> choice,
  Value<bool> correct,
  Value<int> readingMs,
  Value<int> answerMs,
  Value<int> points,
  Value<int> bonus,
  Value<String?> topicId,
  Value<String?> difficulty,
  Value<int> answeredAt,
  Value<int> rowid,
});

final class $RoundAnswersReferences
    extends BaseReferences<_$UserDatabase, RoundAnswers, RoundAnswerRow> {
  $RoundAnswersReferences(super.$_db, super.$_table, super.$_typedResult);

  static Rounds _runIdTable(_$UserDatabase db) =>
      db.rounds.createAlias('round_answers__run_id__rounds__run_id');

  $RoundsProcessedTableManager get runId {
    final $_column = $_itemColumn<String>('run_id')!;

    final manager = $RoundsTableManager(
      $_db,
      $_db.rounds,
    ).filter((f) => f.runId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_runIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $RoundAnswersFilterComposer
    extends Composer<_$UserDatabase, RoundAnswers> {
  $RoundAnswersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get choice => $composableBuilder(
    column: $table.choice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readingMs => $composableBuilder(
    column: $table.readingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answerMs => $composableBuilder(
    column: $table.answerMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bonus => $composableBuilder(
    column: $table.bonus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  $RoundsFilterComposer get runId {
    final $RoundsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoundsFilterComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RoundAnswersOrderingComposer
    extends Composer<_$UserDatabase, RoundAnswers> {
  $RoundAnswersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get choice => $composableBuilder(
    column: $table.choice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readingMs => $composableBuilder(
    column: $table.readingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answerMs => $composableBuilder(
    column: $table.answerMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bonus => $composableBuilder(
    column: $table.bonus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $RoundsOrderingComposer get runId {
    final $RoundsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoundsOrderingComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RoundAnswersAnnotationComposer
    extends Composer<_$UserDatabase, RoundAnswers> {
  $RoundAnswersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get idx =>
      $composableBuilder(column: $table.idx, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get choice =>
      $composableBuilder(column: $table.choice, builder: (column) => column);

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get readingMs =>
      $composableBuilder(column: $table.readingMs, builder: (column) => column);

  GeneratedColumn<int> get answerMs =>
      $composableBuilder(column: $table.answerMs, builder: (column) => column);

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<int> get bonus =>
      $composableBuilder(column: $table.bonus, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  $RoundsAnnotationComposer get runId {
    final $RoundsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoundsAnnotationComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RoundAnswersTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          RoundAnswers,
          RoundAnswerRow,
          $RoundAnswersFilterComposer,
          $RoundAnswersOrderingComposer,
          $RoundAnswersAnnotationComposer,
          $RoundAnswersCreateCompanionBuilder,
          $RoundAnswersUpdateCompanionBuilder,
          (RoundAnswerRow, $RoundAnswersReferences),
          RoundAnswerRow,
          PrefetchHooks Function({bool runId})
        > {
  $RoundAnswersTableManager(_$UserDatabase db, RoundAnswers table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RoundAnswersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RoundAnswersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RoundAnswersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> runId = const Value.absent(),
                Value<int> idx = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<int?> choice = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<int> readingMs = const Value.absent(),
                Value<int> answerMs = const Value.absent(),
                Value<int> points = const Value.absent(),
                Value<int> bonus = const Value.absent(),
                Value<String?> topicId = const Value.absent(),
                Value<String?> difficulty = const Value.absent(),
                Value<int> answeredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoundAnswersCompanion(
                runId: runId,
                idx: idx,
                questionId: questionId,
                choice: choice,
                correct: correct,
                readingMs: readingMs,
                answerMs: answerMs,
                points: points,
                bonus: bonus,
                topicId: topicId,
                difficulty: difficulty,
                answeredAt: answeredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String runId,
                required int idx,
                required String questionId,
                Value<int?> choice = const Value.absent(),
                required bool correct,
                required int readingMs,
                required int answerMs,
                required int points,
                required int bonus,
                Value<String?> topicId = const Value.absent(),
                Value<String?> difficulty = const Value.absent(),
                Value<int> answeredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoundAnswersCompanion.insert(
                runId: runId,
                idx: idx,
                questionId: questionId,
                choice: choice,
                correct: correct,
                readingMs: readingMs,
                answerMs: answerMs,
                points: points,
                bonus: bonus,
                topicId: topicId,
                difficulty: difficulty,
                answeredAt: answeredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<RoundAnswers, RoundAnswerRow>(table),
                  $RoundAnswersReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({runId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (runId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.runId,
                        referencedTable: $RoundAnswersReferences._runIdTable(
                          db,
                        ),
                        referencedColumn: $RoundAnswersReferences
                            ._runIdTable(db)
                            .runId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $RoundAnswersProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      RoundAnswers,
      RoundAnswerRow,
      $RoundAnswersFilterComposer,
      $RoundAnswersOrderingComposer,
      $RoundAnswersAnnotationComposer,
      $RoundAnswersCreateCompanionBuilder,
      $RoundAnswersUpdateCompanionBuilder,
      (RoundAnswerRow, $RoundAnswersReferences),
      RoundAnswerRow,
      PrefetchHooks Function({bool runId})
    >;
typedef $OutboxCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  required int profileId,
  required String kind,
  required String payloadJson,
  required int createdAt,
  Value<int?> sentAt,
});
typedef $OutboxUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  Value<int> profileId,
  Value<String> kind,
  Value<String> payloadJson,
  Value<int> createdAt,
  Value<int?> sentAt,
});

final class $OutboxReferences
    extends BaseReferences<_$UserDatabase, Outbox, OutboxRow> {
  $OutboxReferences(super.$_db, super.$_table, super.$_typedResult);

  static Profiles _profileIdTable(_$UserDatabase db) =>
      db.profiles.createAlias('outbox__profile_id__profiles__id');

  $ProfilesProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $ProfilesTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $OutboxFilterComposer extends Composer<_$UserDatabase, Outbox> {
  $OutboxFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  $ProfilesFilterComposer get profileId {
    final $ProfilesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OutboxOrderingComposer extends Composer<_$UserDatabase, Outbox> {
  $OutboxOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  $ProfilesOrderingComposer get profileId {
    final $ProfilesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OutboxAnnotationComposer extends Composer<_$UserDatabase, Outbox> {
  $OutboxAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  $ProfilesAnnotationComposer get profileId {
    final $ProfilesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OutboxTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          Outbox,
          OutboxRow,
          $OutboxFilterComposer,
          $OutboxOrderingComposer,
          $OutboxAnnotationComposer,
          $OutboxCreateCompanionBuilder,
          $OutboxUpdateCompanionBuilder,
          (OutboxRow, $OutboxReferences),
          OutboxRow,
          PrefetchHooks Function({bool profileId})
        > {
  $OutboxTableManager(_$UserDatabase db, Outbox table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OutboxFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OutboxOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OutboxAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> sentAt = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                profileId: profileId,
                kind: kind,
                payloadJson: payloadJson,
                createdAt: createdAt,
                sentAt: sentAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int profileId,
                required String kind,
                required String payloadJson,
                required int createdAt,
                Value<int?> sentAt = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                profileId: profileId,
                kind: kind,
                payloadJson: payloadJson,
                createdAt: createdAt,
                sentAt: sentAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Outbox, OutboxRow>(table),
                  $OutboxReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $OutboxReferences._profileIdTable(db),
                        referencedColumn: $OutboxReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $OutboxProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      Outbox,
      OutboxRow,
      $OutboxFilterComposer,
      $OutboxOrderingComposer,
      $OutboxAnnotationComposer,
      $OutboxCreateCompanionBuilder,
      $OutboxUpdateCompanionBuilder,
      (OutboxRow, $OutboxReferences),
      OutboxRow,
      PrefetchHooks Function({bool profileId})
    >;
typedef $BadgesCreateCompanionBuilder = BadgesCompanion Function({
  required int profileId,
  required String badgeId,
  required int earnedAt,
  Value<String> runId,
  Value<String> detail,
  Value<int> rowid,
});
typedef $BadgesUpdateCompanionBuilder = BadgesCompanion Function({
  Value<int> profileId,
  Value<String> badgeId,
  Value<int> earnedAt,
  Value<String> runId,
  Value<String> detail,
  Value<int> rowid,
});

final class $BadgesReferences
    extends BaseReferences<_$UserDatabase, Badges, BadgeRow> {
  $BadgesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Profiles _profileIdTable(_$UserDatabase db) =>
      db.profiles.createAlias('badges__profile_id__profiles__id');

  $ProfilesProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $ProfilesTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $BadgesFilterComposer extends Composer<_$UserDatabase, Badges> {
  $BadgesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get badgeId => $composableBuilder(
    column: $table.badgeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get earnedAt => $composableBuilder(
    column: $table.earnedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get runId => $composableBuilder(
    column: $table.runId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  $ProfilesFilterComposer get profileId {
    final $ProfilesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BadgesOrderingComposer extends Composer<_$UserDatabase, Badges> {
  $BadgesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get badgeId => $composableBuilder(
    column: $table.badgeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get earnedAt => $composableBuilder(
    column: $table.earnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get runId => $composableBuilder(
    column: $table.runId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  $ProfilesOrderingComposer get profileId {
    final $ProfilesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BadgesAnnotationComposer extends Composer<_$UserDatabase, Badges> {
  $BadgesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get badgeId =>
      $composableBuilder(column: $table.badgeId, builder: (column) => column);

  GeneratedColumn<int> get earnedAt =>
      $composableBuilder(column: $table.earnedAt, builder: (column) => column);

  GeneratedColumn<String> get runId =>
      $composableBuilder(column: $table.runId, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  $ProfilesAnnotationComposer get profileId {
    final $ProfilesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BadgesTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          Badges,
          BadgeRow,
          $BadgesFilterComposer,
          $BadgesOrderingComposer,
          $BadgesAnnotationComposer,
          $BadgesCreateCompanionBuilder,
          $BadgesUpdateCompanionBuilder,
          (BadgeRow, $BadgesReferences),
          BadgeRow,
          PrefetchHooks Function({bool profileId})
        > {
  $BadgesTableManager(_$UserDatabase db, Badges table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BadgesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BadgesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BadgesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<String> badgeId = const Value.absent(),
                Value<int> earnedAt = const Value.absent(),
                Value<String> runId = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BadgesCompanion(
                profileId: profileId,
                badgeId: badgeId,
                earnedAt: earnedAt,
                runId: runId,
                detail: detail,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int profileId,
                required String badgeId,
                required int earnedAt,
                Value<String> runId = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BadgesCompanion.insert(
                profileId: profileId,
                badgeId: badgeId,
                earnedAt: earnedAt,
                runId: runId,
                detail: detail,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Badges, BadgeRow>(table),
                  $BadgesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $BadgesReferences._profileIdTable(db),
                        referencedColumn: $BadgesReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $BadgesProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      Badges,
      BadgeRow,
      $BadgesFilterComposer,
      $BadgesOrderingComposer,
      $BadgesAnnotationComposer,
      $BadgesCreateCompanionBuilder,
      $BadgesUpdateCompanionBuilder,
      (BadgeRow, $BadgesReferences),
      BadgeRow,
      PrefetchHooks Function({bool profileId})
    >;
typedef $AppMetaCreateCompanionBuilder = AppMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $AppMetaUpdateCompanionBuilder = AppMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $AppMetaFilterComposer extends Composer<_$UserDatabase, AppMeta> {
  $AppMetaFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $AppMetaOrderingComposer extends Composer<_$UserDatabase, AppMeta> {
  $AppMetaOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AppMetaAnnotationComposer extends Composer<_$UserDatabase, AppMeta> {
  $AppMetaAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $AppMetaTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          AppMeta,
          AppMetaRow,
          $AppMetaFilterComposer,
          $AppMetaOrderingComposer,
          $AppMetaAnnotationComposer,
          $AppMetaCreateCompanionBuilder,
          $AppMetaUpdateCompanionBuilder,
          (AppMetaRow, BaseReferences<_$UserDatabase, AppMeta, AppMetaRow>),
          AppMetaRow,
          PrefetchHooks Function()
        > {
  $AppMetaTableManager(_$UserDatabase db, AppMeta table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AppMetaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AppMetaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AppMetaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AppMeta, AppMetaRow>(table),
                  BaseReferences<_$UserDatabase, AppMeta, AppMetaRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AppMetaProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      AppMeta,
      AppMetaRow,
      $AppMetaFilterComposer,
      $AppMetaOrderingComposer,
      $AppMetaAnnotationComposer,
      $AppMetaCreateCompanionBuilder,
      $AppMetaUpdateCompanionBuilder,
      (AppMetaRow, BaseReferences<_$UserDatabase, AppMeta, AppMetaRow>),
      AppMetaRow,
      PrefetchHooks Function()
    >;

class $UserDatabaseManager {
  final _$UserDatabase _db;
  $UserDatabaseManager(this._db);
  $ProfilesTableManager get profiles =>
      $ProfilesTableManager(_db, _db.profiles);
  $ProfileSettingsTableManager get profileSettings =>
      $ProfileSettingsTableManager(_db, _db.profileSettings);
  $RoundsTableManager get rounds => $RoundsTableManager(_db, _db.rounds);
  $RoundAnswersTableManager get roundAnswers =>
      $RoundAnswersTableManager(_db, _db.roundAnswers);
  $OutboxTableManager get outbox => $OutboxTableManager(_db, _db.outbox);
  $BadgesTableManager get badges => $BadgesTableManager(_db, _db.badges);
  $AppMetaTableManager get appMeta => $AppMetaTableManager(_db, _db.appMeta);
}
