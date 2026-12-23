import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('katalogdaki her kimliğin Türkçe adı vardır', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    final missing = [
      for (final part in AvatarCatalog.current.parts)
        if (avatarPartName(l10n, part.id)?.trim().isEmpty ?? true) part.id,
    ];
    expect(missing, isEmpty);
  });

  test('aynı bölümde iki seçenek ayırt edilebilir', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    final catalog = AvatarCatalog.current;
    for (final slot in AvatarSlot.values) {
      for (final figure in catalog.offeredIn(AvatarSlot.figure)) {
        final names = [
          for (final part in catalog.partsFor(slot, figure.id))
            avatarPartName(l10n, part.id),
        ];
        expect(
          names.toSet(),
          hasLength(names.length),
          reason: '${slot.name} ${figure.id}',
        );
      }
    }
  });

  test('her uyumsuzluğun bir nedeni vardır', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    final catalog = AvatarCatalog.current;
    for (final a in catalog.parts) {
      for (final b in catalog.parts) {
        if (!avatarPartsClash(catalog, a.id, b.id)) continue;
        expect(
          avatarBlockedReason(l10n, b.id),
          isNotNull,
          reason: '${a.id} / ${b.id}',
        );
      }
    }
  });
}
