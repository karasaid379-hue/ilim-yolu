/// Tur boyunca sabit erişilebilirlik yardımı (A6, ADR 0017 "Ek (A6)").
library;

import 'package:meta/meta.dart';

/// [RoundEngine]'e tur başında verilen erişilebilirlik yardımı. Tur
/// boyunca değişmez: ekran okuyucu durumu tur başında okunur.
///
/// [screenReader] açıkken (puan formülü ve cevap modu **değişmez**):
/// - okuma evresi her yaşta açılır ve süresizdir (son tarih yok);
/// - "Hazırım" ([RoundEngine.ready]) cevap süresini başlatır; sesli okumanın
///   bitişi ([RoundEngine.readAloudFinished]) cevap evresini kendiliğinden
///   başlatmaz (kullanıcı şıkları dinlerken süre işlemesin);
/// - geri bildirim evresi kendiliğinden geçmez; tur
///   [RoundEngine.advance] ile ilerler.
@immutable
final class RoundAssist {
  /// Yardım. Varsayılan: yok.
  const RoundAssist({this.screenReader = false});

  /// Yardım yok (varsayılan).
  static const RoundAssist none = RoundAssist();

  /// Ekran okuyucu açık mı.
  final bool screenReader;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoundAssist && other.screenReader == screenReader;

  @override
  int get hashCode => Object.hash(RoundAssist, screenReader);

  @override
  String toString() => 'RoundAssist(screenReader: $screenReader)';
}
