/// Avatar doğrulayıcısı ve farklılık puanı (B6-A3; plan §5.3 ve §5.4).
///
/// Sunucuda ve istemcide **aynı** kod çalışır. Doğrulayıcı katalog üyeliğini
/// sürüme göre, yuva/tür eşleşmesini, kombinasyon kurallarını ve kimlik
/// biçimini (yol ve içerik enjeksiyonu dahil) denetler. Hata kodları tipli
/// olup metin ya da eşleşen değer taşımaz.
library;

import '../user/theme.dart' show AvatarKind;
import 'avatar_catalog.dart';
import 'avatar_codec.dart' show kAvatarMaxAccessories;
import 'avatar_spec.dart';

/// Doğrulama sorunu (metin taşımaz).
enum AvatarIssue {
  /// Belirtimin katalog sürümü doğrulayıcının kataloğuyla uyuşmuyor.
  catalogVersionMismatch,

  /// Kimlik biçimi geçersiz (`../`, `file:`, `http`, `<svg`, `\`, boşluk ...).
  invalidId,

  /// Kimlik katalogda yok.
  unknownPart,

  /// Kimlik başka bir yuvaya ait.
  slotMismatch,

  /// Cihazda kalan (hassas) parça taslakta bulunamaz.
  deviceOnlyPartInDraft,

  /// Kaldırılmış parça yeni seçimde kullanılamaz.
  retiredPart,

  /// İkiden çok aksesuar.
  tooManyAccessories,

  /// İki aksesuar aynı katman grubunda.
  accessoryLayerConflict,

  /// Parça, seçili başka bir parçayla birleşemez (`incompatibleWith`).
  incompatible,

  /// Parça, `compatibleWith` listesinin dışında bir parçayla birleşmiş.
  notCompatible,

  /// Parça, seçili kişi türünde kullanılamaz (`figures`).
  figureMismatch,
}

/// Doğrulama sonucu.
final class AvatarValidation {
  /// Sonuç oluşturur.
  AvatarValidation(Iterable<AvatarIssue> issues)
    : issues = List.unmodifiable(issues);

  /// Bulunan sorunlar (tekrarsız, ilk görülme sırasıyla).
  final List<AvatarIssue> issues;

  /// Hiç sorun yok mu.
  bool get isValid => issues.isEmpty;
}

/// Belirtim ve taslak doğrulayıcısı.
final class AvatarSpecValidator {
  /// [catalog] kataloğuna karşı doğrular.
  const AvatarSpecValidator(this.catalog);

  /// Katalog sürümüne göre doğrulayıcı; tanınmayan sürümde `null`
  /// (`catalogUnsupported`).
  static AvatarSpecValidator? forVersion(int version) {
    final catalog = AvatarCatalog.forVersion(version);
    return catalog == null ? null : AvatarSpecValidator(catalog);
  }

  /// Doğrulamanın dayandığı katalog.
  final AvatarCatalog catalog;

  /// Cihazda saklanacak ya da gösterilecek tam [spec]'i doğrular.
  ///
  /// [allowRetired] doğruysa kaldırılmış parçalar kabul edilir (mevcut bir
  /// avatarı değiştirmeden yeniden yazarken); yeni seçimde yanlıştır.
  AvatarValidation validateSpec(AvatarSpec spec, {bool allowRetired = false}) {
    final issues = <AvatarIssue>{};
    if (spec.catalogVersion != catalog.version) {
      issues.add(AvatarIssue.catalogVersionMismatch);
    }
    _validateEntries(
      spec.entries,
      issues,
      allowRetired: allowRetired,
      draft: false,
    );
    return AvatarValidation(issues);
  }

  /// Sunucudan gelen [draft]'ı doğrular: cihazda kalan parçalar, kaldırılmış
  /// parçalar ve kural ihlalleri reddedilir.
  AvatarValidation validateDraft(AvatarDraft draft) {
    final issues = <AvatarIssue>{};
    _validateEntries(draft.entries, issues, allowRetired: false, draft: true);
    return AvatarValidation(issues);
  }

  void _validateEntries(
    List<({AvatarSlot slot, String id})> entries,
    Set<AvatarIssue> issues, {
    required bool allowRetired,
    required bool draft,
  }) {
    final parts = <AvatarPart>[];
    for (final entry in entries) {
      if (!isValidAvatarPartId(entry.id)) {
        issues.add(AvatarIssue.invalidId);
        continue;
      }
      final part = catalog.byId(entry.id);
      if (part == null) {
        issues.add(AvatarIssue.unknownPart);
        continue;
      }
      if (part.slot != entry.slot) {
        issues.add(AvatarIssue.slotMismatch);
        continue;
      }
      if (draft && part.deviceOnly) {
        issues.add(AvatarIssue.deviceOnlyPartInDraft);
        continue;
      }
      if (part.retired && !allowRetired) issues.add(AvatarIssue.retiredPart);
      parts.add(part);
    }
    if (entries.where((e) => e.slot == AvatarSlot.accessory).length >
        kAvatarMaxAccessories) {
      issues.add(AvatarIssue.tooManyAccessories);
    }
    _validateAccessories(parts, issues);
    _validateCompatibility(parts, issues);
    _validateFigure(parts, issues);
  }

