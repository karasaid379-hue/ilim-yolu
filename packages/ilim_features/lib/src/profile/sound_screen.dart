/// Profil > Ses: genel susturma, efekt sesleri, arka plan sesi, sesli okuma
/// ve titreşim (profil başına).
library;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../common/settings_widgets.dart';
import '../session/profile_providers.dart';
import '../session/sound_providers.dart';

/// "Sesleri kapat" anahtarı (testler).
const Key soundMuteKey = ValueKey('ses-sessiz');

/// "Efekt sesleri" ana anahtarı (testler).
const Key soundSfxKey = ValueKey('ses-efekt');

/// Bir efekt kategorisinin alt anahtarı (testler).
Key soundSfxSubKey(SoundCategory category) =>
    ValueKey('ses-efekt-${category.name}');

/// Efekt kartındaki "Sesler kapalı" notu (testler).
const Key soundSfxMutedNoteKey = ValueKey('ses-efekt-kapali-notu');

/// Arka plan kartındaki "Sesler kapalı" notu (testler).
const Key soundBackgroundMutedNoteKey = ValueKey('ses-arkaplan-kapali-notu');

/// Efekt ses düzeyi kaydırıcısı (testler).
const Key soundSfxVolumeKey = ValueKey('ses-efekt-duzey');

/// Arka plan sesi segmentleri (testler).
const Key soundBackgroundKey = ValueKey('ses-arkaplan');

/// Arka plan sesi seçeneği (testler).
Key soundBackgroundOptionKey(BackgroundSound value) =>
    ValueKey('ses-arkaplan-${value.name}');

/// Arka plan ses düzeyi kaydırıcısı (testler).
const Key soundBackgroundVolumeKey = ValueKey('ses-arkaplan-duzey');

/// Otomatik sesli okuma anahtarı (testler).
const Key soundReadAloudKey = ValueKey('ses-okuma');

/// Titreşim anahtarı (testler).
const Key soundHapticsKey = ValueKey('ses-titresim');

/// Türkçe ses yardım kartı (testler).
const Key soundVoiceHelpKey = ValueKey('ses-ses-yardim');

/// iOS sessiz anahtarı notu (testler).
const Key soundIosNoteKey = ValueKey('ses-ios-notu');

/// Ekran okuyucu bilgi notu (testler).
const Key soundScreenReaderNoteKey = ValueKey('ses-ekran-okuyucu-notu');

/// Efekt ses düzeyi kaydırıcısının adımı (yüzde).
const int soundSfxVolumeStep = 10;

/// Arka plan ses düzeyi kaydırıcısının adımı (yüzde). Varsayılan değer (35)
/// bu adımın katıdır.
const int soundBackgroundVolumeStep = 5;

/// Ses ayarları. Seçim anında profile kaydedilir; kapı yoktur (Görünüm gibi).
///
/// - **Sesleri kapat:** efekt ve arka plan sesini birlikte susturur; alttaki
///   tercihleri silmez, sesli okuma ve titreşim etkilenmez.
/// - **Efekt sesleri:** ana anahtar ve altı alt anahtar (doğru, yanlış, düğme
///   ve şık, seri, rozet, tur sonu). Ana anahtar kapalıyken alt anahtarlar
///   devre dışıdır ama değerleri korunur.
/// - **Arka plan sesi:** Kapalı / Doğa / Yumuşak ton; yalnız seçili seçeneğin
///   açıklaması görünür.
/// - **Sesli okuma:** otomatik okuma tercihi (yaş varsayılanı ya da kullanıcı
///   seçimi); "Soruyu sesli oku" düğmesinden bağımsızdır. Cihazda Türkçe ses
///   yoksa yardım kartı çıkar.
/// - **Titreşim.**
/// - iOS'ta sessiz anahtar notu; ekran okuyucu açıkken bilgi notu.
///
/// Enstrümansız mod (`SoundPrefs.instrumentFree`) kararı beklediği için
/// arayüzde yoktur.
class SoundScreen extends ConsumerWidget {
  /// Ekran.
  const SoundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final gutter = pageGutter(context);
    final profile = ref.watch(activeProfileProvider);
    if (profile == null) return const SizedBox.shrink();
    final prefs = ref.watch(soundPrefsProvider);
    final readAloud = ref.watch(effectiveReadAloudProvider);
    final screenReader = ref.watch(screenReaderActiveProvider);
    final capabilities = ref.watch(readAloudCapabilitiesProvider).value;
    final formal = isFormal(context);

