import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import 'iy_tap_feedback.dart';

/// [IyPressable] oluşturucusuna verilen etkileşim durumu.
@immutable
class IyPressState {
  /// Durum.
  const IyPressState({
    required this.pressed,
    required this.focused,
    required this.enabled,
  });

  /// Parmak ya da işaretçi basılı.
  final bool pressed;

  /// Klavye ya da ekran okuyucu odağı bu öğede.
  final bool focused;

  /// Etkin mi.
  final bool enabled;
}

/// Bütün dokunulabilir bileşenlerin ortak tabanı: basma durumu, klavye
/// etkinleştirme, odak halkası, en az 48 × 48 dp hedef ve anlamsal etiket.
class IyPressable extends StatefulWidget {
  /// Dokunulabilir alan kurar.
  const IyPressable({
    required this.builder,
    required this.onPressed,
    this.semanticLabel,
    this.semanticHint,
    this.selected,
    this.announceSelected = true,
    this.toggled,
    this.isButton = true,
    this.minSize,
    this.focusRadius = const BorderRadius.all(
      Radius.circular(IyDetail.focusRadius),
    ),
    super.key,
  });

  /// İçeriği çizer.
  final Widget Function(BuildContext context, IyPressState state) builder;

  /// Dokunulunca; `null` ise öğe devre dışıdır.
  final VoidCallback? onPressed;

  /// Ekran okuyucu etiketi; verilmezse içerikteki metin okunur.
  final String? semanticLabel;

  /// Ekran okuyucu ipucu (ör. devre dışı düğmede "Kaydediliyor…").
  final String? semanticHint;

  /// Seçili durumu (hap, sekme).
  final bool? selected;

  /// [selected] ekran okuyucuya bildirilsin mi (durumu başka bir anlamla,
  /// ör. "işaretli" ile bildiren öğelerde kapatılır).
  final bool announceSelected;

  /// Açık/kapalı durumu (anahtar).
  final bool? toggled;

  /// Düğme olarak duyurulsun mu.
  final bool isButton;

  /// En küçük hedef boyutu; verilmezse temanın `minTarget` değeri.
  final double? minSize;

  /// Odak halkasının köşesi.
  final BorderRadius focusRadius;

  @override
  State<IyPressable> createState() => _IyPressableState();
}

class _IyPressableState extends State<IyPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final min = widget.minSize ?? iy.spacing.minTarget;
    final state = IyPressState(
      pressed: _pressed && _enabled,
      focused: _focused,
      enabled: _enabled,
    );
    final ringColor = iy.palette.isCam && iy.palette.isDark
        ? iy.colors.accent
        : iy.colors.accentStrong;

    // Dokunuş, klavye ve ekran okuyucu aynı yoldan geçer.
    final feedback = IyTapFeedback.maybeOf(context);
    final onPressed = widget.onPressed;
    final VoidCallback? activate = onPressed == null
        ? null
        : () {
            feedback?.call();
            onPressed();
          };

    Widget content = widget.builder(context, state);
    if (_focused) {
      content = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: widget.focusRadius,
          border: Border.all(
            color: ringColor,
            width: iy.highContrast
                ? IyDetail.highContrastFocusRingWidth
                : IyDetail.focusRingWidth,
          ),
        ),
        child: content,
      );
    }

    return MergeSemantics(
      child: Semantics(
        button: widget.isButton,
        enabled: _enabled,
        selected: widget.announceSelected ? widget.selected : null,
        toggled: widget.toggled,
        label: widget.semanticLabel,
        hint: widget.semanticHint,
        onTap: activate,
        child: ExcludeSemantics(
          excluding: widget.semanticLabel != null,
          child: FocusableActionDetector(
            enabled: _enabled,
            onShowFocusHighlight: (v) {
              if (_focused != v && mounted) setState(() => _focused = v);
            },
            mouseCursor: _enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            actions: <Type, Action<Intent>>{
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  activate?.call();
                  return null;
                },
              ),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: _enabled ? (_) => _setPressed(true) : null,
              onTapUp: _enabled ? (_) => _setPressed(false) : null,
              onTapCancel: _enabled ? () => _setPressed(false) : null,
              onTap: activate,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: min, minHeight: min),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
