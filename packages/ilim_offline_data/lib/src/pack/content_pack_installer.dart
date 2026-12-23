/// Uygulamayla gelen içerik paketinin cihaza kurulumu.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:sqlite3/sqlite3.dart';

import '../content/content_database.dart';

/// Uygulamayla gelen paket dosyasını ([contentDbFileName] veya
/// [manifestFileName]) okur; dosya yoksa null.
typedef PackAssetReader = Future<Uint8List?> Function(String name);

/// Kurulum sonucu.
final class ContentPackInstallation {
  /// Kullanılabilir paket; [database] salt okunur açıktır.
  ContentPackInstallation.ready(
    ContentPackManifest manifest,
    ContentDatabase this.database,
  ) : state = ContentPackState.ready(manifest);

  /// [problem] nedeniyle kullanılamayan paket.
  ContentPackInstallation.unavailable(ContentPackProblem problem)
    : state = ContentPackState.unavailable(problem),
      database = null;

  /// Paketin durumu.
  final ContentPackState state;

  /// Açık veritabanı; paket kullanılamıyorsa null. Kapatmak çağırana aittir.
  final ContentDatabase? database;
}

/// Paketi [PackAssetReader]'dan bir klasöre kurar ve açar.
final class ContentPackInstaller {
  /// [directory] klasörüne kuran bir kurucu. [allowDev] false ise geliştirme
  /// paketi, [allowTrial] false ise deneme paketi reddedilir.
  ContentPackInstaller({
    required this._directory,
    required this._readAsset,
    required this._allowDev,
    this._allowTrial = false,
  });

  final Directory _directory;
  final PackAssetReader _readAsset;
  final bool _allowDev;
  final bool _allowTrial;

  /// Paketi denetler, gerekiyorsa kopyalar ve salt okunur açar.
  ///
  /// Kurulu dosyanın özeti manifestle aynıysa kopyalanmaz. Paket veya disk
  /// sorunları hata atmaz; neden sonuçta bildirilir.
  Future<ContentPackInstallation> install() async {
    try {
      return await _install();
    } on FileSystemException {
      return ContentPackInstallation.unavailable(ContentPackProblem.missing);
    }
  }

  Future<ContentPackInstallation> _install() async {
    final manifestBytes = await _readAsset(manifestFileName);
    if (manifestBytes == null) {
      return ContentPackInstallation.unavailable(ContentPackProblem.missing);
    }
    final manifest = _parseManifest(manifestBytes);
    if (manifest == null) {
      return ContentPackInstallation.unavailable(
        ContentPackProblem.invalidManifest,
      );
    }
    if (manifest.schemaVersion != contentSchemaVersion) {
      return ContentPackInstallation.unavailable(
        ContentPackProblem.schemaMismatch,
      );
    }
    if (manifest.dev && !_allowDev) {
      return ContentPackInstallation.unavailable(
        ContentPackProblem.devPackRejected,
      );
    }
    if (manifest.trial && !_allowTrial) {
      return ContentPackInstallation.unavailable(
        ContentPackProblem.trialPackRejected,
      );
    }

    final target = File.fromUri(_directory.uri.resolve(contentDbFileName));
    final installed =
        target.existsSync() &&
        _digest(await target.readAsBytes()) == manifest.sha256;
    if (!installed) {
      final bytes = await _readAsset(contentDbFileName);
      if (bytes == null) {
        return ContentPackInstallation.unavailable(ContentPackProblem.missing);
      }
      if (_digest(bytes) != manifest.sha256) {
        return ContentPackInstallation.unavailable(
          ContentPackProblem.checksumMismatch,
        );
      }
      await _directory.create(recursive: true);
      // Yarım kalan yazma kurulu dosyayı bozmaz.
      final temporary = File('${target.path}.tmp');
      await temporary.writeAsBytes(bytes, flush: true);
      await temporary.rename(target.path);
    }
    return _open(target, manifest);
  }

  Future<ContentPackInstallation> _open(
    File file,
    ContentPackManifest manifest,
  ) async {
    ContentDatabase? database;
    final Map<String, String> meta;
    try {
      database = ContentDatabase.openReadOnly(file);
      meta = {
        for (final row in await database.select(database.packMeta).get())
          row.key: row.value,
      };
    } on ContentSchemaMismatch {
      return ContentPackInstallation.unavailable(
        ContentPackProblem.schemaMismatch,
      );
    } on SqliteException {
      // Veritabanı olmayan veya pack_meta tablosu bulunmayan dosya.
      await database?.close();
      return ContentPackInstallation.unavailable(
        ContentPackProblem.schemaMismatch,
      );
    }

    // Manifest ve paket ayrı ayrı denetlenir; "false" yazmayan paket
    // geliştirme paketi sayılır. Deneme işareti yalnız varsa yazılır.
    final dev = manifest.dev || meta[PackMetaKeys.dev] != 'false';
    final trial = manifest.trial || meta[PackMetaKeys.trial] == 'true';
    final problem = dev && !_allowDev
        ? ContentPackProblem.devPackRejected
        : trial && !_allowTrial
        ? ContentPackProblem.trialPackRejected
        : null;
    if (problem != null) {
      await database.close();
      return ContentPackInstallation.unavailable(problem);
    }
    return ContentPackInstallation.ready(
      manifest.flagged(dev: dev, trial: trial),
      database,
    );
  }

  static ContentPackManifest? _parseManifest(Uint8List bytes) {
    try {
      final json = jsonDecode(utf8.decode(bytes));
      if (json is! Map<String, Object?>) return null;
      return ContentPackManifest.fromJson(json);
    } on FormatException {
      return null;
    }
  }

  static String _digest(List<int> bytes) => '${sha256.convert(bytes)}';
}
