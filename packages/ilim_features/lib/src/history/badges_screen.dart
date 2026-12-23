/// Rozet koleksiyonu: iki sütun, ad, koşul ve kazanılma tarihi.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../stats/stats_providers.dart';

/// Rozetler ekranı.
class BadgesScreen extends ConsumerWidget {
  /// Ekran.
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final formal = isFormal(context);
    final badges = ref.watch(badgeCollectionProvider).value ?? const [];
    final grid = IyTwoColumns(
      children: [
        for (final badge in badges)
          IyBadgeCard(
            icon: badgeMedal(badge.id, group: badge.group?.id ?? ''),
            name: badgeName(l10n, badge.id, group: badge.group?.name ?? ''),
            description: badgeDescription(
              l10n,
              badge.id,
              formal: formal,
              group: badge.group?.name ?? '',
            ),
            status: switch (badge.earnedAt) {
              null => l10n.badgeLocked,
              final at => l10n.badgeEarnedOn(at.toLocal()),
            },
            earned: badge.earned,
          ),
      ],
    );
    return IlimPage(
      veil: true,
      body: IyPinnedActions(
        header: IyScreenTitle(
          title: l10n.badgesTitle,
          leading: const IlimBackButton(),
        ),
        children: [
          if (iy.palette == IyPalette.oyun)
            IySurface(
              padding: EdgeInsets.symmetric(horizontal: iy.spacing.l),
              child: grid,
            )
          else
            grid,
        ],
      ),
    );
  }
}
