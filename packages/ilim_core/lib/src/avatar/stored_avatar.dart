/// Cihazda saklanan avatar değeri (B6-A7; plan §7).
///
/// `profiles.avatar_id` iki biçimden birini tutar: yerleşik avatarın kısa adı
/// (`dede`, `amblem-hatem` ...) ya da kanonik JSON ([AvatarCodec]). Biçim hem
/// yazarken hem okurken doğrulanır. Şema göçü yoktur.
///
/// - **Gösterim ve uygulama açılışı hiçbir zaman yazmaz.** Bu dosyadaki
///   okuma ve çözme işlevleri saf işlevlerdir; hiçbirinin yan etkisi yoktur.
/// - [StoredUnreadable] kayıt hatem olarak gösterilir ve otomatik kayıtla
///   **üzerine yazılmaz** (ham değer korunur).
/// - Bilinmeyen bir kimlik (ileri sürümden gelmiş ya da bozuk) ya da kişi
///   türüyle uyumsuz parça, o yuvanın (türe göre) varsayılanıyla **yalnız
///   gösterimde** çözülür ([resolveSpecForDisplay]); kayda yazılmaz.
///   Kaldırılmış (`retired`) parçalar çizimde korunur.
library;

import '../user/theme.dart';
import 'avatar_catalog.dart';
import 'avatar_codec.dart';
import 'avatar_spec.dart';
import 'avatar_validator.dart';

/// Saklanan avatar değerinin okunmuş hâli.
sealed class StoredAvatar {
  const StoredAvatar();

  /// [raw] saklanan değerini okur. Hiçbir zaman istisna atmaz ve yazmaz.
  factory StoredAvatar.parse(String raw) {
    final builtIn = AvatarId.tryParse(raw);
    if (builtIn != null) return StoredBuiltIn(builtIn);
    final trimmedStart = raw.isEmpty ? '' : raw[0];
    if (trimmedStart == '{') {
      final parsed = AvatarCodec.decodeSpec(raw);
      final spec = parsed.value;
      if (spec != null) return StoredComposed(spec);
    }
    return StoredUnreadable(raw);
  }

  /// Gösterim kaynağı: yerleşik avatar, çözülmüş birleşik avatar ya da (okunamayan kayıtta) hatem.
  AvatarSource toDisplaySource({AvatarCatalog? catalog});
}

/// Yerleşik avatar.
final class StoredBuiltIn extends StoredAvatar {
  /// Yerleşik avatar kaydı.
  const StoredBuiltIn(this.id);

  /// Avatar kimliği.
  final AvatarId id;

  @override
  AvatarSource toDisplaySource({AvatarCatalog? catalog}) => BuiltInAvatar(id);

  @override
  bool operator ==(Object other) => other is StoredBuiltIn && other.id == id;

  @override
  int get hashCode => Object.hash(StoredBuiltIn, id);
}

/// Parçalardan kurulmuş avatar.
final class StoredComposed extends StoredAvatar {
  /// Birleşik avatar kaydı.
  const StoredComposed(this.spec);

  /// Okunan belirtim (kimlikler katalogda olmayabilir; bkz. gösterim).
  final AvatarSpec spec;

  @override
  AvatarSource toDisplaySource({AvatarCatalog? catalog}) =>
      ComposedAvatar(resolveSpecForDisplay(spec, catalog: catalog));

  @override
  bool operator ==(Object other) =>
      other is StoredComposed && other.spec == spec;

  @override
  int get hashCode => Object.hash(StoredComposed, spec);
}

/// Okunamayan kayıt: bozuk, kanonik olmayan ya da ileri sürümden.
final class StoredUnreadable extends StoredAvatar {
  /// Okunamayan kayıt; [raw] aynen korunur.
  const StoredUnreadable(this.raw);

  /// Saklanan ham değer (otomatik kayıtla üzerine yazılmaz).
  final String raw;

  @override
  AvatarSource toDisplaySource({AvatarCatalog? catalog}) =>
      const BuiltInAvatar(AvatarId.amblemHatem);

  @override
  bool operator ==(Object other) =>
      other is StoredUnreadable && other.raw == raw;

  @override
  int get hashCode => Object.hash(StoredUnreadable, raw);
}

