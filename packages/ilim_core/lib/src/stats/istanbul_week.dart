/// Sıralamanın haftası: Pazartesi 00:00, Europe/Istanbul.
library;

import 'package:meta/meta.dart';

/// Bir İstanbul haftası (`[start, end)`, UTC anları).
///
/// Türkiye 2016'dan beri sabit UTC+3'tür (yaz saati yok); bu yüzden saat
/// dilimi paketi kullanılmaz. Cihazın saat dilimi hesaba girmez.
@immutable
final class IstanbulWeek {
  /// [instant] anını içeren hafta.
  factory IstanbulWeek.of(DateTime instant) {
    final wall = instant.toUtc().add(offset);
    final monday = DateTime.utc(
      wall.year,
      wall.month,
      wall.day - (wall.weekday - DateTime.monday),
    );
    final start = monday.subtract(offset);
    return IstanbulWeek._(start, start.add(const Duration(days: 7)));
  }

  const IstanbulWeek._(this.start, this.end);

  /// İstanbul'un UTC'den farkı.
  static const Duration offset = Duration(hours: 3);

  /// Haftanın ilk anı (dahil), UTC.
  final DateTime start;

  /// Sonraki haftanın ilk anı (hariç), UTC.
  final DateTime end;

  /// [instant] bu haftada mı.
  bool contains(DateTime instant) =>
      !instant.isBefore(start) && instant.isBefore(end);

  @override
  bool operator ==(Object other) =>
      other is IstanbulWeek && other.start == start;

  @override
  int get hashCode => start.hashCode;

  @override
  String toString() => 'IstanbulWeek(${start.toIso8601String()})';
}
