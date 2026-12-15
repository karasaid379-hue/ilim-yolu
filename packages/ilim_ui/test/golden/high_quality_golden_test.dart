import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/golden_matrix.dart';

/// Yüksek kalite (kullanıcı kararı 2026-12-15: azami kalite, bütçe yok).
///
/// Cam'da hareketli zeminin durağan bir karesi üstünde her üst düzey cam
/// tuvaldeki kendi bulanıklığıyla çizilir; kartın içindeki cam (çip,
/// anahtar, segment) ikinci bulanıklık çizmez; kart dışındaki anahtar kendi
/// yol bulanıklığını alır. Oyun ve Modern'de cam yoktur:
/// görünüm Dengeli ile aynıdır. Dengeli golden'ları değişmez.
void main() {
  Widget scene(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final background = iy.palette.isCam
        ? const CamZemin.still(at: Duration(seconds: 3))
        : DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [c.bgTop, c.bgMid, c.bgBottom],
              ),
            ),
          );
    return IyGlassScope(
      child: Stack(
        children: [
          Positioned.fill(child: background),
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  IySurface(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        const Text('Kart: içindeki cam ikinci kez bulanmaz'),
                        Wrap(
                          spacing: 8,
                          children: [
                            IyChip(
                              label: 'Namaz',
                              selected: true,
                              onChanged: (_) {},
                            ),
                            IyChip(
                              label: 'Oruç',
                              selected: false,
                              onChanged: (_) {},
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IySwitch(
                              value: true,
                              semanticLabel: 'Açık',
                              onChanged: (_) {},
                            ),
                            IySwitch(
                              value: false,
                              semanticLabel: 'Kapalı',
                              onChanged: (_) {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Üst düzey anahtar (kart dışında): kendi yol
                  // bulanıklığıyla, Dengeli'deki boyutunda (54 × 32).
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IySwitch(
                        value: true,
                        semanticLabel: 'Üst düzey açık',
                        onChanged: (_) {},
                      ),
                      IySwitch(
                        value: false,
                        semanticLabel: 'Üst düzey kapalı',
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                  IyAnswerTile(
                    letter: 'A',
                    label: 'Boşta: günde beş vakit',
                    index: 0,
                    onPressed: () {},
                  ),
                  IyAnswerTile(
                    letter: 'B',
                    label: 'Doğru: günde beş vakit',
                    index: 1,
                    state: IyAnswerState.correct,
                    onPressed: () {},
                  ),
                  const Center(
                    child: IyFeedbackPill(
                      kind: IyFeedbackKind.correct,
                      points: 97,
                    ),
                  ),
                  const Center(child: IyStreakBadge(streak: 3)),
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: IyButton(
                          label: 'İkincil',
                          variant: IyButtonVariant.secondary,
                          onPressed: () {},
                        ),
                      ),
                      Expanded(
                        child: IyButton(label: 'Birincil', onPressed: () {}),
                      ),
                    ],
                  ),
                  Center(
                    child: IyStartButton(
                      label: 'Başlat',
                      subtitle: '10 soru · yaklaşık 2 dk',
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  goldenMatrix(
    'yuksek_kalite',
    scene,
    quality: VisualQuality.high,
    size: const Size(390, 1000),
  );
}
