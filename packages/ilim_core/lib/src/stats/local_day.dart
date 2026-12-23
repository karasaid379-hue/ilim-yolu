/// Yerel takvim günü: günlük hedef, gün serisi ve "7 Gün Serisi" rozetinin
/// ortak değeri.
library;

import 'package:meta/meta.dart';

/// Bir yerel takvim günü (saat ve saat dilimi taşımaz).
///
/// Tur bittiği anda cihazın yerel gününden kurulur ve [key] olarak saklanır;
/// saat dilimi sonradan değişse de aynı kalır.
@immutable
final class LocalDay implements Comparable<LocalDay> {
  /// [local]'ın yıl, ay ve günü. [local] yerel an olmalıdır; dönüşüm
  /// yapılmaz (UTC verilirse UTC günü olur).
  factory LocalDay.of(DateTime local) => LocalDay._(
    // Yaz saati geçişlerinden etkilenmeyen gün numarası.
    DateTime.utc(
      local.year,
      local.month,
      local.day,
    ).difference(DateTime.utc(1970)).inDays,
  );

  /// `YYYY-MM-DD` anahtarından; biçim ya da tarih geçersizse
  /// [FormatException].
  factory LocalDay.parse(String key) {
    final match = _pattern.firstMatch(key);
    if (match != null) {
      final day = LocalDay.of(
        DateTime.utc(
          int.parse(match[1]!),
          int.parse(match[2]!),
          int.parse(match[3]!),
        ),
      );
      // DateTime taşan ayı/günü ileri sarar; geri yazım bunu yakalar.
      if (day.key == key) return day;
    }
    throw FormatException('Gün anahtarı YYYY-MM-DD olmalı', key);
  }

  const LocalDay._(this.number);

  static final RegExp _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// [local]'ın `YYYY-MM-DD` anahtarı.
  static String keyOf(DateTime local) => LocalDay.of(local).key;

  /// 1970-01-01'den bu yana gün sayısı; ardışık günler ardışık sayıdır.
  final int number;

  /// `YYYY-MM-DD`.
  String get key {
    final date = DateTime.utc(1970, 1, 1 + number);
    String two(int value) => value.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-'
        '${two(date.day)}';
  }

  @override
  int compareTo(LocalDay other) => number.compareTo(other.number);

  @override
  bool operator ==(Object other) => other is LocalDay && other.number == number;

  @override
  int get hashCode => number.hashCode;

  @override
  String toString() => key;
}
