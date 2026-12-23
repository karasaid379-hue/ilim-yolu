/// Profil sekmesi: etkin profil, bu cihazdaki profiller, yeni profil,
/// Görünüm, Ses ve modüllerin ayar bölümleri.
library;

import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../common/link_row.dart';
import '../module/feature_modules_provider.dart';
import '../recovery/old_data.dart';
import '../routing/paths.dart';
import '../session/hooks.dart';
import '../session/profile_providers.dart';
import '../session/sound_providers.dart';
import '../session/theme_providers.dart';

/// Düzenle düğmesinin anahtarı (testler).
const Key profileEditKey = ValueKey('profil-duzenle');

/// Yeni profil düğmesinin anahtarı (testler).
const Key profileAddKey = ValueKey('profil-ekle');

/// Görünüm satırının anahtarı (testler).
const Key profileAppearanceKey = ValueKey('profil-gorunum');

/// Ses satırının anahtarı (testler).
const Key profileSoundKey = ValueKey('profil-ses');

/// Geçmiş düğmesinin anahtarı (testler).
const Key profileHistoryKey = ValueKey('profil-gecmis');

/// Hakkında satırının anahtarı (testler).
const Key profileAboutKey = ValueKey('profil-hakkinda');

/// Profil satırının anahtarı (testler).
Key profileRowKey(int id) => ValueKey('profil-satir-$id');

/// Profilin avatarının gösterim kaynağı (B6): yerleşik avatar, parçalardan
/// kurulmuş avatar ya da (okunamayan kayıtta) Hatem amblemi.
///
/// Saf okumadır: ham kayıt hiçbir koşulda yazılmaz ya da değiştirilmez.
AvatarSource avatarSourceOf(Profile profile) =>
    StoredAvatar.parse(profile.avatarId).toDisplaySource();

