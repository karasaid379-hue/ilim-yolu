/// Ekranlarda ortak küçük denetimler.
library;

import 'package:go_router/go_router.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'labels.dart';

/// [action]'ı çalıştırır; beklenmeyen hata yakalanır, yalnızca türü loglanır
/// ve kullanıcıya sabit bir bildirim gösterilir. Hata akışı bölmez.
Future<void> runGuarded(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context);
  final formal = isFormal(context);
  try {
    await action();
  } on Object catch (error) {
    // Hata iletisi kişisel veri taşıyabilir; yalnızca tür yazılır.
    debugPrint('İşlem başarısız (${error.runtimeType})');
    messenger?.showSnackBar(
      SnackBar(
        content: Text(formal ? l10n.actionErrorFormal : l10n.actionError),
      ),
    );
  }
}

/// Yuvarlak simge düğmesi (geri, arama, kupa): 48 dp, temanın yüzeyiyle.
class IlimIconButton extends StatelessWidget {
  /// Düğme.
  const IlimIconButton({
    required this.glyph,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.crossedOut = false,
    this.toggled,
    super.key,
  });

  /// Simge.
  final IyGlyph glyph;

  /// Ekran okuyucu etiketi.
  final String label;

  /// Dokununca.
  final VoidCallback? onPressed;

  /// Seçili görünüm (ör. arama açık).
  final bool selected;

  /// Simgenin üstüne çapraz bir çizgi çizilir (ör. sesler kapalı). Anlam
  /// yalnız çizgiyle verilmez: ekran okuyucu etiketi durumu ve eylemi söyler.
  final bool crossedOut;

  /// Anahtar gibi davranan düğmede açık/kapalı durumu (`null`: anahtar
  /// değil). Ekran okuyucuya durum olarak iletilir; etiket eylemi söyler.
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final size = iy.spacing.minTarget;
    final icon = IyGlyphIcon(glyph, size: 20, color: iy.colors.text);
    return IyPressable(
      onPressed: onPressed,
      semanticLabel: label,
      toggled: toggled,
      selected: selected ? true : null,
      focusRadius: BorderRadius.circular(size),
      builder: (context, state) => SizedBox.square(
        dimension: size,
        child: IySurface(
          kind: selected ? IySurfaceKind.selected : IySurfaceKind.card,
          radius: BorderRadius.circular(size),
          child: Center(
            child: crossedOut
                ? Stack(
                    alignment: Alignment.center,
                    children: [
                      icon,
                      CustomPaint(
                        size: const Size.square(20),
                        painter: _SlashPainter(color: iy.colors.text),
                      ),
                    ],
                  )
                : icon,
          ),
        ),
      ),
    );
  }
}

/// Simgenin üstüne sol üstten sağ alta inen çizgi.
class _SlashPainter extends CustomPainter {
  const _SlashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final inset = size.width * 0.1;
    canvas.drawLine(
      Offset(inset, inset),
      Offset(size.width - inset, size.height - inset),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SlashPainter old) => old.color != color;
}

/// Geri düğmesi: önceki sayfa yoksa ana ekrana döner.
class IlimBackButton extends StatelessWidget {
  /// Düğme.
  const IlimBackButton({super.key});

  @override
  Widget build(BuildContext context) => IlimIconButton(
    glyph: IyGlyph.back,
    label: AppLocalizations.of(context).settingsBack,
    onPressed: () => context.canPop() ? context.pop() : context.go('/'),
  );
}

/// Zemine yazılan metin bağlantısı (Sıfırla, Değiştir): en az 48 dp hedef.
class IlimTextLink extends StatelessWidget {
  /// Bağlantı.
  const IlimTextLink({
    required this.label,
    required this.onPressed,
    this.onSurface = false,
    super.key,
  });

  /// Metin.
  final String label;

  /// Dokununca.
  final VoidCallback? onPressed;

  /// Bir yüzeyin üstünde mi (renk seçimi).
  final bool onSurface;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final color = iy.palette == IyPalette.modern
        ? c.accentStrong
        : (onSurface ? c.text : c.onBackground);
    final text = Text(
      label,
      style: iy.type.label.copyWith(
        color: color,
        decoration: iy.palette == IyPalette.oyun
            ? TextDecoration.underline
            : null,
        decorationColor: color,
      ),
    );
    final padding = EdgeInsets.symmetric(horizontal: iy.spacing.s);
    return IyPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, state) => Center(
        widthFactor: 1,
        // Sayfa zemininde (Cam'ın hareketli zemini) metnin arkasına okunurluk
        // katmanı; yüzey üstünde gerekmez.
        child: onSurface
            ? Padding(padding: padding, child: text)
            : CamZeminTextScrim(
                padding: padding.add(
                  EdgeInsets.symmetric(vertical: iy.spacing.xxs),
                ),
                child: text,
              ),
      ),
    );
  }
}

/// Satır başlığının kalınlığı: Oyun'da gövde metni zaten çok kalındır (800);
/// başlık ondan ince kalmaz.
FontWeight rowTitleWeight(IyTheme iy) => iy.palette == IyPalette.oyun
    ? IyDetail.rowTitleWeightOyun
    : FontWeight.w700;

/// İki satırlı başlık + açıklama (ayar satırlarının sol tarafı).
class IlimRowLabel extends StatelessWidget {
  /// Etiket.
  const IlimRowLabel({
    required this.title,
    this.note,
    this.titleStyle,
    super.key,
  });

  /// Başlık.
  final String title;

  /// Açıklama.
  final String? note;

  /// Başlık stili; verilmezse kalın gövde metni.
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style:
              titleStyle ??
              iy.type.body.copyWith(
                color: c.text,
                fontWeight: rowTitleWeight(iy),
              ),
        ),
        if (note != null)
          Semantics(
            label: spokenText(AppLocalizations.of(context), note!),
            excludeSemantics: true,
            child: Text(
              note!,
              style: iy.type.caption.copyWith(color: c.textMuted),
            ),
          ),
      ],
    );
  }
}
