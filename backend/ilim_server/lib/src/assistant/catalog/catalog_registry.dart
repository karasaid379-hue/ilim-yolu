/// Sunucunun bildiği katalog sürümleri (ADR 0024 §3).
///
/// Anlık görüntüler `assets/katalog/<parmak izi>.json` dosyalarındadır;
/// `assets/katalog/index.json` güncel sürümü ve bütün sürümleri listeler.
/// Eski katalog desteklenir: istem istemcinin katalog sürümüne göre kurulur.
/// Bilinmeyen sürüm `catalogUnsupported` olur (çağıran karar verir).
library;

import 'dart:convert';
import 'dart:io';

import 'catalog_snapshot.dart';

/// Katalog kayıt defteri.
final class CatalogRegistry {
  /// Anlık görüntülerden oluşturur. [current] listede olmalıdır.
  CatalogRegistry({
    required Iterable<CatalogSnapshot> snapshots,
    required String current,
  }) : _byVersion = {for (final s in snapshots) s.fingerprint: s},
       currentVersion = current {
    if (!_byVersion.containsKey(current)) {
      throw ArgumentError.value(current, 'current', 'katalog listede yok');
    }
  }

  /// `assets/katalog` klasöründen yükler. Dosya ile parmak izi
  /// uyuşmazsa [FormatException].
  factory CatalogRegistry.load(Directory directory) {
    final index = jsonDecode(
      File('${directory.path}/index.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final versions = (index['versions']! as List).cast<String>();
    final snapshots = <CatalogSnapshot>[];
    for (final version in versions) {
      final file = File('${directory.path}/$version.json');
      final snapshot = CatalogSnapshot.fromJson(
        jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
      );
      if (snapshot.fingerprint != version) {
        throw const FormatException(
          'katalog dosya adı parmak iziyle uyuşmuyor',
        );
      }
      snapshots.add(snapshot);
    }
    return CatalogRegistry(
      snapshots: snapshots,
      current: index['current']! as String,
    );
  }

  final Map<String, CatalogSnapshot> _byVersion;

  /// Güncel katalog sürümü.
  final String currentVersion;

  /// Güncel anlık görüntü.
  CatalogSnapshot get current => _byVersion[currentVersion]!;

  /// Bilinen bütün sürümler.
  Iterable<String> get versions => _byVersion.keys;

  /// [version] biliniyorsa anlık görüntüsü; yoksa `null`.
  CatalogSnapshot? lookup(String version) => _byVersion[version];
}
