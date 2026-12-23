import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import 'iy_surface.dart';

/// Metin alanı. [IyTextField.numeric] yaş gibi kısa sayılar için sayı klavyesi
/// açar ve yalnızca rakam girilmesine izin verir.
///
/// Etiket alanın üstünde görünür ve ekran okuyucuya alanın adı olarak verilir.
/// Yükseklik en az 50–52 dp'dir; metin ölçeği büyüdükçe uzar.
class IyTextField extends StatefulWidget {
  /// Metin alanı kurar.
  const IyTextField({
    required this.label,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hint,
    this.focusNode,
    this.maxLength,
    this.textInputAction,
    this.autofocus = false,
    this.enableIMEPersonalizedLearning = true,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.maxLines = 1,
    this.minLines,
    this.labelStyle,
    super.key,
  }) : numeric = false;

  /// Sayı alanı: sayı klavyesi, yalnızca rakam, ortalı büyük yazı.
  const IyTextField.numeric({
    required this.label,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hint,
    this.focusNode,
    this.maxLength = 2,
    this.textInputAction,
    this.autofocus = false,
    this.enableIMEPersonalizedLearning = true,
    super.key,
  }) : numeric = true,
       labelStyle = null,
       autocorrect = true,
       enableSuggestions = true,
       maxLines = 1,
       minLines = null;

  /// Alanın üstündeki etiket.
  final String label;

  /// Etiket stili; verilmezse temanın alan etiketi (aynı bölümdeki öteki
  /// başlıklarla eşlemek için).
  final TextStyle? labelStyle;

  /// Denetleyici.
  final TextEditingController? controller;

  /// Metin değişince.
  final ValueChanged<String>? onChanged;

  /// Klavyeden gönderilince.
  final ValueChanged<String>? onSubmitted;

  /// Boşken görünen ipucu.
  final String? hint;

  /// Odak düğümü.
  final FocusNode? focusNode;

  /// En çok karakter.
  final int? maxLength;

  /// Klavye eylem düğmesi.
  final TextInputAction? textInputAction;

  /// Açılışta odaklan.
  final bool autofocus;

  /// Klavye yazılanı öğrenebilir mi. Ad gibi kişisel alanlarda `false`
  /// verilir: klavye uygulaması girilen metni sözlüğüne almaz.
  final bool enableIMEPersonalizedLearning;

  /// Klavye otomatik düzeltme yapabilir mi.
  final bool autocorrect;

  /// Klavye yazım önerisi gösterebilir mi.
  final bool enableSuggestions;

  /// En çok satır; 1'den büyükse metin alt satıra sarılır (Enter yeni satır
  /// açmaz, klavye eylemi çalışır).
  final int maxLines;

  /// En az satır.
  final int? minLines;

  /// Sayı alanı mı.
  final bool numeric;

  @override
  State<IyTextField> createState() => _IyTextFieldState();
}

