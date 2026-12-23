/// Avatar oluşturucunun bölümleri: Ten, Yüz, Saç ... (amblemde Motif, Desen,
/// Çerçeve, Renk).
///
/// Bölümler düz bir satır listesine açılır; liste tembel kurulur, şeritler ve
/// ızgara satırları görünür oldukça çizilir.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'avatar_labels.dart';
import 'composer_controller.dart';
import 'composer_widgets.dart';

/// Bu kadar ve daha çok seçenekli bölümde "Tümünü göster" bağlantısı olur.
const int kComposerShowAllFrom = 9;

/// Seçeneklerin taslaktaki gösterim sırası (katalog veri sırasındadır). Burada
/// olmayan kimlik katalog sırasıyla sona gelir.
const List<String> _displayOrder = [
  'hair.uzun',
  'hair.dalgali',
  'hair.topuz',
  'hair.kare',
  'hair.orgu',
  'hair.atkuyrugu',
  'hair.yarim_topuz',
  'hair.kivircik_uzun',
  'hair.percemli',
  'hair.kisa',
  'hair.yan_ayrik',
  'hair.kume',
  'hair.tarak',
  'hair.dalgali_kisa',
  'hair.kivircik',
  'hair.afro',
  'hair.dazlak',
  'headwear.yok',
  'headwear.basortusu',
  'headwear.basortusu_ince',
  'headwear.basortusu_sal',
  'headwear.basortusu_bagli',
  'headwear.takke',
  'headwear.takke_islemeli',
  'headwear.bere',
  'headwear.kasket',
  'headwear.hasir',
  'headwear.bandana',
  'outfit.tisort',
  'outfit.kazak',
  'outfit.kapusonlu',
  'outfit.gomlek',
  'outfit.tulum',
  'outfit.hirka',
  'outfit.polo',
  'outfit.spor',
  'outfit.ceket',
  'outfit.yelek',
  'outfit.bogazli',
  'outfit.hakim',
  'outfit.takim',
  'outfit.palto',
  'outfit.onluk',
  'acc.gozluk',
  'acc.gozluk_kose',
  'acc.gunes_gozlugu',
  'acc.kulaklik',
  'acc.atki',
  'acc.kitap',
  'acc.top',
  'acc.fidan',
  'acc.firca',
  'acc.kamera',
  'acc.bilgisayar',
  'acc.kalem',
  'acc.cicek',
  'acc.fincan',
  'acc.mutfak',
  'acc.alet',
];

List<String> _inDisplayOrder(Iterable<String> ids) {
  final list = ids.toList();
  int rank(String id) {
    final at = _displayOrder.indexOf(id);
    return at < 0 ? _displayOrder.length + list.indexOf(id) : at;
  }

  final ranks = {for (final id in list) id: rank(id)};
  return list..sort((a, b) => ranks[a]!.compareTo(ranks[b]!));
}

const String _noHeadwear = 'headwear.yok';
const String _noBeard = 'beard.yok';

/// Bölüm satırlarını kuran yardımcı.
class ComposerSections {
  /// Kurucu.
  ComposerSections({
    required this.context,
    required this.state,
    required this.composer,
    required this.catalog,
    required this.expanded,
    required this.onToggleExpanded,
    required this.pad,
    required this.noticeKey,
  }) : iy = IyTheme.of(context),
       look = IyComposerLook.of(IyTheme.of(context)),
       l10n = AppLocalizations.of(context),
       big = isBigText(context);

  /// Bağlam.
  final BuildContext context;

  /// Oluşturucunun durumu.
  final ComposerState state;

  /// Denetleyici.
  final AvatarComposer composer;

  /// Katalog.
  final AvatarCatalog catalog;

  /// Açık ızgaralı bölümler.
  final Set<AvatarSlot> expanded;

  /// "Tümünü göster" / "Daha az göster".
  final ValueChanged<AvatarSlot> onToggleExpanded;

  /// Bölüm içeriğinin yatay boşluğu.
  final double pad;

  /// Aksesuar uyarı kutusunun anahtarı (ekran görünür alana kaydırır).
  final GlobalKey noticeKey;

  /// Tema.
  final IyTheme iy;

  /// Görünüm.
  final IyComposerLook look;

  /// Metinler.
  final AppLocalizations l10n;

  /// Büyük metin.
  final bool big;

  bool get _formal => iy.palette == IyPalette.modern;

  /// Açık sekmenin satırları.
  List<Widget> build() => switch (state.active) {
    final CharacterSpec spec => _character(spec),
    final EmblemSpec spec => _emblem(spec),
    null => const [],
  };

