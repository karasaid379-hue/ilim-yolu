/// Profil > Görünüm: tema, Cam görünümü, yazı boyutu, hareketi ve
/// şeffaflığı azalt (profil başına) ve görsel kalite (cihaz düzeyi).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../session/appearance_root.dart';
import '../session/profile_providers.dart';
import '../session/theme_providers.dart';

/// Tema seçeneğinin anahtarı (testler).
Key appearanceThemeKey(ThemeChoice choice) =>
    ValueKey('gorunum-tema-${choice.name}');

/// Görsel kalite seçeneğinin anahtarı (testler).
Key appearanceQualityKey(VisualQualityPreference preference) =>
    ValueKey('gorunum-kalite-${preference.name}');

/// Cam görünümü seçeneğinin anahtarı (testler).
Key appearanceCamKey(CamAppearance value) =>
    ValueKey('gorunum-cam-${value.name}');

/// Segmentli seçimlerin anahtarları (testler).
const Key appearanceThemeSegmentsKey = ValueKey('gorunum-tema');

/// Cam görünümü segmentleri (testler).
const Key appearanceCamSegmentsKey = ValueKey('gorunum-cam');

/// Görsel kalite segmentleri (testler).
const Key appearanceQualitySegmentsKey = ValueKey('gorunum-kalite');

/// Yazı boyutu kaydırıcısı (testler).
const Key appearanceTextScaleKey = ValueKey('gorunum-yazi');

/// "Hareketi azalt" anahtarı (testler).
const Key appearanceReduceMotionKey = ValueKey('gorunum-hareket');

/// "Şeffaflığı azalt" anahtarı (testler).
const Key appearanceReduceTransparencyKey = ValueKey('gorunum-seffaflik');

/// Yazı boyutu önizlemesi (testler).
const Key appearanceTextPreviewKey = ValueKey('gorunum-yazi-onizleme');

/// Görünüm. Seçim anında kaydedilir; kapı yoktur.
///
/// - Tema: Otomatik / Oyun / Cam / Modern (segmentli); altında yalnızca
///   seçili seçeneğin açıklaması (Otomatik'te "Şu an: …"). Profil başınadır.
/// - Cam görünümü: Cihaza uy / Gece / Gündüz; yalnızca etkin tema Cam iken
///   görünür.
/// - Yazı boyutu: 1.0–2.0 arası kaydırıcı (0,1 adım). Sürüklerken önizleme
///   anında değişir; kayıt sürükleme bitince yapılır. Etkin ölçek cihazın
///   ölçeğiyle büyüğüdür (en çok 2.0).
/// - Hareketi azalt, şeffaflığı azalt: cihazda açıksa açık kalır,
///   kapatılamaz.
/// - Görsel kalite: Otomatik / Yüksek / Dengeli / Pil dostu; cihaz ayarıdır
///   (`app_meta`), bütün profiller için geçerlidir. Otomatik'te açıklama o
///   anki kademeyi söyler.
///
/// Segmentler sığmazsa (dar ekran, büyük yazı) alt alta dizilir
/// ([IySegmented]).
///
/// Tema dışındaki görünüm tercihleri profilin `appearance` alanıdır
/// (user.db `profiles`); profil silinince birlikte silinir.
class AppearanceScreen extends ConsumerWidget {
  /// Ekran.
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final gutter = pageGutter(context);
    final profile = ref.watch(activeProfileProvider);
    if (profile == null) return const SizedBox.shrink();
    final preference =
        ref.watch(visualQualityPreferenceProvider).value ??
        VisualQualityPreference.auto;
    final qualityNow = ref.watch(visualQualityProvider);
    final autoTheme = AgeRules.forAge(profile.age).theme;
    final prefs = profile.appearance;
    final platform = PlatformAccessibility.of(context);
    final showCam = ref.watch(appThemeProvider) == AppTheme.cam;
    final platformBrightness = ref.watch(platformBrightnessProvider);

    void save(AppearancePrefs value) =>
        runGuarded(context, () => saveAppearance(ref, value));

    final themeNote = switch (profile.themeChoice) {
      ThemeChoice.auto => l10n.appearanceAutoNow(themeLabel(l10n, autoTheme)),
      ThemeChoice.oyun => l10n.appearanceThemeOyunNote,
      ThemeChoice.cam => l10n.appearanceThemeCamNote,
      ThemeChoice.modern => l10n.appearanceThemeModernNote,
    };
    final camNow = camAppearanceLabel(
      l10n,
      platformBrightness == Brightness.light
          ? CamAppearance.day
          : CamAppearance.night,
    );