class _IyTextFieldState extends State<IyTextField> {
  FocusNode? _ownNode;
  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _node.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(IyTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownNode)?.removeListener(_onFocus);
      _node.addListener(_onFocus);
    }
  }

  void _onFocus() {
    if (_focused != _node.hasFocus && mounted) {
      setState(() => _focused = _node.hasFocus);
    }
  }

  @override
  void dispose() {
    _node.removeListener(_onFocus);
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final comp = iy.components;
    final palette = iy.palette;
    final c = iy.colors;
    final numeric = widget.numeric;

    final fill = numeric ? comp.fieldFillNumeric : comp.fieldFill;
    final idleBorder = numeric ? comp.fieldBorderNumeric : comp.fieldBorder;
    final border = _focused ? comp.fieldFocusBorder : idleBorder;

    final base = numeric ? iy.type.display : iy.type.body;
    final textStyle = base.copyWith(
      color: c.text,
      fontSize: numeric ? comp.fieldNumericTextSize : comp.fieldTextSize,
      fontWeight: switch (palette) {
        IyPalette.oyun => FontWeight.w800,
        IyPalette.modern => numeric ? FontWeight.w400 : FontWeight.w600,
        _ => numeric ? FontWeight.w700 : FontWeight.w600,
      },
      height: 1.2,
      letterSpacing: 0,
    );
    final labelStyle = iy.type.label.copyWith(
      // Etiket alanın üstünde, alanın durduğu zeminde yazılır: Oyun'da kart
      // içinde soluk metin, mavi sayfa zemininde `onBackground` (beyaz).
      // Cam gece rengi (açık) yalnızca gece zemininde okunur; gündüzde
      // soluk metin.
      color: switch (palette) {
        IyPalette.oyun =>
          IyOnSurface.of(context) ? c.textMuted : c.onBackground,
        IyPalette.camNight => IyDetail.fieldLabelCam,
        IyPalette.camDay || IyPalette.modern => c.textMuted,
      },
      fontSize: palette == IyPalette.oyun ? 14 : 13,
      fontWeight: palette == IyPalette.oyun ? FontWeight.w800 : null,
    );
    final radius = BorderRadius.circular(comp.fieldRadius);
    final padX = palette == IyPalette.oyun
        ? IyDetail.fieldPadXOyun
        : iy.spacing.l;
    // Tuvalde Modern etiket–alan boşluğu 8, Oyun/Cam 6.
    final labelGap = palette == IyPalette.modern
        ? IyDetail.fieldLabelGapModern
        : iy.spacing.xs;
    // Giriş alanının kendisi (erişilebilirlik düğümü) alanın iç yüksekliğini
    // doldurur ve en az `minTarget` yüksekliktedir; böylece dokunma hedefi
    // çizilen çerçeveden küçük kalmaz. Cam alanın çerçevesi yerleşime girmez.
    final borderTotal = palette.isCam ? 0.0 : 2 * comp.fieldBorderWidth;
    final fieldMin = math.max(
      comp.fieldHeight,
      iy.spacing.minTarget + borderTotal,
    );
    final input = Semantics(
      label: widget.label,
      textField: true,
      child: Center(
        child: TextField(
          controller: widget.controller,
          focusNode: _node,
          autofocus: widget.autofocus,
          enableIMEPersonalizedLearning: widget.enableIMEPersonalizedLearning,
          autocorrect: widget.autocorrect,
          enableSuggestions: widget.enableSuggestions,
          maxLines: widget.maxLines,
          minLines: widget.minLines,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          maxLength: widget.maxLength,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          textInputAction: widget.textInputAction,
          keyboardType: numeric
              ? TextInputType.number
              : (widget.maxLines > 1 ? TextInputType.text : null),
          inputFormatters: numeric
              ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
              : null,
          textAlign: numeric ? TextAlign.center : TextAlign.start,
          textAlignVertical: TextAlignVertical.center,
          style: textStyle,
          cursorColor: comp.fieldFocusBorder,
          decoration: InputDecoration(
            isCollapsed: true,
            constraints: BoxConstraints(minHeight: fieldMin - borderTotal),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            counterText: '',
            hintText: widget.hint,
            // İpucu rengi tuvaldekinden (Oyun #7D93AB, Modern #7A8F99, Cam
            // .5–.6) koyudur: 4.5:1 metin kontrastı için `textMuted`
            // (tokens.json `$aciklama`); ağırlık alanınkiyle aynıdır.
            hintStyle: textStyle.copyWith(color: c.textMuted),
            contentPadding: EdgeInsets.symmetric(
              horizontal: padX,
              vertical: numeric ? 0 : iy.spacing.m,
            ),
          ),
        ),
      ),
    );
    final Widget field;
    if (palette.isCam) {
      // .gs cam alanı: bulanıklık 16 ve üst iç ışık .22 (glass.subtle).
      field = IySurface(
        kind: IySurfaceKind.soft,
        radius: radius,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            input,
            if (_focused)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(
                        color: border,
                        width: comp.fieldBorderWidth,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    } else {
      field = DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: radius,
          border: Border.all(color: border, width: comp.fieldBorderWidth),
        ),
        child: input,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: labelGap),
          child: ExcludeSemantics(
            child: Text(widget.label, style: widget.labelStyle ?? labelStyle),
          ),
        ),
        // Yükseklik çerçeve dahil (border-box): sayı alanı 52 dp.
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: fieldMin),
          child: field,
        ),
      ],
    );
  }
}
