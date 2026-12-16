/// Monotonik süre kaynağı.
library;

/// Monotonik geçen süre (ör. uygulama açılışında başlatılmış bir
/// `Stopwatch`'ın `elapsed` değeri). Cihaz saati kullanılmaz: saati geri
/// almak beklemeyi kısaltmaz, puanı ve cevap süresini değiştirmez.
///
/// Ebeveyn kapısının beklemesi ve yarışma motorunun bütün zamanlayıcıları
/// bu işlevle ölçülür; testler elle ilerletilen bir sahte verir.
typedef MonotonicElapsed = Duration Function();