    void update(SoundPrefs Function(SoundPrefs current) change) => runGuarded(
      context,
      () => ref.read(soundPrefsProvider.notifier).update(change),
    );

    final effectsOn = prefs.sfxEnabled;
    final muted = prefs.muted;
    // (kategori, başlık, açıklama, değer, yazma)
    final subs =
        <
          ({
            SoundCategory category,
            String title,
            String note,
            bool value,
            SoundPrefs Function(SoundPrefs p, bool v) write,
          })
        >[
          (
            category: SoundCategory.correct,
            title: l10n.soundSettingsCorrectTitle,
            note: l10n.soundSettingsCorrectNote,
            value: prefs.sfxCorrect,
            write: (p, v) => p.copyWith(sfxCorrect: v),
          ),
          (
            category: SoundCategory.wrong,
            title: l10n.soundSettingsWrongTitle,
            note: l10n.soundSettingsWrongNote,
            value: prefs.sfxWrong,
            write: (p, v) => p.copyWith(sfxWrong: v),
          ),
          (
            category: SoundCategory.tap,
            title: l10n.soundSettingsTapTitle,
            note: l10n.soundSettingsTapNote,
            value: prefs.sfxTap,
            write: (p, v) => p.copyWith(sfxTap: v),
          ),
          (
            category: SoundCategory.streak,
            title: l10n.soundSettingsStreakTitle,
            note: l10n.soundSettingsStreakNote,
            value: prefs.sfxStreak,
            write: (p, v) => p.copyWith(sfxStreak: v),
          ),
          (
            category: SoundCategory.badge,
            title: l10n.soundSettingsBadgeTitle,
            note: l10n.soundSettingsBadgeNote,
            value: prefs.sfxBadge,
            write: (p, v) => p.copyWith(sfxBadge: v),
          ),
          (
            category: SoundCategory.roundEnd,
            title: l10n.soundSettingsRoundEndTitle,
            note: l10n.soundSettingsRoundEndNote,
            value: prefs.sfxRoundEnd,
            write: (p, v) => p.copyWith(sfxRoundEnd: v),
          ),
        ];

    final backgroundNote = switch (prefs.background) {
      BackgroundSound.off => l10n.soundSettingsBackgroundOffNote,
      BackgroundSound.nature => l10n.soundSettingsBackgroundNatureNote,
      BackgroundSound.softTone => l10n.soundSettingsBackgroundSoftToneNote,
    };

