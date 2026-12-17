/// Bileşen galerisi (yalnızca geliştirme).
///
/// Bütün `ilim_ui` bileşenlerini dört palette (Oyun, Cam gece, Cam gündüz,
/// Modern), 1.0–2.0 metin ölçeğinde ve görsel kalite, hareketi azalt ve
/// şeffaflığı azalt ayarlarıyla gösterir. Rota debug yapıda ve
/// `--dart-define=ILIM_GALERI=true` ile derlenen profil yapısında kayıtlıdır;
/// yayın yapısında hiç yoktur (bkz. `app_router.dart`). Galeride gerçek isim
/// yoktur.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Galeri rotasının yolu.
const String galleryPath = '/galeri';

ThemeData _themeFor(IyPalette palette) => switch (palette) {
  IyPalette.oyun => buildIyTheme(AppTheme.oyun),
  IyPalette.camNight => buildIyTheme(AppTheme.cam),
  IyPalette.camDay => buildIyTheme(
    AppTheme.cam,
    camBrightness: Brightness.light,
  ),
  IyPalette.modern => buildIyTheme(AppTheme.modern),
};

/// Bileşen galerisi ekranı.
class GalleryScreen extends StatefulWidget {
  /// Galeriyi kurar.
  const GalleryScreen({
    this.initialPalette = IyPalette.camNight,
    this.initialTextScale = 1,
    super.key,
  });

  /// Açılışta seçili palet.
  final IyPalette initialPalette;

  /// Açılışta metin ölçeği (1.0–2.0).
  final double initialTextScale;

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  late IyPalette _palette = widget.initialPalette;
  late double _textScale = widget.initialTextScale;
  VisualQuality _quality = VisualQuality.balanced;
  bool _reduceMotion = false;
  bool _reduceTransparency = false;
  bool _background = true;

  @override
  Widget build(BuildContext context) {
    final theme = _themeFor(_palette);
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(_textScale)),
          child: IyVisualSettings(
            quality: _quality,
            reduceMotion: _reduceMotion,
            reduceTransparency: _reduceTransparency,
            camBrightness: _palette == IyPalette.camDay
                ? Brightness.light
                : Brightness.dark,
            child: IyGlassScope(
              child: Scaffold(
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_background) Positioned.fill(child: _pageBackground()),
                    SafeArea(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(IyTheme.of(context).spacing.l),
                        child: _Content(
                          palette: _palette,
                          textScale: _textScale,
                          quality: _quality,
                          reduceMotion: _reduceMotion,
                          reduceTransparency: _reduceTransparency,
                          background: _background,
                          onPalette: (v) => setState(() => _palette = v),
                          onTextScale: (v) => setState(() => _textScale = v),
                          onQuality: (v) => setState(() => _quality = v),
                          onReduceMotion: (v) =>
                              setState(() => _reduceMotion = v),
                          onReduceTransparency: (v) =>
                              setState(() => _reduceTransparency = v),
                          onBackground: (v) => setState(() => _background = v),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pageBackground() => switch (_palette) {
    IyPalette.oyun => const OyunDesen(),
    IyPalette.modern => const ModernFiligran(),
    IyPalette.camNight => const CamZemin(),
    IyPalette.camDay => const CamZemin(brightness: Brightness.light),
  };
}

class _Content extends StatelessWidget {
  const _Content({
    required this.palette,
    required this.textScale,
    required this.quality,
    required this.reduceMotion,
    required this.reduceTransparency,
    required this.background,
    required this.onPalette,
    required this.onTextScale,
    required this.onQuality,
    required this.onReduceMotion,
    required this.onReduceTransparency,
    required this.onBackground,
  });

  final IyPalette palette;
  final double textScale;
  final VisualQuality quality;
  final bool reduceMotion, reduceTransparency, background;
  final ValueChanged<IyPalette> onPalette;
  final ValueChanged<double> onTextScale;
  final ValueChanged<VisualQuality> onQuality;
  final ValueChanged<bool> onReduceMotion, onReduceTransparency, onBackground;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final gap = iy.spacing.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        _OnBackground(
          child: Semantics(
            header: true,
            child: Text(l10n.galleryTitle, style: iy.type.title),
          ),
        ),
        _Controls(
          key: galleryControlsKey,
          palette: palette,
          textScale: textScale,
          quality: quality,
          reduceMotion: reduceMotion,
          reduceTransparency: reduceTransparency,
          background: background,
          onPalette: onPalette,
          onTextScale: onTextScale,
          onQuality: onQuality,
          onReduceMotion: onReduceMotion,
          onReduceTransparency: onReduceTransparency,
          onBackground: onBackground,
        ),
        _Section(
          key: GallerySection.backgrounds.key,
          title: l10n.gallerySectionBackgrounds,
          child: _Backgrounds(),
        ),
        _Section(
          key: GallerySection.buttons.key,
          title: l10n.gallerySectionButtons,
          child: _Buttons(),
        ),
        _Section(
          key: GallerySection.controls.key,
          title: l10n.gallerySectionControls,
          child: _ControlsDemo(),
        ),
        _Section(
          key: GallerySection.answers.key,
          title: l10n.gallerySectionAnswers,
          child: _Answers(),
        ),
        _Section(
          key: GallerySection.timer.key,
          title: l10n.gallerySectionTimer,
          child: _Timer(),
        ),
        _Section(
          key: GallerySection.score.key,
          title: l10n.gallerySectionScore,
          child: _Score(),
        ),
        _Section(
          key: GallerySection.people.key,
          title: l10n.gallerySectionPeople,
          child: _People(),
        ),
        _Section(
          key: GallerySection.assistant.key,
          title: l10n.gallerySectionAssistant,
          child: _Assistant(),
        ),
        _Section(
          key: GallerySection.nav.key,
          title: l10n.gallerySectionNav,
          child: _Nav(),
        ),
      ],
    );
  }
}

/// Zemine doğrudan konan metni (Cam gecede) okunur kılar.
class _OnBackground extends StatelessWidget {
  const _OnBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CamZeminTextScrim(child: child);
}

/// Oyun'da içeriği beyaz kartta gösterir; öteki temalarda olduğu gibi bırakır.
///
/// Koyu metinli bileşenler (sayaç, sayı) gerçek ekranlarda kart içindedir;
/// galeride mavi sayfa zeminine konunca okunmaz.
class _OyunCard extends StatelessWidget {
  const _OyunCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    if (iy.palette != IyPalette.oyun) return child;
    return IySurface(padding: EdgeInsets.all(iy.spacing.m), child: child);
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        _OnBackground(
          child: Semantics(
            header: true,
            child: Text(title, style: iy.type.question),
          ),
        ),
        child,
      ],
    );
  }
}

