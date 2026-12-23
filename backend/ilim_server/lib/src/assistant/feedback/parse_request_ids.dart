/// "Yanlış anladı" için tek kullanımlık yanıt kimlikleri (B5 görev 22;
/// ADR 0024 §7).
///
/// - Kimlik rastgeledir; metinden türetilmez ve metin taşımaz.
/// - Yalnız bellekte, **15 dk** geçerli, **tek kullanımlık**: ilk geçerli
///   bildirimde tüketilir ve silinir.
/// - Kayıt yalnız sunucunun bildiği sürüm bilgisini tutar (sağlayıcı,
///   model, istem, katalog, şema); kullanıcı metni, kurulum ve IP yoktur.
library;

import 'dart:collection';
import 'dart:math';

import '../util/clock.dart';

/// Bir kimliğin kaydı.
final class ParseRequestRecord {
  /// Bir kayıt oluşturur.
  const ParseRequestRecord({
    required this.providerId,
    required this.modelId,
    required this.promptVersion,
    required this.catalogVersion,
    required this.intentSchemaVersion,
  });

  /// Sağlayıcı.
  final String providerId;

  /// Model.
  final String modelId;

  /// İstem sürümü.
  final String promptVersion;

  /// Katalog sürümü.
  final String catalogVersion;

  /// Şema sürümü.
  final int intentSchemaVersion;
}

final class _Entry {
  _Entry(this.record, this.expiresAt);

  final ParseRequestRecord record;
  final DateTime expiresAt;
}

/// Bellek içi kimlik deposu.
final class ParseRequestIdStore {
  /// Bir depo oluşturur.
  ParseRequestIdStore({
    this.clock = systemClock,
    this.ttl = const Duration(minutes: 15),
    this.maxEntries = 50000,
    Random? random,
  }) : _random = random ?? Random.secure();

  /// Duvar saati.
  final Clock clock;

  /// Geçerlik süresi.
  final Duration ttl;

  /// En çok kayıt; dolunca en eski düşer.
  final int maxEntries;

  final Random _random;
  final LinkedHashMap<String, _Entry> _entries = LinkedHashMap();

  /// Kayıt sayısı.
  int get length => _entries.length;

  /// Yeni bir kimlik verir.
  String issue(ParseRequestRecord record) {
    final now = clock();
    _purge(now);
    while (_entries.length >= maxEntries) {
      _entries.remove(_entries.keys.first);
    }
    final id = List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    _entries[id] = _Entry(record, now.add(ttl));
    return id;
  }

  /// Kimliği tüketir: geçerliyse kaydı döndürür ve siler. Süresi dolmuş,
  /// tüketilmiş ya da hiç verilmemiş kimlikte null.
  ParseRequestRecord? consume(String id) {
    final entry = _entries.remove(id);
    if (entry == null) return null;
    if (!clock().isBefore(entry.expiresAt)) return null;
    return entry.record;
  }

  /// Kayıtlar veriliş sırasıyla durur ve süreleri aynıdır: süresi dolanlar
  /// baştadır. Baştan ayıklanır, ilk geçerli kayıtta durulur; tam tarama
  /// yoktur (amortize O(1)).
  void _purge(DateTime now) {
    while (_entries.isNotEmpty) {
      final oldest = _entries.entries.first;
      if (now.isBefore(oldest.value.expiresAt)) return;
      _entries.remove(oldest.key);
    }
  }
}