    return IlimPage(
      body: PageScroll(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.l, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.m,
          children: [
            IlimPageHeader(
              title: l10n.soundSettingsTitle,
              back: const IlimBackButton(),
            ),
            if (screenReader)
              _InfoRow(
                key: soundScreenReaderNoteKey,
                text: formal
                    ? l10n.soundSettingsScreenReaderNoteFormal
                    : l10n.soundSettingsScreenReaderNote,
              ),
            SettingsSection(
              children: [
                _SoundSwitchRow(
                  key: soundMuteKey,
                  title: l10n.soundSettingsMuteTitle,
                  note: formal
                      ? l10n.soundSettingsMuteNoteFormal
                      : l10n.soundSettingsMuteNote,
                  value: prefs.muted,
                  onChanged: (v) => update((p) => p.copyWith(muted: v)),
                ),
              ],
            ),
            SettingsSection(
              children: [
                // "Sesleri kapat" açıkken kart düzenlenebilir kalır; yalnız
                // soluk görünür ve kısa bir not söyler (devre dışı değil).
                if (muted) const _MutedNote(key: soundSfxMutedNoteKey),
                _SoundSwitchRow(
                  key: soundSfxKey,
                  title: l10n.soundSettingsEffectsTitle,
                  note: l10n.soundSettingsEffectsNote,
                  value: effectsOn,
                  dimmed: muted,
                  onChanged: (v) => update((p) => p.copyWith(sfxEnabled: v)),
                ),
                if (!effectsOn)
                  Text(
                    l10n.soundSettingsEffectsOffNote,
                    style: iy.type.caption.copyWith(
                      color: iy.colors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                for (final sub in subs)
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: iy.spacing.m),
                    child: _SoundSwitchRow(
                      key: soundSfxSubKey(sub.category),
                      title: sub.title,
                      note: sub.note,
                      value: sub.value,
                      dimmed: muted,
                      onChanged: effectsOn
                          ? (v) => update((p) => sub.write(p, v))
                          : null,
                      disabledSemantic: l10n.soundSettingsSubDisabledSemantic(
                        sub.title,
                      ),
                    ),
                  ),
                _VolumeSlider(
                  sliderKey: soundSfxVolumeKey,
                  title: l10n.soundSettingsSfxVolumeTitle,
                  value: prefs.sfxVolume,
                  dimmed: muted || !effectsOn,
                  step: soundSfxVolumeStep,
                  onCommit: (v) => update((p) => p.copyWith(sfxVolume: v)),
                ),
              ],
            ),
            SettingsSection(
              title: l10n.soundSettingsBackgroundTitle,
              children: [
                if (muted) const _MutedNote(key: soundBackgroundMutedNoteKey),
                IySegmented<BackgroundSound>(
                  key: soundBackgroundKey,
                  expand: true,
                  selected: prefs.background,
                  segments: [
                    for (final value in BackgroundSound.values)
                      IySegment(
                        key: soundBackgroundOptionKey(value),
                        value: value,
                        label: backgroundSoundLabel(l10n, value),
                      ),
                  ],
                  onChanged: (value) =>
                      update((p) => p.copyWith(background: value)),
                ),
                SettingsNote(backgroundNote),
                _VolumeSlider(
                  sliderKey: soundBackgroundVolumeKey,
                  title: l10n.soundSettingsBackgroundVolumeTitle,
                  value: prefs.backgroundVolume,
                  dimmed: muted || prefs.background == BackgroundSound.off,
                  step: soundBackgroundVolumeStep,
                  onCommit: (v) =>
                      update((p) => p.copyWith(backgroundVolume: v)),
                ),
                SettingsNote(l10n.soundSettingsBackgroundWhenNote),
              ],
            ),
            SettingsSection(
              children: [
                _SoundSwitchRow(
                  key: soundReadAloudKey,
                  title: l10n.soundSettingsReadAloudTitle,
                  note: iy.palette == IyPalette.oyun
                      ? l10n.soundSettingsReadAloudNoteOyun
                      : l10n.soundSettingsReadAloudNote,
                  value: readAloud,
                  onChanged: (v) => update((p) => p.copyWith(readAloud: v)),
                ),
                if (capabilities != null &&
                    !const ReadAloudPolicy().enabled(capabilities))
                  const _VoiceHelpCard(key: soundVoiceHelpKey),
                _SoundSwitchRow(
                  key: soundHapticsKey,
                  title: l10n.soundSettingsHapticsTitle,
                  note: l10n.soundSettingsHapticsNote,
                  value: prefs.haptics,
                  onChanged: (v) => update((p) => p.copyWith(haptics: v)),
                ),
              ],
            ),
            if (defaultTargetPlatform == TargetPlatform.iOS)
              _InfoRow(
                key: soundIosNoteKey,
                text: l10n.soundSettingsIosSilentNote,
              ),
          ],
        ),
      ),
    );
  }
}

