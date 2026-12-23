/// Sonuç ve inceleme ekranlarının küçük parçaları: bilgi satırı, başlıklı
/// satır listesi, yeni rozet ve boş durum. Kutu yığını yoktur: parçalar
/// zemine ya da bulundukları yüzeye düz yazılır.
library;

import 'package:material_ui/material_ui.dart';

import '../components/iy_pressable.dart';
import '../components/iy_surface.dart';
import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_result.dart';
import 'iy_medal.dart';

/// Simgeli tek satırlık bilgi ("Sıralamaya girmez").
class IyNotice extends StatelessWidget {
  /// Not.
  const IyNotice({required this.glyph, required this.text, super.key});

  /// Simge.
  final IyGlyph glyph;

  /// Metin.
  final String text;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final color = iy.palette.isCam ? c.accent : c.textMuted;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: iy.spacing.s,
        children: [
          IyGlyphIcon(glyph, size: IyDetail.resultIconSize, color: color),
          Flexible(
            child: Text(
              text,
              style: iy.type.body.copyWith(
                fontSize: IyDetail.resultLineSize,
                fontWeight: FontWeight.w800,
                height: 1.3,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Başlık ve altında satırlar (ör. turdaki hadislerin künyeleri). Satırlar
/// kırpılmaz.
class IyInfoLines extends StatelessWidget {
  /// Bölüm.
  const IyInfoLines({required this.title, required this.lines, super.key});

  /// Başlık.
  final String title;

  /// Satırlar.
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.xxs,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: iy.type.label.copyWith(color: c.text, height: 1.3),
          ),
        ),
        for (final line in lines)
          Text(
            line,
            semanticsLabel: line.replaceAll(' · ', ', '),
            style: iy.type.caption.copyWith(color: c.textMuted, height: 1.4),
          ),
      ],
    );
  }
}

/// Kazanılan rozet: madalya, ad, "Yeni rozet!" ve koşul. Modern'de yumuşak
/// altın zeminlidir; diğer temalarda düz satırdır.
class IyBadgeLine extends StatelessWidget {
  /// Satır. [onPressed] verilirse dokunulabilir.
  const IyBadgeLine({
    required this.icon,
    required this.kicker,
    required this.name,
    required this.description,
    this.onPressed,
    super.key,
  });

  /// Madalya simgesi.
  final IyMedalIcon icon;

  /// Üst etiket ("Yeni rozet!").
  final String kicker;

  /// Rozet adı.
  final String name;

  /// Açıklama.
  final String description;

  /// Dokununca.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final modern = iy.palette == IyPalette.modern;
    final look = IyResultLook.of(iy.palette);
    final small = iy.type.body.copyWith(
      fontSize: IyDetail.screenSubtitleSize,
      height: 1.3,
      color: c.textMuted,
    );
    Widget row = Row(
      spacing: iy.spacing.m,
      children: [
        IyMedal(icon: icon, size: IyDetail.medalLineSize),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: iy.spacing.s,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    name,
                    style: iy.type.label.copyWith(
                      fontSize: IyDetail.badgeNameSize,
                      color: c.text,
                      height: 1.3,
                    ),
                  ),
                  // Oyun'da sarı hap (tuval).
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: iy.palette == IyPalette.oyun ? c.warning : null,
                      shape: const StadiumBorder(),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: iy.palette == IyPalette.oyun
                            ? iy.spacing.s
                            : 0,
                      ),
                      child: Text(
                        kicker,
                        style: small.copyWith(
                          fontWeight: FontWeight.w800,
                          color: look.bonusInk,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Text(description, style: small),
            ],
          ),
        ),
      ],
    );
    row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
      child: row,
    );
    if (modern) {
      row = DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            c.warning.withValues(alpha: IyDetail.badgeTintAlpha),
            c.surface,
          ),
          borderRadius: iy.radii.cardRadius,
        ),
        child: Padding(padding: EdgeInsets.all(iy.spacing.s), child: row),
      );
    }
    final label = '$kicker $name. $description';
    if (onPressed == null) {
      return Semantics(
        container: true,
        label: label,
        child: ExcludeSemantics(child: row),
      );
    }
    return IyPressable(
      onPressed: onPressed,
      semanticLabel: label,
      focusRadius: iy.radii.cardRadius,
      builder: (context, state) => row,
    );
  }
}

/// Boş durum: büyük madalya (Modern'de onay halkası) ve ileti.
class IyEmptyState extends StatelessWidget {
  /// Durum.
  const IyEmptyState({required this.message, super.key});

  /// İleti.
  final String message;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: iy.spacing.l,
      children: [
        if (palette == IyPalette.modern)
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.success, width: 2),
            ),
            child: Padding(
              padding: EdgeInsets.all(iy.spacing.l),
              child: IyGlyphIcon(
                IyGlyph.check,
                size: IyDetail.emptyIconSize,
                color: c.success,
              ),
            ),
          )
        else
          const IyMedal(icon: IyMedalIcon.check, size: IyDetail.medalEmptySize),
        Text(
          message,
          textAlign: TextAlign.center,
          style: (palette == IyPalette.modern ? iy.type.display : iy.type.title)
              .copyWith(
                fontSize: IyDetail.emptyTextSize,
                height: 1.3,
                color: c.text,
              ),
        ),
      ],
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: iy.spacing.xxl),
      child: palette == IyPalette.oyun
          ? IySurface(padding: EdgeInsets.all(iy.spacing.xxl), child: content)
          : content,
    );
  }
}
