/// Avatar metin korumaları: plan §8.1 adım 6–13 (B6-D4).
///
/// Saf ve sağlayıcıdan bağımsızdır. Kurallar `ilim_core`'dan ve Akıllı
/// Rehber korumalarından gelir; burada yalnız sıra ve kategori seçimi vardır.
/// Riskli metin **ayıklanıp gönderilmez**, reddedilir. Sonuç eşleşen parçayı
/// taşımaz; hiçbir şey loglanmaz.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import '../../assistant/guard/inappropriate_filter.dart';
import '../../assistant/guard/server_pii_guard.dart';
import '../../assistant/guard/turkish_text.dart';
import 'avatar_off_topic.dart';

/// Akıllı Rehber korumasının avatarda kullanılan türleri. Okul türü seçilmez:
/// "öğrenciyim", "sınıfımda 30 çocuk var" bir yetişkin için kişisel bilgi
/// değildir; çocuk işareti ayrı adımdır, okul adı `AvatarPiiRules`
/// (kurum adı) ile yakalanır.
final Set<PiiKind> kAvatarServerPiiKinds = Set.unmodifiable(
  {...kAllPiiKinds}..remove(PiiKind.school),
);

/// "sokak hayvanları" adres değildir.
final RegExp _streetAnimals = RegExp(r'\bsokak (?=hayvan|kedi|kopek)');

/// Denetim sonucu.
final class AvatarTextVerdict {
  const AvatarTextVerdict._(
    this.status, {
    this.cleanText = '',
    this.piiCategories = const {},
  });

  /// Ret durumu; geçtiyse `null`.
  final AvatarApiStatus? status;

  /// Geçen metnin normalleştirilmiş hâli; reddedildiyse boş.
  final String cleanText;

  /// Bulunan kişisel bilgi sınıfları (yalnız `rejectedPii`).
  final Set<AvatarPiiCategory> piiCategories;

  /// Metin geçti mi.
  bool get passed => status == null;

  @override
  String toString() => 'AvatarTextVerdict(${status?.name ?? 'ok'})';
}

/// Avatar metin koruması.
final class AvatarTextGuard {
  /// Bir koruma oluşturur.
  const AvatarTextGuard({
    required this.inappropriate,
    this.serverPii = const ServerPiiGuard(),
  });

  /// Uygunsuz sözcük süzgeci.
  final InappropriateFilter inappropriate;

  /// Akıllı Rehber kişisel bilgi koruması.
  final ServerPiiGuard serverPii;

  /// Normalleştirmeden önceki en uzun ham metin (UTF-16 birimi).
  static const int maxRawLength = 2000;

  /// [rawText] metnini sırayla denetler.
  AvatarTextVerdict check(String rawText) {
    AvatarTextVerdict no(AvatarApiStatus status) => AvatarTextVerdict._(status);

    if (rawText.length > maxRawLength) {
      return no(AvatarApiStatus.rejectedTooLong);
    }
    // Satır sonu istemciyle aynı biçimde ". " olur.
    final text = joinAvatarLines(normalizeAssistantText(rawText).trim());
    if (isAvatarTextTooLong(text)) return no(AvatarApiStatus.rejectedTooLong);
    if (hasAvatarChildSignal(text)) {
      return no(AvatarApiStatus.rejectedChildSignal);
    }
    final categories = piiCategories(text);
    if (categories.isNotEmpty) {
      return AvatarTextVerdict._(
        AvatarApiStatus.rejectedPii,
        piiCategories: categories,
      );
    }
    if (findSensitiveCategories(text).isNotEmpty) {
      return no(AvatarApiStatus.rejectedSensitive);
    }
    if (!isMeaningful(text)) return no(AvatarApiStatus.nothingToSend);
    if (inappropriate.matches(text)) {
      return no(AvatarApiStatus.rejectedInappropriate);
    }
    if (detectAvatarOffTopic(text) != null) {
      return no(AvatarApiStatus.rejectedOffTopic);
    }
    return AvatarTextVerdict._(null, cleanText: text);
  }

  /// İki korumanın birleşik kişisel bilgi sonucu.
  Set<AvatarPiiCategory> piiCategories(String text) {
    final found = AvatarPiiRules.findCategories(text);
    final server = [
      serverPii.detect(
        text,
        kinds: {...kAvatarServerPiiKinds}..remove(PiiKind.address),
      ),
      serverPii.detect(
        foldTurkish(text).replaceAll(_streetAnimals, ''),
        kinds: const {PiiKind.address},
      ),
    ];
    return {
      ...found,
      for (final kind in server)
        if (kind != null) _category(kind),
    };
  }

  static AvatarPiiCategory _category(PiiKind kind) => switch (kind) {
    PiiKind.email => AvatarPiiCategory.email,
    PiiKind.phone ||
    PiiKind.nationalId ||
    PiiKind.iban => AvatarPiiCategory.phone,
    PiiKind.address => AvatarPiiCategory.address,
    PiiKind.age => AvatarPiiCategory.age,
    PiiKind.name => AvatarPiiCategory.personName,
    PiiKind.school => AvatarPiiCategory.institutionName,
    PiiKind.handle => AvatarPiiCategory.handle,
    PiiKind.link => AvatarPiiCategory.url,
  };
}