/// Bir durumun başlığı ve örneği.
class _Case extends StatelessWidget {
  const _Case({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.xs,
      children: [
        _OnBackground(child: Text(title, style: iy.type.caption)),
        child,
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.palette,
    super.key,
    required this.textScale,
    required this.quality,
    required this.reduceMotion,
    required this.reduceTransparency,
    required this.background,
    required this.onPalette,
    required this.onTextScale,
    required this.onQuality,
    required this.onReduceMotion,
    required this.onReduceTransparency,
    required this.onBackground,
  });

  final IyPalette palette;
  final double textScale;
  final VisualQuality quality;
  final bool reduceMotion, reduceTransparency, background;
  final ValueChanged<IyPalette> onPalette;
  final ValueChanged<double> onTextScale;
  final ValueChanged<VisualQuality> onQuality;
  final ValueChanged<bool> onReduceMotion, onReduceTransparency, onBackground;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final paletteNames = {
      IyPalette.oyun: l10n.galleryPaletteOyun,
      IyPalette.camNight: l10n.galleryPaletteCamNight,
      IyPalette.camDay: l10n.galleryPaletteCamDay,
      IyPalette.modern: l10n.galleryPaletteModern,
    };
    final qualityNames = {
      VisualQuality.high: l10n.galleryQualityHigh,
      VisualQuality.balanced: l10n.galleryQualityBalanced,
      VisualQuality.batterySaver: l10n.galleryQualityBatterySaver,
    };
    Widget toggle(String label, bool value, ValueChanged<bool> onChanged) =>
        Row(
          spacing: iy.spacing.m,
          children: [
            Expanded(child: Text(label, style: iy.type.body)),
            IySwitch(value: value, onChanged: onChanged, semanticLabel: label),
          ],
        );
    return IySurface(
      padding: EdgeInsets.all(iy.spacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.m,
        children: [
          Text(l10n.galleryPaletteLabel, style: iy.type.label),
          Wrap(
            spacing: iy.spacing.s,
            runSpacing: iy.spacing.s,
            children: [
              for (final p in IyPalette.values)
                IyChip(
                  label: paletteNames[p]!,
                  selected: p == palette,
                  onChanged: (_) => onPalette(p),
                ),
            ],
          ),
          Text(
            l10n.galleryTextScale(textScale.toStringAsFixed(1)),
            style: iy.type.label,
          ),
          Slider(
            value: textScale,
            min: 1,
            max: 2,
            divisions: 10,
            label: textScale.toStringAsFixed(1),
            onChanged: onTextScale,
          ),
          Text(l10n.galleryQualityLabel, style: iy.type.label),
          Wrap(
            spacing: iy.spacing.s,
            runSpacing: iy.spacing.s,
            children: [
              for (final q in VisualQuality.values)
                IyChip(
                  label: qualityNames[q]!,
                  selected: q == quality,
                  onChanged: (_) => onQuality(q),
                ),
            ],
          ),
          toggle(l10n.galleryReduceMotion, reduceMotion, onReduceMotion),
          toggle(
            l10n.galleryReduceTransparency,
            reduceTransparency,
            onReduceTransparency,
          ),
          toggle(l10n.galleryBackground, background, onBackground),
        ],
      ),
    );
  }
}

