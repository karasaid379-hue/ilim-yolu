/// Giden kutusundaki tek kayıt.
final class OutboxEntry {
  /// Bir giden kutusu kaydı oluşturur.
  const OutboxEntry({
    required this.id,
    required this.kind,
    required this.payloadJson,
    required this.createdAt,
    this.sentAt,
  });

  /// Kayıt kimliği.
  final int id;

  /// Olay türü.
  final String kind;

  /// JSON olarak serileştirilmiş içerik.
  final String payloadJson;

  /// Oluşturulma zamanı.
  final DateTime createdAt;

  /// Gönderilme zamanı; gönderilmediyse null.
  final DateTime? sentAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OutboxEntry &&
          other.id == id &&
          other.kind == kind &&
          other.payloadJson == payloadJson &&
          other.createdAt == createdAt &&
          other.sentAt == sentAt;

  @override
  int get hashCode => Object.hash(id, kind, payloadJson, createdAt, sentAt);
}

/// Giden kutusunu okuyan arayüz. Dal 1'de dolar, Dal 2'de gönderilir.
abstract interface class OutboxReader {
  /// Gönderilmemiş kayıtları en fazla [limit] adet döndürür.
  Future<List<OutboxEntry>> pending({int limit = 100});

  /// Verilen kimlikli kayıtları gönderildi olarak işaretler.
  Future<void> markSent(List<int> ids);
}
