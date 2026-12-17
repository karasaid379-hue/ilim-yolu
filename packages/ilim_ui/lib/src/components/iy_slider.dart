import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';

/// Sürekli bir değeri adımlarla seçtiren kaydırıcı (ör. yazı boyutu).
///
/// - Sürüklerken ve dokununca [onChanged] her adımda çağrılır; kayıt gibi
///   pahalı işler için [onChangeEnd] yalnızca sürükleme ya da dokunuş
///   bitince bir kez çağrılır.
/// - Dokunma alanı en az 48 dp yüksekliktedir.
/// - Ekran okuyucu "kaydırıcı" olarak duyurur; değer [semanticValue] ile
///   okunur, artır/azalt eylemleri bir adım ilerletir. Klavyede ok tuşları
///   bir adım ilerletir.
/// - Düğme konumu animasyonsuz değişir (hareketi azalt ile uyumlu).
/// - Etkin parça vurgu renginde ve düğmenin solundadır: değer yalnızca
///   renkle değil konumla da anlaşılır.
class IySlider extends StatefulWidget {
  /// Kaydırıcı kurar. [onChanged] `null` ise devre dışıdır.
  const IySlider({
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    required this.semanticLabel,
    required this.semanticValue,
    this.onChangeEnd,
    super.key,
  }) : assert(max > min, 'max > min'),
       assert(step > 0, 'step > 0');

  /// Değer.
  final double value;

  /// En küçük ve en büyük değer.
  final double min, max;

  /// Adım.
  final double step;

  /// Her adımda yeni değer.
  final ValueChanged<double>? onChanged;

  /// Sürükleme, dokunuş ya da tek adımlık değişiklik bitince son değer.
  final ValueChanged<double>? onChangeEnd;

  /// Ekran okuyucu etiketi (ör. "Yazı boyutu").
  final String semanticLabel;

  /// Değerin okunuşu (ör. 1.3 → "yüzde 130").
  final String Function(double value) semanticValue;

  @override
  State<IySlider> createState() => _IySliderState();
}

class _IySliderState extends State<IySlider> {
  bool _focused = false;
  bool _dragging = false;
  late double _last = widget.value;

  bool get _enabled => widget.onChanged != null;

  double _snap(double value) {
    final clamped = value.clamp(widget.min, widget.max);
    final index = ((clamped - widget.min) / widget.step).round();
    // Kayan nokta artığı kalmasın (1.3, 1.30000000004 değil).
    final snapped = widget.min + index * widget.step;
    return double.parse(snapped.toStringAsFixed(6));
  }

  void _set(double value) {
    final next = _snap(value);
    _last = next;
    if (next != widget.value) widget.onChanged?.call(next);
  }

  void _fromPosition(double dx, double width, double thumb) {
    final usable = math.max(width - thumb, 1);
    final fraction = ((dx - thumb / 2) / usable).clamp(0.0, 1.0);
    _set(widget.min + fraction * (widget.max - widget.min));
  }

  void _end() => widget.onChangeEnd?.call(_last);

  void _dragStart(double dx, double width, double thumb) {
    _dragging = true;
    _fromPosition(dx, width, thumb);
  }

  void _dragEnd() {
    // Dokunuş kazanınca sürükleme iptal edilir: bitiş bir kez (dokunuştan).
    if (!_dragging) return;
    _dragging = false;
    _end();
  }

  void _stepBy(int direction) {
    if (!_enabled) return;
    // Yeniden çizimden önce art arda gelen tuşlar son değerden ilerler.
    final base = _last;
    final next = _snap(base + direction * widget.step);
    if (next == base) return;
    _last = next;
    widget.onChanged?.call(next);
    widget.onChangeEnd?.call(next);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowUp) {
      _stepBy(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowDown) {
      _stepBy(-1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void didUpdateWidget(IySlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    _last = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final comp = iy.components;
    final oyun = iy.palette == IyPalette.oyun;
    final trackHeight = oyun
        ? IyDetail.sliderTrackHeightOyun
        : IyDetail.sliderTrackHeight;
    final thumb = oyun ? IyDetail.sliderThumbOyun : IyDetail.sliderThumb;
    final hit = math.max(thumb, iy.spacing.minTarget);
    final value = _snap(widget.value);
    final fraction = (value - widget.min) / (widget.max - widget.min);
    final ringColor = iy.palette.isCam && iy.palette.isDark
        ? iy.colors.accent
        : iy.colors.accentStrong;
    final up = _snap(value + widget.step);
    final down = _snap(value - widget.step);

    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      focusable: _enabled ? true : null,
      focused: _enabled ? _focused : null,
      label: widget.semanticLabel,
      value: widget.semanticValue(value),
      increasedValue: up == value ? null : widget.semanticValue(up),
      decreasedValue: down == value ? null : widget.semanticValue(down),
      onIncrease: _enabled && up != value ? () => _stepBy(1) : null,
      onDecrease: _enabled && down != value ? () => _stepBy(-1) : null,
      child: ExcludeSemantics(
        child: Focus(
          canRequestFocus: _enabled,
          onKeyEvent: _onKey,
          onFocusChange: (v) => setState(() => _focused = v),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final left = fraction * (width - thumb);
              final radius = BorderRadius.circular(trackHeight / 2);
              final Widget body = SizedBox(
                height: hit,
                width: width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // İz: etkin parça (solda) ve kalan parça.
                    Positioned(
                      left: thumb / 2,
                      right: thumb / 2,
                      top: (hit - trackHeight) / 2,
                      height: trackHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: comp.switchOffTrack,
                          borderRadius: radius,
                          border: oyun
                              ? null
                              : Border.all(color: comp.switchOffEdge),
                        ),
                      ),
                    ),
                    Positioned(
                      left: thumb / 2,
                      width: math.max(left, 0),
                      top: (hit - trackHeight) / 2,
                      height: trackHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: comp.switchOnTrack,
                          borderRadius: radius,
                        ),
                      ),
                    ),
                    // Düğme.
                    Positioned(
                      left: left,
                      top: (hit - thumb) / 2,
                      width: thumb,
                      height: thumb,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [comp.switchKnobColor, comp.switchKnobEnd],
                          ),
                          border: Border.all(color: comp.switchOnEdge),
                          boxShadow: [comp.switchKnobShadow],
                        ),
                      ),
                    ),
                    if (_focused)
                      Positioned(
                        left: left - IyDetail.focusRingWidth * 2,
                        top: (hit - thumb) / 2 - IyDetail.focusRingWidth * 2,
                        width: thumb + IyDetail.focusRingWidth * 4,
                        height: thumb + IyDetail.focusRingWidth * 4,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: ringColor,
                              width: IyDetail.focusRingWidth,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
              return Opacity(
                opacity: _enabled ? 1 : IyDetail.disabledOpacity,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: _enabled
                      ? (d) {
                          _fromPosition(d.localPosition.dx, width, thumb);
                          _end();
                        }
                      : null,
                  onHorizontalDragStart: _enabled
                      ? (d) => _dragStart(d.localPosition.dx, width, thumb)
                      : null,
                  onHorizontalDragUpdate: _enabled
                      ? (d) => _fromPosition(d.localPosition.dx, width, thumb)
                      : null,
                  onHorizontalDragEnd: _enabled ? (_) => _dragEnd() : null,
                  onHorizontalDragCancel: _enabled ? _dragEnd : null,
                  child: body,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
