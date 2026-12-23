/// Ekranların ortak iskeleti: temanın zemini, cam kapsamı ve güvenli alan.
library;

import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Temanın sayfa zemini: Oyun deseni, Cam hareketli zemin, Modern filigran.
class IlimBackground extends StatelessWidget {
  /// Zemin. [camSpeed] Cam zemininin zaman çarpanıdır (soru sırasında 0,5:
  /// zemin dikkat dağıtmasın).
  const IlimBackground({this.camSpeed = 1, super.key});

  /// Cam zemininin hızı.
  final double camSpeed;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final Widget art = switch (iy.palette) {
      IyPalette.oyun => const OyunDesen(),
      IyPalette.camNight || IyPalette.camDay => CamZemin(speed: camSpeed),
      IyPalette.modern => const ModernFiligran(),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.bgTop, c.bgMid, c.bgBottom],
        ),
      ),
      child: art,
    );
  }
}

/// Ekran iskeleti. [body] kaydırılabilir içeriktir; [bottom] altta sabit
/// durur (ör. birincil düğme ya da alt menü).
class IlimPage extends StatelessWidget {
  /// İskelet.
  const IlimPage({
    required this.body,
    this.bottom,
    this.veil = false,
    super.key,
  });

  /// İçerik.
  final Widget body;

  /// Altta sabit kısım.
  final Widget? bottom;

  /// Zeminin üstüne okunurluk perdesi ([IyPageVeil]; yoğun yazılı ekranlar).
  final bool veil;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return IyGlassScope(
      child: Scaffold(
        backgroundColor: iy.colors.bgMid,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(child: IlimBackground()),
            if (veil) const Positioned.fill(child: IyPageVeil()),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: body),
                  ?bottom,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kayan sayfa içeriği ([IlimPage.body]); kaydırırken yeniden boyanmaz
/// ([IyScrollBoundary]).
class PageScroll extends StatelessWidget {
  /// İçerik.
  const PageScroll({required this.child, required this.padding, super.key});

  /// Kenar boşluğu.
  final EdgeInsets padding;

  /// İçerik.
  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: IyScrollBoundary(
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Sayfanın yatay kenar boşluğu (tuvalde 20).
double pageGutter(BuildContext context) => IyTheme.of(context).spacing.xl;

/// Zemine doğrudan yazılan metnin rengi.
Color onPage(BuildContext context) => IyTheme.of(context).colors.onBackground;

/// Zemine doğrudan konan gövde metni (Cam gecede okunurluk katmanıyla).
class PageText extends StatelessWidget {
  /// Metin.
  const PageText(this.text, {required this.style, this.align, super.key});

  /// Metin.
  final String text;

  /// Stil (renk verilmezse zemin rengi).
  final TextStyle style;

  /// Hizalama.
  final TextAlign? align;

  @override
  Widget build(BuildContext context) => CamZeminTextScrim(
    padding: EdgeInsets.zero,
    child: Text(
      text,
      textAlign: align,
      style: style.color == null
          ? style.copyWith(color: onPage(context))
          : style,
    ),
  );
}
