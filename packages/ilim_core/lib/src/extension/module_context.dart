import '../content/content_pack_source.dart';
import '../outbox/outbox_reader.dart';

/// Modüllere `init` sırasında verilen çekirdek hizmetler.
final class ModuleContext {
  /// Bir bağlam oluşturur.
  const ModuleContext({required this.outbox, required this.contentPacks});

  /// Giden kutusu okuyucusu.
  final OutboxReader outbox;

  /// İçerik paketi kaynağı.
  final ContentPackSource contentPacks;
}
