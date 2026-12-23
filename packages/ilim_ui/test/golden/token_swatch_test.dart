import 'package:flutter/widgets.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../helpers/golden_matrix.dart';

/// Golden altyapısının kendi sınaması: bir palet örneklemesi. Yüzey, vurgu,
/// metin ve başlık stillerinin dört palette ve iki metin ölçeğinde çizildiğini
/// doğrular. Bileşen golden'ları P4'ten itibaren bu yardımcıyı kullanır.
void main() {
  goldenMatrix('token_swatch', (context) {
    final t = IyTheme.of(context);
    Widget chip(Color c) => Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: c, borderRadius: t.radii.buttonRadius),
    );
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [t.colors.bgTop, t.colors.bgMid, t.colors.bgBottom],
        ),
      ),
      padding: EdgeInsets.all(t.spacing.xl),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'İlim Yolu',
              style: t.type.display.copyWith(color: t.colors.onBackground),
            ),
            SizedBox(height: t.spacing.m),
            Text(
              'Soru metni örneği',
              style: t.type.question.copyWith(color: t.colors.onBackground),
            ),
            SizedBox(height: t.spacing.m),
            Container(
              padding: EdgeInsets.all(t.spacing.l),
              decoration: BoxDecoration(
                color: t.colors.surface,
                borderRadius: t.radii.cardRadius,
                boxShadow: t.shadows.card,
              ),
              child: Text(
                'Gövde metni',
                style: t.type.body.copyWith(color: t.colors.text),
              ),
            ),
            SizedBox(height: t.spacing.m),
            Row(
              spacing: t.spacing.s,
              children: [
                chip(t.colors.accent),
                chip(t.colors.accentStrong),
                chip(t.colors.scoreLiquid),
                chip(t.colors.scoreBonus),
                chip(t.colors.gold),
              ],
            ),
          ],
        ),
      ),
    );
  });
}
