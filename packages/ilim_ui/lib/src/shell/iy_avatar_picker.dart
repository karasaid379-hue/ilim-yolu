import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_pressable.dart';
import '../components/iy_segmented.dart';
import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import 'iy_avatar.dart';

/// [IyAvatarPicker]'a eklenebilen üçüncü sekme.
///
/// Dal 1'de kullanılmaz. Çevrimiçi yapay zekâ avatarı (B6) bu yuvayı
/// `UiFeatureModule` üzerinden doldurur; bu pakette üretim ya da ağ kodu yoktur.
@immutable
class IyAvatarExtraTab {
  /// Sekme.
  const IyAvatarExtraTab({required this.label, required this.builder});

  /// Sekme başlığı (ARB'den gelir).
  final String label;

  /// Sekmenin içeriği.
  final WidgetBuilder builder;
}

/// Karakter ve Amblem sekmeleriyle 16 yerleşik avatardan birini seçtiren
/// ızgara.
///
/// [extraTabBuilder] `null` ya da `null` döndürüyorsa ek sekme gizlidir
/// (Dal 1). Seçili avatar halka ve onay işaretiyle belirtilir (yalnızca renk
/// değil) ve ekran okuyucuya `selected` olarak iletilir.
class IyAvatarPicker extends StatefulWidget {
  /// Seçici kurar.
  const IyAvatarPicker({
    required this.selected,
    required this.onSelected,
    this.extraTabBuilder,
    super.key,
  });

  /// Seçili avatar.
  final AvatarId? selected;

  /// Avatar seçilince.
  final ValueChanged<AvatarId> onSelected;

  /// Ek sekme yuvası; Dal 1'de `null`.
  final IyAvatarExtraTab? Function(BuildContext context)? extraTabBuilder;

  @override
  State<IyAvatarPicker> createState() => _IyAvatarPickerState();
}

class _IyAvatarPickerState extends State<IyAvatarPicker> {
  static const int _extra = 2;
  late int _tab = widget.selected?.kind == AvatarKind.emblem ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final shell = iy.shell;
    final palette = iy.palette;
    final l10n = AppLocalizations.of(context);
    final extra = widget.extraTabBuilder?.call(context);
    final tab = (_tab == _extra && extra == null) ? 0 : _tab;

    final Widget body;
    if (tab == _extra) {
      body = extra!.builder(context);
    } else {
      final ids = tab == 0 ? AvatarId.characters : AvatarId.emblems;
      body = LayoutBuilder(
        builder: (context, constraints) {
          // Tuvalde 5 sütunlu ızgara: avatar hücreyi doldurur (kare).
          final cols = shell.pickerColumns.round();
          final cell =
              (constraints.maxWidth - shell.pickerGap * (cols - 1)) / cols;
          return Wrap(
            spacing: shell.pickerGap,
            runSpacing: shell.pickerGap,
            children: [
              for (final id in ids)
                _Cell(
                  id: id,
                  size: cell,
                  selected: widget.selected == id,
                  onTap: () => widget.onSelected(id),
                ),
            ],
          );
        },
      );
    }

