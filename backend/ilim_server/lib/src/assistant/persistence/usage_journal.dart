/// Bellekte toplanan durum sayaçları (B5; ADR 0024 §6 "Kalıcı yazma").
///
/// İstek başına veritabanı yazması yapılmaz (yükseltme saldırısına karşı:
/// her istek bir yazma doğurursa ucuz istekler veritabanını yorar). Bütün
/// durumlar (`disabled` ve `badRequest` dahil) burada toplanır ve en çok
/// 60 sn'de bir ve kapanışta toplu yazılır. Anahtar sayısı gün × sağlayıcı
/// × model × katman × durum ile sınırlıdır; bellek isteğe göre büyümez.
/// Çökmede en çok son 60 sn'nin sayımı kaybolur (kabul edilen). Harcama
/// bundan etkilenmez: harcama, çağrıdan önce kalıcı filigranla korunur
/// (`spend_watermark.dart`).
library;

import '../pipeline/parse_pipeline.dart';
import '../util/clock.dart';

/// Toplu yazma aralığı (en çok).
const Duration kUsageFlushInterval = Duration(seconds: 60);

/// Bir sayaç satırının anahtarı.
final class UsageKey {
  /// Bir anahtar oluşturur.
  UsageKey({
    required DateTime day,
    required this.providerId,
    required this.modelId,
    required this.tier,
    required this.status,
  }) : day = utcDay(day);

  /// UTC günü.
  final DateTime day;

  /// Sağlayıcı.
  final String providerId;

  /// Model.
  final String modelId;

  /// Katman.
  final String tier;

  /// Durum adı.
  final String status;

  @override
  bool operator ==(Object other) =>
      other is UsageKey &&
      other.day == day &&
      other.providerId == providerId &&
      other.modelId == modelId &&
      other.tier == tier &&
      other.status == status;

  @override
  int get hashCode => Object.hash(day, providerId, modelId, tier, status);
}

/// Bir anahtarın birikmiş toplamları.
final class UsageTotals {
  /// İstek sayısı.
  int requestCount = 0;

  /// Sağlayıcı çağrısı.
  int providerCalls = 0;

  /// Giriş token.
  int promptTokens = 0;

  /// Yanıt token.
  int candidatesTokens = 0;

  /// Düşünme token.
  int thoughtsTokens = 0;

  /// Rezervasyon toplamı (nano-USD).
  int reservedNanoUsd = 0;

  /// Bütçeden düşülen (nano-USD).
  int chargedNanoUsd = 0;

  /// Bir isteği ekler.
  void addEvent(UsageEvent e) {
    requestCount += 1;
    providerCalls += e.providerCalls;
    promptTokens += e.promptTokens;
    candidatesTokens += e.candidatesTokens;
    thoughtsTokens += e.thoughtsTokens;
    reservedNanoUsd += e.reservedNanoUsd;
    chargedNanoUsd += e.chargedNanoUsd;
  }

  /// Başka bir toplamı ekler.
  void merge(UsageTotals o) {
    requestCount += o.requestCount;
    providerCalls += o.providerCalls;
    promptTokens += o.promptTokens;
    candidatesTokens += o.candidatesTokens;
    thoughtsTokens += o.thoughtsTokens;
    reservedNanoUsd += o.reservedNanoUsd;
    chargedNanoUsd += o.chargedNanoUsd;
  }
}

/// Bellekte sayaç defteri.
final class UsageJournal {
  final Map<UsageKey, UsageTotals> _pending = {};

  /// Bekleyen anahtar sayısı.
  int get pendingKeys => _pending.length;

  /// Bekleyen yazma yok mu.
  bool get isEmpty => _pending.isEmpty;

  /// Bir isteği ekler (bellekte; yazma yok).
  void record(UsageEvent e) {
    final key = UsageKey(
      day: e.day,
      providerId: e.providerId,
      modelId: e.modelId,
      tier: e.tier,
      status: e.status.name,
    );
    _pending.putIfAbsent(key, UsageTotals.new).addEvent(e);
  }

  /// Bekleyenleri alır ve defteri boşaltır.
  Map<UsageKey, UsageTotals> drain() {
    final out = Map<UsageKey, UsageTotals>.of(_pending);
    _pending.clear();
    return out;
  }

  /// Yazılamayan toplamları geri koyar (sonraki yazmada denenir).
  void restore(Map<UsageKey, UsageTotals> batch) {
    for (final entry in batch.entries) {
      _pending.putIfAbsent(entry.key, UsageTotals.new).merge(entry.value);
    }
  }
}