/// Not simgesinin boyutu: token değeri metin ölçeğiyle büyür (büyük metinde
/// simge satırdan küçük kalmaz).
double _noteGlyphSize(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(IyDetail.noteGlyphSize);

/// "Sesleri kapat" açıkken efekt ve arka plan kartlarının başındaki kısa not.
class _MutedNote extends StatelessWidget {
  const _MutedNote({super.key});

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return Row(
      spacing: iy.spacing.s,
      children: [
        ExcludeSemantics(
          child: IyGlyphIcon(
            IyGlyph.speakerWaves,
            size: _noteGlyphSize(context),
            color: iy.colors.text,
          ),
        ),
        Expanded(
          child: Text(
            l10n.soundSettingsMutedCardNote,
            style: iy.type.caption.copyWith(
              color: iy.colors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Soluk gösterim (yalnız anahtar ve kaydırıcıda; metin 4.5:1'i korumak için
/// soluk renkle çizilir, saydamlaşmaz): ayar yine de düzenlenebilir, devre
/// dışı değil. Yüksek kontrastta solukluk 3:1 kenar oranını bozacağından
/// çizilmez; durumu not söyler.
Widget _fade(
  BuildContext context, {
  required bool dimmed,
  required Widget child,
}) {
  final iy = IyTheme.of(context);
  if (!dimmed || iy.highContrast) return child;
  return Opacity(opacity: IyDetail.mutedSettingOpacity, child: child);
}

/// Simgeli bilgi satırı (ekranın kendi bölümü olmayan notlar).
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.text, super.key});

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: iy.spacing.s,
        children: [
          ExcludeSemantics(
            child: IyGlyphIcon(
              IyGlyph.info,
              size: _noteGlyphSize(context),
              color: c.text,
            ),
          ),
          Expanded(
            child: Text(text, style: iy.type.caption.copyWith(color: c.text)),
          ),
        ],
      ),
    );
  }
}

/// Başlık, açıklama ve anahtardan oluşan satır. [onChanged] `null` ise
/// anahtar devre dışıdır: değeri korunur, başlık soluk çizilir ve ekran
/// okuyucu [disabledSemantic] etiketini okur.
class _SoundSwitchRow extends StatelessWidget {
  const _SoundSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.note,
    this.disabledSemantic,
    this.dimmed = false,
    super.key,
  });

  final String title;
  final String? note;

  /// Sesler kapalı: satır soluk çizilir ama düzenlenebilir kalır.
  final bool dimmed;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? disabledSemantic;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final enabled = onChanged != null;
    final note = this.note;
    return Row(
      spacing: iy.spacing.m,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: iy.type.body.copyWith(
                  color: enabled && !dimmed ? c.text : c.textMuted,
                  fontWeight: rowTitleWeight(iy),
                ),
              ),
              if (note != null) SettingsNote(note),
            ],
          ),
        ),
        _fade(
          context,
          dimmed: dimmed,
          child: IySwitch(
            value: value,
            onChanged: onChanged,
            semanticLabel: enabled ? title : (disabledSemantic ?? title),
          ),
        ),
      ],
    );
  }
}

/// Ses düzeyi: başlık, değer ve kaydırıcı. Sürüklerken değer yalnız burada
/// tutulur; sürükleme bitince (adım adım ayarlamada her adımda) bir kez
/// kaydedilir.
class _VolumeSlider extends StatefulWidget {
  const _VolumeSlider({
    required this.title,
    required this.value,
    required this.step,
    required this.onCommit,
    required this.sliderKey,
    this.dimmed = false,
  });

  /// Kaydırıcının anahtarı (testler).
  final Key sliderKey;

  /// Ses kapalı ya da bu ses türü kapalı: soluk çizilir, düzenlenebilir kalır.
  final bool dimmed;
  final String title;
  final int value;
  final int step;
  final ValueChanged<int> onCommit;

  @override
  State<_VolumeSlider> createState() => _VolumeSliderState();
}

