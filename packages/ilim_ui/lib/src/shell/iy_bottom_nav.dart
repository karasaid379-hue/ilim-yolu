import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_pressable.dart';
import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import 'iy_box.dart';

/// Alt gezinmenin hedefleri.
enum IyNavDestination {
  /// Ana sayfa.
  home(IyGlyph.home),

  /// Sıralama.
  leaderboard(IyGlyph.chart),

  /// Profil.
  profile(IyGlyph.profile);

  const IyNavDestination(this.glyph);

  /// Simge.
  final IyGlyph glyph;
}

/// Alt gezinme çubuğu: Ana sayfa, Sıralama, Profil.
///
/// Oyun'da beyaz 3B kutu, Cam'da buzlu cam, Modern'de üst çizgili düz şerit.
/// Seçili hedef yalnızca renkle değil, kutu ve ağırlıkla da ayrılır; ekran
/// okuyucuya `selected` olarak iletilir. Her hedef en az 44 × 44 dp'dir.
class IyBottomNav extends StatelessWidget {
  /// Çubuk kurar.
  const IyBottomNav({
    required this.current,
    required this.onSelected,
    super.key,
  });

  /// Seçili hedef.
  final IyNavDestination current;

  /// Bir hedefe dokunulunca.
  final ValueChanged<IyNavDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final l10n = AppLocalizations.of(context);
    String label(IyNavDestination d) => switch (d) {
      IyNavDestination.home => l10n.navHome,
      IyNavDestination.leaderboard => l10n.navLeaderboard,
      IyNavDestination.profile => l10n.navProfile,
    };

    // Tuvalde `justify-content: space-around`: öğeler içeriğe göre boyutlanır.
    // Büyük metin ölçeğinde (ör. Oyun'da 2.0) üç hedef yan yana sığmazsa
    // satır bir bütün olarak sığacak kadar küçültülür: etiket kesilmez, harf
    // ortasından bölünmez ve hedefler sırasını korur. Sığdığı sürece ölçek
    // 1'dir ve yerleşim tuvaldeki gibidir.
    final row = LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: constraints.hasBoundedWidth ? constraints.maxWidth : 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final d in IyNavDestination.values)
                _Item(
                  destination: d,
                  label: label(d),
                  selected: d == current,
                  onTap: () => onSelected(d),
                ),
            ],
          ),
        ),
      ),
    );

    final padding = EdgeInsets.fromLTRB(
      s.navPadding,
      s.navPaddingTop,
      s.navPadding,
      s.navPadding,
    );
    return Semantics(
      container: true,
      label: l10n.navLabel,
      child: s.navTopBorderWidth > 0
          ? DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: s.navTopBorder,
                    width: s.navTopBorderWidth,
                  ),
                ),
              ),
              child: Padding(padding: padding, child: row),
            )
          : IyBox(look: s.navBox, padding: padding, child: row),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.destination,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IyNavDestination destination;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final color = selected ? s.navSelectedText : s.navUnselectedText;
    final weight =
        FontWeight.values[(selected
                        ? s.navSelectedWeight
                        : s.navUnselectedWeight)
                    .round() ~/
                100 -
            1];
    final style = iy.type.body.copyWith(
      color: color,
      fontSize: s.navLabelSize,
      fontWeight: weight,
      height: 1.2,
    );
    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: s.navItemPadH,
        vertical: s.navItemPadV,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IyGlyphIcon(
            destination.glyph,
            size: s.navIconSize,
            color: color,
            strokeWidth: s.navIconStroke,
          ),
          SizedBox(height: s.navItemGap),
          Text(label, style: style, maxLines: 1, softWrap: false),
        ],
      ),
    );
    final radius = s.navSelectedBox.borderRadius;
    return IyPressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel: label,
      focusRadius: radius,
      builder: (context, state) =>
          selected ? IyBox(look: s.navSelectedBox, child: content) : content,
    );
  }
}