/// Galeri ayar kartının (tema, metin ölçeği, kalite, anahtarlar) anahtarı.
@visibleForTesting
const Key galleryControlsKey = ValueKey('galeri-ayarlar');

/// Zemin önizlemesinin anahtarı (testler bölümün içinde çizildiğini denetler).
@visibleForTesting
Key galleryBackgroundKey(IyPalette palette) =>
    ValueKey('galeri-zemin-${palette.name}');

/// Galeri bölümlerinin sırası ve anahtarları (testler ve golden'lar).
@visibleForTesting
enum GallerySection {
  /// Zeminler.
  backgrounds,

  /// Düğmeler.
  buttons,

  /// Seçim denetimleri.
  controls,

  /// Şıklar ve geri bildirim.
  answers,

  /// Süre ve geri sayım.
  timer,

  /// Puan ve seri.
  score,

  /// Avatar ve sıralama.
  people,

  /// Akıllı Rehber.
  assistant,

  /// Gezinme ve yüzeyler.
  nav;

  /// Bölümün anahtarı.
  Key get key => ValueKey('galeri-bolum-$name');
}

/// Dört paletin zemini, her biri kendi temasında ve tuval karesinin
/// (390 × 844) küçültülmüş tam ekran görünümüyle.
///
/// Zeminler ekran koordinatıyla çizilir (Modern filigranı ekranın alt
/// yarısında, Cam ışıkları tuval karesinde); bu yüzden küçük bir kutuya
/// doğrudan konmaz, tuval karesi ölçeklenir. Her önizleme kendi paletinin
/// temasını alır: galerinin seçili paleti zemin rengini etkilemez.
class _Backgrounds extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final names = {
      IyPalette.oyun: l10n.galleryPaletteOyun,
      IyPalette.camNight: l10n.galleryPaletteCamNight,
      IyPalette.camDay: l10n.galleryPaletteCamDay,
      IyPalette.modern: l10n.galleryPaletteModern,
    };
    const frame = Size(IyNurOrguTokens.frameWidth, IyNurOrguTokens.frameHeight);
    final gap = iy.spacing.m;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final p in IyPalette.values)
              SizedBox(
                width: width,
                child: _Case(
                  title: names[p]!,
                  child: SizedBox(
                    key: galleryBackgroundKey(p),
                    width: width,
                    height: width * frame.height / frame.width,
                    // Çerçeve: sayfa zemini önizlemeyle aynı olduğunda (Oyun
                    // galerisinde Oyun deseni) kutunun sınırı görünsün.
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        border: Border.all(color: iy.colors.border),
                        borderRadius: iy.radii.buttonRadius,
                      ),
                      child: ClipRRect(
                        borderRadius: iy.radii.buttonRadius,
                        child: FittedBox(
                          child: SizedBox.fromSize(
                            size: frame,
                            child: Theme(
                              data: _themeFor(p),
                              child: _backgroundFor(p),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Cam önizlemesinin anı: kafeste ışıkların göründüğü bir kare.
  static const _stillAt = Duration(seconds: 19);

  static Widget _backgroundFor(IyPalette palette) => switch (palette) {
    IyPalette.oyun => const OyunDesen(),
    IyPalette.camNight => const CamZemin.still(
      at: _stillAt,
      brightness: Brightness.dark,
    ),
    IyPalette.camDay => const CamZemin.still(
      at: _stillAt,
      brightness: Brightness.light,
    ),
    IyPalette.modern => const ModernFiligran(),
  };
}

class _Buttons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    void noop() {}
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        IyButton(label: l10n.gallerySampleButton, onPressed: noop),
        IyButton(
          label: l10n.gallerySampleSecondary,
          variant: IyButtonVariant.secondary,
          onPressed: noop,
        ),
        IyButton(
          label: l10n.gallerySampleText,
          variant: IyButtonVariant.text,
          onPressed: noop,
        ),
        IyButton(label: l10n.gallerySampleDisabled, onPressed: null),
        IyButton(
          label: l10n.gallerySampleDisabled,
          variant: IyButtonVariant.secondary,
          onPressed: null,
        ),
        Center(
          child: IyStartButton(
            label: l10n.gallerySampleStartLabel,
            subtitle: l10n.gallerySampleStartSubtitle,
            progress: 0.6,
            onPressed: noop,
          ),
        ),
      ],
    );
  }
}

class _ControlsDemo extends StatefulWidget {
  @override
  State<_ControlsDemo> createState() => _ControlsDemoState();
}

class _ControlsDemoState extends State<_ControlsDemo> {
  bool _chip = true;
  bool _switch = true;
  int _count = 10;
  int _difficulty = 1;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final difficulties = [
      l10n.gallerySampleEasy,
      l10n.gallerySampleMedium,
      l10n.gallerySampleHard,
      l10n.gallerySampleMixed,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        _Case(
          title:
              '${l10n.galleryStateSelected} · ${l10n.galleryStateUnselected}'
              ' · ${l10n.gallerySampleDisabled}',
          child: Wrap(
            spacing: iy.spacing.s,
            runSpacing: iy.spacing.s,
            children: [
              IyChip(
                label: l10n.gallerySampleTopicA,
                selected: _chip,
                onChanged: (v) => setState(() => _chip = v),
              ),
              IyChip(
                label: l10n.gallerySampleTopicB,
                selected: !_chip,
                onChanged: (v) => setState(() => _chip = !v),
              ),
              IyChip(
                label: l10n.gallerySampleTopicC,
                selected: false,
                onChanged: null,
              ),
            ],
          ),
        ),
        IySegmented<int>(
          segments: [
            for (var i = 0; i < difficulties.length; i++)
              IySegment(
                value: i,
                label: difficulties[i],
                // Oyun: Kolay yeşil, Orta sarı, Zor pembe, Karışık mor (tuval).
                face: switch ((iy.colors.oyun, i)) {
                  (final o?, 0) => (face: o.green, edge: o.greenShadow),
                  (final o?, 1) => (face: o.yellow, edge: o.yellowShadow),
                  (final o?, 2) => (face: o.pink, edge: o.pinkShadow),
                  (final o?, 3) => (face: o.purple, edge: o.purpleShadow),
                  _ => null,
                },
              ),
          ],
          selected: _difficulty,
          expand: true,
          onChanged: (v) => setState(() => _difficulty = v),
        ),
        _Case(
          title:
              '${l10n.galleryStateOn} · ${l10n.galleryStateOff}'
              ' · ${l10n.gallerySampleDisabled}',
          child: Row(
            spacing: iy.spacing.l,
            children: [
              IySwitch(
                value: _switch,
                onChanged: (v) => setState(() => _switch = v),
                semanticLabel: l10n.gallerySampleSwitch,
              ),
              IySwitch(
                value: !_switch,
                onChanged: (v) => setState(() => _switch = !v),
                semanticLabel: l10n.gallerySampleSwitch,
              ),
              IySwitch(
                value: true,
                onChanged: null,
                semanticLabel: l10n.gallerySampleSwitch,
              ),
            ],
          ),
        ),
        _Case(
          title: l10n.gallerySampleQuestionCount,
          // Sayı Oyun'da koyu lacivert; ayar ekranındaki gibi beyaz kartta
          // durur (mavi sayfa zemininde 4.5:1 olmaz).
          child: _OyunCard(
            child: Wrap(
              spacing: iy.spacing.l,
              runSpacing: iy.spacing.s,
              children: [
                IyStepper(
                  value: _count,
                  min: 10,
                  max: 50,
                  step: 5,
                  onChanged: (v) => setState(() => _count = v),
                ),
                IyStepper(value: 10, min: 10, max: 50, onChanged: (_) {}),
                IyStepper(value: 50, min: 10, max: 50, onChanged: (_) {}),
              ],
            ),
          ),
        ),
        IyTextField(
          label: l10n.gallerySampleFieldLabel,
          hint: l10n.gallerySampleFieldHint,
          maxLength: 20,
        ),
        _Case(
          title: l10n.galleryStateNumeric,
          child: IyTextField.numeric(label: l10n.gallerySampleAgeLabel),
        ),
      ],
    );
  }
}

