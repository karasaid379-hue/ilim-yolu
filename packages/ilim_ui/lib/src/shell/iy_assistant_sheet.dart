import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_pressable.dart';
import '../components/iy_surface.dart';
import '../foundation/css_values.dart';
import '../foundation/iy_glyph.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_shell.dart';
import 'iy_box.dart';
import 'iy_nur_mascot.dart';
import 'shell_text.dart';

/// Akıllı Rehber'in komutu nasıl anladığı: etiketle gösterilir.
enum IyAssistantSource {
  /// Cihazdaki kural tabanlı anlama.
  onDevice,

  /// Çevrimiçi anlama (Dal 2).
  online,
}

/// Örnek istek çipi: [label] çipte görünür, [command] gönderilir.
@immutable
class IyAssistantExample {
  /// Örnek.
  const IyAssistantExample({required this.label, required this.command});

  /// Çipteki kısa metin.
  final String label;

  /// Çipe dokunulunca gönderilen komut.
  final String command;
}

/// Akıllı Rehber alt sayfası: başlık, anlama kaynağı etiketi, kart, metin
/// alanı ve örnek çipler.
///
/// Kart ([child]) uzarsa yalnızca kart kayar; metin alanı ve çipler yerinde
/// kalır. Mikrofon düğmesi [onMic] verilmezse (tanıyıcı yok ya da izin
/// verilmedi) hiç görünmez. Oyun'da başlığın altında maskot Nur ve
/// [nurSays] konuşma balonu bulunur. Bu bileşen yalnızca sunumdur: komutu
/// anlamak ve soru seçmek A3'ün işidir.
class IyAssistantSheet extends StatefulWidget {
  /// Alt sayfa kurar.
  const IyAssistantSheet({
    required this.onClose,
    required this.onSubmit,
    required this.child,
    this.source = IyAssistantSource.onDevice,
    this.nurSays,
    this.examples = const [],
    this.controller,
    this.onMic,
    this.listening = false,
    super.key,
  });

  /// En çok komut uzunluğu.
  static const int maxLength = 200;

  /// Kapat düğmesine dokunulunca.
  final VoidCallback onClose;

  /// Metin gönderilince (boş değilse, kırpılmış hâliyle); alan temizlenir.
  final ValueChanged<String> onSubmit;

  /// Kartın içeriği (genellikle [IyQuizReadyCard]).
  final Widget child;

  /// Anlama kaynağı etiketi.
  final IyAssistantSource source;

  /// Oyun'da Nur'un konuşma balonundaki metin; `null` ise balon yok.
  final String? nurSays;

  /// Örnek istek çipleri.
  final List<IyAssistantExample> examples;

  /// Metin alanı denetleyicisi; verilmezse sayfa kendisi kurar.
  final TextEditingController? controller;

  /// Mikrofon düğmesine dokunulunca; `null` ise düğme gizlidir.
  final VoidCallback? onMic;

  /// Mikrofon dinliyor mu ("Dinliyorum…" ve ses dalgası görünür).
  final bool listening;

  @override
  State<IyAssistantSheet> createState() => _IyAssistantSheetState();
}

class _IyAssistantSheetState extends State<IyAssistantSheet> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _submit(String text) {
    final value = text.trim();
    if (value.isEmpty) return;
    widget.onSubmit(value);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final c = iy.colors;
    final l10n = AppLocalizations.of(context);
    final palette = iy.palette;
    final oyun = palette == IyPalette.oyun;

