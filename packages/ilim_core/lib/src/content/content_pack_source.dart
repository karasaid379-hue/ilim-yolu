/// İçerik paketi bildirimi, durumu ve kaynağı.
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

/// content.db şema sürümü (`PRAGMA user_version` ve manifest `schemaVersion`).
const int contentSchemaVersion = 1;

/// Paket veritabanının dosya adı.
const String contentDbFileName = 'content.db';

/// Paket bildiriminin dosya adı.
const String manifestFileName = 'manifest.json';

final RegExp _sha256Pattern = RegExp(r'^[0-9a-f]{64}$');

/// Paketin varsayılan içerik dili.
const String defaultContentLocale = 'tr';

/// Yeni manifest biçiminin sürümü (`manifestVersion`). Alan yoksa eski biçim.
const int manifestFormatVersion = 2;

const DeepCollectionEquality _deep = DeepCollectionEquality();

/// Pakette kullanılan bir eserin künyesi, lisansı ve atfı.
@immutable
final class PackSourceCredit {
  /// Bir künye oluşturur. Bilinmeyen alan null kalır.
  const PackSourceCredit({
    required this.title,
    this.publisher,
    this.edition,
    this.license,
    this.attribution,
  });

  /// `sources` listesinin bir öğesini okur; katıdır.
  factory PackSourceCredit.fromJson(Map<String, Object?> json) {
    const keys = {'title', 'publisher', 'edition', 'license', 'attribution'};
    String? text(String key) {
      final value = json[key];
      if (value == null) return null;
      if (value is String && value.isNotEmpty) return value;
      throw FormatException('manifest: sources.$key geçersiz');
    }

    if (json.keys.any((key) => !keys.contains(key))) {
      throw const FormatException('manifest: sources içinde tanımsız alan');
    }
    final title = text('title');
    if (title == null) {
      throw const FormatException('manifest: sources.title eksik');
    }
    return PackSourceCredit(
      title: title,
      publisher: text('publisher'),
      edition: text('edition'),
      license: text('license'),
      attribution: text('attribution'),
    );
  }

  /// Eser adı.
  final String title;

  /// Yayınevi.
  final String? publisher;

  /// Baskı ya da çeviri.
  final String? edition;

  /// Lisans ya da kullanım koşulu.
  final String? license;

  /// Gösterilecek atıf metni.
  final String? attribution;

  /// manifest.json nesnesi.
  Map<String, Object?> toJson() => {
    'title': title,
    'publisher': publisher,
    'edition': edition,
    'license': license,
    'attribution': attribution,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PackSourceCredit &&
          other.title == title &&
          other.publisher == publisher &&
          other.edition == edition &&
          other.license == license &&
          other.attribution == attribution;

  @override
  int get hashCode =>
      Object.hash(title, publisher, edition, license, attribution);
}

/// Bir içerik paketinin bildirimi (manifest).
///
/// İki biçim vardır. Eski biçim (A1) altı alandır; [contentHash] null olur.
/// Yeni biçim (ADR 0028) `manifestVersion: 2` taşır ve bütün alanlar
/// zorunludur.
@immutable
final class ContentPackManifest {
  /// Bir manifest oluşturur. [contentHash] verilmezse eski biçim yazılır;
  /// deneme paketi ([trial]) yeni biçim ister.
  const ContentPackManifest({
    required this.packVersion,
    required this.schemaVersion,
    required this.questionCount,
    required this.sha256,
    required this.createdAt,
    required this.dev,
    this.trial = false,
    this.contentLocale = defaultContentLocale,
    this.topicCounts = const {},
    this.difficultyCounts = const {},
    this.approvedQuestionIds = const [],
    this.contentHash,
    this.sources = const [],
  }) : assert(!trial || contentHash != null, 'deneme paketi yeni biçimdedir');