/// Profil sekmesi.
///
/// - Başka bir profile her geçiş ebeveyn kapısından geçer
///   ([ParentGateAction.switchProfile]); kapı geçilmezse (yanlış cevap,
///   Vazgeç ya da bekleme) etkin profil değişmez.
/// - Yeni profil ebeveyn kapısından geçer; geçilirse profil oluşturma
///   [ParentGatePassed] yüküyle açılır.
/// - Görünüm ve Ses kapısızdır.
class ProfileScreen extends ConsumerWidget {
  /// Ekran.
  const ProfileScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final passed = await ref
        .read(parentGateProvider)
        .confirm(context, ParentGateAction.newProfile);
    if (passed == null || !context.mounted) return;
    await context.push(profileCreatePath, extra: passed);
  }

  Future<void> _switch(BuildContext context, WidgetRef ref, int id) async {
    final passed = await ref
        .read(parentGateProvider)
        .confirm(context, ParentGateAction.switchProfile);
    if (passed == null || !context.mounted) return;
    await runGuarded(
      context,
      () => ref.read(activeProfileProvider.notifier).select(id, gate: passed),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final gutter = pageGutter(context);
    final active = ref.watch(activeProfileProvider);
    final profiles = ref.watch(profileListProvider).value ?? const <Profile>[];
    if (active == null) return const SizedBox.shrink();
    final history = IyButton(
      key: profileHistoryKey,
      label: l10n.historyLink,
      variant: IyButtonVariant.secondary,
      onPressed: () => context.push(historyPath),
    );
    final sections = [
      for (final module in ref.watch(featureModulesProvider))
        ...module.settingsSections,
    ];

    return IlimPage(
      body: PageScroll(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.l, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.l,
          children: [
            IlimPageHeader(
              title: l10n.profileTabTitle,
              back: const IlimBackButton(),
            ),
            _ActiveCard(profile: active),
            Semantics(
              header: true,
              child: PageText(l10n.profileListTitle, style: iy.type.label),
            ),
            for (final profile in profiles)
              IlimChoiceRow(
                key: profileRowKey(profile.id),
                title: profile.name,
                note: _bandAndAge(l10n, profile),
                selected: profile.id == active.id,
                semanticLabel: profile.id == active.id
                    ? '${profile.name}. ${l10n.profileCurrent}'
                    : l10n.profileSwitchLabel(profile.name),
                leading: IyAvatar(
                  source: avatarSourceOf(profile),
                  size: IyDetail.profileRowAvatarSize,
                ),
                onPressed: profile.id == active.id
                    ? null
                    : () => _switch(context, ref, profile.id),
              ),
            IyButton(
              key: profileAddKey,
              label: l10n.profileAdd,
              variant: IyButtonVariant.secondary,
              leading: IyGlyphIcon(
                IyGlyph.plus,
                size: IyDetail.profileSmallGlyphSize,
                color: iy.colors.text,
              ),
              onPressed: () => _add(context, ref),
            ),
            PageText(l10n.profileAddNote, style: iy.type.caption),
            const _AppearanceLink(),
            const _SoundLink(),
            // Modül bölümleri (Dal 2); modül yoksa hiçbir şey eklenmez ve
            // Geçmiş düğmesi doğrudan bu sütundadır. Bölüm görünmezse
            // (boyutu sıfır) arkasına boşluk da eklenmez.
            if (sections.isEmpty)
              history
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final section in sections)
                    _TrailingGapIfVisible(
                      gap: iy.spacing.l,
                      child: Builder(builder: section),
                    ),
                  history,
                ],
              ),
            // En altta: künye, lisanslar ve gizlilik.
            IlimLinkRow(
              key: profileAboutKey,
              glyph: IyGlyph.info,
              title: l10n.aboutTitle,
              note: l10n.aboutLinkNote,
              onPressed: () => context.push(aboutPath),
            ),
            // Yalnız kurtarmadan kalan bir eski kopya varken; en altta.
            if (ref.watch(hasOldUserDataProvider).value ?? false)
              const OldDataCopyRow(),
          ],
        ),
      ),
      bottom: Padding(
        padding: EdgeInsets.fromLTRB(gutter, 0, gutter, iy.spacing.m),
        child: IyBottomNav(
          current: IyNavDestination.profile,
          onSelected: (d) => switch (d) {
            IyNavDestination.home => context.go(homePath),
            IyNavDestination.leaderboard => context.push(leaderboardPath),
            IyNavDestination.profile => null,
          },
        ),
      ),
    );
  }
}

String _bandAndAge(AppLocalizations l10n, Profile profile) =>
    l10n.profileBandAndAge(
      bandLabel(l10n, AgeRules.forAge(profile.age).band),
      profile.age,
    );

