/// Lisanslar: [LicenseRegistry]'deki yazı tipi, görsel ve açık kaynak
/// lisansları, temanın yüzeyleriyle.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/ilim_page.dart';

/// Bir paketin (ya da varlık grubunun) lisans paragrafları.
@immutable
final class LicenseGroup {
  /// Grup.
  const LicenseGroup(this.name, this.paragraphs);

  /// Paket adı.
  final String name;

  /// Bütün lisans metinlerinin paragrafları.
  final List<String> paragraphs;
}

/// Kayıtlı lisanslar, paket adına göre sıralı.
final licenseGroupsProvider = FutureProvider.autoDispose<List<LicenseGroup>>((
  ref,
) async {
  final groups = <String, List<String>>{};
  await for (final entry in LicenseRegistry.licenses) {
    final paragraphs = [for (final p in entry.paragraphs) p.text];
    for (final package in entry.packages) {
      groups.putIfAbsent(package, () => []).addAll(paragraphs);
    }
  }
  final names = groups.keys.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return [for (final name in names) LicenseGroup(name, groups[name]!)];
}, retry: (_, _) => null);

/// Lisans grubu satırının anahtarı (testler).
Key licenseGroupKey(String name) => ValueKey('lisans-$name');

/// Lisanslar ekranı. Bir ada dokununca metni altında açılır.
class LicensesScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const LicensesScreen({super.key});

  @override
  ConsumerState<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends ConsumerState<LicensesScreen> {
  final Set<String> _open = {};

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final gutter = pageGutter(context);
    final licenses = ref.watch(licenseGroupsProvider);
    // Metin parçaları ayrı ayrı çizilir: uzun lisans listeyi kilitlemez.
    final rows = <Object>[
      for (final group in licenses.value ?? const <LicenseGroup>[]) ...[
        group,
        if (_open.contains(group.name)) ...group.paragraphs,
      ],
    ];
    final message = licenses.hasError
        ? l10n.licensesError
        : licenses.isLoading
        ? l10n.licensesLoading
        : rows.isEmpty
        ? l10n.licensesEmpty
        : null;
    return IlimPage(
      veil: true,
      body: ListView.builder(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.l, gutter, gutter),
        itemCount: 1 + (message != null ? 1 : rows.length),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: EdgeInsets.only(bottom: iy.spacing.l),
              child: IlimPageHeader(
                title: l10n.licensesTitle,
                back: const IlimBackButton(),
              ),
            );
          }
          if (message != null) {
            return PageText(message, style: iy.type.body);
          }
          final row = rows[index - 1];
          if (row is LicenseGroup) return _header(context, row);
          return Padding(
            padding: EdgeInsets.only(bottom: iy.spacing.s),
            child: IySurface(
              kind: IySurfaceKind.soft,
              radius: BorderRadius.circular(iy.radii.tile),
              padding: EdgeInsets.all(iy.spacing.m),
              child: Text(
                row as String,
                style: iy.type.caption.copyWith(color: iy.colors.text),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context, LicenseGroup group) {
    final iy = IyTheme.of(context);
    final open = _open.contains(group.name);
    final radius = BorderRadius.circular(iy.radii.tile);
    return Padding(
      padding: EdgeInsets.only(bottom: iy.spacing.s),
      child: Semantics(
        expanded: open,
        child: IyPressable(
          key: licenseGroupKey(group.name),
          onPressed: () => setState(
            () => open ? _open.remove(group.name) : _open.add(group.name),
          ),
          semanticLabel: group.name,
          focusRadius: radius,
          builder: (context, state) => IySurface(
            radius: radius,
            padding: EdgeInsets.symmetric(
              horizontal: iy.spacing.l,
              vertical: iy.spacing.m,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: iy.spacing.xl),
              child: Row(
                spacing: iy.spacing.m,
                children: [
                  Expanded(
                    child: Text(
                      group.name,
                      style: iy.type.body.copyWith(color: iy.colors.text),
                    ),
                  ),
                  IyGlyphIcon(
                    open ? IyGlyph.chevronDown : IyGlyph.chevronRight,
                    size: IyDetail.profileSmallGlyphSize,
                    color: iy.colors.text,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