  /// manifest.json nesnesini okur.
  ///
  /// Katıdır: eksik veya fazla alan, yanlış tür, boş sürüm, negatif sayı,
  /// hatalı özet veya tarih [FormatException] verir.
  factory ContentPackManifest.fromJson(Map<String, Object?> json) {
    final current = json.containsKey('manifestVersion');
    final keys = {
      'packVersion',
      'schemaVersion',
      'questionCount',
      'sha256',
      'createdAt',
      'dev',
      if (current) ...{
        'manifestVersion',
        'trial',
        'contentLocale',
        'topicCounts',
        'difficultyCounts',
        'approvedQuestionIds',
        'contentHash',
        'sources',
      },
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
    if (!current) {
      return ContentPackManifest(
        packVersion: packVersion,
        schemaVersion: schemaVersion,
        questionCount: questionCount,
        sha256: sha256,
        createdAt: createdAt.toUtc(),
        dev: dev,
      );
    }

    if (field<int>('manifestVersion') != manifestFormatVersion) {
      throw const FormatException('manifest: manifestVersion desteklenmiyor');
    }
    final contentLocale = field<String>('contentLocale');
    if (contentLocale.isEmpty) {
      throw const FormatException('manifest: contentLocale boş');
    }
    Map<String, int> counts(String key) {
      final result = <String, int>{};
      for (final entry in field<Map<String, Object?>>(key).entries) {
        final value = entry.value;
        if (value is! int || value < 0) {
          throw FormatException('manifest: $key.${entry.key} geçersiz');
        }
        result[entry.key] = value;
      }
      return Map.unmodifiable(result);
    }

    final ids = <String>[];
    for (final id in field<List<Object?>>('approvedQuestionIds')) {
      if (id is! String || id.isEmpty || (ids.isNotEmpty && ids.last == id)) {
        throw const FormatException('manifest: approvedQuestionIds geçersiz');
      }
      ids.add(id);
    }
    if (ids.toSet().length != ids.length) {
      throw const FormatException('manifest: approvedQuestionIds yinelenmiş');
    }
    final contentHash = field<String>('contentHash');
    if (!_sha256Pattern.hasMatch(contentHash)) {
      throw const FormatException('manifest: contentHash geçersiz');
    }
    final sources = <PackSourceCredit>[];
    for (final source in field<List<Object?>>('sources')) {
      if (source is! Map<String, Object?>) {
        throw const FormatException('manifest: sources geçersiz');
      }
      sources.add(PackSourceCredit.fromJson(source));
    }
    return ContentPackManifest(
      packVersion: packVersion,
      schemaVersion: schemaVersion,
      questionCount: questionCount,
      sha256: sha256,
      createdAt: createdAt.toUtc(),
      dev: dev,
      trial: field<bool>('trial'),
      contentLocale: contentLocale,
      topicCounts: counts('topicCounts'),
      difficultyCounts: counts('difficultyCounts'),
      approvedQuestionIds: List.unmodifiable(ids),
      contentHash: contentHash,
      sources: List.unmodifiable(sources),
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

  /// Deneme derlemesi için yapay içerikli paket mi; yayına giremez.
  final bool trial;

  /// İçerik dili.
  final String contentLocale;

  /// Alt konu kimliği → paketteki soru sayısı.
  final Map<String, int> topicCounts;

  /// Zorluk (`kolay`, `orta`, `zor`) → paketteki soru sayısı.
  final Map<String, int> difficultyCounts;

  /// Paketteki onaylı soruların sıralı kimlikleri.
  final List<String> approvedQuestionIds;

  /// Dosya biçiminden bağımsız içerik özeti; eski biçimde null.
  final String? contentHash;

  /// Kullanılan eserler, lisans ve atıflarıyla.
  final List<PackSourceCredit> sources;

  /// Aynı bildirimin [dev] ve [trial] işaretleri yükseltilmiş kopyası.
  /// İşaretler kaldırılamaz.
  ContentPackManifest flagged({bool dev = false, bool trial = false}) =>
      ContentPackManifest(
        packVersion: packVersion,
        schemaVersion: schemaVersion,
        questionCount: questionCount,
        sha256: sha256,
        createdAt: createdAt,
        dev: this.dev || dev,
        trial: this.trial || (trial && contentHash != null),
        contentLocale: contentLocale,
        topicCounts: topicCounts,
        difficultyCounts: difficultyCounts,
        approvedQuestionIds: approvedQuestionIds,
        contentHash: contentHash,
        sources: sources,
      );

  /// manifest.json nesnesi.
  Map<String, Object?> toJson() => {
    if (contentHash != null) 'manifestVersion': manifestFormatVersion,
    'packVersion': packVersion,
    'schemaVersion': schemaVersion,
    'questionCount': questionCount,
    'sha256': sha256,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'dev': dev,
    if (contentHash != null) ...{
      'trial': trial,
      'contentLocale': contentLocale,
      'topicCounts': topicCounts,
      'difficultyCounts': difficultyCounts,
      'approvedQuestionIds': approvedQuestionIds,
      'contentHash': contentHash,
      'sources': [for (final source in sources) source.toJson()],
    },
  };

  List<Object?> get _props => [
    packVersion,
    schemaVersion,
    questionCount,
    sha256,
    createdAt,
    dev,
    trial,
    contentLocale,
    topicCounts,
    difficultyCounts,
    approvedQuestionIds,
    contentHash,
    sources,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentPackManifest && _deep.equals(other._props, _props);

  @override
  int get hashCode => _deep.hash(_props);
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

  /// Deneme paketi (`trial`) bu yapıda kabul edilmiyor.
  trialPackRejected,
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