class _Answers extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    void noop() {}
    Widget tile(
      String title,
      IyAnswerState state,
      int index, {
      bool reading = false,
    }) => _Case(
      title: title,
      child: IyAnswerTile(
        letter: String.fromCharCode(65 + index),
        label: '${3 + index * 2}',
        index: index,
        state: state,
        reading: reading,
        onPressed: noop,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        tile(l10n.galleryStateAnswerIdle, IyAnswerState.idle, 0),
        tile(l10n.galleryStateAnswerCorrect, IyAnswerState.correct, 1),
        tile(l10n.galleryStateAnswerWrong, IyAnswerState.wrong, 2),
        tile(l10n.galleryStateAnswerReveal, IyAnswerState.reveal, 3),
        tile(l10n.galleryStateAnswerDim, IyAnswerState.dim, 0),
        tile(l10n.galleryStateReading, IyAnswerState.idle, 1, reading: true),
        const IyFeedbackPill(kind: IyFeedbackKind.correct, points: 97),
        const IyFeedbackPill(kind: IyFeedbackKind.wrong),
        const IyFeedbackPill(kind: IyFeedbackKind.late),
      ].map((w) => w is IyFeedbackPill ? Center(child: w) : w).toList(),
    );
  }
}

class _Timer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        _Case(
          title: l10n.galleryStateNormal,
          child: const IyTimerBar(
            fraction: 0.8,
            secondsLeft: 8,
            announce: _ignore,
          ),
        ),
        _Case(
          title: l10n.galleryStateTimerLow,
          child: const IyTimerBar(
            fraction: 0.2,
            secondsLeft: 2,
            announce: _ignore,
          ),
        ),
        Center(
          child: IyCountdown(
            running: false,
            subtitle: l10n.gallerySampleCountdownSubtitle,
          ),
        ),
      ],
    );
  }
}

