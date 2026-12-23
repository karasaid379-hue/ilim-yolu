/// Avatar hattının metinsiz hata ve güvenlik sayaçları (plan §8.1).
///
/// Yalnız sınıf kodu yazılır: metin, yetki, model yanıtı, kurulum kimliği ya
/// da IP hiçbir alana girmez. İşletim hataları ile güvenlik olayları ayrı
/// sınıflardır ve ayrı sayılır.
library;

import 'dart:io' show stderr;

/// Güvenlik olayı.
enum AvatarSecurityEvent {
  /// Yetki bozuk, imzası geçersiz, anahtarı bilinmiyor ya da kitlesi yanlış.
  consentSignatureInvalid('consent_signature_invalid'),

  /// Yetki başka bir kişiye ya da cihaza bağlı.
  consentBindingMismatch('consent_binding_mismatch'),

  /// İptal edilmiş yetki kullanıldı.
  consentRevokedUsed('consent_revoked_used'),

  /// İstekte izin listesi dışında alan ya da parametre.
  requestFieldRejected('request_field_rejected');

  const AvatarSecurityEvent(this.code);

  /// Makine kodu.
  final String code;
}

/// İşletim hatası.
enum AvatarOperationError {
  /// Sağlayıcı beklenmedik biçimde düştü.
  providerCrash('provider_crash'),

  /// Katalog yüklenemedi.
  catalogLoadFailed('catalog_load_failed'),

  /// Harcama defteri ya da sayaç hatası.
  ledgerError('ledger_error'),

  /// Yukarıdaki sınıflara girmeyen beklenmedik hata (ör. iptal deposu).
  internalError('internal_error');

  const AvatarOperationError(this.code);

  /// Makine kodu.
  final String code;
}

/// Bellekte, metinsiz olay sayacı.
final class AvatarEventLog {
  /// [sink] testte yakalamak için değiştirilir (varsayılan stderr).
  AvatarEventLog({void Function(String line)? sink})
    : _sink = sink ?? _stderrSink;

  static void _stderrSink(String line) => stderr.writeln(line);

  final void Function(String line) _sink;
  final Map<AvatarSecurityEvent, int> _security = {};
  final Map<AvatarOperationError, int> _operations = {};

  /// Güvenlik olayı kaydeder.
  void security(AvatarSecurityEvent event) {
    _security[event] = securityCount(event) + 1;
    _sink('avatar_security: ${event.code}');
  }

  /// İşletim hatası kaydeder.
  void operation(AvatarOperationError error) {
    _operations[error] = operationCount(error) + 1;
    _sink('avatar_error: ${error.code}');
  }

  /// Süreç başından beri olay sayısı.
  int securityCount(AvatarSecurityEvent event) => _security[event] ?? 0;

  /// Süreç başından beri hata sayısı.
  int operationCount(AvatarOperationError error) => _operations[error] ?? 0;
}
