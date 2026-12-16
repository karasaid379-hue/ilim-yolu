import 'package:ilim_core/ilim_core.dart' show scoreStarThresholds, trUpper;
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import '../foundation/iy_keyframes.dart';
import '../foundation/iy_visual_settings.dart';
import '../score/score_shapes.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_colors.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_button.dart';
import 'iy_surface.dart';

enum _OverlayKind { roundEnd, paused, saveError }

/// Tam ekran tur katmanı: tur sonu, ara verildi ve kayıt hatası.
///
/// - [IyRoundOverlay.roundEnd] (tuval `isEnd`): yıldızlar, "Tur bitti!",
///   "N doğru · N yanlış · N boş", toplam puan, "Sonucu gör" (yalnız kayıt
///   başarılıysa etkin) ve "Tekrar oyna". En yüksek puan ve yüzde yazılmaz.
/// - [IyRoundOverlay.paused] (A4 karar 13): "Ara verildi", "Devam Et" ve
///   "Turu bırak". Örtü her zaman opaktır; altındaki soru görünmez.
/// - [IyRoundOverlay.saveError]: "Tur kaydedilemedi", "Tekrar dene" ve
///   "Çık" ("Çık"ın onayı ekranın işidir). Kendiliğinden kapanmaz.
///
/// Katman modaldir: altındaki ekran anlamsal ağaçtan düşer, örtüye dokunmak
/// hiçbir şey yapmaz ve altına geçmez. Ekran okuyucu için katman kendi
/// kapsamını kurar ve başlığıyla adlanır (`scopesRoute`, `namesRoute`);
/// başlık `header` ve canlı bölgedir, katman açılınca duyurulur. Altındaki
/// odaklanabilir öğeleri odaktan çıkarmak çağıranın işidir (`ExcludeFocus`). Tur sonu ve kayıt hatası örtüsü
/// tuvaldeki gibi yarı saydamdır; Cam'da Yüksek kalitede
/// [IyGlassBackdrop.overlay] ile bulanır (içindeki kart ikinci bulanıklık
/// çizmez). "Şeffaflığı azalt" açıkken bütün örtüler opaktır. Kart
/// [IySurface] ile çizilir (cam kipi ve şeffaflığı azalt kuralları oradan).
/// Kartın girişi Oyun ve Cam'da `pop`, Modern'de alttan kayan sayfadır;
/// hareketi azalt açıkken anlıktır.
class IyRoundOverlay extends StatefulWidget {
  /// Tur sonu katmanı. [score] toplam puandır (`RoundSummary.totalScore`),
  /// [stars] 0–3 (`RoundSummary.stars`); burada hesaplanmaz.
  const IyRoundOverlay.roundEnd({
    required int this.correct,
    required int this.wrong,
    required int this.empty,
    required int this.score,
    required int this.stars,
    required bool this.saved,
    required VoidCallback this.onViewResult,
    required VoidCallback this.onPlayAgain,
    this.saving = false,
    super.key,
  }) : _kind = _OverlayKind.roundEnd,
       onResume = null,
       onQuit = null,
       onRetry = null,
       onExit = null;

  /// Ara verildi katmanı.
  const IyRoundOverlay.paused({
    required VoidCallback this.onResume,
    required VoidCallback this.onQuit,
    super.key,
  }) : _kind = _OverlayKind.paused,
       saving = false,
       correct = null,
       wrong = null,
       empty = null,
       score = null,
       stars = null,
       saved = null,
       onViewResult = null,
       onPlayAgain = null,
       onRetry = null,
       onExit = null;

  /// Kayıt hatası katmanı.
  const IyRoundOverlay.saveError({
    required VoidCallback this.onRetry,
    required VoidCallback this.onExit,
    super.key,
  }) : _kind = _OverlayKind.saveError,
       saving = false,
       correct = null,
       wrong = null,
       empty = null,
       score = null,
       stars = null,
       saved = null,
       onViewResult = null,
       onPlayAgain = null,
       onResume = null,
       onQuit = null;

  final _OverlayKind _kind;