  List<Widget> _character(CharacterSpec spec) {
    final figure = spec.figureId;
    final scarf = spec.headwearId.startsWith('headwear.basortusu');
    final deviceNote = _formal
        ? l10n.avatarDeviceNoteFormal
        : l10n.avatarDeviceNote;

    CharacterSpec bare(CharacterSpec s) => s.copyWith(headwearId: _noHeadwear);

    final sections = <List<Widget>>[
      _skin(spec, deviceNote),
      _section(
        AvatarSlot.face,
        spec,
        current: spec.faceId,
        art: (id) => ComposerPartArt(
          spec: spec.copyWith(faceId: id),
          crop: IyAvatarCrops.face(figure),
        ),
        after: [_deviceNote(deviceNote)],
      ),
      _section(
        AvatarSlot.hair,
        spec,
        current: spec.hairId,
        before: [
          if (scarf)
            ComposerBox(
              glyph: IyGlyph.info,
              body: _formal
                  ? l10n.avatarHairCoveredNoteFormal
                  : l10n.avatarHairCoveredNote,
            ),
        ],
        art: (id) => ComposerPartArt(
          spec: bare(spec).copyWith(hairId: id),
          crop: IyAvatarCrops.hair(figure),
        ),
        after: [_deviceNote(deviceNote)],
      ),
      _section(
        AvatarSlot.hairColor,
        spec,
        current: spec.hairColorId,
        art: (id) => ComposerPartArt(
          spec: bare(spec).copyWith(hairColorId: id),
          crop: IyAvatarCrops.hair(figure),
        ),
        after: [_note(l10n.avatarHairColorNote)],
      ),
      _section(
        AvatarSlot.headwear,
        spec,
        current: spec.headwearId,
        art: (id) => id == _noHeadwear
            ? const _NoneArt()
            : ComposerPartArt(
                spec: spec.copyWith(headwearId: id),
                crop: IyAvatarCrops.head(figure),
              ),
        after: [_deviceNote(deviceNote)],
      ),
      if (catalog.partsFor(AvatarSlot.facialHair, figure).length > 1)
        _section(
          AvatarSlot.facialHair,
          spec,
          current: spec.facialHairId,
          art: (id) => id == _noBeard
              ? const _NoneArt()
              : ComposerPartArt(
                  spec: spec.copyWith(facialHairId: id),
                  crop: IyAvatarCrops.beard(figure),
                ),
          after: [_deviceNote(deviceNote)],
        ),
      _section(
        AvatarSlot.outfit,
        spec,
        current: spec.outfitId,
        art: (id) => ComposerPartArt(
          // Aksesuar kıyafeti örtmesin.
          spec: spec.copyWith(outfitId: id, accessoryIds: const []),
          // Başörtüsü kıyafeti kapatır: kıyafet tek başına gösterilir.
          outfitOnly: scarf,
          crop: scarf
              ? IyAvatarCrops.garment(figure)
              : IyAvatarCrops.outfit(figure),
        ),
      ),
      _accessory(spec),
      _section(
        AvatarSlot.palette,
        spec,
        current: spec.paletteId,
        art: (id) => ComposerPartArt(
          spec: spec.copyWith(paletteId: id, accessoryIds: const []),
          crop: IyAvatarCrops.outfit(figure),
        ),
      ),
      _section(
        AvatarSlot.background,
        spec,
        current: spec.backgroundId,
        art: (id) => ComposerPartArt(spec: spec.copyWith(backgroundId: id)),
      ),
    ];
    return _joined(sections);
  }

  List<Widget> _emblem(EmblemSpec spec) => _joined([
    _section(
      AvatarSlot.motif,
      spec,
      current: spec.motifId,
      art: (id) => ComposerPartArt(spec: spec.copyWith(motifId: id)),
    ),
    _section(
      AvatarSlot.pattern,
      spec,
      current: spec.patternId,
      art: (id) => ComposerPartArt(spec: spec.copyWith(patternId: id)),
    ),
    _section(
      AvatarSlot.frame,
      spec,
      current: spec.frameId,
      art: (id) => ComposerPartArt(spec: spec.copyWith(frameId: id)),
    ),
    _section(
      AvatarSlot.palette,
      spec,
      current: spec.paletteId,
      art: (id) => ComposerPartArt(spec: spec.copyWith(paletteId: id)),
    ),
  ]);

