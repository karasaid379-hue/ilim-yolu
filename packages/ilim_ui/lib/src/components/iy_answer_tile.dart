import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_arabic.dart';
import '../foundation/iy_keyframes.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_components.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_depth.dart';
import 'iy_glass_rim.dart';
import 'iy_pressable.dart';
import 'iy_result_glyph.dart';
import 'iy_surface.dart';

/// Şık kutusunun durumu.
enum IyAnswerState {
  /// Henüz cevap verilmedi.
  idle,

  /// Seçilen şık doğru.
  correct,

  /// Seçilen şık yanlış.
  wrong,

  /// Yanlış cevaptan sonra doğru şıkkı göster.
  reveal,

  /// Seçilmeyen, sönük şık.
  dim,
}

/// Tek şıklı sorunun bir şık kutusu: harf rozeti, metin ve (cevaptan sonra)
/// sonuç simgesi.
///
/// En az 56 dp yüksekliktedir (Oyun ve Cam 60, Modern 58); metin büyüdükçe
/// uzar. Doğru/yanlış yalnızca renkle verilmez: onay ya da çarpı simgesi
/// de çizilir. Ekran okuyucu etiketi "A şıkkı: 5" biçimindedir; sonuçta
/// ", doğru cevap" gibi bir ek alır.
///
/// Giriş hareketleri tek seferliktir: yanlış cevapta sallanma (Oyun, Cam) ya da
/// hafif itme (Modern), doğru cevapta büyüyüp yerine oturma (Oyun, Cam).
/// "Hareketi azalt" açıkken hiçbiri çalışmaz.
class IyAnswerTile extends StatefulWidget {
  /// Şık kutusu kurar.
  const IyAnswerTile({
    required this.letter,
    required this.label,
    required this.onPressed,
    this.index = 0,
    this.state = IyAnswerState.idle,
    this.reading = false,
    super.key,
  });

  /// Rozet harfi ("A", "B", ...).
  final String letter;

  /// Şık metni.
  final String label;

  /// Seçilince; `null` ya da durum [IyAnswerState.idle] değilse dokunma yok.
  final VoidCallback? onPressed;

  /// Oyun'da rozet rengini seçen sıra (0–3).
  final int index;

  /// Durum.
  final IyAnswerState state;

  /// Okuma süresi: şıklar soluk ve dokunulmaz (10 yaş ve altı).
  final bool reading;

  @override
  State<IyAnswerTile> createState() => _IyAnswerTileState();
}