  /// Doğru, yanlış ve boş (süresi dolan) soru sayısı (tur sonu).
  final int? correct, wrong, empty;

  /// Toplam puan (tur sonu).
  final int? score;

  /// Yıldız sayısı, 0–3 (tur sonu).
  final int? stars;

  /// Tur kaydedildi mi; değilse "Sonucu gör" etkin değildir (tur sonu).
  final bool? saved;

  /// Kayıt sürüyor mu: etkin olmayan "Sonucu gör" ekran okuyucuya
  /// "Kaydediliyor…" ipucuyla okunur (tur sonu).
  final bool saving;

  /// "Sonucu gör" ve "Tekrar oyna" (tur sonu).
  final VoidCallback? onViewResult, onPlayAgain;

  /// "Devam Et" ve "Turu bırak" (ara verildi).
  final VoidCallback? onResume, onQuit;

  /// "Tekrar dene" ve "Çık" (kayıt hatası).
  final VoidCallback? onRetry, onExit;

  @override
  State<IyRoundOverlay> createState() => _IyRoundOverlayState();
}

class _IyRoundOverlayState extends State<IyRoundOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final iy = IyTheme.of(context);
    if (IyVisualSettings.of(context).reduceMotion) {
      _enter.value = 1;
      return;
    }
    _enter
      ..duration = iy.palette == IyPalette.modern
          ? Duration(milliseconds: IyDetail.feedbackInModernMs.round())
          : iy.motion.pop
      ..forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Color _scrim(IyPalette palette) => switch (palette) {
    IyPalette.oyun => IyDetail.overlayScrimOyun,
    IyPalette.camNight => IyDetail.overlayScrimCamNight,
    IyPalette.camDay => IyDetail.overlayScrimCamDay,
    IyPalette.modern => IyDetail.overlayScrimModern,
  };

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final visual = IyVisualSettings.of(context);
    final opaque =
        widget._kind == _OverlayKind.paused || visual.reduceTransparency;
    final scrim = _scrim(palette);
    final modern = palette == IyPalette.modern;
    // Opak örtü, örtü renginin zemine karışımıdır. Modern'de zemin açık
    // olduğundan bu karışım düz bir gri levhaya döner; orada opak örtü
    // zeminin tonuna yakın kenar rengidir (beyaz sayfa üstünde seçilir).
    final fill = !opaque
        ? scrim
        : (modern ? iy.colors.border : overlayColor(scrim, iy.colors.bgMid));
    // Örtü gerçekten bulanıyor mu (Cam, Yüksek, kapsam içinde). Bulanmıyorsa
    // yarı saydam cam kartın arkasından alttaki soru keskin sızardı; kart
    // örtü renginin opak karışımı üstüne çizilir (bulanıklığın yerine).
    final blurred = palette.isCam && !opaque && IyBackdropBlur.active(context);

    final card = AnimatedBuilder(
      animation: _enter,
      builder: (context, child) {
        final t = _enter.value;
        if (t >= 1) return child!;
        switch (palette) {
          case IyPalette.oyun:
          case IyPalette.camNight:
          case IyPalette.camDay:
            final pop = palette == IyPalette.oyun ? iyPopOyun(t) : iyPopCam(t);
            return Opacity(
              opacity: pop.opacity,
              child: Transform.scale(scale: pop.scale, child: child),
            );
          case IyPalette.modern:
            final e = Curves.easeOut.transform(t);
            return Opacity(
              opacity: e,
              child: Transform.translate(
                offset: Offset(0, IyDetail.feedbackSlideDistance * (1 - e)),
                child: child,
              ),
            );
        }
      },
      child: _card(
        context,
        iy,
        solidBase: !blurred ? overlayColor(scrim, iy.colors.bgMid) : null,
      ),
    );

    final Widget placed = modern
        ? Align(alignment: Alignment.bottomCenter, child: card)
        : Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(
                palette == IyPalette.oyun
                    ? IyDetail.overlayPadOyun
                    : iy.spacing.xxl,
              ),
              child: card,
            ),
          );

    final l10n = AppLocalizations.of(context);
    return BlockSemantics(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: _titleText(l10n, palette),
        child: SizedBox.expand(
          child: GestureDetector(
            // Örtüye dokunmak hiçbir şey yapmaz ve altına geçmez.
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            excludeFromSemantics: true,
            child: IyBackdropBlur(
              enabled: palette.isCam && !opaque,
              blur: IyGlassBackdrop.overlay,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: fill),
                  SafeArea(child: placed),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Katmanın başlığı (ekran okuyucunun katman adı ve duyurusu).
  String _titleText(AppLocalizations l10n, IyPalette palette) =>
      switch (widget._kind) {
        _OverlayKind.roundEnd =>
          palette == IyPalette.modern
              ? l10n.roundEndTitleModern
              : l10n.roundEndTitle,
        _OverlayKind.paused => l10n.roundPausedTitle,
        _OverlayKind.saveError => l10n.roundSaveErrorTitle,
      };

  Widget _card(BuildContext context, IyTheme iy, {Color? solidBase}) {
    final palette = iy.palette;
    final modern = palette == IyPalette.modern;
    final gap = modern ? iy.spacing.m : IyDetail.overlayGap;
    final children = switch (widget._kind) {
      _OverlayKind.roundEnd => _roundEnd(context, iy),
      _OverlayKind.paused => _paused(context, iy),
      _OverlayKind.saveError => _saveError(context, iy),
    };
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: modern
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          children[i],
        ],
      ],
    );

    switch (palette) {
      case IyPalette.oyun:
        return IySurface(
          radius: BorderRadius.circular(IyDetail.overlayCardRadiusOyun),
          depth: IyDetail.overlayCardDepthOyun,
          padding: EdgeInsets.all(iy.spacing.xxl),
          child: column,
        );
      case IyPalette.camNight:
      case IyPalette.camDay:
        final radius = BorderRadius.circular(IyDetail.overlayCardRadiusCam);
        final surface = IySurface(
          radius: radius,
          padding: EdgeInsets.all(iy.spacing.xxl),
          child: column,
        );
        if (solidBase == null) return surface;
        return DecoratedBox(
          decoration: BoxDecoration(color: solidBase, borderRadius: radius),
          child: surface,
        );
      case IyPalette.modern:
        return DecoratedBox(
          decoration: BoxDecoration(
            color: iy.colors.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(IyDetail.overlaySheetRadiusModern),
            ),
          ),
          child: IyOnSurface(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                iy.spacing.xxl,
                IyDetail.overlaySheetPadTopModern,
                iy.spacing.xxl,
                IyDetail.overlaySheetPadBottomModern,
              ),
              child: column,
            ),
          ),
        );
    }
  }

  // ---- içerik ----

  Widget _title(IyTheme iy, String text, {String? modernText}) {
    final palette = iy.palette;
    final c = iy.colors;
    // Başlık bir başlıktır ve canlı bölgedir: katman açılınca okunur.
    return Semantics(
      header: true,
      liveRegion: true,
      child: _titleLook(iy, palette, c, text, modernText),
    );
  }

  Widget _titleLook(
    IyTheme iy,
    IyPalette palette,
    IyColors c,
    String text,
    String? modernText,
  ) {
    return switch (palette) {
      IyPalette.oyun => Text(
        trUpper(text),
        textAlign: TextAlign.center,
        style: iy.type.display.copyWith(
          fontSize: widget._kind == _OverlayKind.roundEnd
              ? IyDetail.overlayTitleSizeOyun
              : IyDetail.overlayDialogTitleSizeOyun,
          height: 1.05,
          letterSpacing: 0,
          color: c.text,
        ),
      ),
      IyPalette.camNight || IyPalette.camDay => Text(
        text,
        textAlign: TextAlign.center,
        style: iy.type.title.copyWith(
          fontSize: IyDetail.overlayTitleSizeCam,
          height: 1.2,
          letterSpacing: 0,
          color: c.text,
        ),
      ),
      IyPalette.modern => Text(
        trUpper(modernText ?? text),
        style: iy.type.body.copyWith(
          fontSize: IyDetail.overlayTitleSizeModern,
          fontWeight: FontWeight.w800,
          letterSpacing: IyDetail.overlayTitleTrackingModern,
          height: 1.2,
          color: c.accent,
        ),
      ),
    };
  }

  Widget _secondaryText(IyTheme iy, String text) {
    final palette = iy.palette;
    final c = iy.colors;
    return Text(
      text,
      textAlign: palette == IyPalette.modern ? null : TextAlign.center,
      style: iy.type.body.copyWith(
        fontSize: IyDetail.overlayCountsSize,
        fontWeight: palette == IyPalette.oyun ? FontWeight.w800 : null,
        height: 1.3,
        letterSpacing: 0,
        color: palette == IyPalette.camNight
            ? IyDetail.overlayCountsCamNight
            : c.textMuted,
      ),
    );
  }

  Widget _buttons(
    IyTheme iy, {
    required String primary,
    required VoidCallback? onPrimary,
    required String secondary,
    required VoidCallback onSecondary,
    String? primaryHint,
  }) {
    final palette = iy.palette;
    final top = switch (palette) {
      IyPalette.oyun => 0.0,
      IyPalette.modern => iy.spacing.xs,
      _ => iy.spacing.xxs,
    };
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IyButton(
            label: primary,
            onPressed: onPrimary,
            size: IyButtonSize.medium,
            semanticHint: primaryHint,
          ),
          SizedBox(
            height: palette == IyPalette.modern
                ? iy.spacing.m
                : IyDetail.overlayGap +
                      (palette == IyPalette.oyun ? iy.spacing.xs : 0),
          ),
          IyButton(
            label: secondary,
            onPressed: onSecondary,
            variant: IyButtonVariant.secondary,
          ),
        ],
      ),
    );
  }

  List<Widget> _roundEnd(BuildContext context, IyTheme iy) {
    final l10n = AppLocalizations.of(context);
    final palette = iy.palette;
    final c = iy.colors;
    final modern = palette == IyPalette.modern;
    final stars = (widget.stars ?? 0).clamp(0, scoreStarThresholds.length);

    final (double numberSize, Color numberColor) = switch (palette) {
      IyPalette.oyun => (IyDetail.overlayScoreSizeOyun, c.success),
      IyPalette.camNight => (
        IyDetail.overlayScoreSizeCam,
        IyDetail.riseColorCamNight,
      ),
      IyPalette.camDay => (IyDetail.overlayScoreSizeCam, c.accentStrong),
      IyPalette.modern => (IyDetail.overlayScoreSizeModern, c.text),
    };
    final numberStyle =
        switch (palette) {
          IyPalette.oyun => iy.type.display,
          IyPalette.modern => iy.type.body.copyWith(
            fontWeight: FontWeight.w800,
          ),
          _ => iy.type.title,
        }.copyWith(
          fontSize: numberSize,
          color: numberColor,
          height: 1.1,
          letterSpacing: modern ? -1 : 0,
        );
    final unitStyle = palette == IyPalette.oyun
        ? numberStyle
        : iy.type.body.copyWith(
            fontSize: modern
                ? IyDetail.overlayScoreUnitSizeModern
                : IyDetail.overlayScoreUnitSize,
            fontWeight: FontWeight.w600,
            height: 1.2,
            letterSpacing: 0,
            color: palette == IyPalette.camNight
                ? IyDetail.overlayScoreUnitCamNight
                : c.textMuted,
          );

    final score = Wrap(
      alignment: modern ? WrapAlignment.start : WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: iy.spacing.s,
      children: [
        Text(l10n.scoreValue(widget.score ?? 0), style: numberStyle),
        Text(l10n.roundEndPointsUnit, style: unitStyle),
      ],
    );

    final counts = _secondaryText(
      iy,
      l10n.roundEndCounts(
        widget.correct ?? 0,
        widget.wrong ?? 0,
        widget.empty ?? 0,
      ),
    );

    return [
      _StarRow(lit: stars, label: l10n.roundStarsLabel(stars)),
      _title(iy, l10n.roundEndTitle, modernText: l10n.roundEndTitleModern),
      if (modern) ...[score, counts] else ...[counts, score],
      _buttons(
        iy,
        primary: l10n.roundViewResult,
        onPrimary: widget.saved ?? false ? widget.onViewResult : null,
        primaryHint: widget.saving && !(widget.saved ?? false)
            ? l10n.roundSavingHint
            : null,
        secondary: l10n.roundPlayAgain,
        onSecondary: widget.onPlayAgain!,
      ),
    ];
  }

  List<Widget> _paused(BuildContext context, IyTheme iy) {
    final l10n = AppLocalizations.of(context);
    return [
      _title(iy, l10n.roundPausedTitle),
      _buttons(
        iy,
        primary: l10n.roundResume,
        onPrimary: widget.onResume,
        secondary: l10n.roundQuit,
        onSecondary: widget.onQuit!,
      ),
    ];
  }

  List<Widget> _saveError(BuildContext context, IyTheme iy) {
    final l10n = AppLocalizations.of(context);
    return [
      _title(iy, l10n.roundSaveErrorTitle),
      _secondaryText(
        iy,
        iy.palette == IyPalette.modern
            ? l10n.roundSaveErrorBodyModern
            : l10n.roundSaveErrorBody,
      ),
      _buttons(
        iy,
        primary: l10n.roundRetry,
        onPrimary: widget.onRetry,
        secondary: l10n.roundExit,
        onSecondary: widget.onExit!,
      ),
    ];
  }
}

