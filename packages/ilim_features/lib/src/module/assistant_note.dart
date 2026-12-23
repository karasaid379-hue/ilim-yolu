/// Rehber kartının altına modülün (Dal 2) iletebildiği sabit notlar
/// (eklemeli not kanalı; ADR 0009, ADR 0023 "Çocuk işareti").
///
/// `IntentParser`, `QuizIntent` ve `IntentValidator` değişmez: not,
/// ayrıştırma sonucunun yanında ayrı taşınır. Not metni Dal 1 ARB'sindedir;
/// modül yalnız hangi notun gösterileceğini söyler, metin göndermez.
/// Modül takılı değilken (ya da ayrıştırıcı [NoteAwareIntentParser] değilse)
/// not yoktur ve Rehber'in görünümü değişmez.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart' show immutable;

/// Rehber kartının altında gösterilebilen sabit not.
enum AssistantNote {
  /// İstekte çocuk işareti vardı: istek sunucuya gönderilmedi, cihazda
  /// anlaşıldı. Kartın altında "Bu istek cihazında anlaşıldı. Çocuklar için
  /// ayrı bir profil açabilirsin." yazar. Hiçbir şey kaydedilmez.
  childSignal,
}

/// Ayrıştırma sonucu ve kartın altında gösterilecek notlar.
@immutable
final class NotedParseResult {
  /// Bir sonuç oluşturur.
  const NotedParseResult(this.result, {this.notes = const {}});

  /// Ayrıştırma sonucu (Dal 1 denetleyicisi bunu her zamanki gibi
  /// doğrular).
  final IntentParseResult result;

  /// Notlar; çoğu istekte boştur.
  final Set<AssistantNote> notes;

  /// Değer yazılmaz (log güvenliği).
  @override
  String toString() => 'NotedParseResult';
}

/// Sonucun yanında not iletebilen ayrıştırıcı (isteğe bağlı). Rehber
/// denetleyicisi ayrıştırıcı bu arayüzü uyguluyorsa [parseWithNotes]'u,
/// değilse [IntentParser.parse]'ı çağırır.
abstract interface class NoteAwareIntentParser implements IntentParser {
  /// [text] komutunu çözer; sonucu ve notları döndürür. Sonuç, aynı girdiyle
  /// [IntentParser.parse]'ın döndüreceğiyle aynıdır.
  Future<NotedParseResult> parseWithNotes(String text, IntentContext context);
}
