import 'package:flutter/widgets.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../helpers/golden_matrix.dart';

/// Elle çizilen motifler: Nur yıldızı, faset yıldız, hatem, Oyun deseni ve
/// Modern filigranı; her palette ve iki metin ölçeğinde.
void main() {
  goldenMatrix('motifs', (context) {
    final t = IyTheme.of(context);
    Widget box(Widget child, {double size = 96}) =>
        SizedBox(width: size, height: size, child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [t.colors.bgTop, t.colors.bgMid, t.colors.bgBottom],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(t.spacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  box(const CustomPaint(painter: NurStar16Painter())),
                  SizedBox(width: t.spacing.l),
                  box(const CustomPaint(painter: FacetStar5Painter())),
                  SizedBox(width: t.spacing.l),
                  box(
                    CustomPaint(
                      painter: Hatem8Painter(
                        color: t.colors.onBackground,
                        strokeWidth: 3,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: t.spacing.l),
              Expanded(
                child: Row(
                  children: [
                    const Expanded(
                      child: ClipRect(
                        child: CustomPaint(
                          painter: OyunDesenPainter(),
                          child: SizedBox.expand(),
                        ),
                      ),
                    ),
                    SizedBox(width: t.spacing.l),
                    const Expanded(
                      child: ClipRect(
                        child: CustomPaint(
                          painter: ModernFiligranPainter(
                            edge: 260,
                            origin: Offset(-60, 0),
                          ),
                          child: SizedBox.expand(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  });
}
