/// İmzalı onay yetkisi (`ConsentGrant`; B6-D2; plan §3.2).
///
/// Biçim: `v1.<base64url(JSON alanlar)>.<base64url(HMAC-SHA256)>`. İmza,
/// sunucunun belirli bir bilgilendirme ve politika sürümüne ait onay beyanını
/// kabul ettiğini gösterir; kullanıcının metni okuduğunu **kanıtlamaz**.
///
/// Yetki, anahtar ve alan değerleri hiçbir loga, istisna iletisine ya da
/// `toString`'e girmez.
library;

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../../assistant/pipeline/parse_pipeline.dart' show constantTimeEquals;
import '../../assistant/util/clock.dart';

/// Yetkinin tek kitlesi.
const String kAvatarGrantAudience = 'avatar.suggest';

/// Yetkinin süresi.
const Duration kAvatarGrantTtl = Duration(minutes: 15);

/// İleri tarihli `issuedAt` için saat payı.
const Duration kAvatarGrantClockSkew = Duration(seconds: 60);

/// Kabul edilen en uzun yetki metni.
const int kAvatarGrantMaxLength = 2048;

/// Yetkinin alanları.
final class ConsentClaims {
  /// Alanlar.
  const ConsentClaims({
    required this.grantId,
    required this.subjectId,
    required this.disclosureVersion,
    required this.processingPolicyVersion,
    required this.providerId,
    required this.issuedAt,
    required this.expiresAt,
    required this.audience,
    required this.keyId,
    required this.bindingId,
  });

  /// Tekil yetki kimliği.
  final String grantId;

  /// Yetkinin sahibi.
  final String subjectId;

  /// Onay verilen bilgilendirme sürümü.
  final int disclosureVersion;

  /// Kabul edilen veri işleme politikası sürümü.
  final int processingPolicyVersion;

  /// İşlemi yapan sağlayıcının kimliği.
  final String providerId;

  /// Oluşturma anı (UTC).
  final DateTime issuedAt;

  /// Sona erme anı (UTC).
  final DateTime expiresAt;

  /// Kitle.
  final String audience;

  /// İmza anahtarının sürümü.
  final String keyId;

  /// Cihaz (ve B1'de oturum) bağının HMAC özeti.
  final String bindingId;

  @override
  String toString() => 'ConsentClaims()';
}

/// Ret nedeni.
enum ConsentRejection {
  /// Biçim bozuk.
  malformed,

  /// `keyId` etkin ya da önceki anahtara ait değil.
  unknownKey,

  /// İmza tutmuyor.
  badSignature,

  /// Başka kitle.
  audience,

  /// Süresi geçmiş.
  expired,

  /// İleri tarihli ya da süresi izinden uzun.
  notYetValid,
}

/// Doğrulama sonucu.
sealed class ConsentVerification {
  const ConsentVerification();
}

/// İmza, kitle ve süre geçerli.
final class ConsentVerified extends ConsentVerification {
  /// Bir sonuç.
  const ConsentVerified(this.claims);

  /// Alanlar.
  final ConsentClaims claims;
}

/// Geçersiz.
final class ConsentInvalid extends ConsentVerification {
  /// Bir sonuç.
  const ConsentInvalid(this.reason);

  /// Neden.
  final ConsentRejection reason;

  @override
  String toString() => 'ConsentInvalid(${reason.name})';
}

/// Yeni üretilen yetki.
final class IssuedConsent {
  /// Bir sonuç.
  const IssuedConsent(this.token, this.claims);

  /// İstemciye giden opak metin.
  final String token;

  /// Alanlar.
  final ConsentClaims claims;

  @override
  String toString() => 'IssuedConsent()';
}

final class _Key {
  _Key(String secret) : _hmac = Hmac(sha256, utf8.encode(secret)) {
    id = _hmac
        .convert(utf8.encode('ilim-avatar-key-id'))
        .toString()
        .substring(0, 16);
  }

  final Hmac _hmac;
  late final String id;

  String mac(String data) =>
      base64Url.encode(_hmac.convert(utf8.encode(data)).bytes);
}

/// Yetkiyi imzalar ve doğrular.
final class ConsentGrantSigner {
  /// [activeKey] yeni yetkileri imzalar; [previousKey] yalnız doğrular.
  ConsentGrantSigner({
    required String activeKey,
    String? previousKey,
    this.clock = systemClock,
    Random? random,
  }) : _active = _Key(activeKey),
       _previous = previousKey == null ? null : _Key(previousKey),
       _random = random ?? Random.secure();

  static const String _version = 'v1';

  /// Duvar saati (UTC).
  final Clock clock;

  final _Key _active;
  final _Key? _previous;
  final Random _random;

  DateTime _now() => DateTime.fromMillisecondsSinceEpoch(
    clock().millisecondsSinceEpoch,
    isUtc: true,
  );

