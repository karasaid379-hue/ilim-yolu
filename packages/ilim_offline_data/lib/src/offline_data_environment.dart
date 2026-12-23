/// Uygulamanın çevrimdışı veri ortamı.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';

import 'content/content_database.dart';
import 'content/drift_content_repository.dart';
import 'content/drift_question_repository.dart';
import 'pack/content_pack_installer.dart';
import 'pack/installed_content_pack_source.dart';
import 'user/a5_backfill.dart';
import 'user/drift_badge_repository.dart';
import 'user/drift_device_settings_repository.dart';
import 'user/drift_mistake_repository.dart';
import 'user/drift_outbox_reader.dart';
import 'user/drift_profile_repository.dart';
import 'user/drift_round_repository.dart';
import 'user/user_database.dart' show UserDatabase;
import 'user/user_db_health.dart';

/// Kullanıcı verisi dosyasının adı.
const String userDbFileName = 'user.db';

/// İki veritabanını ve depolarını bir arada tutar.
///
/// Paket kullanılamıyorsa içerik depoları şemalı, boş bir veritabanı üzerinde
/// çalışır; neden [contentPackState] ile öğrenilir. [reloadContent] paketi
/// yeniden kurmayı dener; kullanıcı verisine dokunmaz.
final class OfflineDataEnvironment {
  OfflineDataEnvironment._(
    this._contentDatabase,
    this._userDatabase,
    this._contentPackState,
    Clock clock, [
    this._installContent,
  ]) : profiles = DriftProfileRepository(_userDatabase, clock: clock),
       _rounds = DriftRoundRepository(_userDatabase, clock: clock),
       mistakes = DriftMistakeRepository(_userDatabase),
       badges = DriftBadgeRepository(_userDatabase),
       outbox = DriftOutboxReader(_userDatabase, clock: clock),
       deviceSettings = DriftDeviceSettingsRepository(_userDatabase) {
    _openContentRepositories();
    contentPacks = _CurrentContentPackSource(this);
  }

  /// Testler için bellek içi, boş ortam.
  factory OfflineDataEnvironment.inMemory({
    ContentPackState contentPackState = const ContentPackState.unavailable(
      ContentPackProblem.missing,
    ),
    Clock clock = const SystemClock(),
  }) => OfflineDataEnvironment._(
    _emptyContent(),
    UserDatabase(NativeDatabase.memory()),
    contentPackState,
    clock,
  );

  /// Paketi [contentDirectory] altına kurar, [userDirectory] altındaki
  /// kullanıcı verisini açar.
  ///
  /// [allowDev] false ise geliştirme paketi, [allowTrial] false ise deneme
  /// paketi kullanılmaz; [allowTrial] yalnız deneme derlemesinde `true`dur.
  ///
  /// Paket sorunları hata atmaz. Kullanıcı verisi açılamazsa
  /// [UserDataException] ya da SQLite hatası yükselir (bkz.
  /// [classifyUserDataError]); dosyaya dokunulmaz (silinmez, yeniden
  /// oluşturulmaz).
  static Future<OfflineDataEnvironment> open({
    required Directory contentDirectory,
    required Directory userDirectory,
    required PackAssetReader readAsset,
    required bool allowDev,
    bool allowTrial = false,
    Clock clock = const SystemClock(),
  }) async {
    Future<ContentPackInstallation> install() async {
      try {
        return await ContentPackInstaller(
          directory: contentDirectory,
          readAsset: readAsset,
          allowDev: allowDev,
          allowTrial: allowTrial,
        ).install();
      } on Object {
        // Beklenmeyen bir paket hatası kullanıcı verisini engellemesin.
        return ContentPackInstallation.unavailable(ContentPackProblem.missing);
      }
    }

    final installation = await install();
    final UserDatabase user;
    try {
      user = await _openUser(userDirectory);
    } on Object {
      await installation.database?.close();
      rethrow;
    }
    return OfflineDataEnvironment._(
      installation.database ?? _emptyContent(),
      user,
      installation.state,
      clock,
      install,
    );
  }

