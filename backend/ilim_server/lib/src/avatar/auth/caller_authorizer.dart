/// Çağıranın yetkisi (B6-D2; plan §2.1, §2.2, §8.1 adım 1).
///
/// Yaş uygunluğu **yalnız** buradan gelir; metinden yaş çıkarılmaz. Gerçek
/// kullanıcı yetkisi (`AdultEntitlementAuthorizer`) B1 ile eklenecek. O güne
/// kadar geliştirme ve testte geliştirici belirteci, uzak kipte
/// [ClosedAuthorizer] kullanılır.
library;

import '../../assistant/pipeline/parse_pipeline.dart' show constantTimeEquals;
import '../../assistant/pipeline/request_context.dart';

/// Yetkili çağıran.
final class AvatarCaller {
  /// Bir çağıran oluşturur.
  const AvatarCaller({required this.subjectId, this.sessionId});

  /// Onay yetkisinin sahibi: B1'de hesap/profil, geliştirmede kurulum
  /// kimliği.
  final String subjectId;

  /// B1 oturum kimliği (geliştirmede yok).
  final String? sessionId;

  @override
  String toString() => 'AvatarCaller()';
}

/// Yetki denetimi.
abstract interface class CallerAuthorizer {
  /// Gerçek kullanıcı yetkisini sunucuda doğruluyor mu. `false` olanla uzak
  /// kipte özellik açılamaz.
  bool get isProductionGrade;

  /// Yetkiliyse çağıranı, değilse `null` döner. [installId] yalnız istekte
  /// varsa verilir ve bu aşamada biçimi henüz denetlenmemiştir.
  Future<AvatarCaller?> authorize({
    required RequestContext context,
    String? installId,
  });
}

/// Kimseyi yetkilendirmez (uzak kiplerin varsayılanı).
final class ClosedAuthorizer implements CallerAuthorizer {
  /// Tekil değer.
  const ClosedAuthorizer();

  @override
  bool get isProductionGrade => false;

  @override
  Future<AvatarCaller?> authorize({
    required RequestContext context,
    String? installId,
  }) async => null;
}

/// Geliştirme ve test: geliştirici erişim belirteci (ADR 0024 §10).
final class DevTokenAuthorizer implements CallerAuthorizer {
  /// Bir denetleyici oluşturur.
  const DevTokenAuthorizer(this._token);

  final String _token;

  @override
  bool get isProductionGrade => false;

  @override
  Future<AvatarCaller?> authorize({
    required RequestContext context,
    String? installId,
  }) async {
    final presented = context.devToken;
    if (presented == null || !constantTimeEquals(presented, _token)) {
      return null;
    }
    return AvatarCaller(subjectId: installId ?? '');
  }

  @override
  String toString() => 'DevTokenAuthorizer()';
}
