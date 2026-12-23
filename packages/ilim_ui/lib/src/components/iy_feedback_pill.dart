import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_keyframes.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_components.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_depth.dart';
import 'iy_glass_rim.dart';
import 'iy_result_glyph.dart';
import 'iy_surface.dart';

/// Cevap sonrası geri bildirimin türü.
enum IyFeedbackKind {
  /// Doğru cevap.
  correct,

  /// Yanlış cevap.
  wrong,

  /// Süre doldu.
  late,
}

/// Cevaptan sonra şık listesinin üstünde görünen geri bildirim hapı
/// ("Doğru! +97", "Yanlış", "Süre doldu").
///
/// Anlam yalnızca renkle verilmez: simge ve metin birlikte gelir. Yükseklik en
/// az 44 dp'dir (Oyun'da 50). Ekran okuyucuya varsayılan olarak canlı bölge
/// olarak duyurulur; sonucu kendisi duyuran ekran (tur ekranı) [liveRegion]'ı
/// kapatır, böylece aynı sonuç iki kez okunmaz. Giriş hareketi ("pop" ya da "slide") tek seferliktir ve "hareketi azalt"
/// açıkken yoktur.
class IyFeedbackPill extends StatefulWidget {
  /// Hap kurar. [points] yalnızca [IyFeedbackKind.correct] için gösterilir.
  const IyFeedbackPill({
    required this.kind,
    this.points,
    this.liveRegion = true,
    super.key,
  });

  /// Tür.
  final IyFeedbackKind kind;

  /// Kazanılan puan.
  final int? points;

  /// Hap ekran okuyucuya canlı bölge olarak duyurulsun mu. Sonuç başka yolla
  /// duyuruluyorsa (tur ekranı `SemanticsService` ile, doğru şıkkı da
  /// söyleyerek) `false` verilir; hap yine okunabilir ama kendiliğinden
  /// duyurulmaz.
  final bool liveRegion;

  @override
  State<IyFeedbackPill> createState() => _IyFeedbackPillState();
}

class _IyFeedbackPillState extends State<IyFeedbackPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final iy = IyTheme.of(context);
    if (IyVisualSettings.of(context).reduceMotion) {
      _controller.value = 1;
      return;
    }
    _controller.duration = switch (iy.palette) {
      IyPalette.oyun => iy.motion.pop,
      IyPalette.modern => Duration(
        milliseconds: IyDetail.feedbackInModernMs.round(),
      ),
      _ => iy.motion.feedbackIn,
    };
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IyTileLook _look(IyComponents comp) => switch (widget.kind) {
    IyFeedbackKind.correct => comp.feedbackCorrect,
    IyFeedbackKind.wrong => comp.feedbackWrong,
    IyFeedbackKind.late => comp.feedbackLate,
  };

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final comp = iy.components;
    final palette = iy.palette;
    final look = _look(
      comp,
    ).scrimmed(IyComponents.textScrim(palette, highContrast: iy.highContrast));

    var text = switch (widget.kind) {
      IyFeedbackKind.correct =>
        widget.points == null
            ? l10n.feedbackCorrect
            : (palette == IyPalette.modern
                  ? l10n.feedbackCorrectWithPointsModern(widget.points!)
                  : l10n.feedbackCorrectWithPoints(widget.points!)),
      IyFeedbackKind.wrong => l10n.feedbackWrong,
      IyFeedbackKind.late => l10n.feedbackTimeUp,
    };
    if (palette == IyPalette.oyun) text = trUpper(text);

    // Çıplak çizgi simgeler. Tuvalde "Süre doldu" saati yalnızca Cam.dadır;
    // üç temada aynı bilgi aynı biçimde verilsin diye (doğru ve yanlışta
    // olduğu gibi) saat bütün temalarda metnin yanındadır.
    final glyphKind = switch (widget.kind) {
      IyFeedbackKind.correct => IyResultGlyphKind.tick,
      IyFeedbackKind.wrong => IyResultGlyphKind.cross,
      IyFeedbackKind.late => IyResultGlyphKind.clock,
    };
    final late = widget.kind == IyFeedbackKind.late;

    final style = (palette == IyPalette.oyun ? iy.type.display : iy.type.body)
        .copyWith(
          color: look.text,
          fontSize: palette == IyPalette.oyun && late
              ? IyDetail.feedbackLateLabelSizeOyun
              : comp.feedbackLabelSize,
          fontWeight: palette == IyPalette.oyun ? null : FontWeight.w800,
          height: 1.15,
          letterSpacing: 0,
        );
    final radius = BorderRadius.circular(comp.feedbackRadius);
    final decoration = BoxDecoration(
      borderRadius: radius,
      color: look.fill == look.fillEnd ? look.fill : null,
      gradient: look.fill == look.fillEnd
          ? null
          : cssAngleGradient([look.fill, look.fillEnd]),
      border: look.borderWidth > 0
          ? Border.all(color: look.border, width: look.borderWidth)
          : null,
    );
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: comp.feedbackHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: switch (palette) {
            IyPalette.oyun =>
              widget.kind == IyFeedbackKind.correct
                  ? IyDetail.feedbackPadXOyunOk
                  : IyDetail.feedbackPadXOyun,
            IyPalette.modern => IyDetail.feedbackPadXModern,
            _ => iy.spacing.xl - 2,
          },
          vertical: iy.spacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            iyResultGlyph(
              palette: palette,
              kind: glyphKind,
              color: look.text,
              pill: true,
            ),
            SizedBox(width: iy.spacing.s),
            Flexible(child: Text(text, style: style)),
          ],
        ),
      ),
    );

    final Widget pill;
    if (palette == IyPalette.oyun) {
      pill = IyDepth(
        decoration: decoration,
        edge: look.edge,
        depth: iy.shadows.depthButton,
        pressed: false,
        child: content,
      );
    } else if (palette.isCam) {
      // Cam (gece ve gündüz): öteki cam yüzeylerle aynı reçete ([IyGlassPane],
      // [IyGlassRim]) ve durum rengiyle ışıma. Yüksek'te tuvaldeki kendi
      // bulanıklığıyla ([IyGlassBackdrop.feedback]), değilse taklit.
      final glow = switch (widget.kind) {
        IyFeedbackKind.correct => IyDetail.pillGlowCorrectCam,
        IyFeedbackKind.wrong => IyDetail.pillGlowWrongCam,
        IyFeedbackKind.late => null,
      };
      pill = IyGlassPane(
        fillTop: look.fill,
        fillBottom: look.fillEnd,
        rim: IyGlassRim(
          border: look.border,
          width: look.borderWidth,
          sheen: look.highlight,
        ),
        radius: radius,
        shadows: [?glow],
        backdrop: IyGlassBackdrop.feedback,
        child: content,
      );
    } else {
      pill = DecoratedBox(decoration: decoration, child: content);
    }

    return Semantics(
      liveRegion: widget.liveRegion,
      container: true,
      label: text,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value;
            if (palette == IyPalette.oyun) {
              // pop: ölçek .3 → 1.2 → .95 → 1, saydamlık 0 → 1
              final pop = iyPopOyun(t);
              return Opacity(
                opacity: pop.opacity,
                child: Transform.scale(scale: pop.scale, child: child),
              );
            }
            // slide / up: 8 dp aşağıdan, `ease-out`.
            final e = Curves.easeOut.transform(t);
            return Opacity(
              opacity: e,
              child: Transform.translate(
                offset: Offset(0, IyDetail.feedbackSlideDistance * (1 - e)),
                child: child,
              ),
            );
          },
          child: pill,
        ),
      ),
    );
  }
}
