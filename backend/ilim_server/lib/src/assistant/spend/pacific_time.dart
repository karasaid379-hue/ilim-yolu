/// ABD Pasifik saati gece yarısı hesabı (ADR 0024 §6; ADR 0022 §3).
///
/// Google'ın ücretsiz katman günlük kotası (RPD) Pasifik saatiyle gece
/// yarısı sıfırlanır. Yalnız sağlayıcı kotası kilidi bunu kullanır; bizim
/// sayaçlarımız UTC 00.00'dadır. Yaz saati ABD kuralıdır: Mart'ın ikinci
/// pazarı 02.00 (PST) ile Kasım'ın ilk pazarı 02.00 (PDT) arası UTC−7,
/// öteki zamanlar UTC−8.
library;

DateTime _nthSunday(int year, int month, int n) {
  final first = DateTime.utc(year, month);
  final offset = (DateTime.sunday - first.weekday) % 7;
  return DateTime.utc(year, month, 1 + offset + 7 * (n - 1));
}

/// [utc] anında Pasifik yaz saati mi.
bool isPacificDaylightTime(DateTime utc) {
  final moment = utc.toUtc();
  final year = moment.year;
  // 02.00 PST = 10.00 UTC; 02.00 PDT = 09.00 UTC.
  final start = _nthSunday(year, 3, 2).add(const Duration(hours: 10));
  final end = _nthSunday(year, 11, 1).add(const Duration(hours: 9));
  return !moment.isBefore(start) && moment.isBefore(end);
}

/// [utc] anındaki Pasifik saat farkı (−7 ya da −8 saat).
Duration pacificOffset(DateTime utc) =>
    Duration(hours: isPacificDaylightTime(utc) ? -7 : -8);

/// [utc] anından sonraki ilk Pasifik gece yarısı (UTC olarak).
DateTime nextPacificMidnight(DateTime utc) {
  final moment = utc.toUtc();
  final local = moment.add(pacificOffset(moment));
  final nextDate = DateTime.utc(local.year, local.month, local.day + 1);
  // Gece yarısı geçişten (02.00) önce olduğu için o günün farkı, bir önceki
  // günün 23.59'undaki farkla aynıdır; adayı iki farkla dene.
  for (final hours in const [7, 8]) {
    final candidate = nextDate.add(Duration(hours: hours));
    if (pacificOffset(candidate).inHours == -hours) return candidate;
  }
  return nextDate.add(const Duration(hours: 8));
}
