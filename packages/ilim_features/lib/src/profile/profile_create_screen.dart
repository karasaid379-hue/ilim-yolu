/// Profil oluşturma (ilk açılış ve ebeveyn kapısından sonra yeni profil).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_page.dart';
import '../module/avatar_tab_module.dart';
import '../session/profile_providers.dart';
import 'avatar/avatar_picker_slots.dart';
import 'profile_age_field.dart';

/// Ad, yaş ve avatar alıp profili kaydeder; ardından ana ekran açılır.
///
/// Yaş yazıldıkça yaş bandı ve yaşa göre tema gösterilir; 1–3 yaşta
/// "Bir büyükle birlikte kullanılır" notu görünür. Ad ve yaş yalnızca bu
/// cihazdaki veritabanına yazılır.
class ProfileCreateScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const ProfileCreateScreen({super.key});

  @override
  ConsumerState<ProfileCreateScreen> createState() =>
      _ProfileCreateScreenState();
}

class _ProfileCreateScreenState extends ConsumerState<ProfileCreateScreen> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  // Seçilmezse Hatem amblemi kullanılır (yaşa ya da cinsiyete göre
  // varsayılan karakter seçilmez).
  AvatarSource? _avatar;
  // Son kurulan birleşik avatar: başka bir avatar seçilse de korunur.
  AvatarSpec? _built;
  bool _nameTouched = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(_changed);
    _age.addListener(_changed);
  }

  void _changed() => setState(() {});

  void _pick(AvatarSource source) {
    // Seçim, ekran kapandıktan sonra (oluşturucu ya da modül sekmesinden)
    // gelebilir.
    if (!mounted) return;
    setState(() {
      _avatar = source;
      if (source case ComposedAvatar(:final spec)) _built = spec;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  int? get _ageValue {
    final value = int.tryParse(_age.text);
    return value != null && AgeRules.isValidAge(value) ? value : null;
  }

  bool get _valid =>
      AgeRules.checkName(_name.text) == null && _ageValue != null;

  Future<void> _submit() async {
    final age = _ageValue;
    if (!_valid || age == null || _saving) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(activeProfileProvider.notifier)
          .create(
            name: _name.text,
            age: age,
            avatar: switch (_avatar) {
              BuiltInAvatar(:final id) => id,
              _ => AvatarId.amblemHatem,
            },
            composed: switch (_avatar) {
              ComposedAvatar(:final spec) => spec,
              _ => null,
            },
          );
      if (mounted) context.go('/');
    } on Object catch (error) {
      // Ad ve yaş loglanmaz; yalnızca hata türü.
      debugPrint('Profil kaydedilemedi (${error.runtimeType})');
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaveError)));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final palette = iy.palette;
    final formal = palette == IyPalette.modern;
    final gutter = pageGutter(context);
    final tabRequest = AvatarTabRequest(
      age: _ageValue,
      selected: _avatar,
      onSelected: _pick,
    );
    final moduleTab = moduleAvatarTab(context, ref, tabRequest);
    final moduleNote = moduleTab == null
        ? moduleAvatarTabNote(context, ref, tabRequest)
        : null;

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.l,
      children: [
        IyTextField(
          key: profileNameFieldKey,
          label: formal ? l10n.profileNameLabelFormal : l10n.profileNameLabel,
          controller: _name,
          maxLength: AgeRules.maxNameLength,
          textInputAction: TextInputAction.next,
          // Çocuğun adı klavyenin sözlüğüne alınmaz.
          enableIMEPersonalizedLearning: false,
          onChanged: (_) => _nameTouched = true,
        ),
        if (_nameTouched && AgeRules.checkName(_name.text) != null)
          _Hint(formal ? l10n.profileNameEmptyFormal : l10n.profileNameEmpty),
        ProfileAgeField(
          controller: _age,
          age: _ageValue,
          fieldKey: profileAgeFieldKey,
        ),
        IyAvatarPicker(
          selectedSource: _avatar,
          onSourceSelected: _pick,
          composerBuilder: (context, tab) => avatarComposerTab(
            context,
            tab,
            built: _built,
            onReuse: () {
              final built = _built;
              if (built != null) _pick(ComposedAvatar(built));
            },
          ),
          extraTabBuilderWithContext: moduleTab == null
              ? null
              : (context, tab) => moduleTab,
        ),
        if (_avatar case BuiltInAvatar(:final id) when formal)
          _Hint(l10n.profileSelectedAvatar(iyAvatarName(l10n, id))),
        // Modül bir sekme eklediyse "Yakında" satırı gösterilmez; yalnız
        // açıklama verdiyse onun yerine açıklama yazılır.
        if (moduleNote != null)
          _ModuleNote(moduleNote)
        else if (moduleTab == null)
          const _AiAvatarRow(),
      ],
    );

    return IlimPage(
      body: PageScroll(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.xxl, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.l,
          children: [
            // Kapıdan geçilip ikinci profil ekleniyorsa geri dönülebilir.
            if (ref.watch(activeProfileProvider) != null)
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: IlimBackButton(),
              ),
            const _Header(),
            if (palette == IyPalette.modern)
              form
            else
              IySurface(padding: EdgeInsets.all(iy.spacing.xl), child: form),
          ],
        ),
      ),
      bottom: Padding(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.s, gutter, gutter),
        child: IyButton(
          key: profileStartKey,
          label: l10n.profileStart,
          onPressed: _valid && !_saving ? _submit : null,
        ),
      ),
    );
  }
}