  List<Widget> _joined(List<List<Widget>> sections) => [
    for (var i = 0; i < sections.length; i++) ...[
      if (i > 0)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: iy.spacing.s),
            child: ColoredBox(
              color: look.divider,
              child: SizedBox(height: look.dividerWidth),
            ),
          ),
        ),
      ...sections[i],
    ],
  ];

  Widget _inset(Widget child) => Padding(
    padding: EdgeInsets.fromLTRB(pad, iy.spacing.xxs, pad, iy.spacing.xxs),
    child: child,
  );

  Widget _deviceNote(String text) => _inset(
    ComposerNote(text: text, color: look.muted, glyph: IyGlyph.device),
  );

  Widget _note(String text) =>
      _inset(ComposerNote(text: text, color: look.muted));

  ComposerOption _option({
    required AvatarSlot slot,
    required String id,
    required bool selected,
    required String? why,
    required VoidCallback onTap,
    required Widget art,
    bool named = true,
  }) {
    final name = partLabel(l10n, id);
    final label = l10n.avatarOptionLabel(avatarSectionName(l10n, slot), name);
    return ComposerOption(
      id: id,
      name: named ? name : null,
      semanticLabel: why == null
          ? label
          : l10n.avatarOptionUnavailable(label, why),
      selected: selected,
      why: why,
      onTap: onTap,
      art: art,
    );
  }

  String? _why(AvatarSpec spec, String id) {
    final blocking = avatarBlockingPart(catalog, spec, id);
    return blocking == null ? null : avatarBlockedReason(l10n, blocking);
  }

  List<String> _offered(AvatarSlot slot, AvatarSpec spec) => _inDisplayOrder([
    for (final part in switch (spec) {
      CharacterSpec() => catalog.partsFor(slot, spec.figureId),
      EmblemSpec() => catalog.offeredIn(slot),
    })
      part.id,
  ]);

  /// Tek seçimli bölüm.
  List<Widget> _section(
    AvatarSlot slot,
    AvatarSpec spec, {
    required String current,
    required Widget Function(String id) art,
    List<Widget> before = const [],
    List<Widget> after = const [],
  }) {
    final options = [
      for (final id in _offered(slot, spec))
        _option(
          slot: slot,
          id: id,
          selected: id == current,
          why: id == current ? null : _why(spec, id),
          onTap: () => composer.choose(slot, id),
          art: art(id),
        ),
    ];
    return [
      _header(slot, options.length, value: partLabel(l10n, current)),
      for (final widget in before) _inset(widget),
      ..._options(slot, options),
      ...after,
    ];
  }

  Widget _header(
    AvatarSlot slot,
    int count, {
    String? value,
    String? valueSemantics,
  }) {
    final open = expanded.contains(slot);
    return ComposerSectionHeader(
      key: ValueKey('bolum-${slot.name}'),
      title: avatarSectionName(l10n, slot),
      value: value,
      valueSemantics: valueSemantics,
      pad: pad,
      trailing: count < kComposerShowAllFrom
          ? null
          : ComposerLink(
              key: ValueKey('tumu-${slot.name}'),
              label: open ? l10n.avatarShowLess : l10n.avatarShowAll(count),
              semanticLabel:
                  '${avatarSectionName(l10n, slot)}: '
                  '${open ? l10n.avatarShowLess : l10n.avatarShowAll(count)}',
              onPressed: () => onToggleExpanded(slot),
            ),
    );
  }

  List<Widget> _options(AvatarSlot slot, List<ComposerOption> options) {
    if (!expanded.contains(slot) || options.length < kComposerShowAllFrom) {
      return [
        ComposerStrip(
          key: PageStorageKey('serit-${slot.name}'),
          options: options,
          pad: pad,
          radius: look.tileRadius,
        ),
      ];
    }
    final columns = big ? 2 : 4;
    return [
      for (var i = 0; i < options.length; i += columns)
        ComposerGridRow(
          key: ValueKey('izgara-${slot.name}-$i'),
          options: options.sublist(
            i,
            i + columns > options.length ? options.length : i + columns,
          ),
          columns: columns,
          gap: IyComposerSizes.gridGap,
          pad: pad,
          radius: look.tileRadius,
        ),
    ];
  }

  /// Ten: altı karo yan yana (dar ekranda ve büyük metinde üçer).
  List<Widget> _skin(CharacterSpec spec, String deviceNote) {
    final crop = IyAvatarCrops.face(spec.figureId);
    final options = [
      for (final id in _offered(AvatarSlot.skinTone, spec))
        _option(
          slot: AvatarSlot.skinTone,
          id: id,
          selected: id == spec.skinToneId,
          why: null,
          onTap: () => composer.choose(AvatarSlot.skinTone, id),
          art: ComposerPartArt(
            spec: spec.copyWith(skinToneId: id),
            crop: crop,
          ),
          named: false,
        ),
    ];
    final outer = _formal ? 0.0 : look.gutter;
    final available = MediaQuery.sizeOf(context).width - 2 * (outer + pad);
    final sixFit =
        (available - 5 * IyComposerSizes.sixGap) / 6 >= iy.spacing.minTarget;
    final columns = !big && sixFit ? 6 : 3;
    return [
      _header(AvatarSlot.skinTone, 0, value: partLabel(l10n, spec.skinToneId)),
      for (var i = 0; i < options.length; i += columns)
        ComposerGridRow(
          key: ValueKey('ten-$i'),
          options: options.sublist(
            i,
            i + columns > options.length ? options.length : i + columns,
          ),
          columns: columns,
          gap: IyComposerSizes.sixGap,
          pad: pad,
          radius: look.smallTileRadius,
        ),
      _deviceNote(deviceNote),
    ];
  }

  List<Widget> _accessory(CharacterSpec spec) {
    final figure = spec.figureId;
    final chosen = spec.accessoryIds;
    Rect crop(String id) {
      if (id.startsWith('acc.gunes')) return IyAvatarCrops.sunglasses(figure);
      return switch (catalog.byId(id)?.layerGroup) {
        'accessory.face' => IyAvatarCrops.glasses(figure),
        'accessory.head' => IyAvatarCrops.head(figure),
        _ => IyAvatarCrops.hand(figure),
      };
    }

    final options = [
      for (final id in _offered(AvatarSlot.accessory, spec))
        _option(
          slot: AvatarSlot.accessory,
          id: id,
          selected: chosen.contains(id),
          why: chosen.contains(id) ? null : _why(spec, id),
          onTap: () => composer.toggleAccessory(id),
          art: ComposerPartArt(
            spec: spec.copyWith(accessoryIds: [id]),
            crop: crop(id),
          ),
        ),
    ];
    final notice = state.notice;
    return [
      _header(
        AvatarSlot.accessory,
        options.length,
        value: l10n.avatarAccessoryCount(chosen.length),
        valueSemantics: l10n.avatarAccessoryCountLabel(chosen.length),
      ),
      _note(
        iy.palette == IyPalette.oyun
            ? l10n.avatarAccessoryHintOyun
            : l10n.avatarAccessoryHint,
      ),
      if (notice is HandConflictNotice)
        _inset(KeyedSubtree(key: noticeKey, child: _handConflict(notice))),
      if (notice is AccessoryLimitNotice)
        _inset(
          KeyedSubtree(
            key: noticeKey,
            child: ComposerBox(
              key: const ValueKey('aksesuar-siniri'),
              glyph: IyGlyph.warning,
              warning: true,
              announced: true,
              body: _formal
                  ? l10n.avatarAccessoryLimitFormal
                  : l10n.avatarAccessoryLimit,
            ),
          ),
        ),
      ..._options(AvatarSlot.accessory, options),
    ];
  }

  Widget _handConflict(HandConflictNotice notice) {
    final current = partLabel(l10n, notice.currentId);
    final next = partLabel(l10n, notice.nextId);
    return ComposerBox(
      key: const ValueKey('el-uyarisi'),
      glyph: IyGlyph.warning,
      warning: true,
      announced: true,
      title: l10n.avatarHandConflictTitle,
      body: _formal
          ? l10n.avatarHandConflictBodyFormal(current)
          : l10n.avatarHandConflictBody(current),
      actions: [
        IyButton(
          key: const ValueKey('el-degistir'),
          label: l10n.avatarHandConflictReplace(current, next),
          variant: IyButtonVariant.secondary,
          size: IyButtonSize.compact,
          expand: false,
          onPressed: () => composer.resolveHandConflict(replace: true),
        ),
        IyButton(
          key: const ValueKey('el-kalsin'),
          label: l10n.avatarHandConflictKeep(current),
          variant: IyButtonVariant.secondary,
          size: IyButtonSize.compact,
          expand: false,
          onPressed: () => composer.resolveHandConflict(replace: false),
        ),
      ],
    );
  }
}

/// "Yok" karosunun resmi.
class _NoneArt extends StatelessWidget {
  const _NoneArt();

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return Center(
      child: IyGlyphIcon(
        IyGlyph.ban,
        size: IyComposerSizes.noneGlyph,
        color: iy.colors.text,
      ),
    );
  }
}