class _VolumeSliderState extends State<_VolumeSlider> {
  /// Sürüklenen değer; yoksa kayıtlı değer.
  int? _pending;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final value = _pending ?? widget.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: iy.spacing.m,
          children: [
            Expanded(
              child: Text(
                widget.title,
                style: iy.type.body.copyWith(
                  color: widget.dimmed ? iy.colors.textMuted : iy.colors.text,
                  fontWeight: rowTitleWeight(iy),
                ),
              ),
            ),
            // Değer kaydırıcının anlamsal değeri olarak da okunur.
            ExcludeSemantics(
              child: Text(
                l10n.soundSettingsVolumeValue(value),
                style: iy.type.body.copyWith(
                  color: widget.dimmed ? iy.colors.textMuted : iy.colors.text,
                  fontWeight: rowTitleWeight(iy),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        _fade(
          context,
          dimmed: widget.dimmed,
          child: IySlider(
            key: widget.sliderKey,
            value: value.toDouble(),
            min: SoundRules.minVolume.toDouble(),
            max: SoundRules.maxVolume.toDouble(),
            step: widget.step.toDouble(),
            semanticLabel: widget.title,
            semanticValue: (v) => l10n.soundSettingsVolumeSpoken(v.round()),
            onChanged: (v) => setState(() => _pending = v.round()),
            onChangeEnd: (v) {
              // Gösterilen değer yazma sürerken de yeni tercihtir
              // ([SoundPrefsNotifier] anında yansıtır); yerel değer bırakılır.
              widget.onCommit(v.round());
              setState(() => _pending = null);
            },
          ),
        ),
      ],
    );
  }
}

/// Cihazda Türkçe ses yokken: sesin nasıl yükleneceğini anlatan kart.
class _VoiceHelpCard extends StatelessWidget {
  const _VoiceHelpCard({super.key});

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final formal = isFormal(context);
    final steps = switch (defaultTargetPlatform) {
      TargetPlatform.android =>
        formal
            ? l10n.soundSettingsVoiceHelpAndroidFormal
            : l10n.soundSettingsVoiceHelpAndroid,
      TargetPlatform.iOS =>
        formal
            ? l10n.soundSettingsVoiceHelpIosFormal
            : l10n.soundSettingsVoiceHelpIos,
      _ =>
        formal
            ? l10n.soundSettingsVoiceHelpOtherFormal
            : l10n.soundSettingsVoiceHelpOther,
    };
    // Ekran okuyucu ">" işaretini okumaz ya da "büyüktür" der; virgül olur.
    final spokenSteps = steps.replaceAll(' > ', ', ');
    return IySurface(
      kind: IySurfaceKind.soft,
      radius: BorderRadius.circular(iy.radii.tile),
      padding: EdgeInsets.all(iy.spacing.l),
      child: Semantics(
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: iy.spacing.xs,
          children: [
            Row(
              spacing: iy.spacing.s,
              children: [
                ExcludeSemantics(
                  child: IyGlyphIcon(
                    IyGlyph.info,
                    size: _noteGlyphSize(context),
                    color: c.text,
                  ),
                ),
                Expanded(
                  child: Text(
                    l10n.soundSettingsVoiceHelpTitle,
                    style: iy.type.body.copyWith(
                      color: c.text,
                      fontWeight: rowTitleWeight(iy),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              l10n.soundSettingsVoiceHelpIntro,
              style: iy.type.caption.copyWith(color: c.text),
            ),
            Semantics(
              label: spokenSteps,
              excludeSemantics: true,
              child: Text(
                steps,
                style: iy.type.caption.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              l10n.soundSettingsVoiceHelpMenuNote,
              style: iy.type.caption.copyWith(color: c.textMuted),
            ),
            // Oyun'da kullanıcı çocuk olabilir: ses yükleme adımları için
            // bir yetişkinden yardım istenir.
            if (iy.palette == IyPalette.oyun)
              Text(
                l10n.soundSettingsVoiceHelpOyunAsk,
                style: iy.type.caption.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
