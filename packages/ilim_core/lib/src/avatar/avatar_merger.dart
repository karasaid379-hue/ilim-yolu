/// `AvatarDraft → AvatarSpec` birleştirme (B6-A5; plan §5.1).
///
/// Taslak **yalnız kendi alanlarını** değiştirir. `figureId`, `hairColorId`,
/// `skinToneId`, `hairId`, `headwearId`, `facialHairId` ve `faceId` her zaman
/// yerelden gelir ve şu öncelikle çözülür ([ResolvedLocalAvatar.resolve]):
/// 1. Bu oturumda verilmiş açık tercih (seçici ya da cihazda yakalanan
///    sözcük).
/// 2. Mevcut birleşik avatardaki değer.
/// 3. Kişi türünün varsayılanı.
///
/// Kişi türünün varsayılanı **yoktur**: seçilmemişse karakter kurulmaz.
library;

import 'avatar_catalog.dart';
import 'avatar_local_fields.dart';
import 'avatar_spec.dart';
import 'avatar_validator.dart';

/// Taslak birleştirici.
final class AvatarDraftMerger {
  /// [catalog] kataloğuna göre birleştirir ve sonucu doğrular.
  const AvatarDraftMerger(this.catalog);

  /// Birleştirmenin dayandığı katalog.
  final AvatarCatalog catalog;

  /// [accessoryId] aksesuarı [local]'daki cihazda kalan parçalardan biriyle
  /// uyumsuz mu (`incompatibleWith`, iki yönde; ör. kulaklık ile hasır şapka).
  bool conflictsWithLocal(String accessoryId, ResolvedLocalAvatar local) {
    bool forbids(String owner, String other) =>
        catalog
            .byId(owner)
            ?.incompatibleWith
            .any((pattern) => avatarPatternMatches(pattern, other)) ??
        false;
    return [
      local.figureId,
      local.hairColorId,
      local.skinToneId,
      local.hairId,
      local.headwearId,
      local.facialHairId,
      local.faceId,
    ].any((id) => forbids(accessoryId, id) || forbids(id, accessoryId));
  }

  /// [draft]'ı çözülmüş yerel alanlarla birleştirir. Sonuç katalog
  /// doğrulamasından geçmezse (ör. taslak parçası, cihazdaki bir parçayla
  /// uyumsuz) `null` döner; çağıran o öneriyi atar. Karakter taslağı için
  /// [local] `null` ise (kişi türü seçilmemiş) sonuç `null`'dır; amblem yerel
  /// alan istemez.
  ///
  /// Cihazdaki bir parçayla uyumsuz **aksesuar** taslağı reddettirmez: yerel
  /// parça korunur, aksesuar düşürülür ([conflictsWithLocal]).
  AvatarSpec? merge(AvatarDraft draft, ResolvedLocalAvatar? local) {
    final AvatarSpec spec;
    switch (draft) {
      case CharacterDraft():
        if (local == null) return null;
        spec = CharacterSpec(
          catalogVersion: catalog.version,
          figureId: local.figureId,
          hairColorId: local.hairColorId,
          skinToneId: local.skinToneId,
          hairId: local.hairId,
          headwearId: local.headwearId,
          facialHairId: local.facialHairId,
          faceId: local.faceId,
          outfitId: draft.outfitId,
          accessoryIds: [
            for (final id in draft.accessoryIds)
              if (!conflictsWithLocal(id, local)) id,
          ],
          paletteId: draft.paletteId,
          backgroundId: draft.backgroundId,
        );
      case EmblemDraft():
        spec = EmblemSpec(
          catalogVersion: catalog.version,
          motifId: draft.motifId,
          patternId: draft.patternId,
          frameId: draft.frameId,
          paletteId: draft.paletteId,
        );
    }
    // Taslağın kendi parçaları katı doğrulanır (kaldırılmış parça sunulmaz);
    // cihazdaki mevcut avatardan gelen kaldırılmış parçalar korunur.
    final validator = AvatarSpecValidator(catalog);
    if (!validator.validateDraft(draft).isValid) return null;
    return validator.validateSpec(spec, allowRetired: true).isValid
        ? spec
        : null;
  }

  /// Oturum tercihi ve mevcut avatardan yerel alanları çözüp birleştirir.
  AvatarSpec? mergeResolving(
    AvatarDraft draft, {
    AvatarLocalFields session = const AvatarLocalFields(),
    CharacterSpec? existing,
  }) => merge(
    draft,
    ResolvedLocalAvatar.resolve(
      catalog: catalog,
      session: session,
      existing: existing,
    ),
  );
}
