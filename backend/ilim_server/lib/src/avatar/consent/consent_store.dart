/// İptal edilen onay yetkileri (plan §3.2).
///
/// Kayıt metin içermez: yalnız `grantId` ve yetkinin sona erme anı. B6'da
/// bellektedir ve **tek sunucu örneği** için yeterlidir; uzak kipte bellek
/// içi depoyla özellik açılamaz (paylaşılan depo gerçek trafik şartıdır).
library;

import '../../assistant/util/clock.dart';

/// İptal deposu.
abstract interface class ConsentStore {
  /// Bütün sunucu örneklerinin paylaştığı kalıcı depo mu.
  bool get isShared;

  /// [grantId] yetkisini [expiresAt] anına kadar iptal listesinde tutar.
  Future<void> revoke(String grantId, {required DateTime expiresAt});

  /// Yetki iptal edilmiş mi.
  Future<bool> isRevoked(String grantId);
}

/// Bellek içi, tek süreçlik depo.
final class InMemoryConsentStore implements ConsentStore {
  /// Bir depo oluşturur.
  InMemoryConsentStore({this.clock = systemClock});

  /// Duvar saati (UTC).
  final Clock clock;

  final Map<String, DateTime> _revoked = {};

  /// Tutulan kayıt sayısı.
  int get length => _revoked.length;

  @override
  bool get isShared => false;

  @override
  Future<void> revoke(String grantId, {required DateTime expiresAt}) async {
    _prune();
    _revoked[grantId] = expiresAt;
  }

  @override
  Future<bool> isRevoked(String grantId) async {
    _prune();
    return _revoked.containsKey(grantId);
  }

  void _prune() {
    final now = clock();
    _revoked.removeWhere((_, expiresAt) => !now.isBefore(expiresAt));
  }
}