class _IyAnswerTileState extends State<IyAnswerTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didUpdateWidget(IyAnswerTile old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state &&
        (widget.state == IyAnswerState.correct ||
            widget.state == IyAnswerState.wrong)) {
      _play();
    }
  }

  void _play() {
    final iy = IyTheme.of(context);
    if (IyVisualSettings.of(context).reduceMotion) return;
    final wrong = widget.state == IyAnswerState.wrong;
    final oyun = iy.palette == IyPalette.oyun;
    final modern = iy.palette == IyPalette.modern;
    _controller.duration = wrong
        ? IyDetail.answerWrong(oyun, modern)
        : (modern
              ? IyDetail.answerWrong(oyun, modern)
              : IyDetail.answerCorrect(oyun: oyun));
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IyTileLook _look(IyComponents comp) => switch (widget.state) {
    IyAnswerState.idle => comp.answerIdle,
    IyAnswerState.correct => comp.answerCorrect,
    IyAnswerState.wrong => comp.answerWrong,
    IyAnswerState.reveal => comp.answerReveal,
    IyAnswerState.dim => comp.answerDim,
  };

  /// Modern yüzü: renk geçişi 200 ms'dir (tuval `transition: background .2s`).
  Widget _plainFace(BoxDecoration decoration, Widget content) {
    final reduce = IyVisualSettings.of(context).reduceMotion;
    return AnimatedContainer(
      duration: reduce
          ? Duration.zero
          : const Duration(milliseconds: IyDetail.answerColorMs ~/ 1),
      decoration: decoration,
      child: content,
    );
  }

  /// Cam yüzü (gece ve gündüz): öteki cam yüzeylerle aynı reçete
  /// ([IyGlassPane]: degrade dolgu, Yüksek'te gerçek bulanıklık
  /// ([IyGlassBackdrop.answer]), değilse taklit zemin ya da opak dolgu,
  /// [IyGlassRim] kenarı ve üst iç ışığı). Durum farkı dolgu tonu ve saydamlığıyla verilir;
  /// durum rengiyle ışıma eklenir. Renk geçişi 200 ms'dir.
  Widget _glassFace(IyTileLook look, Widget content, BorderRadius radius) {
    final reduce = IyVisualSettings.of(context).reduceMotion;
    final glow = switch (widget.state) {
      IyAnswerState.idle => IyDetail.tileShadowIdleCam,
      IyAnswerState.correct => IyDetail.tileGlowCorrectCam,
      IyAnswerState.reveal => IyDetail.tileGlowRevealCam,
      IyAnswerState.wrong => IyDetail.tileGlowWrongCam,
      IyAnswerState.dim => null,
    };
    return TweenAnimationBuilder<IyTileLook>(
      tween: _TileLookTween(end: look),
      duration: reduce
          ? Duration.zero
          : const Duration(milliseconds: IyDetail.answerColorMs ~/ 1),
      builder: (context, l, child) => IyGlassPane(
        fillTop: l.fill,
        fillBottom: l.fillEnd,
        rim: IyGlassRim(
          border: l.border,
          width: l.borderWidth,
          sheen: l.highlight,
        ),
        radius: radius,
        shadows: [?glow],
        backdrop: IyGlassBackdrop.answer,
        child: child,
      ),
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final comp = iy.components;
    final c = iy.colors;
    final palette = iy.palette;
    final base = _look(comp);
    final state = widget.state;
    // Okuma süresi ve sönük şık: dolgu, çerçeve ve rozet tuvaldeki saydamlıkla
    // sönükleşir; metin ayrı (daha yüksek) saydamlıkla çizilir, 4.5:1 korunur.
    final fade = state == IyAnswerState.dim
        ? comp.dimOpacity
        : (widget.reading ? comp.readingOpacity : 1.0);
    final textFade = state == IyAnswerState.dim
        ? comp.dimTextOpacity
        : (widget.reading ? comp.readingTextOpacity : 1.0);
    final look =
        (state == IyAnswerState.idle || state == IyAnswerState.dim
                ? base
                : base.scrimmed(
                    IyComponents.textScrim(
                      palette,
                      highContrast: iy.highContrast,
                    ),
                  ))
            .faded(opacity: fade, textOpacity: textFade);
    final result =
        state == IyAnswerState.correct || state == IyAnswerState.wrong;
    final interactive =
        widget.onPressed != null &&
        !widget.reading &&
        state == IyAnswerState.idle;

    final semanticLabel = switch (state) {
      IyAnswerState.correct => l10n.answerOptionLabelCorrect(
        widget.letter,
        widget.label,
      ),
      IyAnswerState.wrong => l10n.answerOptionLabelWrong(
        widget.letter,
        widget.label,
      ),
      IyAnswerState.reveal => l10n.answerOptionLabelReveal(
        widget.letter,
        widget.label,
      ),
      _ => l10n.answerOptionLabel(widget.letter, widget.label),
    };

    final radius = BorderRadius.circular(comp.answerRadius);
    final textStyle = iyWithArabic(
      iy.type.body.copyWith(
        color: look.text,
        fontSize: comp.answerLabelSize,
        fontWeight: switch (palette) {
          IyPalette.oyun => FontWeight.w800,
          _ => FontWeight.w600,
        },
        height: 1.25,
      ),
    );

    // Harf rozeti.
    final keyIdleFill = palette == IyPalette.oyun
        ? switch (widget.index % 4) {
            0 => c.oyun!.blue,
            1 => c.oyun!.yellow,
            2 => c.oyun!.green,
            _ => c.oyun!.pink,
          }
        : comp.keyFill;
    final keyColor = fadeColor(result ? comp.keyResultFill : keyIdleFill, fade);
    final keyBorder = fadeColor(
      result ? comp.keyResultBorder : comp.keyBorder,
      fade,
    );
    final keyText = fadeColor(
      !result
          ? comp.keyText
          : (state == IyAnswerState.correct
                ? comp.keyCorrectText
                : comp.keyWrongText),
      textFade,
    );
    final keySize = comp.answerKeySize;
    final key = Container(
      width: keySize,
      height: keySize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: keyColor,
        border: keyBorder.a == 0
            ? null
            : Border.all(
                color: keyBorder,
                width: iy.highContrast
                    ? iy.hairline
                    : (palette == IyPalette.modern ? 1.5 : 1),
              ),
      ),
      child: Text(
        widget.letter,
        // Tuvalde: Oyun Nunito 900/16, Cam Sora 700/13,5, Modern 800/13.
        style: (palette.isCam ? iy.type.display : iy.type.label).copyWith(
          color: keyText,
          fontWeight: switch (palette) {
            IyPalette.oyun => FontWeight.w900,
            IyPalette.modern => FontWeight.w800,
            _ => FontWeight.w700,
          },
          fontSize: switch (palette) {
            IyPalette.oyun => IyDetail.answerKeyLabelSizeOyun,
            IyPalette.modern => IyDetail.answerKeyLabelSizeModern,
            _ => IyDetail.answerKeyLabelSizeCam,
          },
          letterSpacing: 0,
          height: 1,
        ),
      ),
    );

    final IyResultGlyphKind? trailing = switch (state) {
      IyAnswerState.correct || IyAnswerState.reveal => IyResultGlyphKind.tick,
      IyAnswerState.wrong => IyResultGlyphKind.cross,
      _ => null,
    };

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: comp.answerHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.m + IyDetail.answerPadExtra,
          vertical: iy.spacing.s + IyDetail.answerPadExtra,
        ),
        child: Row(
          children: [
            key,
            SizedBox(width: iy.spacing.m),
            Expanded(
              child: Text(
                widget.label,
                style: textStyle,
                textDirection: iyTextDirection(widget.label),
              ),
            ),
            if (trailing != null) ...[
              SizedBox(
                width: palette == IyPalette.oyun
                    ? IyDetail.answerIconGapOyun
                    : iy.spacing.s,
              ),
              iyResultGlyph(
                palette: palette,
                kind: trailing,
                color: look.text,
                pill: false,
              ),
            ],
          ],
        ),
      ),
    );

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

    return IyPressable(
      onPressed: interactive ? widget.onPressed : null,
      semanticLabel: semanticLabel,
      selected: result,
      focusRadius: radius,
      minSize: comp.answerHeight,
      builder: (context, press) {
        final Widget face = palette == IyPalette.oyun
            ? IyDepth(
                decoration: decoration,
                edge: look.edge,
                depth: iy.shadows.depthButton,
                pressed: press.pressed,
                translucentFace: fade < 1,
                child: content,
              )
            : palette.isCam
            ? _glassFace(look, content, radius)
            : _plainFace(decoration, content);
        final staticScale = palette.isCam && state == IyAnswerState.correct
            ? IyDetail.answerCorrectScaleCam
            : 1.0;
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value;
            final animating = _controller.isAnimating;
            var dx = 0.0;
            var scale = staticScale;
            var opacity = 1.0;
            if (animating) {
              if (state == IyAnswerState.wrong) {
                dx = iyShake(t, switch (palette) {
                  IyPalette.oyun => IyDetail.answerShakeOyun,
                  IyPalette.modern => IyDetail.answerShakeModern,
                  _ => IyDetail.answerShakeCam,
                });
              } else if (state == IyAnswerState.correct &&
                  palette != IyPalette.modern) {
                final pop = palette == IyPalette.oyun
                    ? iyPopOyun(t)
                    : iyPopCam(t);
                scale *= pop.scale;
                opacity = pop.opacity;
              }
            }
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(dx, 0),
                child: Transform.scale(scale: scale, child: child),
              ),
            );
          },
          child: face,
        );
      },
    );
  }
}

/// Şık görünümleri arasında geçiş ([IyTileLook.lerp]).
class _TileLookTween extends Tween<IyTileLook> {
  _TileLookTween({super.end});

  @override
  IyTileLook lerp(double t) => IyTileLook.lerp(begin ?? end!, end!, t);
}