/// [spec]'i yalnız **gösterim** için çözer; kayda yazılmaz.
///
/// Katalogda olmayan, başka yuvaya ait ya da kayıttaki kişi türünde
/// kullanılamayan kimlik, o yuvanın (kişi türüne göre) varsayılanıyla
/// değiştirilir (aksesuarda varsayılan "yok" olduğundan o aksesuar atılır).
/// Kaldırılmış parçalar korunur: çizimleri silinmez. Katalog, belirtimin
/// sürümünden ya da (tanınmayan ileri sürümde) güncel katalogdan seçilir.
AvatarSpec resolveSpecForDisplay(AvatarSpec spec, {AvatarCatalog? catalog}) {
  final cat =
      catalog ??
      AvatarCatalog.forVersion(spec.catalogVersion) ??
      AvatarCatalog.current;
  String pick(AvatarSlot slot, String id, [String? figureId]) {
    final part = cat.byId(id);
    final usable =
        part != null &&
        part.slot == slot &&
        (figureId == null || part.allowsFigure(figureId));
    return usable ? id : cat.defaultFor(slot, figureId: figureId);
  }

  switch (spec) {
    case CharacterSpec():
      final figure = pick(AvatarSlot.figure, spec.figureId);
      return CharacterSpec(
        catalogVersion: spec.catalogVersion,
        figureId: figure,
        hairColorId: pick(AvatarSlot.hairColor, spec.hairColorId, figure),
        skinToneId: pick(AvatarSlot.skinTone, spec.skinToneId, figure),
        hairId: pick(AvatarSlot.hair, spec.hairId, figure),
        headwearId: pick(AvatarSlot.headwear, spec.headwearId, figure),
        facialHairId: pick(AvatarSlot.facialHair, spec.facialHairId, figure),
        faceId: pick(AvatarSlot.face, spec.faceId, figure),
        outfitId: pick(AvatarSlot.outfit, spec.outfitId),
        accessoryIds: [
          for (final id in spec.accessoryIds)
            if (cat.byId(id)?.slot == AvatarSlot.accessory) id,
        ],
        paletteId: pick(AvatarSlot.palette, spec.paletteId),
        backgroundId: pick(AvatarSlot.background, spec.backgroundId),
      );
    case EmblemSpec():
      return EmblemSpec(
        catalogVersion: spec.catalogVersion,
        motifId: pick(AvatarSlot.motif, spec.motifId),
        patternId: pick(AvatarSlot.pattern, spec.patternId),
        frameId: pick(AvatarSlot.frame, spec.frameId),
        paletteId: pick(AvatarSlot.palette, spec.paletteId),
      );
  }
}

/// [raw]'ın `profiles.avatar_id` olarak **yazılabilir** olup olmadığı.
///
/// Yazılabilir değer ya yerleşik avatarın kısa adıdır ya da doğrulayıcıdan
/// geçen, kanonik (yeniden kodlanınca aynı metin) ve en çok
/// [kAvatarCanonicalMaxLength] karakterlik birleşik avatar JSON'udur. Boş,
/// aşırı uzun, okunamayan ya da kanonik olmayan değer yazılamaz. Saf işlevdir.
///
/// Kaldırılmış parça yalnız [replacing] (yerine yazılacak kayıttaki ham
/// değer) içinde zaten varsa yazılabilir. [catalog] verilmezse belirtimin
/// sürümündeki katalog kullanılır.
bool isWritableAvatarValue(
  String raw, {
  String? replacing,
  AvatarCatalog? catalog,
}) {
  if (raw.isEmpty || raw.length > kAvatarCanonicalMaxLength) return false;
  return switch (StoredAvatar.parse(raw)) {
    StoredBuiltIn() => true,
    StoredComposed(:final spec) =>
      encodeComposedForWrite(
            spec,
            keeping: switch (replacing == null
                ? null
                : StoredAvatar.parse(replacing)) {
              StoredComposed(:final spec) => spec,
              _ => null,
            },
            catalog: catalog,
          ) ==
          raw,
    StoredUnreadable() => false,
  };
}

/// [spec]'i saklanacak kanonik JSON'a çevirir; yazmadan önce doğrular.
///
/// Sürüm tanınmıyorsa, doğrulama başarısızsa ya da 512 karakter aşılıyorsa
/// `null` döner (yazılmaz). [allowRetired], mevcut avatarı değiştirmeden
/// yeniden yazarken kaldırılmış parçaları kabul eder. [keeping] yerine
/// yazılacak avatardır: yalnız onda zaten bulunan kaldırılmış parçalar
/// korunabilir. [catalog] verilmezse belirtimin sürümündeki katalog
/// kullanılır.
String? encodeComposedForWrite(
  AvatarSpec spec, {
  bool allowRetired = false,
  AvatarSpec? keeping,
  AvatarCatalog? catalog,
}) {
  final validator = catalog != null
      ? AvatarSpecValidator(catalog)
      : AvatarSpecValidator.forVersion(spec.catalogVersion);
  if (validator == null) return null;
  final validation = validator.validateSpec(
    spec,
    allowRetired: allowRetired || keeping != null,
  );
  if (!validation.isValid) return null;
  if (!allowRetired && keeping != null) {
    final kept = {for (final e in keeping.entries) e.id};
    final added = spec.entries.any(
      (e) =>
          (validator.catalog.byId(e.id)?.retired ?? false) &&
          !kept.contains(e.id),
    );
    if (added) return null;
  }
  final json = AvatarCodec.encodeSpec(spec);
  return json.length <= kAvatarCanonicalMaxLength ? json : null;
}