/// Ad alanının anahtarı (testler).
const Key profileNameFieldKey = ValueKey('profil-ad');

/// Yaş alanının anahtarı (testler).
const Key profileAgeFieldKey = ValueKey('profil-yas');

/// Başla düğmesinin anahtarı (testler).
const Key profileStartKey = ValueKey('profil-basla');

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final palette = iy.palette;
    final title = Semantics(
      header: true,
      child: PageText(
        switch (palette) {
          IyPalette.oyun => l10n.profileWelcomeOyun,
          IyPalette.modern => l10n.profileWelcomeFormal,
          _ => l10n.profileWelcome,
        },
        style: palette == IyPalette.modern
            ? iy.type.display.copyWith(
                fontSize: IyDetail.welcomeTitleSizeModern,
              )
            : iy.type.title.copyWith(
                fontSize: palette.isCam
                    ? IyDetail.welcomeTitleSizeCam
                    : IyDetail.welcomeTitleSizeOyun,
              ),
      ),
    );
    if (palette == IyPalette.oyun) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.m,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: iy.spacing.m,
            children: [
              const SizedBox.square(dimension: 56, child: IyNurMascot()),
              Expanded(
                child: IySurface(
                  padding: EdgeInsets.symmetric(
                    horizontal: iy.spacing.l,
                    vertical: iy.spacing.m,
                  ),
                  child: Text(
                    l10n.profileIntroOyun,
                    style: iy.type.body.copyWith(color: iy.colors.text),
                  ),
                ),
              ),
            ],
          ),
          title,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.s,
      children: [
        Row(
          spacing: iy.spacing.s,
          children: [
            const IyAvatar(
              source: BuiltInAvatar(AvatarId.amblemHatem),
              size: 28,
            ),
            Flexible(
              child: PageText(
                l10n.appTitle,
                style: iy.type.label.copyWith(
                  fontSize: IyDetail.brandLabelSize,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: iy.spacing.m),
        title,
        PageText(
          palette == IyPalette.modern
              ? l10n.profileIntroFormal
              : l10n.profileIntro,
          style: iy.type.body,
        ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    // Uyarı belirince ekran okuyucu duyurur.
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: iy.type.caption.copyWith(color: iy.colors.textMuted),
      ),
    );
  }
}

/// Modülün avatar sekmesi için açıklaması ([AvatarTabModule.avatarTabNote]).
class _ModuleNote extends StatelessWidget {
  const _ModuleNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(iy.radii.tile),
          border: Border.all(color: c.border),
        ),
        child: Padding(
          padding: EdgeInsets.all(iy.spacing.m),
          child: Row(
            spacing: iy.spacing.m,
            children: [
              IyGlyphIcon(IyGlyph.sparkle, size: 22, color: c.text),
              Expanded(
                child: Text(
                  text,
                  style: iy.type.caption.copyWith(
                    color: iy.palette == IyPalette.modern
                        ? c.textMuted
                        : c.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Yapay zekâ ile avatar · Yakında": Dal 1'de devre dışı, açıklamalı satır.
class _AiAvatarRow extends StatelessWidget {
  const _AiAvatarRow();

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final body = switch (palette) {
      IyPalette.oyun => l10n.profileAiAvatarOyun,
      IyPalette.modern => l10n.profileAiAvatarFormal,
      _ => l10n.profileAiAvatar,
    };
    return Semantics(
      container: true,
      enabled: false,
      label: l10n.comingSoonLabel(
        palette == IyPalette.modern ? l10n.profileAiAvatarTitleFormal : body,
      ),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(iy.radii.tile),
            border: Border.all(color: c.border),
          ),
          child: Padding(
            padding: EdgeInsets.all(iy.spacing.m),
            child: Row(
              spacing: iy.spacing.m,
              children: [
                IyGlyphIcon(IyGlyph.sparkle, size: 22, color: c.text),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (palette == IyPalette.modern)
                        Text(
                          l10n.profileAiAvatarTitleFormal,
                          style: iy.type.label.copyWith(color: c.text),
                        ),
                      Text(
                        body,
                        style: iy.type.caption.copyWith(
                          color: palette == IyPalette.modern
                              ? c.textMuted
                              : c.text,
                        ),
                      ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.accent.withValues(
                      alpha: IyDetail.selectedTintAlpha,
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: c.accent),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: iy.spacing.s,
                      vertical: iy.spacing.xxs,
                    ),
                    child: Text(
                      l10n.comingSoon,
                      style: iy.type.caption.copyWith(color: c.text),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