    final title = switch (palette) {
      IyPalette.oyun => l10n.avatarPickerTitleOyun,
      IyPalette.modern => l10n.avatarPickerTitleModern,
      _ => l10n.avatarPickerTitleCam,
    };
    final titleStyle = switch (palette) {
      IyPalette.oyun => iy.type.label.copyWith(
        color: iy.colors.textMuted,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
      IyPalette.modern => iy.type.label.copyWith(
        color: iy.colors.textMuted,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      // Cam gece etiket rengi açıktır; gündüz zemininde soluk metin.
      _ => iy.type.label.copyWith(
        color: palette == IyPalette.camNight
            ? IyDetail.fieldLabelCam
            : iy.colors.textMuted,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    };
    final tabsStyle = switch (palette) {
      IyPalette.oyun => IySegmentedStyle.darkCompact,
      IyPalette.modern => IySegmentedStyle.underlineCompact,
      _ => IySegmentedStyle.compact,
    };

    return Semantics(
      container: true,
      label: l10n.avatarPickerLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Başlık solda, kompakt sekmeler sağa yaslı.
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: IyDetail.pickerHeadingGap,
                  ),
                  child: ExcludeSemantics(
                    child: Text(title, style: titleStyle),
                  ),
                ),
              ),
              Flexible(
                flex: 3,
                child: IySegmented<int>(
                  style: tabsStyle,
                  segments: [
                    IySegment(value: 0, label: l10n.avatarTabCharacter),
                    IySegment(value: 1, label: l10n.avatarTabEmblem),
                    if (extra != null)
                      IySegment(value: _extra, label: extra.label),
                  ],
                  selected: tab,
                  onChanged: (v) => setState(() => _tab = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: IyDetail.pickerTabsGap),
          body,
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.id,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final AvatarId id;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final shell = iy.shell;
    final c = iy.colors;
    final palette = iy.palette;
    final l10n = AppLocalizations.of(context);

    // Seçili ve seçili olmayan görünüm (tuvalde Profil ekranları).
    final Color border;
    final double borderWidth;
    final Color fill;
    final List<BoxShadow> shadows;
    switch (palette) {
      case IyPalette.oyun:
        border = selected ? c.text : shell.avatarBorder;
        borderWidth = selected
            ? shell.avatarSelectedRingWidth
            : shell.avatarBorderWidth;
        fill = c.surfaceSoft;
        shadows = [IyDetail.pickerShadowOyun];
      case IyPalette.camNight:
      case IyPalette.camDay:
        border = selected ? c.accent : c.border;
        borderWidth = selected ? shell.avatarSelectedRingWidth : 1;
        fill = IyDetail.pickerFillCam;
        shadows = selected
            ? [
                BoxShadow(
                  color: c.accent.withValues(
                    alpha: IyDetail.pickerRingAlphaCam,
                  ),
                  spreadRadius: IyDetail.pickerRingSpreadCam,
                ),
                BoxShadow(
                  color: c.accent.withValues(
                    alpha: IyDetail.pickerGlowAlphaCam,
                  ),
                  blurRadius: IyDetail.pickerGlowBlurCam,
                ),
              ]
            : const [];
      case IyPalette.modern:
        border = c.border;
        borderWidth = selected ? 0 : 1;
        fill = c.surface;
        shadows = selected
            ? [
                BoxShadow(
                  color: c.bgMid,
                  spreadRadius: IyDetail.pickerRingGapModern,
                ),
                BoxShadow(
                  color: c.accent,
                  spreadRadius:
                      IyDetail.pickerRingGapModern +
                      IyDetail.pickerRingWidthModern,
                ),
              ]
            : const [];
    }

    final avatar = IyAvatar(
      source: BuiltInAvatar(id),
      size: size,
      borderColor: border,
      borderWidth: borderWidth,
      fillColor: fill,
      shadows: shadows,
    );
    final scaled = selected && palette != IyPalette.modern
        ? Transform.scale(scale: IyDetail.pickerSelectedScale, child: avatar)
        : avatar;

    return IyPressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel: iyAvatarName(l10n, id),
      focusRadius: BorderRadius.circular(size),
      builder: (context, state) => SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            scaled,
            if (selected && palette == IyPalette.oyun)
              Positioned(
                top: IyDetail.pickerBadgeOffsetOyun,
                right: IyDetail.pickerBadgeOffsetOyun,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.oyun!.green,
                    border: Border.all(
                      color: c.onBackground,
                      width: IyDetail.pickerBadgeBorderOyun,
                    ),
                  ),
                  child: SizedBox.square(
                    dimension: IyDetail.pickerBadgeSizeOyun,
                    child: Center(
                      child: IyGlyphIcon(
                        IyGlyph.check,
                        size: IyDetail.pickerBadgeGlyphOyun,
                        color: c.text,
                        strokeWidth: IyDetail.pickerBadgeStrokeOyun,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
