import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../avatars/composed_avatar.dart';
import '../avatars/generated/index.g.dart';
import '../avatars/vector_art.dart';
import '../theme/iy_theme.dart';

/// [AvatarId] için ekran okuyucu adı.
String iyAvatarName(AppLocalizations l10n, AvatarId id) => switch (id) {
  AvatarId.dede => l10n.avatarDede,
  AvatarId.nine => l10n.avatarNine,
  AvatarId.erkekCocuk => l10n.avatarErkekCocuk,
  AvatarId.erkekKivircik => l10n.avatarErkekKivircik,
  AvatarId.erkekSakalli => l10n.avatarErkekSakalli,
  AvatarId.gencErkek => l10n.avatarGencErkek,
  AvatarId.gencKiz => l10n.avatarGencKiz,
  AvatarId.kadinBasortulu => l10n.avatarKadinBasortulu,
  AvatarId.kizBasortulu => l10n.avatarKizBasortulu,
  AvatarId.kizSacli => l10n.avatarKizSacli,
  AvatarId.amblemHatem => l10n.avatarAmblemHatem,
  AvatarId.amblemHilal => l10n.avatarAmblemHilal,
  AvatarId.amblemKandil => l10n.avatarAmblemKandil,
  AvatarId.amblemKitap => l10n.avatarAmblemKitap,
  AvatarId.amblemKubbe => l10n.avatarAmblemKubbe,
  AvatarId.amblemLale => l10n.avatarAmblemLale,
};

/// Yuvarlak, çerçeveli avatar.
///
/// [source] bir [BuiltInAvatar] ise üretilmiş çizici ([generatedAvatarArt]),
/// [ComposedAvatar] ise parçalardan çizen [IyComposedAvatar], [ImageAvatar] ise
/// `Image.memory` kullanılır. Görüntü çözülemezse çerçeve boş kalır, hata
/// fırlatılmaz. [semanticLabel] verilmezse avatar süs sayılır ve ekran
/// okuyucudan gizlenir.
class IyAvatar extends StatelessWidget {
  /// Avatar kurar.
  const IyAvatar({
    required this.source,
    this.size = 48,
    this.semanticLabel,
    this.borderColor,
    this.borderWidth,
    this.fillColor,
    this.shadows,
    super.key,
  });

  /// Avatarın kaynağı.
  final AvatarSource source;

  /// Çap (dp), çerçeve dahil.
  final double size;

  /// Ekran okuyucu etiketi; `null` ise gizlenir.
  final String? semanticLabel;

  /// Çerçeve rengi ve kalınlığı; verilmezse temanın avatar çerçevesi.
  final Color? borderColor;

  /// Çerçeve kalınlığı.
  final double? borderWidth;

  /// Çerçevenin içindeki zemin; verilmezse temanın avatar zemini.
  final Color? fillColor;

  /// Dış gölgeler (ör. kürsüde ışıma).
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final shell = IyTheme.of(context).shell;
    final border = borderWidth ?? shell.avatarBorderWidth;
    final Widget art = switch (source) {
      BuiltInAvatar(:final id) => CustomPaint(
        painter: VectorArtPainter(generatedAvatarArt[id.slug]!),
      ),
      // Parçalardan kurulmuş avatar; kırpma ve çerçeve yukarıdaki ortak
      // sarmalayıcıdadır (yerleşik avatarla aynı).
      ComposedAvatar(:final spec) => IyComposedAvatar(spec: spec),
      ImageAvatar(:final bytes) => Image.memory(
        bytes,
        // Büyük görüntüler (ör. üretilmiş avatar) yalnızca gösterilen boyutta
        // çözülür; bellekte tam çözünürlük tutulmaz.
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
        fit: BoxFit.cover,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stack) => const SizedBox.shrink(),
      ),
    };
    final frame = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fillColor ?? shell.avatarFill,
        border: border > 0
            ? Border.all(
                color: borderColor ?? shell.avatarBorder,
                width: border,
              )
            : null,
        boxShadow: shadows,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Padding(
          padding: EdgeInsets.all(border),
          child: ClipOval(child: art),
        ),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: frame);
    return Semantics(label: semanticLabel, image: true, child: frame);
  }
}