class _ActiveCard extends StatelessWidget {
  const _ActiveCard({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    return IySurface(
      padding: EdgeInsets.all(iy.spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.l,
        children: [
          Row(
            spacing: iy.spacing.l,
            children: [
              IyAvatar(
                source: avatarSourceOf(profile),
                size: IyDetail.profileCardAvatarSize,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: iy.spacing.xxs,
                  children: [
                    Text(
                      profile.name,
                      style: iy.type.title.copyWith(color: c.text),
                    ),
                    Semantics(
                      label: spokenText(l10n, _bandAndAge(l10n, profile)),
                      excludeSemantics: true,
                      child: Text(
                        _bandAndAge(l10n, profile),
                        style: iy.type.caption.copyWith(color: c.textMuted),
                      ),
                    ),
                    Text(
                      l10n.profileCurrent,
                      style: iy.type.caption.copyWith(color: c.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
          IyButton(
            key: profileEditKey,
            label: l10n.profileEdit,
            semanticLabel: l10n.profileEditLabel(profile.name),
            variant: IyButtonVariant.secondary,
            onPressed: () => context.push(profileEditLocation(profile.id)),
          ),
        ],
      ),
    );
  }
}

/// Görünüm sayfasına giden satır: tema ve görsel kalite özeti.
class _AppearanceLink extends ConsumerWidget {
  const _AppearanceLink();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final choice =
        ref.watch(activeProfileProvider)?.themeChoice ?? ThemeChoice.auto;
    final preference =
        ref.watch(visualQualityPreferenceProvider).value ??
        VisualQualityPreference.auto;
    final summary = l10n.appearanceSummary(
      themeChoiceLabel(l10n, choice),
      preference == VisualQualityPreference.auto
          ? l10n.qualityAutoSummary(
              qualityLabel(l10n, ref.watch(visualQualityProvider)),
            )
          : qualityPreferenceLabel(l10n, preference),
    );
    return IyPressable(
      key: profileAppearanceKey,
      onPressed: () => context.push(appearancePath),
      semanticLabel: '${l10n.appearanceTitle}. ${spokenText(l10n, summary)}',
      focusRadius: BorderRadius.circular(iy.radii.tile),
      builder: (context, state) => IySurface(
        radius: BorderRadius.circular(iy.radii.tile),
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.l,
          vertical: iy.spacing.m,
        ),
        child: Row(
          spacing: iy.spacing.m,
          children: [
            IyGlyphIcon(
              IyGlyph.sliders,
              size: IyDetail.profileRowGlyphSize,
              color: c.text,
            ),
            Expanded(
              child: IlimRowLabel(title: l10n.appearanceTitle, note: summary),
            ),
            IyGlyphIcon(
              IyGlyph.chevronRight,
              size: IyDetail.profileSmallGlyphSize,
              color: c.text,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ses sayfasına giden satır: efekt ve arka plan sesi özeti.
class _SoundLink extends ConsumerWidget {
  const _SoundLink();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final prefs = ref.watch(soundPrefsProvider);
    final background = backgroundSoundLabel(l10n, prefs.background);
    final summary = prefs.muted
        ? l10n.soundSettingsSummaryMuted
        : (prefs.sfxEnabled
              ? l10n.soundSettingsSummaryEffectsOn(background)
              : l10n.soundSettingsSummaryEffectsOff(background));
    return IyPressable(
      key: profileSoundKey,
      onPressed: () => context.push(soundPath),
      semanticLabel: '${l10n.soundSettingsTitle}. ${spokenText(l10n, summary)}',
      focusRadius: BorderRadius.circular(iy.radii.tile),
      builder: (context, state) => IySurface(
        radius: BorderRadius.circular(iy.radii.tile),
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.l,
          vertical: iy.spacing.m,
        ),
        child: Row(
          spacing: iy.spacing.m,
          children: [
            IyGlyphIcon(
              IyGlyph.speaker,
              size: IyDetail.profileRowGlyphSize,
              color: c.text,
            ),
            Expanded(
              child: IlimRowLabel(
                title: l10n.soundSettingsTitle,
                note: summary,
              ),
            ),
            IyGlyphIcon(
              IyGlyph.chevronRight,
              size: IyDetail.profileSmallGlyphSize,
              color: c.text,
            ),
          ],
        ),
      ),
    );
  }
}

/// Çocuğu çizer; çocuğun yüksekliği sıfırdan büyükse altına [gap] kadar
/// boşluk ekler. Görünmeyen (boyutu sıfır) modül bölümü sayfada boşluk
/// bırakmaz.
class _TrailingGapIfVisible extends SingleChildRenderObjectWidget {
  /// Sarmalayıcı.
  const _TrailingGapIfVisible({required this.gap, required super.child});

  /// Görünür çocuğun altındaki boşluk.
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTrailingGap(gap);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderTrailingGap renderObject,
  ) => renderObject.gap = gap;
}

class _RenderTrailingGap extends RenderProxyBox {
  _RenderTrailingGap(this._gap);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _extra(double childHeight) => childHeight > 0 ? _gap : 0;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints.copyWith(minHeight: 0), parentUsesSize: true);
    final height = child.size.height;
    size = constraints.constrain(
      Size(child.size.width, height + _extra(height)),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final h = super.computeMinIntrinsicHeight(width);
    return h + _extra(h);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final h = super.computeMaxIntrinsicHeight(width);
    return h + _extra(h);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final childSize = child.getDryLayout(constraints.copyWith(minHeight: 0));
    return constraints.constrain(
      Size(childSize.width, childSize.height + _extra(childSize.height)),
    );
  }
}
