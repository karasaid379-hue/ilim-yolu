/// İçerik paketi bildirimi, durumu ve kaynağı.
library;

import 'package:meta/meta.dart';

/// content.db şema sürümü (`PRAGMA user_version` ve manifest `schemaVersion`).
const int contentSchemaVersion = 1;

/// Paket veritabanının dosya adı.
const String contentDbFileName = 'content.db';

/// Paket bildiriminin dosya adı.
const String manifestFileName = 'manifest.json';

final RegExp _sha256Pattern = RegExp(r'^[0-9a-f]{64}$');

/// Bir içerik paketinin bildirimi (manifest).
@immutable
final class ContentPackManifest {
  /// Bir manifest oluşturur.
  const ContentPackManifest({
    required this.packVersion,
    required this.schemaVersion,
    required this.questionCount,
    required this.sha256,
    required this.createdAt,
    required this.dev,
  });

  /// manifest.json nesnesini okur.
  ///
  /// Katıdır: eksik veya fazla alan, yanlış tür, boş sürüm, negatif sayı,
  /// hatalı özet veya tarih [FormatException] verir.
  factory ContentPackManifest.fromJson(Map<String, Object?> json) {
    const keys = {
      'packVersion',
      'schemaVersion',
      'questionCount',
      'sha256',
      'createdAt',
      'dev',
    };
    final unknown = json.keys.where((key) => !keys.contains(key));
    if (unknown.isNotEmpty) {
      throw FormatException('manifest: tanımsız alan ${unknown.first}');
    }

    T field<T extends Object>(String key) {
      final value = json[key];
      if (value is T) return value;
      throw FormatException('manifest: $key eksik veya türü yanlış');
    }

    final packVersion = field<String>('packVersion');
    final schemaVersion = field<int>('schemaVersion');
    final questionCount = field<int>('questionCount');
    final sha256 = field<String>('sha256');
    final createdAt = DateTime.tryParse(field<String>('createdAt'));
    final dev = field<bool>('dev');

    if (packVersion.isEmpty) {
      throw const FormatException('manifest: packVersion boş');
    }
    if (schemaVersion < 1) {
      throw const FormatException('manifest: schemaVersion geçersiz');
    }
    if (questionCount < 0) {
      throw const FormatException('manifest: questionCount negatif');
    }
    if (!_sha256Pattern.hasMatch(sha256)) {
      throw const FormatException('manifest: sha256 geçersiz');
    }
    if (createdAt == null) {
      throw const FormatException('manifest: createdAt geçersiz');
    }
    return ContentPackManifest(
      packVersion: packVersion,
      schemaVersion: schemaVersion,
      questionCount: questionCount,
      sha256: sha256,
      createdAt: createdAt.toUtc(),
      dev: dev,
    );
  }

  /// Paket sürümü.
  final String packVersion;

  /// Şema sürümü.
  final int schemaVersion;

  /// Paketteki soru sayısı.
  final int questionCount;

  /// Paket dosyasının SHA-256 özeti (küçük harf, onaltılık).
  final String sha256;

  /// Paketin üretildiği an.
  final DateTime createdAt;

  /// Geliştirme amaçlı (örnek) paket mi.
  final bool dev;

  /// manifest.json nesnesi.
  Map<String, Object?> toJson() => {
    'packVersion': packVersion,
    'schemaVersion': schemaVersion,
    'questionCount': questionCount,
    'sha256': sha256,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'dev': dev,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentPackManifest &&
          other.packVersion == packVersion &&
          other.schemaVersion == schemaVersion &&
          other.questionCount == questionCount &&
          other.sha256 == sha256 &&
          other.createdAt == createdAt &&
          other.dev == dev;

  @override
  int get hashCode => Object.hash(
    packVersion,
    schemaVersion,
    questionCount,
    sha256,
    createdAt,
    dev,
  );
}

/// İçerik paketinin kullanılamama nedeni.
enum ContentPackProblem {
  /// Paket dosyası veya manifest yok.
  missing,

  /// Manifest okunamadı.
  invalidManifest,

  /// Dosya özeti manifestle uyuşmuyor.
  checksumMismatch,

  /// Şema sürümü desteklenmiyor.
  schemaMismatch,

  /// Geliştirme paketi bu yapıda kabul edilmiyor.
  devPackRejected,
}

/// Kurulu içerik paketinin durumu.
@immutable
sealed class ContentPackState {
  const ContentPackState();

  /// Paket kullanılabilir.
  const factory ContentPackState.ready(ContentPackManifest manifest) =
      ContentPackReady;

  /// Paket kullanılamıyor.
  const factory ContentPackState.unavailable(ContentPackProblem problem) =
      ContentPackUnavailable;
}

/// Kullanılabilir paket.
final class ContentPackReady extends ContentPackState {
  /// [manifest] ile bir durum oluşturur.
  const ContentPackReady(this.manifest);

  /// Kurulu paketin manifesti.
  final ContentPackManifest manifest;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentPackReady && other.manifest == manifest;

  @override
  int get hashCode => manifest.hashCode;
}

/// Kullanılamayan paket.
final class ContentPackUnavailable extends ContentPackState {
  /// [problem] nedeniyle bir durum oluşturur.
  const ContentPackUnavailable(this.problem);

  /// Neden.
  final ContentPackProblem problem;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentPackUnavailable && other.problem == problem;

  @override
  int get hashCode => problem.hashCode;
}

/// İçerik paketi kaynağı.
abstract interface class ContentPackSource {
  /// Kaynağın benzersiz kimliği.
  String get id;

  /// En güncel paketin manifesti; yoksa null.
  Future<ContentPackManifest?> latest();
}