  /// Etkin anahtarla 15 dakikalık yetki üretir. [audience] yalnız testte
  /// değiştirilir.
  IssuedConsent issue({
    required String subjectId,
    required String installId,
    required int disclosureVersion,
    required int processingPolicyVersion,
    required String providerId,
    String? sessionId,
    String audience = kAvatarGrantAudience,
  }) {
    final issuedAt = _now();
    final claims = ConsentClaims(
      grantId: List.generate(
        16,
        (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
      subjectId: subjectId,
      disclosureVersion: disclosureVersion,
      processingPolicyVersion: processingPolicyVersion,
      providerId: providerId,
      issuedAt: issuedAt,
      expiresAt: issuedAt.add(kAvatarGrantTtl),
      audience: audience,
      keyId: _active.id,
      bindingId: _binding(_active, installId, sessionId),
    );
    final payload = base64Url.encode(
      utf8.encode(
        jsonEncode({
          'grantId': claims.grantId,
          'subjectId': claims.subjectId,
          'disclosureVersion': claims.disclosureVersion,
          'processingPolicyVersion': claims.processingPolicyVersion,
          'providerId': claims.providerId,
          'issuedAt': claims.issuedAt.millisecondsSinceEpoch,
          'expiresAt': claims.expiresAt.millisecondsSinceEpoch,
          'audience': claims.audience,
          'keyId': claims.keyId,
          'bindingId': claims.bindingId,
        }),
      ),
    );
    final signed = '$_version.$payload';
    return IssuedConsent('$signed.${_active.mac(signed)}', claims);
  }

  /// İmza, anahtar, kitle ve süre denetimi. İptal, sahip ve cihaz bağı
  /// çağıranın işidir.
  ConsentVerification verify(String token) {
    const malformed = ConsentInvalid(ConsentRejection.malformed);
    if (token.length > kAvatarGrantMaxLength) return malformed;
    final parts = token.split('.');
    if (parts.length != 3 || parts[0] != _version) return malformed;
    final claims = _decode(parts[1]);
    if (claims == null) return malformed;
    final key = _keyFor(claims.keyId);
    if (key == null) return const ConsentInvalid(ConsentRejection.unknownKey);
    if (!constantTimeEquals(key.mac('${parts[0]}.${parts[1]}'), parts[2])) {
      return const ConsentInvalid(ConsentRejection.badSignature);
    }
    if (claims.audience != kAvatarGrantAudience) {
      return const ConsentInvalid(ConsentRejection.audience);
    }
    final now = _now();
    if (claims.issuedAt.isAfter(now.add(kAvatarGrantClockSkew)) ||
        claims.expiresAt.difference(claims.issuedAt) > kAvatarGrantTtl) {
      return const ConsentInvalid(ConsentRejection.notYetValid);
    }
    if (!now.isBefore(claims.expiresAt)) {
      return const ConsentInvalid(ConsentRejection.expired);
    }
    return ConsentVerified(claims);
  }

  /// Doğrulanmış yetki bu kurulum (ve oturum) için mi.
  bool isBoundTo(
    ConsentClaims claims, {
    required String installId,
    String? sessionId,
  }) {
    final key = _keyFor(claims.keyId);
    return key != null &&
        constantTimeEquals(
          claims.bindingId,
          _binding(key, installId, sessionId),
        );
  }

  _Key? _keyFor(String keyId) {
    if (keyId == _active.id) return _active;
    final previous = _previous;
    return previous != null && keyId == previous.id ? previous : null;
  }

  static String _binding(_Key key, String installId, String? sessionId) =>
      key.mac('ilim-avatar-binding\u0000$installId\u0000${sessionId ?? ''}');

  static ConsentClaims? _decode(String payload) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(base64Url.decode(payload)));
    } on FormatException {
      return null;
    }
    if (json case {
      'grantId': final String grantId,
      'subjectId': final String subjectId,
      'disclosureVersion': final int disclosureVersion,
      'processingPolicyVersion': final int processingPolicyVersion,
      'providerId': final String providerId,
      'issuedAt': final int issuedAt,
      'expiresAt': final int expiresAt,
      'audience': final String audience,
      'keyId': final String keyId,
      'bindingId': final String bindingId,
    }) {
      // Aralık dışı değer DateTime'ı düşürmesin.
      const limit = 8640000000000000;
      if (issuedAt.abs() > limit || expiresAt.abs() > limit) return null;
      DateTime at(int ms) =>
          DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
      return ConsentClaims(
        grantId: grantId,
        subjectId: subjectId,
        disclosureVersion: disclosureVersion,
        processingPolicyVersion: processingPolicyVersion,
        providerId: providerId,
        issuedAt: at(issuedAt),
        expiresAt: at(expiresAt),
        audience: audience,
        keyId: keyId,
        bindingId: bindingId,
      );
    }
    return null;
  }

  @override
  String toString() => 'ConsentGrantSigner()';
}
