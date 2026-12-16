/// Tur kimliği (`run_id`): rastgele UUID v4 (RFC 4122).
library;

import 'dart:math';

/// Yeni bir tur kimliği üretir: 36 karakter, küçük harf onaltılık UUID v4.
///
/// Varsayılan rastgelelik kaynağı [Random.secure]'dur; testler
/// deterministik bir [random] verebilir. Kimlik "Tekrar dene" ile yapılan
/// yeniden kayıtta aynı kalır (idempotent kayıt, K5); yeni tur yeni kimlik
/// alır.
String generateRunId({Random? random}) {
  final source = random ?? Random.secure();
  final bytes = List<int>.generate(16, (_) => source.nextInt(256));
  // Sürüm 4: 7. baytın üst dört biti 0100.
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  // Varyant RFC 4122: 9. baytın üst iki biti 10.
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')];
  return '${hex.sublist(0, 4).join()}-${hex.sublist(4, 6).join()}-'
      '${hex.sublist(6, 8).join()}-${hex.sublist(8, 10).join()}-'
      '${hex.sublist(10).join()}';
}
