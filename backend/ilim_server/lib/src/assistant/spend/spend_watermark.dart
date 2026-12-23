/// Harcama filigranı: çökmeye karşı tutucu kalıcı harcama sınırı
/// (B5; ADR 0024 §6 "Kalıcı yazma").
///
/// Durum sayaçları bellekte toplanıp en çok 60 sn'de bir yazılır; çökme
/// olursa son 60 sn'nin sayımı kaybolabilir. Harcama için bu kabul
/// edilemez: yeniden başlayan süreç bütçeyi olduğundan az görürse tavan
/// aşılabilir. Bu yüzden defter, sağlayıcı çağrısından **önce** kalıcı bir
/// filigranın (`assistant_spend_watermark`) altında kalmak zorundadır.
/// Filigran blok blok (tavanın 1/20'si) ileri alınır: istek başına değil,
/// yalnız blok dolunca bir yazma yapılır. Filigran yazılamazsa sağlayıcı
/// çağrılmaz (`providerUnavailable`). Yeniden başlatmada bugünün değeri
/// `max(toplu yazılan toplam, filigran)` olarak geri yüklenir; böylece
/// kayıtlı değer gerçek harcamadan hiçbir zaman az olmaz (en çok bir blok
/// fazla).
library;

/// Filigran değerleri (bir UTC günü için).
final class SpendWatermark {
  /// Bir filigran oluşturur.
  const SpendWatermark({
    required this.nanoUsd,
    required this.calls,
    required this.tokens,
  });

  /// Bütçeden düşülebilecek en çok tutar (nano-USD).
  final int nanoUsd;

  /// En çok sağlayıcı çağrısı.
  final int calls;

  /// En çok giriş + çıkış token.
  final int tokens;

  /// Sıfır filigran.
  static const SpendWatermark zero = SpendWatermark(
    nanoUsd: 0,
    calls: 0,
    tokens: 0,
  );

  /// Her boyutta büyük olanı alır.
  SpendWatermark max(SpendWatermark other) => SpendWatermark(
    nanoUsd: nanoUsd > other.nanoUsd ? nanoUsd : other.nanoUsd,
    calls: calls > other.calls ? calls : other.calls,
    tokens: tokens > other.tokens ? tokens : other.tokens,
  );

  @override
  bool operator ==(Object other) =>
      other is SpendWatermark &&
      other.nanoUsd == nanoUsd &&
      other.calls == calls &&
      other.tokens == tokens;

  @override
  int get hashCode => Object.hash(nanoUsd, calls, tokens);

  @override
  String toString() =>
      'SpendWatermark(nanoUsd: $nanoUsd, calls: $calls, tokens: $tokens)';
}

/// Filigranı ileri alma isteği.
final class SpendLeaseRequest {
  /// Bir istek oluşturur.
  const SpendLeaseRequest({required this.day, required this.watermark});

  /// UTC günü.
  final DateTime day;

  /// Yazılacak (yükseltilecek) filigran.
  final SpendWatermark watermark;
}

/// Filigranın yazıldığı yer. Yazma yalnız yükseltir (`GREATEST`); düşürmez.
abstract interface class SpendWatermarkSink {
  /// Filigranı kalıcı olarak yükseltir. Hata fırlatırsa sağlayıcı
  /// çağrılmaz.
  Future<void> raise({
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    required SpendWatermark watermark,
  });
}

/// Bellekte filigran (birim testleri ve kalıcılığı olmayan kurulum).
final class MemorySpendWatermarkSink implements SpendWatermarkSink {
  /// Yazılan filigranlar (sırayla).
  final List<SpendLeaseRequest> writes = [];

  /// Sonraki yazma hata versin mi.
  bool failNext = false;

  @override
  Future<void> raise({
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    required SpendWatermark watermark,
  }) async {
    if (failNext) {
      failNext = false;
      throw StateError('watermark_write_failed');
    }
    writes.add(SpendLeaseRequest(day: day, watermark: watermark));
  }
}
