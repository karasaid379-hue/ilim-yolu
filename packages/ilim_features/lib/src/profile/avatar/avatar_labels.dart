/// Avatar oluşturucunun ekran metinleri (ARB'den).
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';

import 'avatar_part_names.dart';

export 'avatar_part_names.dart';

/// Kimliğin adı; katalogda olmayan (ileri sürümden) kimlikte kimliğin kendisi.
String partLabel(AppLocalizations l10n, String id) =>
    avatarPartName(l10n, id) ?? id;

/// Bölüm adı.
String avatarSectionName(AppLocalizations l10n, AvatarSlot slot) =>
    switch (slot) {
      AvatarSlot.skinTone => l10n.avatarSectionSkin,
      AvatarSlot.face => l10n.avatarSectionFace,
      AvatarSlot.hair => l10n.avatarSectionHair,
      AvatarSlot.hairColor => l10n.avatarSectionHairColor,
      AvatarSlot.headwear => l10n.avatarSectionHeadwear,
      AvatarSlot.facialHair => l10n.avatarSectionFacialHair,
      AvatarSlot.outfit => l10n.avatarSectionOutfit,
      AvatarSlot.accessory => l10n.avatarSectionAccessory,
      AvatarSlot.palette => l10n.avatarSectionPalette,
      AvatarSlot.background => l10n.avatarSectionBackground,
      AvatarSlot.motif => l10n.avatarSectionMotif,
      AvatarSlot.pattern => l10n.avatarSectionPattern,
      AvatarSlot.frame => l10n.avatarSectionFrame,
      AvatarSlot.figure => l10n.avatarFigureChangeShort,
    };

/// [blockingId] parçası yüzünden seçilemeyen seçeneğin nedeni; kendi metni
/// olmayan çiftlerde genel neden.
String avatarBlockedReason(AppLocalizations l10n, String blockingId) =>
    switch (blockingId) {
      'headwear.kasket' => l10n.avatarIncompatibleKasket,
      'headwear.hasir' => l10n.avatarIncompatibleHasir,
      'acc.atki' => l10n.avatarIncompatibleAtki,
      'acc.kulaklik' => l10n.avatarIncompatibleKulaklik,
      _ when blockingId.startsWith('headwear.basortusu') =>
        l10n.avatarIncompatibleBasortusu,
      _ => l10n.avatarIncompatibleOther,
    };

/// Bölüm adlarını "Saç ve başlık" biçiminde birleştirir: ilki olduğu gibi,
/// ötekiler Türkçe küçük harfle.
String avatarSectionList(AppLocalizations l10n, List<AvatarSlot> slots) {
  final names = [
    for (var i = 0; i < slots.length; i++)
      i == 0
          ? avatarSectionName(l10n, slots[i])
          : trLower(avatarSectionName(l10n, slots[i])),
  ];
  if (names.length < 2) return names.join();
  return l10n.avatarListAnd(
    names.sublist(0, names.length - 1).join(', '),
    names.last,
  );
}

/// Avatarın sözle anlatımı (önizleme etiketi).
String avatarSummary(AppLocalizations l10n, AvatarSpec spec) {
  String line(AvatarSlot slot, String value) =>
      l10n.avatarOptionLabel(avatarSectionName(l10n, slot), value);
  final parts = switch (spec) {
    CharacterSpec() => [
      partLabel(l10n, spec.figureId),
      line(AvatarSlot.skinTone, partLabel(l10n, spec.skinToneId)),
      line(AvatarSlot.face, partLabel(l10n, spec.faceId)),
      line(AvatarSlot.hair, partLabel(l10n, spec.hairId)),
      line(AvatarSlot.hairColor, partLabel(l10n, spec.hairColorId)),
      if (spec.headwearId != 'headwear.yok')
        line(AvatarSlot.headwear, partLabel(l10n, spec.headwearId)),
      if (spec.facialHairId != 'beard.yok')
        line(AvatarSlot.facialHair, partLabel(l10n, spec.facialHairId)),
      line(AvatarSlot.outfit, partLabel(l10n, spec.outfitId)),
      if (spec.accessoryIds.isNotEmpty)
        line(
          AvatarSlot.accessory,
          spec.accessoryIds.map((id) => partLabel(l10n, id)).join(', '),
        ),
      line(AvatarSlot.palette, partLabel(l10n, spec.paletteId)),
      line(AvatarSlot.background, partLabel(l10n, spec.backgroundId)),
    ],
    EmblemSpec() => [
      line(AvatarSlot.motif, partLabel(l10n, spec.motifId)),
      line(AvatarSlot.pattern, partLabel(l10n, spec.patternId)),
      line(AvatarSlot.frame, partLabel(l10n, spec.frameId)),
      line(AvatarSlot.palette, partLabel(l10n, spec.paletteId)),
    ],
  };
  return parts.join('. ');
}
