import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_cam_zemin.dart';
import '../tokens/iy_palette.dart';

/// [CamZemin] üstüne cam yüzey olmadan doğrudan konan gövde metninin
/// (başlık altı satırı, açıklama, küçük etiket) altına serilen koyu katman.
///
/// Gece zemininde yol ışığı ve şerit süpürmesi kafes düğümlerinde parladığı
/// anlarda zemin tek başına gövde metni için 4.5:1'i sağlamaz (en kötü
/// ~3,3:1); bu katmanla döngünün her anında ≥ 4.5:1 olur. Zeminin tuvaldeki
/// görünümü değişmez, katman yalnızca metnin kapladığı alana serilir.
///
/// - Renk: [IyCamZeminLook.textScrim] (gecede `rgba(3,19,31,0.25)`).
/// - Cam gündüz, Cam dışı paletlerde ve yüksek kontrastta saydamdır; yalnızca [padding] uygulanır,
///   böylece yerleşim temadan bağımsız kalır.
/// - Büyük metin (≥ 24 dp ya da ≥ 18,7 dp kalın) zemine doğrudan konabilir;
///   zemin her anda ≥ 3:1'dir.
///
/// Süsleme olduğu için anlam ağacına bir şey eklemez; çocuğun anlamı aynen
/// geçer.
class CamZeminTextScrim extends StatelessWidget {
  /// Katmanı kurar.
  const CamZeminTextScrim({required this.child, this.padding, super.key});

  /// Katmanın üstündeki metin.
  final Widget child;

  /// Katman ile metin arası boşluk; `null` ise yatayda `spacing.m`, dikeyde
  /// `spacing.xs`.
  final EdgeInsetsGeometry? padding;

  /// Bağlamdaki palete göre katman rengi (saydam olabilir).
  static Color colorOf(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    // Yüksek kontrastta zemin ışıkları kapalı ve düz koyudur (7:1 zaten
    // sağlanır); koyu kapsül gereksiz ve "altlık kapalı" kuralına aykırıdır.
    if (!palette.isCam || iy.highContrast) return Colors.transparent;
    return IyCamZeminLook.of(
      palette == IyPalette.camDay ? Brightness.light : Brightness.dark,
    ).textScrim;
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.spacing;
    final content = Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: s.m, vertical: s.xs),
      child: child,
    );
    final color = colorOf(context);
    if (color.a == 0) return content;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: iy.radii.buttonRadius,
      ),
      child: content,
    );
  }
}
