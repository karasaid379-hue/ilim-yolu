/// Akıllı Rehber'in bağlamı.
/// A3'te docs/01-mimari.md §Akıllı Rehber'e göre doldurulur.
final class IntentContext {
  /// Boş bağlam.
  const IntentContext();
}

/// Niyet çözümleme sonucu.
/// A3'te docs/01-mimari.md §Akıllı Rehber'e göre doldurulur.
sealed class IntentParseResult {}

/// Doğal Türkçe komutu yarışma niyetine çeviren çözümleyici.
abstract interface class IntentParser {
  /// Çözümleyicinin benzersiz kimliği.
  String get id;

  /// [text] komutunu çözümler.
  Future<IntentParseResult> parse(String text, IntentContext context);
}