void _ignore(String message) {}

class _Score extends StatefulWidget {
  @override
  State<_Score> createState() => _ScoreState();
}

class _ScoreState extends State<_Score> {
  // Canlı taşma örneği: 950'den başlar; her basışta +50 bonus. Dolgu bara
  // ulaşınca bar yeniden dolmaz, rengi sağ uçtan sola orantılı dönüşür.
  static const int _liveStart = 950;
  static const int _liveStep = 50;
  static const int _liveMax = 1150;

  int _bonus = 0;
  int? _pending = 100;
  int _run = 0;
  int _liveBonus = 0;

  void _replay() => setState(() {
    _run++;
    _bonus = 0;
    _pending = 100;
    _liveBonus = 0;
  });

  void _addPoints() => setState(() {
    _liveBonus = _liveStart + _liveBonus + _liveStep > _liveMax
        ? 0
        : _liveBonus + _liveStep;
  });

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    // Puan çubuğu tur ekranındaki gibi kendi yüzeyinde durur: Oyun'da sayı
    // koyu lacivert olduğundan mavi sayfa zemininde okunmaz (4.5:1).
    Widget onCard(Widget bar) => iy.palette == IyPalette.oyun
        ? IySurface(
            radius: BorderRadius.circular(IyDetail.roundScoreRadiusOyun),
            depth: IyDetail.roundScoreDepthOyun,
            padding: EdgeInsets.fromLTRB(
              iy.spacing.l,
              iy.spacing.m,
              iy.spacing.l,
              IyDetail.roundScorePadBottom,
            ),
            child: bar,
          )
        : bar;
    Widget bar(String title, int raw, int bonus, {int streak = 4}) => _Case(
      title: title,
      child: onCard(
        IyScoreBar(
          rawScore: raw,
          streakBonus: bonus,
          capacity: 1000,
          badge: IyStreakBadge(streak: streak),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        bar(l10n.galleryStateNormal, 450, 0),
        bar(l10n.galleryStateBonus, 450, 120),
        bar(l10n.galleryStateFull, 1000, 0, streak: 6),
        bar(l10n.galleryStateOverflow, 900, 205, streak: 6),
        bar(l10n.galleryStateOverflowBig, 1000, 141, streak: 6),
        _Case(
          title: l10n.galleryStateOverflowLive,
          child: onCard(
            IyScoreBar(
              key: ValueKey('live$_run'),
              rawScore: _liveStart,
              streakBonus: _liveBonus,
              capacity: 1000,
              badge: const IyStreakBadge(streak: 6),
            ),
          ),
        ),
        IyButton(
          label: l10n.galleryStateAddPoints,
          variant: IyButtonVariant.secondary,
          onPressed: _addPoints,
        ),
        _Case(
          title: l10n.galleryStateDrop,
          child: onCard(
            IyScoreBar(
              key: ValueKey(_run),
              rawScore: 300,
              streakBonus: _bonus,
              capacity: 1000,
              pendingDrop: _pending,
              badge: const IyStreakBadge(streak: 4),
              onDropLanded: () => setState(() {
                _bonus += _pending ?? 0;
                _pending = null;
              }),
            ),
          ),
        ),
        IyButton(
          label: l10n.galleryStateReplay,
          variant: IyButtonVariant.secondary,
          onPressed: _replay,
        ),
        _Case(
          title: l10n.gallerySectionScore,
          // Rozetin yıldızı, hâlesi ve basamak noktaları hap kutusunun dışına
          // taşar; satırlar arası boşluk bu payı da kapsar, alt satırdaki
          // rozet üsttekinin noktalarına binmez.
          child: Builder(
            builder: (context) {
              final ink = IyStreakBadge.inkOverflow(context);
              return Padding(
                padding: EdgeInsets.only(top: ink.top, bottom: ink.bottom),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: iy.spacing.m,
                  runSpacing: ink.vertical + iy.spacing.s,
                  children: [
                    for (var streak = 2; streak <= 6; streak++)
                      IyStreakBadge(streak: streak),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _People extends StatefulWidget {
  @override
  State<_People> createState() => _PeopleState();
}

class _PeopleState extends State<_People> {
  AvatarId _selected = AvatarId.kizSacli;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final podium = [
      IyPodiumEntry(
        name: l10n.gallerySampleNameA,
        value: '4.820',
        avatar: const BuiltInAvatar(AvatarId.erkekCocuk),
      ),
      IyPodiumEntry(
        name: l10n.gallerySampleNameB,
        value: '4.410',
        avatar: const BuiltInAvatar(AvatarId.gencKiz),
      ),
      IyPodiumEntry(
        name: l10n.gallerySampleNameC,
        value: '3.990',
        avatar: const BuiltInAvatar(AvatarId.dede),
      ),
    ];
    final names = [
      l10n.gallerySampleNameA,
      l10n.gallerySampleNameB,
      l10n.gallerySampleNameC,
      l10n.gallerySampleNameMe,
    ];
    const avatars = [
      AvatarId.erkekCocuk,
      AvatarId.gencKiz,
      AvatarId.dede,
      AvatarId.kizSacli,
    ];
    const values = ['4.820', '4.410', '3.990', '3.120'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final id in const [
              AvatarId.dede,
              AvatarId.nine,
              AvatarId.amblemHatem,
              AvatarId.amblemLale,
            ])
              IyAvatar(source: BuiltInAvatar(id), size: 64),
          ],
        ),
        IySurface(
          padding: EdgeInsets.all(iy.spacing.m),
          child: IyAvatarPicker(
            selected: _selected,
            onSelected: (id) => setState(() => _selected = id),
          ),
        ),
        IyPodium(entries: podium),
        IySurface(
          padding: EdgeInsets.all(iy.spacing.s),
          child: Column(
            children: [
              for (var i = 0; i < names.length; i++)
                IyLeaderRow(
                  rank: i + 1,
                  name: names[i],
                  value: values[i],
                  avatar: BuiltInAvatar(avatars[i]),
                  detail: l10n.gallerySampleDetail,
                  isMe: i == names.length - 1,
                  showDivider: i < names.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Assistant extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    void noop() {}
    final rows = [
      IyQuizReadyRow(
        kind: IyQuizReadyRowKind.topics,
        value: l10n.gallerySampleTopicA,
      ),
      const IyQuizReadyRow(kind: IyQuizReadyRowKind.count, value: '10'),
      IyQuizReadyRow(
        kind: IyQuizReadyRowKind.difficulty,
        value: l10n.gallerySampleEasy,
        fromSavedSetting: true,
      ),
      IyQuizReadyRow(
        kind: IyQuizReadyRowKind.mode,
        value: l10n.gallerySampleMixed,
      ),
    ];
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    // Kart Akıllı Rehber sayfasının panelinde durur (Oyun'da beyaz sayfa
    // içindeki açık mavi kutu); galeride de aynı panelin içinde gösterilir.
    final panel = iy.shell.panelBox;
    Widget card(String title, IyQuizReadyVariant variant) => _Case(
      title: title,
      child: IyBox(
        look: panel,
        padding: EdgeInsets.all(iy.shell.panelPad),
        child: IyQuizReadyCard(
          variant: variant,
          command: variant == IyQuizReadyVariant.empty
              ? null
              : l10n.gallerySampleCommand,
          rows:
              variant == IyQuizReadyVariant.ready ||
                  variant == IyQuizReadyVariant.review
              ? rows
              : const [],
          examples: [l10n.gallerySampleExample],
          onStart: noop,
          onChange: noop,
          onReport: variant == IyQuizReadyVariant.ready ? noop : null,
          onExample: (_) {},
          onDismiss: noop,
          suggestionLabel: l10n.gallerySampleTopicB,
          onSuggest: noop,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        card(l10n.galleryStateVariantEmpty, IyQuizReadyVariant.empty),
        card(l10n.galleryStateVariantReady, IyQuizReadyVariant.ready),
        card(l10n.galleryStateVariantReview, IyQuizReadyVariant.review),
        card(l10n.galleryStateVariantUnclear, IyQuizReadyVariant.unclear),
        card(l10n.galleryStateVariantRuling, IyQuizReadyVariant.refusedRuling),
        card(
          l10n.galleryStateVariantKnowledge,
          IyQuizReadyVariant.refusedKnowledge,
        ),
        card(l10n.galleryStateVariantOutOfScope, IyQuizReadyVariant.outOfScope),
        _Case(
          title: l10n.galleryStateListening,
          // Alt sayfa ekranın altına yaslanır; galeride sayfanın ortasında
          // durduğu için alt köşeleri ekran köşeleri gibi yuvarlatılır.
          // Yükseklik metin ölçeğiyle büyür: kart (Başla ve Değiştir dahil)
          // iç kaydırma olmadan sığar, sayfa kaydırması kartta takılmaz.
          // Oyun'da Nur'un konuşma balonu da vardır.
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(iy.shell.sheetRadius),
            ),
            child: SizedBox(
              height: switch (iy.palette) {
                IyPalette.oyun => 720 + 500 * (textScale - 1),
                _ => 660 + 300 * (textScale - 1),
              },
              child: IyAssistantSheet(
                onClose: noop,
                onSubmit: (_) {},
                onMic: noop,
                listening: true,
                nurSays: iyNurSays(l10n, IyQuizReadyVariant.ready),
                examples: [
                  IyAssistantExample(
                    label: l10n.gallerySampleExample,
                    command: l10n.gallerySampleExample,
                  ),
                ],
                child: IyQuizReadyCard(
                  variant: IyQuizReadyVariant.ready,
                  command: l10n.gallerySampleCommand,
                  rows: rows,
                  onStart: noop,
                  onChange: noop,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Nav extends StatefulWidget {
  @override
  State<_Nav> createState() => _NavState();
}

class _NavState extends State<_Nav> {
  IyNavDestination _current = IyNavDestination.home;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        for (final kind in IySurfaceKind.values)
          IySurface(
            kind: kind,
            padding: EdgeInsets.all(iy.spacing.l),
            child: Text(l10n.gallerySampleSurface, style: iy.type.body),
          ),
        IyBottomNav(
          current: _current,
          onSelected: (d) => setState(() => _current = d),
        ),
      ],
    );
  }
}