  static Future<UserDatabase> _openUser(Directory directory) async {
    await directory.create(recursive: true);
    final file = File.fromUri(directory.uri.resolve(userDbFileName));
    // Göçten önce: bozuk ya da daha yeni bir dosyaya yazılmaz.
    await checkUserDatabase(
      file,
      currentVersion: UserDatabase.currentSchemaVersion,
    );
    final user = UserDatabase(NativeDatabase.createInBackground(file));
    // Dosya hemen açılır: göç hatası açılışta görülür ve dosya, yedekten
    // hariç tutulabilmesi için var olur.
    try {
      await user.customSelect('SELECT 1').get();
    } on Object {
      await user.close();
      rethrow;
    }
    return user;
  }

  static ContentDatabase _emptyContent() =>
      ContentDatabase(NativeDatabase.memory());

  ContentDatabase _contentDatabase;
  final UserDatabase _userDatabase;
  final Future<ContentPackInstallation> Function()? _installContent;
  ContentPackState _contentPackState;
  late QuestionRepository _questions;
  late ContentRepository _content;

  /// Kurulu paketin durumu.
  ContentPackState get contentPackState => _contentPackState;

  /// Soru bankası. [reloadContent] sonrası yeniden okunmalıdır.
  QuestionRepository get questions => _questions;

  /// Konu ağacı. [reloadContent] sonrası yeniden okunmalıdır.
  ContentRepository get content => _content;

  void _openContentRepositories() {
    _questions = DriftQuestionRepository(_contentDatabase);
    _content = DriftContentRepository(_contentDatabase);
  }

  /// Paketi yeniden kurar ve açar. Bellek içi ortamda bir şey yapmaz.
  Future<void> reloadContent() async {
    final install = _installContent;
    if (install == null) return;
    // Açık dosyanın üzerine yazılamaz (Windows): önce kapatılır.
    await _contentDatabase.close();
    final installation = await install();
    _contentDatabase = installation.database ?? _emptyContent();
    _contentPackState = installation.state;
    _openContentRepositories();
  }

  /// Profiller.
  final ProfileRepository profiles;

  final DriftRoundRepository _rounds;

  /// Bitmiş turlar.
  RoundRepository get rounds => _rounds;

  /// Geçmiş, sıralama ve istatistik sorguları.
  RoundStatsRepository get roundStats => _rounds;

  /// Yanlışlar ve zayıf konular.
  final MistakeRepository mistakes;

  /// Rozetler.
  final BadgeRepository badges;

  /// Giden kutusu.
  final OutboxReader outbox;

  /// Cihaz ayarları (görsel kalite, ebeveyn kapısı).
  final DeviceSettingsRepository deviceSettings;

  /// Kurulu paket kaynağı.
  late final ContentPackSource contentPacks;

  /// Şema güncellemesinden sonraki tek seferlik veri doldurma. Açılışta,
  /// depolar kullanılmadan önce çağrılır; yapılacak iş yoksa bir şey yazmaz.
  /// Hata atarsa hiçbir şey yazılmamıştır ve sonraki açılışta yeniden
  /// denenebilir.
  Future<void> runDataBackfill() => A5Backfill(
    _userDatabase,
    questions: questions,
    content: content,
  ).run(contentAvailable: contentPackState is ContentPackReady);

  /// Veritabanlarını kapatır.
  Future<void> close() async {
    await _contentDatabase.close();
    await _userDatabase.close();
  }
}

/// Ortamın o anki paket durumunu bildiren kaynak.
final class _CurrentContentPackSource implements ContentPackSource {
  _CurrentContentPackSource(this._environment);

  final OfflineDataEnvironment _environment;

  @override
  String get id => _current.id;

  InstalledContentPackSource get _current =>
      InstalledContentPackSource(_environment.contentPackState);

  @override
  Future<ContentPackManifest?> latest() => _current.latest();
}
