/// Yapay zekâ avatarı ekranlarının ortak küçük parçaları (B6-E3).
library;

import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Yumuşak zeminli bilgi kutusu: ağırlık yerine yüzeyle ayrılan uyarı.
class AvatarAiSoftBox extends StatelessWidget {
  /// Kutu.
  const AvatarAiSoftBox({required this.child, super.key});

  /// İçerik.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: iy.colors.surfaceSoft,
        borderRadius: BorderRadius.circular(iy.radii.field),
        border: iy.highContrast
            ? Border.all(color: iy.colors.border, width: iy.hairline)
            : null,
      ),
      child: Padding(padding: EdgeInsets.all(iy.spacing.m), child: child),
    );
  }
}

/// Yazmaya başlatan sade, tam genişlik düğme: yalnız ince çerçeve, gölge ve
/// dolgu yok (metin alanının önüne geçmez).
class AvatarAiStarterButton extends StatelessWidget {
  /// Düğme.
  const AvatarAiStarterButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// Görünen metin.
  final String label;

  /// Dokunulunca.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final radius = BorderRadius.circular(iy.radii.field);
    return IyPressable(
      onPressed: onPressed,
      semanticLabel: label,
      focusRadius: radius,
      builder: (context, state) => DecoratedBox(
        decoration: BoxDecoration(
          color: state.pressed ? c.surfaceSoft : null,
          borderRadius: radius,
          border: Border.all(color: c.border, width: iy.hairline),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: iy.spacing.m,
              vertical: iy.spacing.s,
            ),
            child: Center(
              heightFactor: 1,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: iy.type.label.copyWith(color: c.text),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hapları eşit iki sütuna dizer; aynı satırdakiler aynı yüksekliktedir. En
/// uzun sözcük yarım genişliğe sığmıyorsa (büyük metin, dar ekran) sözcük
/// bölünmez, tek sütuna düşer.
class AvatarAiChipPairs extends StatelessWidget {
  /// Izgara.
  const AvatarAiChipPairs({
    required this.labels,
    required this.chipBuilder,
    super.key,
  });

  /// Hap metinleri (sığma ölçümü için).
  final List<String> labels;

  /// [labels] sırasındaki hap.
  final Widget Function(int index) chipBuilder;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            _longestWord(context) <=
                (constraints.maxWidth - iy.spacing.s) / 2 -
                    // Hapın iç boşluğu ve onay işareti.
                    2 * (iy.spacing.l - 2) -
                    IyDetail.chipCheckSizeModern -
                    iy.spacing.xs
            ? 2
            : 1;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.s,
          children: [
            for (var start = 0; start < labels.length; start += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: iy.spacing.s,
                  children: [
                    for (var i = start; i < start + columns; i++)
                      Expanded(
                        child: i < labels.length
                            ? chipBuilder(i)
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  double _longestWord(BuildContext context) {
    final iy = IyTheme.of(context);
    final style = DefaultTextStyle.of(context).style
        .merge(iy.type.label.copyWith(fontSize: iy.components.chipLabelSize));
    var longest = 0.0;
    for (final word in labels.expand((label) => label.split(' '))) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      if (painter.width > longest) longest = painter.width;
      painter.dispose();
    }
    return longest;
  }
}
