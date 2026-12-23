/// Ortak iletişim kutusu ve seçim satırı.
library;

import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'controls.dart';
import 'ilim_page.dart';

/// Temanın yüzeyiyle iletişim kutusu. Yüzey opaktır; içerik kaydırılabilir:
/// büyük metin ölçeğinde küçük ekranda da düğmelere kaydırarak ulaşılır.
class IlimDialog extends StatelessWidget {
  /// Kutu.
  const IlimDialog({
    required this.title,
    required this.children,
    this.semanticLabel,
    super.key,
  });

  /// Başlık.
  final String title;

  /// Ekran okuyucunun kutu açılınca okuduğu ad; verilmezse [title].
  final String? semanticLabel;

  /// Başlığın altındaki içerik (düğmeler dahil).
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final gutter = pageGutter(context);
    final dialog = Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: gutter,
        vertical: iy.spacing.xxl,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: IyDetail.dialogMaxWidth),
        // İletişim kutusu sayfanın üstünde durur: arkadaki içerik okunurluğu
        // bozmasın diye yüzey her kalitede opaktır (şeffaflığı azalt gibi).
        child: _OpaqueSurfaces(
          child: IySurface(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(iy.spacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: iy.spacing.m,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: iy.type.question.copyWith(color: iy.colors.text),
                    ),
                  ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Kutu açılınca ekran okuyucu adını duyurur.
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: semanticLabel ?? title,
      child: dialog,
    );
  }
}

class _OpaqueSurfaces extends StatelessWidget {
  const _OpaqueSurfaces({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final visual = IyVisualSettings.of(context);
    return IyVisualSettings(
      quality: visual.quality,
      reduceMotion: visual.reduceMotion,
      reduceTransparency: true,
      highContrast: visual.highContrast,
      camBrightness: visual.camBrightness,
      child: child,
    );
  }
}

/// Tek seçimli listenin satırı (tema, görsel kalite, profil): başlık, bir
/// satırlık açıklama ve seçiliyken onay işareti. En az 48 dp.
class IlimChoiceRow extends StatelessWidget {
  /// Seçili ve seçili olmayan satırın ortak çerçeve kalınlığı.
  static const double borderWidth = 2;

  /// Satır.
  const IlimChoiceRow({
    required this.title,
    required this.selected,
    required this.onPressed,
    this.note,
    this.leading,
    this.semanticLabel,
    super.key,
  });

  /// Başlık.
  final String title;

  /// Açıklama.
  final String? note;

  /// Seçili mi.
  final bool selected;

  /// Dokununca.
  final VoidCallback? onPressed;

  /// Baştaki görsel (ör. avatar).
  final Widget? leading;

  /// Ekran okuyucu etiketi; verilmezse başlık ve açıklama.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final note = this.note;
    final radius = BorderRadius.circular(iy.radii.tile);
    return IyPressable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: semanticLabel ?? (note == null ? title : '$title. $note'),
      focusRadius: BorderRadius.circular(iy.radii.tile),
      builder: (context, state) => IySurface(
        kind: selected ? IySurfaceKind.selected : IySurfaceKind.soft,
        radius: radius,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: iy.spacing.l,
                vertical: iy.spacing.m,
              ),
              child: Row(
                spacing: iy.spacing.m,
                children: [
                  ?leading,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: iy.type.body.copyWith(
                            color: c.text,
                            fontWeight: rowTitleWeight(iy),
                          ),
                        ),
                        if (note != null)
                          Text(
                            note,
                            // Seçili zeminde soluk metin kontrastı düşürür.
                            style: iy.type.caption.copyWith(
                              color: selected ? c.text : c.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox.square(
                    dimension: 24,
                    child: selected
                        ? IyGlyphIcon(IyGlyph.check, size: 20, color: c.text)
                        : null,
                  ),
                ],
              ),
            ),
            // Çerçeve her satırda aynı kalınlık ve köşede çizilir; seçili olan
            // yalnız rengiyle ayrılır (kenar ve boyut zıplamaz).
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: selected ? c.text : c.border,
                      width: IlimChoiceRow.borderWidth,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sayfa başlığı: geri düğmesi ve başlık.
class IlimPageHeader extends StatelessWidget {
  /// Başlık satırı.
  const IlimPageHeader({
    required this.title,
    required this.back,
    this.trailing,
    super.key,
  });

  /// Başlık.
  final String title;

  /// Geri düğmesi.
  final Widget back;

  /// Sağdaki öğe.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return Row(
      spacing: iy.spacing.m,
      children: [
        back,
        Expanded(
          child: Semantics(
            header: true,
            child: PageText(title, style: iy.type.title),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
