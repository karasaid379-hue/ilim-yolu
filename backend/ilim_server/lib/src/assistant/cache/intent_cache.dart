/// Niyet önbelleği (B5 görev 16; ADR 0024 §12).
///
/// - Yalnız bellekte; diske, veritabanına ve loga yazılmaz.
/// - En çok 5.000 kayıt, 24 sa TTL, LRU ve ek bayt sınırı.
/// - Anahtar: HMAC(temizlenmiş metin) + sağlayıcı + model + istem sürümü +
///   sağlayıcı istek ayarları (`requestSettings`: düşünme biçimi, şema/JSON
///   kipi, `strict`) + katalog sürümü + şema sürümü. Düz metin anahtarda
///   tutulmaz; gizli anahtar süreç ömrü boyunca geçerlidir. İstek ayarları
///   bugün süreç ömrünce sabittir (sağlayıcı bir kez kurulur); yine de
///   kapsamdadır ki biçim değişince eski biçimin sonucu dönmesin.
/// - Değer yalnız çıktı kapısından geçmiş başarılı niyetin kanonik JSON'udur
///   (`OutputAccepted`); ret, hata ve geçersiz çıktı önbelleğe girmez.
library;

import 'dart:collection';
import 'dart:convert';

import '../guard/turkish_text.dart';
import '../output/intent_output_gate.dart';
import '../util/clock.dart';
import '../util/hmac_keyer.dart';

/// Önbellek anahtarının sürüm bileşenleri.
final class IntentCacheScope {
  /// Bir kapsam oluşturur.
  const IntentCacheScope({
    required this.providerId,
    required this.modelId,
    required this.promptVersion,
    required this.requestSettings,
    required this.catalogVersion,
    required this.intentSchemaVersion,
  });

  /// Sağlayıcı.
  final String providerId;

  /// Model.
  final String modelId;

  /// İstem sürümü.
  final String promptVersion;

  /// Sağlayıcı istek biçimi ayarları (`LlmProvider.requestSettings`).
  final String requestSettings;

  /// Katalog sürümü (parmak izi).
  final String catalogVersion;

  /// Niyet şeması sürümü.
  final int intentSchemaVersion;
}

final class _Entry {
  _Entry(this.intentJson, this.storedAt, this.bytes);

  final String intentJson;
  final DateTime storedAt;
  final int bytes;
}

/// Bellek içi LRU niyet önbelleği.
final class IntentCache {
  /// Bir önbellek oluşturur. Varsayılanlar ADR 0024 §12 değerleridir;
  /// [maxBytes] anahtar ve değerlerin UTF-8 toplamıdır.
  IntentCache({
    required this.keyer,
    this.clock = systemClock,
    this.maxEntries = 5000,
    this.ttl = const Duration(hours: 24),
    this.maxBytes = 4 * 1024 * 1024,
  });

  /// Süreç ömrü gizli anahtarı.
  final HmacKeyer keyer;

  /// Duvar saati.
  final Clock clock;

  /// En çok kayıt.
  final int maxEntries;

  /// Yaşam süresi.
  final Duration ttl;

  /// En çok bayt.
  final int maxBytes;

  // LinkedHashMap ekleme sırasını korur: ilk kayıt en eski kullanılandır.
  final LinkedHashMap<String, _Entry> _entries = LinkedHashMap();
  int _bytes = 0;

  /// Kayıt sayısı.
  int get length => _entries.length;

  /// Toplam bayt.
  int get bytes => _bytes;

  /// [cleanText] için önbellek anahtarı. Büyük/küçük harf ve fazla boşluk
  /// anahtarı değiştirmez (Türkçe kurallarıyla küçültülür).
  String keyFor(String cleanText, IntentCacheScope scope) {
    final normalized = turkishLower(
      cleanText.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    return [
      keyer.key('cache-text', normalized),
      scope.providerId,
      scope.modelId,
      scope.promptVersion,
      scope.requestSettings,
      scope.catalogVersion,
      '${scope.intentSchemaVersion}',
    ].join('|');
  }

  /// İsabet varsa kanonik niyet JSON'u; yoksa ya da süresi dolduysa null.
  String? get(String cleanText, IntentCacheScope scope) {
    final key = keyFor(cleanText, scope);
    final entry = _entries.remove(key);
    if (entry == null) return null;
    if (clock().difference(entry.storedAt) >= ttl) {
      _bytes -= entry.bytes;
      return null;
    }
    _entries[key] = entry; // En son kullanılan sona.
    return entry.intentJson;
  }

  /// Çıktı kapısından geçmiş sonucu saklar.
  void put(String cleanText, IntentCacheScope scope, OutputAccepted accepted) {
    final key = keyFor(cleanText, scope);
    final json = jsonEncode(accepted.intentJson);
    final size = utf8.encode(key).length + utf8.encode(json).length;
    if (size > maxBytes) return;
    final old = _entries.remove(key);
    if (old != null) _bytes -= old.bytes;
    _entries[key] = _Entry(json, clock(), size);
    _bytes += size;
    _evict();
  }

  /// Bütün kayıtları siler.
  void clear() {
    _entries.clear();
    _bytes = 0;
  }

  void _evict() {
    final now = clock();
    _entries.removeWhere((_, e) {
      final expired = now.difference(e.storedAt) >= ttl;
      if (expired) _bytes -= e.bytes;
      return expired;
    });
    while (_entries.length > maxEntries || _bytes > maxBytes) {
      final oldest = _entries.keys.first;
      _bytes -= _entries.remove(oldest)!.bytes;
    }
  }
}
