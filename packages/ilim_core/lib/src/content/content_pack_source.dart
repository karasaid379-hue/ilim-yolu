/// Bir içerik paketinin bildirimi (manifest).
final class ContentPackManifest {
  /// Bir manifest oluşturur.
  const ContentPackManifest({
    required this.packVersion,
    required this.schemaVersion,
    required this.questionCount,
    required this.sha256,
    required this.dev,
  });

  /// Paket sürümü.
  final String packVersion;

  /// Şema sürümü.
  final int schemaVersion;

  /// Paketteki soru sayısı.
  final int questionCount;

  /// Paket dosyasının SHA-256 özeti.
  final String sha256;

  /// Geliştirme amaçlı (örnek) paket mi.
  final bool dev;
}

/// İçerik paketi kaynağı.
abstract interface class ContentPackSource {
  /// Kaynağın benzersiz kimliği.
  String get id;

  /// En güncel paketin manifesti; yoksa null.
  Future<ContentPackManifest?> latest();
}
