import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Sürüm ve bakım bilgisini verir (kimlik doğrulama gerektirmez).
///
/// Kişisel veri döndürmez. Politika kaydı eksik ya da geçersizse istemciye
/// yalnız genel bir [ApiUnavailableException] gider; neden, veri içermeyen kısa
/// bir kodla yalnız sunucu logunda yazılır.
class VersionEndpoint extends Endpoint {
  /// Tek etkin politika satırının anahtarı (benzersiz indeks).
  static const String activeKey = 'active';

  /// İstemciye giden sabit, genel hata kodu.
  static const String publicErrorCode = 'service_unavailable';

  /// Sunucu logundaki kısa nedenler (değer, tablo adı ya da SQL içermez).
  static const String logMissing = 'version_policy_missing';
  static const String logInvalidVersion = 'version_policy_invalid_version';
  static const String logOrder = 'version_policy_latest_below_minimum';
  static const String logReadFailed = 'version_policy_read_failed';

  /// Geçerli sürüm bilgisini döndürür.
  Future<VersionInfo> get(Session session) async {
    final AppVersionPolicy? policy;
    try {
      policy = await AppVersionPolicy.db.findFirstRow(
        session,
        where: (t) => t.singletonKey.equals(activeKey),
      );
    } on Object {
      // Bağlantı ya da sorgu hatası: istemciye ayrıntı sızmaz; logda yalnız
      // kısa kod yazılır (hatanın kendisi Serverpod sorgu logundadır).
      _fail(session, logReadFailed);
    }

    if (policy == null) _fail(session, logMissing);

    final minimum = AppVersion.tryParse(policy.minimumSupportedAppVersion);
    final latest = AppVersion.tryParse(policy.latestAppVersion);
    if (minimum == null || latest == null) _fail(session, logInvalidVersion);
    if (latest < minimum) _fail(session, logOrder);

    return VersionInfo(
      apiVersion: kApiVersion,
      minimumSupportedAppVersion: policy.minimumSupportedAppVersion,
      latestAppVersion: policy.latestAppVersion,
      maintenance: policy.maintenance,
    );
  }

  Never _fail(Session session, String shortCode) {
    session.log(shortCode, level: LogLevel.error);
    throw ApiUnavailableException(code: publicErrorCode);
  }
}