    final title = oyun ? l10n.assistantTitleNur : l10n.assistantTitle;
    final titleStyle = iy.heading.copyWith(
      color: c.text,
      fontSize: s.sheetTitleSize,
      fontWeight: FontWeight.values[s.sheetTitleWeight.round() ~/ 100 - 1],
      height: 1.1,
      letterSpacing: palette == IyPalette.modern ? -0.3 : 0,
    );
    final badge = _SourceBadge(source: widget.source, shell: s);

    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (s.headIconSize > 0) ...[
          IyBox(
            look: s.headIconBox,
            minWidth: s.headIconSize,
            minHeight: s.headIconSize,
            alignment: Alignment.center,
            child: IyGlyphIcon(
              // Modern başlık simgesi tek dört uçlu ışıltıdır.
              palette == IyPalette.modern
                  ? IyGlyph.sparkleSingle
                  : IyGlyph.sparkle,
              size: s.headIconGlyph,
              color: s.headIconColor,
              strokeWidth: s.headIconStroke,
            ),
          ),
          SizedBox(width: s.sheetItemGap),
        ],
        Expanded(
          child: oyun
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: titleStyle),
                    SizedBox(height: s.sheetTitleGap),
                    badge,
                  ],
                )
              // Cam ve Modern: kaynak etiketi sağa yaslı, kapat düğmesinin
              // solunda. Başlık ve etiket aynı satıra sığmazsa (büyük metin
              // ölçeği) etiket başlığın altına iner; başlık kelime ortasından
              // bölünmez.
              : Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: s.sheetItemGap,
                  runSpacing: s.sheetTitleGap,
                  children: [
                    Text(title, style: titleStyle),
                    badge,
                  ],
                ),
        ),
        SizedBox(width: s.sheetItemGap),
        IyPressable(
          onPressed: widget.onClose,
          semanticLabel: l10n.assistantClose,
          minSize: s.iconButtonSize,
          focusRadius: s.iconButtonBox.borderRadius,
          builder: (context, state) => IyBox(
            look: s.iconButtonBox,
            pressed: state.pressed,
            minWidth: s.iconButtonSize,
            minHeight: s.iconButtonSize,
            alignment: Alignment.center,
            child: IyGlyphIcon(
              IyGlyph.close,
              size: s.iconButtonGlyph,
              color: c.text,
              strokeWidth: s.iconButtonStroke,
            ),
          ),
        ),
      ],
    );

    final panel = LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            maxHeight: constraints.maxHeight,
          ),
          child: IyBox(
            look: s.panelBox,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(s.panelPad),
              child: widget.child,
            ),
          ),
        ),
      ),
    );

    final gap = SizedBox(height: s.sheetGap);
    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        s.sheetPadH,
        s.sheetPadTop,
        s.sheetPadH,
        // Kenardan kenara: sayfa sistem gezinme çubuğunun altına uzanır,
        // alan ve örnekler onun üstünde kalır (klavye açıkken 0'dır).
        s.sheetPadBottom + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: s.sheetHandle,
                borderRadius: BorderRadius.circular(s.sheetHandleHeight / 2),
              ),
              child: SizedBox(
                width: s.sheetHandleWidth,
                height: s.sheetHandleHeight,
              ),
            ),
          ),
          gap,
          header,
          if (oyun && widget.nurSays != null) ...[
            gap,
            _NurSays(text: widget.nurSays!),
          ],
          gap,
          Expanded(child: panel),
          gap,
          _InputBar(
            controller: _controller,
            onSubmit: _submit,
            onMic: widget.onMic,
            listening: widget.listening,
          ),
          if (widget.examples.isNotEmpty) ...[
            palette == IyPalette.modern
                ? const SizedBox(height: IyDetail.sheetExamplesGapModern)
                : gap,
            _Examples(examples: widget.examples, onPick: widget.onSubmit),
          ],
        ],
      ),
    );

    final radius = BorderRadius.vertical(top: Radius.circular(s.sheetRadius));
    var top = s.sheetFill;
    var bottom = s.sheetFillEnd;
    var topBorder = s.sheetBorderTop;
    // Cam: tuvalde sayfa 26 px bulanıklıkla arkasını okunmaz kılar. Yüksek
    // kalitede (kapsam içinde) aynısı yapılır: tuvaldeki yarı saydam dolgu ve
    // gerçek bulanıklık ([IyGlassBackdrop.sheet]). Öteki kalitelerde
    // bulanıklık yerine dolgu zemin bgMid üzerine bindirilip opak yapılır;
    // arkadaki ana ekran görünmez (şeffaflığı azalt açıkken de aynı).
    final realBlur = palette.isCam && IyBackdropBlur.active(context);
    if (palette.isCam && !realBlur) {
      top = overlayColor(top, c.bgMid);
      bottom = overlayColor(bottom, c.bgMid);
      topBorder = overlayColor(topBorder, c.bgMid);
    }
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [s.sheetShadow],
        ),
        // Ağaç şekli kaliteden bağımsızdır (sarmalayıcı her zaman var,
        // bulanıklık yalnızca Yüksek'te ve Cam'da): kalite değişince metin
        // alanının odağı ve yazılan komut korunur.
        child: IyBackdropBlur(
          blur: IyGlassBackdrop.sheet,
          radius: radius,
          enabled: palette.isCam,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              color: top == bottom ? top : null,
              gradient: top == bottom
                  ? null
                  : LinearGradient(
                      begin: const Alignment(-0.17, -1),
                      end: const Alignment(0.17, 1),
                      colors: [top, bottom],
                    ),
              border: s.sheetBorderTopWidth > 0
                  ? Border(
                      top: BorderSide(
                        color: topBorder,
                        width: s.sheetBorderTopWidth,
                      ),
                    )
                  : null,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.source, required this.shell});

  final IyAssistantSource source;
  final IyShellLook shell;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final online = source == IyAssistantSource.online;
    final text = online ? shell.sourceOnlineText : shell.sourceDeviceText;
    final fill = online ? shell.sourceOnlineFill : shell.sourceDeviceFill;
    final border = online ? shell.sourceOnlineBorder : shell.sourceDeviceBorder;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(iy.radii.chip),
          border: border.a > 0 ? Border.all(color: border) : null,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: shell.sourcePadH,
            vertical: shell.sourcePadV,
          ),
          child: Text(
            online ? l10n.assistantOnline : l10n.assistantOnDevice,
            style: iy.type.body.copyWith(
              color: text,
              fontSize: shell.sourceSize,
              fontWeight:
                  FontWeight.values[shell.sourceWeight.round() ~/ 100 - 1],
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _NurSays extends StatelessWidget {
  const _NurSays({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const IyNurMascot(),
        SizedBox(width: s.sheetItemGap),
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: s.balloonFill,
                  borderRadius: BorderRadius.circular(s.balloonRadius),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: s.balloonPadH,
                    vertical: s.balloonPadV,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      text,
                      style: iy.type.body.copyWith(
                        color: iy.colors.text,
                        fontSize: s.balloonTextSize,
                        fontWeight: FontWeight
                            .values[s.balloonTextWeight.round() ~/ 100 - 1],
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              ),
              // Konuşma balonunun Nur'a bakan küçük kuyruğu.
              Positioned(
                left: -s.balloonTail / 2,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: s.balloonFill,
                        borderRadius: BorderRadius.circular(
                          IyDetail.assistantTailRadius,
                        ),
                      ),
                      child: SizedBox.square(dimension: s.balloonTail),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.onSubmit,
    required this.onMic,
    required this.listening,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;
  final VoidCallback? onMic;
  final bool listening;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final c = iy.colors;
    final l10n = AppLocalizations.of(context);
    final palette = iy.palette;
    final label = switch (palette) {
      IyPalette.oyun => l10n.assistantFieldLabelNur,
      IyPalette.modern => l10n.assistantFieldLabelFormal,
      _ => l10n.assistantFieldLabel,
    };
    final hint = switch (palette) {
      IyPalette.oyun => l10n.assistantHintNur,
      IyPalette.modern => l10n.assistantHintFormal,
      _ => l10n.assistantHint,
    };
    final textStyle = iy.type.body.copyWith(
      color: c.text,
      fontSize: s.inputTextSize,
      fontWeight: FontWeight.values[s.inputTextWeight.round() ~/ 100 - 1],
      height: 1.2,
    );

    final Widget field = listening
        ? _Listening(style: textStyle)
        : Semantics(
            label: label,
            textField: true,
            child: TextField(
              controller: controller,
              onSubmitted: onSubmit,
              textInputAction: TextInputAction.send,
              // Komut klavyenin sözlüğüne alınmaz (çocuk gizliliği).
              enableIMEPersonalizedLearning: false,
              inputFormatters: [
                LengthLimitingTextInputFormatter(IyAssistantSheet.maxLength),
              ],
              style: textStyle,
              cursorColor: iy.components.fieldFocusBorder,
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.symmetric(vertical: iy.spacing.m),
                hintText: hint,
                hintStyle: textStyle.copyWith(
                  color: c.textMuted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          );

    Widget round({
      required IyBoxLook look,
      required Widget icon,
      required String semanticLabel,
      required VoidCallback onTap,
    }) => IyPressable(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      focusRadius: look.borderRadius,
      builder: (context, state) => Center(
        child: IyBox(
          look: look,
          pressed: state.pressed,
          minWidth: s.sendSize,
          minHeight: s.sendSize,
          alignment: Alignment.center,
          child: icon,
        ),
      ),
    );

    final bar = IyBox(
      look: s.inputBox,
      minHeight: s.inputHeight,
      padding: EdgeInsetsDirectional.only(
        start: s.inputPadStart,
        end: s.inputPadEnd,
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(child: field),
          if (onMic != null) ...[
            round(
              look: s.iconButtonBox,
              semanticLabel: l10n.assistantMic,
              onTap: onMic!,
              icon: Icon(
                Icons.mic_none_rounded,
                size: s.sendGlyph + 2,
                color: c.text,
              ),
            ),
            SizedBox(width: iy.spacing.xs),
          ],
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => round(
              look: s.sendBox,
              semanticLabel: l10n.assistantSend,
              onTap: () => onSubmit(controller.text),
              icon: IyGlyphIcon(
                IyGlyph.send,
                size: s.sendGlyph,
                color: s.sendIcon,
                strokeWidth: switch (iy.palette) {
                  IyPalette.oyun => IyDetail.sendStrokeOyun,
                  IyPalette.modern => IyDetail.sendStrokeModern,
                  _ => IyDetail.sendStrokeCam,
                },
              ),
            ),
          ),
        ],
      ),
    );

    if (s.inputInset <= 0) return bar;
    // Oyun: alanın üst kenarında içe doğru 3 dp'lik gölge (`inset 0 3px 0`).
    return Stack(
      children: [
        bar,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: s.inputInset,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: s.inputInsetColor,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(s.inputBox.radius),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Listening extends StatefulWidget {
  const _Listening({required this.style});

  final TextStyle style;

  @override
  State<_Listening> createState() => _ListeningState();
}

class _ListeningState extends State<_Listening>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = IyTheme.of(context).motion.assistantPulse;
    final animate = IyVisualSettings.of(context).animateBackground;
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      label: l10n.assistantListening,
      child: ExcludeSemantics(
        child: Row(
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                size: Size(iy.spacing.xxl, iy.spacing.l),
                painter: _WavePainter(
                  color: iy.colors.accentStrong,
                  phase: _controller.value,
                ),
              ),
            ),
            SizedBox(width: iy.spacing.s),
            Flexible(child: Text(l10n.assistantListening, style: widget.style)),
          ],
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({required this.color, required this.phase});

  final Color color;
  final double phase;

  static const int _bars = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width / (_bars * 2);
    for (var i = 0; i < _bars; i++) {
      final x = size.width * (i + 0.5) / _bars;
      final k =
          0.35 +
          0.65 * (0.5 + 0.5 * math.sin(2 * math.pi * (phase + i / _bars)));
      final h = size.height * k;
      canvas.drawLine(
        Offset(x, (size.height - h) / 2),
        Offset(x, (size.height + h) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.color != color || old.phase != phase;
}

class _Examples extends StatelessWidget {
  const _Examples({required this.examples, required this.onPick});

  final List<IyAssistantExample> examples;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final l10n = AppLocalizations.of(context);
    final style = iy.type.body.copyWith(
      color: iy.colors.text,
      fontSize: s.chipTextSize,
      fontWeight: FontWeight.values[s.chipTextWeight.round() ~/ 100 - 1],
      height: 1.2,
    );
    return Semantics(
      container: true,
      label: l10n.assistantExamples,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => LinearGradient(
          colors: const [Colors.black, Colors.transparent],
          stops: [s.chipsFadeStart, 1],
        ).createShader(rect),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < examples.length; i++) ...[
                if (i > 0) SizedBox(width: iy.spacing.s),
                IyPressable(
                  onPressed: () => onPick(examples[i].command),
                  semanticLabel: examples[i].label,
                  focusRadius: s.chipBox.borderRadius,
                  builder: (context, state) => IyBox(
                    look: s.chipBox,
                    pressed: state.pressed,
                    minHeight: iy.spacing.minTarget,
                    padding: EdgeInsets.symmetric(horizontal: s.chipPadH),
                    alignment: Alignment.center,
                    child: Text(examples[i].label, style: style),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
