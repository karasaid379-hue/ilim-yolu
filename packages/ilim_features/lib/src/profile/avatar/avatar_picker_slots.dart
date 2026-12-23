/// Avatar seçicisinin yuvaları: "Elle oluştur" kartı (B6-C3) ve modül sekmesi
/// (B6-C4). Profil oluşturma ve düzenleme ekranları ortak kullanır.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/labels.dart';
import '../../module/avatar_tab_module.dart';
import '../../module/feature_modules_provider.dart';
import 'avatar_composer_screen.dart';

/// "Elle oluştur" kartının düğmesi.
const Key avatarComposeOpenKey = ValueKey('elle-olustur-ac');

/// "Kurduğun avatarı kullan" düğmesi.
const Key avatarComposeReuseKey = ValueKey('elle-olustur-kurulan');

/// Kayıtlı modüllerin ilk avatar sekmesi; modül yoksa `null`.
IyAvatarExtraTab? moduleAvatarTab(
  BuildContext context,
  WidgetRef ref,
  AvatarTabRequest request,
) {
  for (final module
      in ref.watch(featureModulesProvider).whereType<AvatarTabModule>()) {
    final tab = module.avatarTab(context, request);
    if (tab != null) return tab;
  }
  return null;
}

/// Kayıtlı modüllerin ilk sekme açıklaması
/// ([AvatarTabModule.avatarTabNote]); yoksa `null`.
String? moduleAvatarTabNote(
  BuildContext context,
  WidgetRef ref,
  AvatarTabRequest request,
) {
  for (final module
      in ref.watch(featureModulesProvider).whereType<AvatarTabModule>()) {
    final note = module.avatarTabNote(context, request);
    if (note != null) return note;
  }
  return null;
}

/// [IyAvatarPicker.composerBuilder] için "Elle oluştur" sekmesi.
///
/// [built] formun sakladığı son birleşik avatardır (kayıttaki ya da bu ekranda
/// kurulan); başka bir avatar seçiliyken de oluşturucu onunla açılır ve
/// [onReuse] ile geri seçilebilir.
Widget avatarComposerTab(
  BuildContext context,
  IyAvatarTabContext tab, {
  required AvatarSpec? built,
  required VoidCallback onReuse,
}) => _ComposerCard(tab: tab, built: built, onReuse: onReuse);

class _ComposerCard extends StatelessWidget {
  const _ComposerCard({
    required this.tab,
    required this.built,
    required this.onReuse,
  });

  final IyAvatarTabContext tab;
  final AvatarSpec? built;
  final VoidCallback onReuse;

  Future<void> _open(BuildContext context) async {
    final selected = tab.selected;
    final start =
        built ??
        switch (selected) {
          ComposedAvatar(:final spec) => spec,
          _ => null,
        };
    final composed = selected is ComposedAvatar;
    final spec = await showAvatarComposer(
      context,
      start: start,
      startSelected: composed,
    );
    if (spec == null) return;
    if (!composed && spec == start) {
      onReuse();
    } else {
      tab.onSelected(ComposedAvatar(spec));
    }
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final formal = isFormal(context);
    final composed = switch (tab.selected) {
      final ComposedAvatar avatar => avatar,
      _ => null,
    };
    final title = composed == null
        ? (formal
              ? l10n.avatarComposeCardTitleFormal
              : l10n.avatarComposeCardTitle)
        : (formal
              ? l10n.avatarComposeCardSelectedFormal
              : l10n.avatarComposeCardSelected);
    final body = composed == null
        ? (formal
              ? l10n.avatarComposeCardBodyFormal
              : l10n.avatarComposeCardBody)
        : l10n.avatarComposeCardSaveNote;

    return CustomPaint(
      painter: _DashedBorder(color: iy.colors.border, radius: iy.radii.tile),
      child: Padding(
        padding: EdgeInsets.all(iy.spacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.m,
          children: [
            if (composed != null)
              Center(
                child: IyAvatar(
                  source: composed,
                  size: IyComposerSizes.cardPreview,
                ),
              ),
            Column(
              spacing: iy.spacing.xxs,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: iy.type.label.copyWith(
                    color: iy.colors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: iy.type.caption.copyWith(color: iy.colors.textMuted),
                ),
              ],
            ),
            if (composed == null && built != null)
              IyButton(
                key: avatarComposeReuseKey,
                label: formal
                    ? l10n.avatarComposeReuseFormal
                    : l10n.avatarComposeReuse,
                variant: IyButtonVariant.secondary,
                onCard: true,
                onPressed: onReuse,
              ),
            IyButton(
              key: avatarComposeOpenKey,
              label: composed != null || built != null
                  ? l10n.avatarComposeCardEdit
                  : (formal
                        ? l10n.avatarComposeCardActionFormal
                        : l10n.avatarComposeCardAction),
              variant: IyButtonVariant.secondary,
              onCard: true,
              onPressed: () => _open(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kesikli, yuvarlak köşeli çerçeve.
class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  static const double _width = 2;
  static const double _dash = 7;
  static const double _gap = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(_width / 2),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        canvas.drawPath(metric.extractPath(at, at + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) =>
      old.color != color || old.radius != radius;
}
