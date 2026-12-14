import 'dart:math' as math;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_components.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_shell.dart';
import 'iy_avatar.dart';

/// Kürsüdeki bir kişi.
@immutable
class IyPodiumEntry {
  /// Kürsü girdisi.
  const IyPodiumEntry({
    required this.name,
    required this.value,
    required this.avatar,
  });

  /// Görünen ad (takma ad; gerçek isim değil).
  final String name;

  /// Puan ya da süre metni (ör. "4.820").
  final String value;

  /// Avatar.
  final AvatarSource avatar;
}

/// İlk üç sıranın kürsüsü: ortada birinci, solda ikinci, sağda üçüncü.
///
/// Kürsü yalnızca Oyun ve Cam temalarındadır. Modern'de kürsü yoktur: ilk üç
/// sıra [IyLeaderRow] üzerindeki madalya rozetiyle belirtilir ve bu bileşen
/// yer kaplamaz ([IyPodium.shownIn]).
class IyPodium extends StatelessWidget {
  /// Kürsü kurar; [entries] birinci, ikinci ve üçüncü sırayla tam üç girdidir.
  const IyPodium({required this.entries, super.key});

  /// Sıraya göre girdiler (1, 2, 3).
  final List<IyPodiumEntry> entries;

  /// Palette kürsü çizilir mi (Modern'de çizilmez).
  static bool shownIn(IyPalette palette) => palette != IyPalette.modern;

  @override
  Widget build(BuildContext context) {
    assert(entries.length == 3, 'Kürsü tam üç girdi ister.');
    final iy = IyTheme.of(context);
    if (!shownIn(iy.palette)) return const SizedBox.shrink();
    final shell = iy.shell;
    const order = [1, 0, 2];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < order.length; i++) ...[
          if (i > 0) SizedBox(width: iy.spacing.s),
          Expanded(
            child: _Column(
              rank: order[i] + 1,
              entry: entries[order[i]],
              shell: shell,
            ),
          ),
        ],
      ],
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({required this.rank, required this.entry, required this.shell});

  final int rank;
  final IyPodiumEntry entry;
  final IyShellLook shell;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final l10n = AppLocalizations.of(context);
    final palette = iy.palette;
    final oyun = palette == IyPalette.oyun;
    final first = rank == 1;
    final (face, edge) = switch (rank) {
      1 => (shell.medal1Face, shell.medal1Edge),
      2 => (shell.medal2Face, shell.medal2Edge),
      _ => (shell.medal3Face, shell.medal3Edge),
    };
    final baseHeight = switch (rank) {
      1 => shell.podiumBase1,
      2 => shell.podiumBase2,
      _ => shell.podiumBase3,
    };
    final ringSize = first ? shell.podiumFirstRing : shell.podiumRing;
    final glowBlur = first ? shell.podiumGlowBlurFirst : shell.podiumGlowBlur;
    final glowAlpha = first
        ? shell.podiumGlowAlphaFirst
        : shell.podiumGlowAlpha;

    final ring = IyAvatar(
      source: entry.avatar,
      // Oyun halkası content-box'tır: çap = içerik + 2 × kenarlık (68 / 58).
      size: oyun ? ringSize + 2 * shell.podiumRingBorder : ringSize,
      borderWidth: shell.podiumRingBorder,
      borderColor: oyun ? shell.avatarBorder : edge,
      fillColor: face.withValues(alpha: shell.podiumRingFillAlpha),
      shadows: oyun
          ? [shell.podiumRingShadow]
          : [
              BoxShadow(
                color: face.withValues(alpha: glowAlpha),
                blurRadius: glowBlur,
              ),
            ],
    );

    final nameStyle = iy.type.body.copyWith(
      color: oyun ? c.onBackground : c.text,
      fontSize: shell.podiumNameSize,
      fontWeight: FontWeight.values[shell.podiumNameWeight ~/ 100 - 1],
      height: oyun ? 1.15 : 1.2,
    );
    final valueStyle = (oyun ? iy.type.body : iy.type.display).copyWith(
      color: oyun ? c.text : c.gold,
      fontSize: shell.podiumValueSize,
      fontWeight: FontWeight.values[shell.podiumValueWeight ~/ 100 - 1],
      letterSpacing: 0,
    );

    final BoxDecoration baseDecoration;
    if (oyun) {
      baseDecoration = BoxDecoration(
        color: face,
        borderRadius: _baseRadius(shell),
      );
    } else {
      // Şeffaflığı azalt: Cam'da yarı saydam yüz, zemin rengi üstüne birleşir.
      final opaque =
          IyVisualSettings.of(context).reduceTransparency && palette.isCam;
      // Sıra numarası renkli camın üstündedir: Cam gecede renkli cam
      // yüzeylerdeki gibi metin katmanı bindirilir (tuval dolgusu korunur,
      // metin kontrastı 4.5:1'e çıkar).
      final scrim = IyComponents.textScrim(palette);
      Color solid(Color color) => opaque ? overlayColor(color, c.bgMid) : color;
      Color fill(double alpha) =>
          solid(Color.alphaBlend(scrim, face.withValues(alpha: alpha)));

      baseDecoration = BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fill(shell.podiumFillAlphaTop),
            fill(shell.podiumFillAlphaBottom),
          ],
        ),
        border: Border.all(
          color: solid(face.withValues(alpha: shell.podiumBorderAlpha)),
        ),
        borderRadius: _baseRadius(shell),
      );
    }
    final rankStyle = iy.type.display.copyWith(
      color: c.text,
      fontSize: shell.podiumRankSize,
      height: 1,
      letterSpacing: 0,
    );
    // Blok yüksekliği tuvaldeki sıralamayı (1 > 2 > 3) taşır; büyük metin
    // ölçeğinde sıra rakamı büyüdüğü kadar her blok aynı miktarda uzar, böylece
    // rakam kesilmez ve bloklar arasındaki fark korunur.
    final rankGrowth =
        MediaQuery.textScalerOf(context).scale(shell.podiumRankSize) -
        shell.podiumRankSize;
    final base = SizedBox(
      width: double.infinity,
      height: baseHeight + math.max(0, rankGrowth),
      child: ClipRRect(
        borderRadius: _baseRadius(shell),
        child: DecoratedBox(
          decoration: baseDecoration,
          child: Stack(
            children: [
              if (shell.podiumBaseInset > 0)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: shell.podiumBaseInset,
                  child: ColoredBox(color: edge),
                ),
              if (shell.podiumHighlight.a > 0)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 1,
                  child: ColoredBox(color: shell.podiumHighlight),
                ),
              Padding(
                padding: EdgeInsets.only(top: shell.podiumBasePadTop),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Text('$rank', style: rankStyle),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      label: l10n.leaderRowLabel(rank, entry.name, entry.value),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ring,
            SizedBox(height: shell.podiumGap),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: shell.podiumNameMinHeight),
              child: Center(
                child: Text(
                  entry.name,
                  style: nameStyle,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            SizedBox(height: shell.podiumGap),
            DecoratedBox(
              decoration: BoxDecoration(
                color: shell.podiumValuePill,
                borderRadius: iy.radii.chipRadius,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: shell.podiumValuePadH,
                  vertical: shell.podiumValuePadV,
                ),
                child: Text(entry.value, style: valueStyle),
              ),
            ),
            SizedBox(height: shell.podiumGap),
            base,
          ],
        ),
      ),
    );
  }

  BorderRadius _baseRadius(IyShellLook shell) => BorderRadius.vertical(
    top: Radius.circular(shell.podiumBaseRadiusTop),
    bottom: Radius.circular(shell.podiumBaseRadiusBottom),
  );
}