/// Tur sonundaki üç yıldız; [lit] tanesi yanık.
///
/// Yıldızlar grafik nesnedir: kart zemininde en az 3:1 seçilmelidir (dolu da
/// boş da). Oyun'da yıldızın lacivert dış çizgisi bunu sağlar (tuval). Cam ve
/// Modern'de yıldız, puan barının eşik yıldızının tokenlarıyla çizilir
/// ([IyScoreStarLook]): yanık yıldız `on` degradesi ve `outline` çizgisi,
/// sönük yıldız `offFill` dolgusu ve `off` çizgisi (Modern'de sönük yıldız
/// görünür kalır).
class _StarRow extends StatelessWidget {
  const _StarRow({required this.lit, required this.label});

  final int lit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final size = switch (palette) {
      IyPalette.oyun => IyDetail.overlayStarSizeOyun,
      IyPalette.modern => IyDetail.overlayStarSizeModern,
      _ => IyDetail.overlayStarSizeCam,
    };
    final header = iy.score.header;
    final star = iy.score.star;
    _StarPainter painterFor(bool on) {
      if (palette == IyPalette.oyun) {
        return _StarPainter(
          fill: on
              ? header.iconFill
              : [
                  IyDetail.overlayStarOffTopOyun,
                  IyDetail.overlayStarOffBottomOyun,
                ],
          stops: on ? header.iconStops : const [0, 1],
          stroke: header.iconStroke,
        );
      }
      return _StarPainter(
        fill: on ? star.on : [star.offFill, star.offFill],
        stops: on ? star.onStops : const [0, 1],
        stroke: on
            ? (star.outlineWidth > 0 && star.outline.a > 0
                  ? star.outline
                  : null)
            : star.off,
      );
    }

    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: palette == IyPalette.modern
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          children: [
            for (var i = 0; i < scoreStarThresholds.length; i++) ...[
              if (i > 0) SizedBox(width: iy.spacing.xs),
              CustomPaint(
                size: Size.square(size),
                painter: painterFor(i < lit),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.fill, required this.stops, this.stroke});

  final List<Color> fill;
  final List<double> stops;
  final Color? stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24;
    canvas
      ..save()
      ..scale(s);
    final path = scoreStarIconPath();
    const box = Rect.fromLTWH(0, 0, 24, 24);
    canvas.drawPath(path, Paint()..shader = verticalShader(box, fill, stops));
    final line = stroke;
    if (line != null) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = IyDetail.overlayStarStroke
          ..color = line,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill || old.stops != stops || old.stroke != stroke;
}