  void _validateFigure(List<AvatarPart> parts, Set<AvatarIssue> issues) {
    final figure = parts
        .where((p) => p.slot == AvatarSlot.figure)
        .map((p) => p.id)
        .firstOrNull;
    if (figure == null) return;
    if (parts.any((p) => !p.allowsFigure(figure))) {
      issues.add(AvatarIssue.figureMismatch);
    }
  }

  void _validateAccessories(List<AvatarPart> parts, Set<AvatarIssue> issues) {
    final accessories = [
      for (final part in parts)
        if (part.slot == AvatarSlot.accessory) part,
    ];
    // Aksesuar kimlikleri belirtimde tekildir (kurucu tekilleştirir); bu
    // yüzden aynı gruptan iki parça her zaman farklı iki aksesuardır.
    final groups = accessories.map((p) => p.layerGroup).toList();
    if (groups.toSet().length != groups.length) {
      issues.add(AvatarIssue.accessoryLayerConflict);
    }
  }

  void _validateCompatibility(List<AvatarPart> parts, Set<AvatarIssue> issues) {
    for (var i = 0; i < parts.length; i++) {
      final part = parts[i];
      for (var j = 0; j < parts.length; j++) {
        if (i == j) continue;
        final other = parts[j];
        if (part.incompatibleWith.any(
          (pattern) => avatarPatternMatches(pattern, other.id),
        )) {
          issues.add(AvatarIssue.incompatible);
        }
      }
      if (part.compatibleWith.isEmpty) continue;
      // İzin listesi yalnız listede adı geçen yuvaları kısıtlar.
      final constrainedSlots = {
        for (final pattern in part.compatibleWith) AvatarSlot.forId(pattern),
      };
      for (var j = 0; j < parts.length; j++) {
        if (i == j) continue;
        final other = parts[j];
        if (!constrainedSlots.contains(other.slot)) continue;
        final allowed = part.compatibleWith.any(
          (pattern) => avatarPatternMatches(pattern, other.id),
        );
        if (!allowed) issues.add(AvatarIssue.notCompatible);
      }
    }
  }
}

/// İki önerinin birbirinden ne kadar farklı olduğunu puanlar (§5.4).
///
/// - Karakter: kıyafet farkı +1, aksesuar kümesi farkı +1, zemin farkı +1.
/// - Amblem: motif farkı +1, desen farkı +1, çerçeve farkı +1.
/// - Palet, ten, yüz ve cihazda kalan öteki alanlar 0 puandır.
///
/// Her öneri çifti için toplam en az [kMinDistinctScore] olmalıdır. Kural
/// yerel ve kural tabanlı adaylara da uygulanır.
abstract final class AvatarDistinctness {
  /// Bir çiftin "farklı" sayılması için en az puan.
  static const int kMinDistinctScore = 2;

  /// Her öneri adedi: tam bir sonuç 3 farklı öneridir.
  static const int kSuggestionCount = 3;

  /// [a] ile [b] arasındaki farklılık puanı (0–3). Türleri farklı iki avatar
  /// karşılaştırılamaz; en yüksek puan (3) sayılır.
  static int score(AvatarScoredFields a, AvatarScoredFields b) {
    if (a.kind != b.kind) return 3;
    var points = 0;
    switch (a.kind) {
      case AvatarKind.character:
        if (a.outfit != b.outfit) points++;
        if (!_sameSet(a.accessories, b.accessories)) points++;
        if (a.background != b.background) points++;
      case AvatarKind.emblem:
        if (a.motif != b.motif) points++;
        if (a.pattern != b.pattern) points++;
        if (a.frame != b.frame) points++;
    }
    return points;
  }

  /// İki belirtimin puanı.
  static int scoreSpecs(AvatarSpec a, AvatarSpec b) =>
      score(a.scored, b.scored);

  /// İki taslağın puanı.
  static int scoreDrafts(AvatarDraft a, AvatarDraft b) =>
      score(a.scored, b.scored);

  /// [candidate], [others]'ın her birinden en az [kMinDistinctScore] puan
  /// farklı mı.
  static bool isDistinctFromAll(
    AvatarScoredFields candidate,
    Iterable<AvatarScoredFields> others,
  ) => others.every((o) => score(candidate, o) >= kMinDistinctScore);

  /// [items] içindeki her çift yeterince farklı mı.
  static bool allPairsDistinct(List<AvatarScoredFields> items) {
    for (var i = 0; i < items.length; i++) {
      for (var j = i + 1; j < items.length; j++) {
        if (score(items[i], items[j]) < kMinDistinctScore) return false;
      }
    }
    return true;
  }

  static bool _sameSet(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    final set = b.toSet();
    return a.every(set.contains);
  }
}