    return IlimPage(
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.l, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.m,
          children: [
            IlimPageHeader(
              title: l10n.appearanceTitle,
              back: const IlimBackButton(),
            ),
            _Section(
              title: l10n.appearanceTheme,
              note: l10n.appearanceThemeNote,
              children: [
                IySegmented<ThemeChoice>(
                  key: appearanceThemeSegmentsKey,
                  expand: true,
                  selected: profile.themeChoice,
                  segments: [
                    for (final choice in ThemeChoice.values)
                      IySegment(
                        key: appearanceThemeKey(choice),
                        value: choice,
                        label: choice == ThemeChoice.auto
                            ? l10n.themeChoiceAutoShort
                            : themeChoiceLabel(l10n, choice),
                      ),
                  ],
                  onChanged: (choice) => runGuarded(
                    context,
                    () => ref
                        .read(activeProfileProvider.notifier)
                        .save(profile.copyWith(themeChoice: choice)),
                  ),
                ),
                _Note(themeNote),
              ],
            ),
            if (showCam)
              _Section(
                title: l10n.appearanceCam,
                children: [
                  IySegmented<CamAppearance>(
                    key: appearanceCamSegmentsKey,
                    expand: true,
                    selected: prefs.camAppearance,
                    segments: [
                      for (final value in CamAppearance.values)
                        IySegment(
                          key: appearanceCamKey(value),
                          value: value,
                          label: camAppearanceLabel(l10n, value),
                        ),
                    ],
                    onChanged: (value) =>
                        save(prefs.copyWith(camAppearance: value)),
                  ),
                  if (prefs.camAppearance == CamAppearance.system)
                    _Note(l10n.camAppearanceSystemNote(camNow)),
                ],
              ),
            _TextSizeSection(prefs: prefs),
            _Section(
              title: l10n.appearanceAccessibility,
              note: l10n.appearanceAccessibilityNote,
              children: [
                _AccessibilitySwitch(
                  key: appearanceReduceMotionKey,
                  title: l10n.reduceMotionTitle,
                  note: l10n.reduceMotionNote,
                  value: prefs.reduceMotion,
                  platformOn: platform.reduceMotion,
                  onChanged: (value) =>
                      save(prefs.copyWith(reduceMotion: value)),
                ),
                _AccessibilitySwitch(
                  key: appearanceReduceTransparencyKey,
                  title: l10n.reduceTransparencyTitle,
                  note: l10n.reduceTransparencyNote,
                  value: prefs.reduceTransparency,
                  platformOn: platform.reduceTransparency,
                  onChanged: (value) =>
                      save(prefs.copyWith(reduceTransparency: value)),
                ),
              ],
            ),
            _Section(
              title: l10n.appearanceQuality,
              note: l10n.appearanceQualityNote,
              children: [
                IySegmented<VisualQualityPreference>(
                  key: appearanceQualitySegmentsKey,
                  expand: true,
                  selected: preference,
                  segments: [
                    for (final value in VisualQualityPreference.values)
                      IySegment(
                        key: appearanceQualityKey(value),
                        value: value,
                        label: qualityPreferenceLabel(l10n, value),
                      ),
                  ],
                  onChanged: (value) => runGuarded(
                    context,
                    () => ref
                        .read(visualQualityPreferenceProvider.notifier)
                        .set(value),
                  ),
                ),
                _Note(
                  qualityNote(
                    l10n,
                    preference,
                    now: qualityNow,
                    formal: isFormal(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Başlık, isteğe bağlı kısa not ve denetimlerden oluşan kart.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.note});

  final String title;
  final String? note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return IySurface(
      padding: EdgeInsets.all(iy.spacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.s,
        children: [
          Semantics(
            header: true,
            child: IlimRowLabel(title: title, note: note),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// Seçili seçeneğin tek satırlık açıklaması.
class _Note extends StatelessWidget {
  const _Note(this.text, {this.spoken});

  final String text;
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return Semantics(
      label: spoken ?? spokenText(AppLocalizations.of(context), text),
      excludeSemantics: true,
      child: Text(
        text,
        style: iy.type.caption.copyWith(color: iy.colors.textMuted),
      ),
    );
  }
}

/// Yazı boyutu: kaydırıcı, değer, cihaz notu ve önizleme.
///
/// Sürüklerken değer yalnızca bu bölümde tutulur ve önizlemeye uygulanır;
/// sürükleme bitince (ya da adım adım ayarlamada her adımda) bir kez
/// kaydedilir. Kayıt bitene kadar kaydırıcı bırakılan değerde kalır.
class _TextSizeSection extends ConsumerStatefulWidget {
  const _TextSizeSection({required this.prefs});

  final AppearancePrefs prefs;

  @override
  ConsumerState<_TextSizeSection> createState() => _TextSizeSectionState();
}

class _TextSizeSectionState extends ConsumerState<_TextSizeSection> {
  /// Sürüklenen ya da kaydedilmekte olan değer; yoksa profilin değeri.
  double? _pending;

  static int _percent(double value) => (value * 100).round();

  Future<void> _commit(double value) async {
    setState(() => _pending = value);
    await runGuarded(
      context,
      () => saveAppearance(ref, widget.prefs.copyWith(textScale: value)),
    );
    if (mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final l10n = AppLocalizations.of(context);
    final formal = isFormal(context);
    final platform = PlatformAccessibility.of(context);
    final value = _pending ?? widget.prefs.textScale;
    final platformScale = platform.textScaler.scale(1);
    final effective = AppearanceRules.textScale(
      platform: platformScale,
      preferred: value,
    );
    final deviceLarger =
        platformScale > AppearanceRules.normalizeTextScale(value);
    final note = deviceLarger
        ? _Note(
            l10n.appearanceTextScaleDevice(_percent(effective)),
            spoken: l10n.appearanceTextScaleDeviceSpoken(_percent(effective)),
          )
        : _Note(
            formal
                ? l10n.appearanceTextSizeNoteFormal
                : l10n.appearanceTextSizeNote,
          );

    return _Section(
      title: l10n.appearanceTextSize,
      children: [
        Row(
          spacing: iy.spacing.m,
          children: [
            Expanded(
              child: IySlider(
                key: appearanceTextScaleKey,
                value: value,
                min: AppearanceRules.minTextScale,
                max: AppearanceRules.maxTextScale,
                step: AppearanceRules.textScaleStep,
                semanticLabel: l10n.appearanceTextSize,
                semanticValue: (v) =>
                    l10n.appearanceTextScaleSpoken(_percent(v)),
                onChanged: (v) => setState(() => _pending = v),
                onChangeEnd: _commit,
              ),
            ),
            // Değer kaydırıcının anlamsal değeri olarak da okunur.
            ExcludeSemantics(
              child: Text(
                l10n.appearanceTextScaleValue(_percent(value)),
                style: iy.type.body.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        note,
        // Önizleme kökün ölçekleyicisini değil, kaydırıcının o anki değerini
        // kullanır; kayıttan sonra ikisi aynıdır.
        MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: effectiveTextScaler(platform.textScaler, value),
          ),
          child: _TextPreview(
            key: appearanceTextPreviewKey,
            title: l10n.appearanceTextPreviewTitle,
            text: formal
                ? l10n.appearanceTextPreviewFormal
                : l10n.appearanceTextPreview,
          ),
        ),
      ],
    );
  }
}

/// Yazı boyutu önizlemesi.
class _TextPreview extends StatelessWidget {
  const _TextPreview({required this.title, required this.text, super.key});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return IySurface(
      kind: IySurfaceKind.soft,
      radius: BorderRadius.circular(iy.radii.tile),
      padding: EdgeInsets.symmetric(
        horizontal: iy.spacing.l,
        vertical: iy.spacing.m,
      ),
      child: Semantics(
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: iy.spacing.xs,
          children: [
            Text(title, style: iy.type.caption.copyWith(color: c.textMuted)),
            Text(text, style: iy.type.body.copyWith(color: c.text)),
          ],
        ),
      ),
    );
  }
}

/// Erişilebilirlik anahtarı. Cihazda açıksa açık görünür, kapatılamaz ve
/// "Cihaz ayarı açık" notu gösterilir; ekran okuyucu nedenini okur.
class _AccessibilitySwitch extends StatelessWidget {
  const _AccessibilitySwitch({
    required this.title,
    required this.note,
    required this.value,
    required this.platformOn,
    required this.onChanged,
    super.key,
  });

  final String title;
  final String note;
  final bool value;
  final bool platformOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return Row(
      spacing: iy.spacing.m,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              IlimRowLabel(title: title, note: note),
              if (platformOn)
                Text(
                  l10n.appearanceDeviceSettingOn,
                  style: iy.type.caption.copyWith(
                    color: iy.colors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        IySwitch(
          value: platformOn || value,
          onChanged: platformOn ? null : onChanged,
          semanticLabel: platformOn
              ? l10n.appearanceLockedSemantic(title)
              : title,
        ),
      ],
    );
  }
}
