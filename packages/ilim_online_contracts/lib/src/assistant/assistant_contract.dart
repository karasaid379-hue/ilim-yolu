/// Akıllı Rehber çevrimiçi anlama sözleşmesinin sabitleri ve yapısal kuralları
/// (ADR 0023, ADR 0024 §1).
///
/// Saf Dart; yalnız sözleşme modelleri kullanılır. Metin uzunluğunun Unicode
/// karakter kümesiyle sayılması sunucunun işidir (`characters` paketi
/// sözleşmenin çalışma zamanı bağımlılığı olamaz).
library;

import '../generated/protocol.dart';

/// İzinli kitle: yalnız 18 yaş ve üstü profiller (ADR 0023).
const String kAssistantAudienceAdults18 = 'adults18';

/// Niyet şeması sürümü (ADR 0015).
const int kIntentSchemaVersion = 3;

/// Komut metninin en çok karakter sayısı; aşan metin kırpılmaz, reddedilir.
const int kAssistantMaxTextChars = 200;

/// `AssistantParseRequest` için izin verilen alanlar (ADR 0024 §1).
///
/// Sözleşme testi `toJson` anahtarlarının bu kümeye tam eşit olduğunu
/// denetler; yeni alan gizlilik değerlendirmesi ister.
const Set<String> kAssistantParseRequestFields = {
  'text',
  'catalogVersion',
  'installId',
  'disclosureVersion',
  'appVersion',
  'intentSchemaVersion',
};

/// `MisunderstandingReport.reportedAt` yalnız gün taşır: UTC gece yarısı.
bool isDayPrecisionUtc(DateTime value) =>
    value.isUtc &&
    value.hour == 0 &&
    value.minute == 0 &&
    value.second == 0 &&
    value.millisecond == 0 &&
    value.microsecond == 0;

/// [moment] anının UTC günü (gece yarısı). İstemci `reportedAt` için kullanır.
DateTime utcDayOf(DateTime moment) {
  final utc = moment.toUtc();
  return DateTime.utc(utc.year, utc.month, utc.day);
}

/// `ok` dışındaki her durum kural tabanlı sonuca düşer (ADR 0024 §2).
bool assistantStatusFallsBack(AssistantParseStatus status) =>
    status != AssistantParseStatus.ok;
