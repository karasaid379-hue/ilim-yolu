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

/// Seçicinin sekme yuvalarına ([IyAvatarPicker.composerBuilder],
/// [IyAvatarPicker.extraTabBuilderWithContext]) verdiği bağlam: o anki seçili
/// kaynak ve seçim bildirimi.
///
/// Sekme içeriği seçimi buradan bildirir; seçici bunu `onSourceSelected` (ve
/// yerleşik avatarsa `onSelected`) üzerinden üst widget'a iletir. Kimse bu
/// bağlamı saklamamalıdır: her kurulumda yeniden verilir.
@immutable
class IyAvatarTabContext {
  /// Bağlam.
  const IyAvatarTabContext({required this.selected, required this.onSelected});

  /// Seçili kaynak (yerleşik ya da elle kurulmuş); yoksa `null`.
  final AvatarSource? selected;

  /// Sekme içeriği bir kaynak seçince bildirir.
  final ValueChanged<AvatarSource> onSelected;
}

/// [IyAvatarPicker]'ın bağlam taşıyan ek sekme yuvası biçimi. `null`
/// döndürürse sekme gizlidir.
typedef IyAvatarExtraTabBuilder = IyAvatarExtraTab? Function(
  BuildContext context,
  IyAvatarTabContext tab,
);

/// "Elle oluştur" sekmesinin içeriğini kuran yuva. Sekme başlığı seçicinin
/// ARB metnidir (`avatarTabCompose`).
typedef IyAvatarComposerBuilder = Widget Function(
  BuildContext context,
  IyAvatarTabContext tab,
);

/// Karakter ve Amblem sekmeleriyle 16 yerleşik avatardan birini seçtiren
/// ızgara.
///
/// Sekme sırası: Karakter, Amblem, [Elle oluştur], [ek sekme].
/// [composerBuilder] `null` ise "Elle oluştur" sekmesi gizlidir (Dal 1
/// oluşturucusu B6-C3'te bağlanır). Ek sekme için eski [extraTabBuilder]
/// (bağlamsız) ya da [extraTabBuilderWithContext] verilir; ikisi birden
/// verilirse bağlamlı olan geçerlidir. Yuva `null` ya da `null` döndürüyorsa
/// ek sekme gizlidir (Dal 1). Sekme sayısı üçe çıkınca başlık ve sekmeler iki
/// satıra ayrılır; böylece kompakt segment taşmaz. Dört sekme 2×2 eşit ızgaraya
/// dizilir (etiket sığmazsa tek sütun).
///
/// Seçili avatar halka ve onay işaretiyle belirtilir (yalnızca renk değil) ve
/// ekran okuyucuya `selected` olarak iletilir. Seçim iki biçimde verilip
/// bildirilebilir: yerleşik avatar için [selected]/[onSelected] (eski, Dal 1
/// çağıranlar), elle kurulmuş avatar da dahil [selectedSource]/
/// [onSourceSelected]. [selectedSource] verilirse [selected]'a baskındır.
class IyAvatarPicker extends StatefulWidget {
  /// Seçici kurar.
  const IyAvatarPicker({
    this.selected,
    this.onSelected,
    this.selectedSource,
    this.onSourceSelected,
    this.extraTabBuilder,
    this.extraTabBuilderWithContext,
    this.composerBuilder,
    super.key,
  });

  /// Seçili yerleşik avatar (eski biçim).
  final AvatarId? selected;

  /// Yerleşik avatar seçilince (eski biçim).
  final ValueChanged<AvatarId>? onSelected;

  /// Seçili kaynak (yerleşik ya da elle kurulmuş). Verilirse [selected]'a
  /// baskındır.
  final AvatarSource? selectedSource;

  /// Herhangi bir kaynak seçilince (yerleşik ızgara ya da sekme içeriği).
  /// Yerleşik avatarlarda [onSelected] de çağrılır.
  final ValueChanged<AvatarSource>? onSourceSelected;

  /// Ek sekme yuvası (bağlamsız, eski biçim); Dal 1'de `null`.
  final IyAvatarExtraTab? Function(BuildContext context)? extraTabBuilder;

  /// Ek sekme yuvası (bağlamlı); verilirse [extraTabBuilder]'a baskındır.
  final IyAvatarExtraTabBuilder? extraTabBuilderWithContext;

  /// "Elle oluştur" sekmesinin içeriği; `null` ise sekme gizli.
  final IyAvatarComposerBuilder? composerBuilder;

  @override
  State<IyAvatarPicker> createState() => _IyAvatarPickerState();
}

class _IyAvatarPickerState extends State<IyAvatarPicker> {
  static const int _character = 0;
  static const int _emblem = 1;
  static const int _composer = 2;
  static const int _extra = 3;

  AvatarSource? get _source =>
      widget.selectedSource ??
      (widget.selected == null ? null : BuiltInAvatar(widget.selected!));

  late int _tab = switch (_source) {
    BuiltInAvatar(:final id) when id.kind == AvatarKind.emblem => _emblem,
    ComposedAvatar() when widget.composerBuilder != null => _composer,
    _ => _character,
  };

  void _select(AvatarSource source) {
    if (source case BuiltInAvatar(:final id)) widget.onSelected?.call(id);
    widget.onSourceSelected?.call(source);
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final shell = iy.shell;
    final palette = iy.palette;
    final l10n = AppLocalizations.of(context);
    final source = _source;
    final tabContext = IyAvatarTabContext(
      selected: source,
      onSelected: _select,
    );
    final composer = widget.composerBuilder;
    final withContext = widget.extraTabBuilderWithContext;
    final extra = withContext != null
        ? withContext(context, tabContext)
        : widget.extraTabBuilder?.call(context);
    final available = {
      _character,
      _emblem,
      if (composer != null) _composer,
      if (extra != null) _extra,
    };
    final tab = available.contains(_tab) ? _tab : _character;

    final Widget body;
    if (tab == _extra) {
      body = extra!.builder(context);
    } else if (tab == _composer) {
      body = composer!(context, tabContext);
    } else {
      final ids = tab == _character ? AvatarId.characters : AvatarId.emblems;
      final selectedId = switch (source) {
        BuiltInAvatar(:final id) => id,
        _ => null,
      };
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
                  selected: selectedId == id,
                  onTap: () => _select(BuiltInAvatar(id)),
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

    final tabs = IySegmented<int>(
      style: tabsStyle,
      segments: [
        IySegment(value: _character, label: l10n.avatarTabCharacter),
        IySegment(value: _emblem, label: l10n.avatarTabEmblem),
        if (composer != null)
          IySegment(value: _composer, label: l10n.avatarTabCompose),
        if (extra != null) IySegment(value: _extra, label: extra.label),
      ],
      selected: tab,
      onChanged: (v) => setState(() => _tab = v),
      expand: available.length > 2,
      // Dört sekme tek satıra sığmaz: 2×2 eşit ızgara.
      columns: available.length > 3 ? 2 : null,
    );
    final heading = ExcludeSemantics(child: Text(title, style: titleStyle));

    return Semantics(
      container: true,
      label: l10n.avatarPickerLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (available.length > 2) ...[
            // Üç ya da dört sekme: başlık üstte, sekmeler tam genişlikte.
            heading,
            const SizedBox(height: IyDetail.pickerTabsGap),
            tabs,
          ] else
            // Başlık solda, kompakt sekmeler sağa yaslı.
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      right: IyDetail.pickerHeadingGap,
                    ),
                    child: heading,
                  ),
                ),
                Flexible(flex: 3, child: tabs),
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
