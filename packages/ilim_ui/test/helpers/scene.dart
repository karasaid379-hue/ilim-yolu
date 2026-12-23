import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'golden_matrix.dart';

/// Palet zemini üzerinde alt alta dizilen bileşen sahnesi (golden ve widget
/// testleri için). Cam'da zemin degradesi, diğerlerinde düz renk çizilir.
class IyScene extends StatelessWidget {
  /// Sahne kurar.
  const IyScene({required this.children, this.gap = 14, super.key});

  /// Alt alta dizilen öğeler.
  final List<Widget> children;

  /// Öğeler arası boşluk.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.bgTop, c.bgMid, c.bgBottom],
        ),
      ),
      child: SizedBox.expand(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget testleri için tek bileşeni, seçilen palet ve ayarlarla kurar.
Future<void> pumpIy(
  WidgetTester tester,
  Widget child, {
  IyPalette palette = IyPalette.camNight,
  double textScale = 1,
  bool disableAnimations = false,
  // Yüksek kontrast paleti: tema ve uygulama ayarı birlikte kurulur.
  bool highContrast = false,
  // Yalnızca platformun `MediaQuery.highContrast` bayrağı (tema değişmez).
  bool platformHighContrast = false,
  VisualQuality quality = VisualQuality.balanced,
  bool reduceMotion = false,
  bool reduceTransparency = false,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Her çağrıda sıfırdan kurulur: önceki sahnenin durumu (animasyon, odak) kalmaz.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: themeForPalette(palette, highContrast: highContrast),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
          highContrast: platformHighContrast,
        ),
        child: child!,
      ),
      home: IyVisualSettings(
        quality: quality,
        reduceMotion: reduceMotion,
        reduceTransparency: reduceTransparency,
        highContrast: highContrast,
        camBrightness: palette == IyPalette.camDay
            ? Brightness.light
            : Brightness.dark,
        child: Material(type: MaterialType.transparency, child: child),
      ),
    ),
  );
}
