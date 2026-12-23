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
    this.detail,
  });

  /// Görünen ad (takma ad; gerçek isim değil).
  final String name;

  /// Puan ya da süre metni (ör. "4.820").
  final String value;

  /// Avatar.
  final AvatarSource avatar;

  /// Değerin altındaki satır (ör. "9 doğru cevap üzerinden").
  final String? detail;
}

/// İlk üç sıranın kürsüsü: ortada birinci, solda ikinci, sağda üçüncü. Üçten
/// az kişi varsa boş yerler adsız kaide ve kesik çizgili halka olarak çizilir.
///
/// Oyun'da ad ve değer renkli kaidenin içinde, sıra avatarın köşesindeki
/// rozettedir; Cam'da sıra kaidededir.
///
/// Kürsü yalnızca Oyun ve Cam temalarındadır. Modern'de kürsü yoktur: ilk üç
/// sıra [IyLeaderRow] üzerindeki madalya rozetiyle belirtilir ve bu bileşen
/// yer kaplamaz ([IyPodium.shownIn]).
class IyPodium extends StatelessWidget {
  /// Kürsü kurar; [entries] sıra sırasıyla bir, iki ya da üç girdidir.
  const IyPodium({required this.entries, super.key});

  /// Sıraya göre girdiler (1, 2, 3).
  final List<IyPodiumEntry> entries;

  /// Palette kürsü çizilir mi (Modern'de çizilmez).
  static bool shownIn(IyPalette palette) => palette != IyPalette.modern;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.isNotEmpty && entries.length <= 3,
      'Kürsü bir ile üç arası girdi ister.',
    );
    final iy = IyTheme.of(context);
    if (!shownIn(iy.palette)) return const SizedBox.shrink();
    final shell = iy.shell;
    const order = [1, 0, 2];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 2 * iy.spacing.s) / 3;
        // Oyun: içerik kaidenin içindedir. Taşan en büyük fark bütün kaidelere
        // eklenir; 1 > 2 > 3 farkı her metin ölçeğinde korunur.
        var grow = 0.0;
        if (iy.palette == IyPalette.oyun) {
          for (final (i, entry) in entries.indexed) {
            grow = math.max(
              grow,
              _blockContent(context, entry, width) - _baseOf(shell, i + 1),
            );
          }
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < order.length; i++) ...[
              if (i > 0) SizedBox(width: iy.spacing.s),
              Expanded(
                child: _Column(
                  rank: order[i] + 1,
                  entry: order[i] < entries.length ? entries[order[i]] : null,
                  shell: shell,
                  grow: grow,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  /// Oyun kaidesinin içeriğinin yüksekliği.
  double _blockContent(
    BuildContext context,
    IyPodiumEntry entry,
    double width,
  ) {
    final iy = IyTheme.of(context);
    final shell = iy.shell;
    final styles = _oyunStyles(iy);
    double height(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        textAlign: TextAlign.center,
      )..layout(maxWidth: math.max(0, width - 2 * shell.podiumValuePadH));
      final result = painter.height;
      painter.dispose();
      return result;
    }

    final detail = entry.detail;
    return shell.podiumBasePadTop +
        height(entry.name, styles.name) +
        height(entry.value, styles.value) +
        (detail == null ? 0 : height(detail, styles.detail)) +
        shell.podiumBaseInset;
  }
}

double _baseOf(IyShellLook shell, int rank) => switch (rank) {
  1 => shell.podiumBase1,
  2 => shell.podiumBase2,
  _ => shell.podiumBase3,
};

({TextStyle name, TextStyle value, TextStyle detail}) _oyunStyles(IyTheme iy) {
  final shell = iy.shell;
  final color = iy.colors.text;
  return (
    name: iy.type.body.copyWith(
      color: color,
      fontSize: shell.podiumNameSize,
      fontWeight: FontWeight.values[shell.podiumNameWeight ~/ 100 - 1],
      height: 1.2,
    ),
    value: iy.type.display.copyWith(
      color: color,
      fontSize: shell.podiumValueSize,
      fontWeight: FontWeight.values[shell.podiumValueWeight ~/ 100 - 1],
      height: 1.15,
      letterSpacing: 0,
    ),
    detail: iy.type.caption.copyWith(color: color, height: 1.15),
  );
}

/// Kürsü kaidesinin anahtarı (testler).
Key iyPodiumBaseKey(int rank) => ValueKey('kursu-kaide-$rank');

class _Column extends StatelessWidget {
  const _Column({
    required this.rank,
    required this.entry,
    required this.shell,
    required this.grow,
  });

  final int rank;
  final IyPodiumEntry? entry;
  final IyShellLook shell;
  final double grow;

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
    final baseHeight = _baseOf(shell, rank);
    final ringSize = first ? shell.podiumFirstRing : shell.podiumRing;
    final glowBlur = first ? shell.podiumGlowBlurFirst : shell.podiumGlowBlur;
    final glowAlpha = first
        ? shell.podiumGlowAlphaFirst
        : shell.podiumGlowAlpha;

    final entry = this.entry;
    if (oyun) {
      return _oyunColumn(context, ringSize + 2 * shell.podiumRingBorder, face);
    }
    if (entry == null) return _emptyColumn(context, ringSize, edge);

    final ring = IyAvatar(
      source: entry.avatar,
      // Oyun halkası content-box'tır: çap = içerik + 2 × kenarlık (68 / 58).
      size: oyun ? ringSize + 2 * shell.podiumRingBorder : ringSize,
      borderWidth: shell.podiumRingBorder,
      // Cam gündüzde madalya kenarı koyu çerçeve rengidir (blok için);
      // halka madalya rengini yüz renginden alır (altın, gümüş, bronz).
      borderColor: oyun
          ? shell.avatarBorder
          : (palette == IyPalette.camDay ? face : edge),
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
      final scrim = IyComponents.textScrim(
        palette,
        highContrast: IyTheme.of(context).highContrast,
      );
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
          // Cam gündüz: açık blok açık zeminden ayrışmaz (≈1.29:1); koyu
          // madalya kenarı çerçeve olur (≥ 3:1, A6). Gece: yüz renginden.
          color: solid(
            palette == IyPalette.camDay
                ? edge
                : face.withValues(alpha: shell.podiumBorderAlpha),
          ),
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
      key: iyPodiumBaseKey(rank),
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
      label: l10n.leaderRowLabel(rank, entry.name, _spokenValue(entry)),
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
            if (entry.detail != null)
              Text(
                entry.detail!,
                textAlign: TextAlign.center,
                style: iy.type.caption.copyWith(color: c.text),
              ),
            SizedBox(height: shell.podiumGap),
            base,
          ],
        ),
      ),
    );
  }

  String _spokenValue(IyPodiumEntry entry) =>
      entry.detail == null ? entry.value : '${entry.value}, ${entry.detail}';

  Widget _dashedRing(Color color, double extent) => CustomPaint(
    size: Size.square(extent),
    painter: _DashedRing(color, shell.podiumRingBorder),
  );

  /// Cam: kesik çizgili halka ve soluk kaide.
  Widget _emptyColumn(BuildContext context, double extent, Color edge) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dashedRing(c.textMuted, extent),
          SizedBox(height: shell.podiumGap),
          Container(
            key: iyPodiumBaseKey(rank),
            width: double.infinity,
            height: _baseOf(shell, rank),
            decoration: BoxDecoration(
              color: c.surfaceSoft,
              borderRadius: _baseRadius(shell),
            ),
          ),
        ],
      ),
    );
  }

  /// Oyun: avatar ve sıra rozeti, altında ad ve değeri taşıyan renkli kaide.
  Widget _oyunColumn(BuildContext context, double extent, Color face) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final l10n = AppLocalizations.of(context);
    final styles = _oyunStyles(iy);
    final entry = this.entry;
    final edge = switch (rank) {
      1 => shell.medal1Edge,
      2 => shell.medal2Edge,
      _ => shell.medal3Edge,
    };
    final head = Stack(
      clipBehavior: Clip.none,
      children: [
        if (entry == null)
          _dashedRing(c.onBackground, extent)
        else
          IyAvatar(
            source: entry.avatar,
            size: extent,
            borderWidth: shell.podiumRingBorder,
            borderColor: shell.avatarBorder,
            fillColor: face,
            shadows: [shell.podiumRingShadow],
          ),
        PositionedDirectional(
          end: -iy.spacing.s,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.text,
              border: Border.all(color: shell.avatarBorder, width: 2),
            ),
            child: Padding(
              padding: EdgeInsets.all(iy.spacing.xs),
              child: Text(
                '$rank',
                style: iy.type.label.copyWith(
                  color: shell.avatarBorder,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    final block = ClipRRect(
      key: iyPodiumBaseKey(rank),
      borderRadius: _baseRadius(shell),
      child: ColoredBox(
        color: edge,
        child: Container(
          width: double.infinity,
          height: _baseOf(shell, rank) + grow - shell.podiumBaseInset,
          margin: EdgeInsets.only(bottom: shell.podiumBaseInset),
          padding: EdgeInsets.fromLTRB(
            shell.podiumValuePadH,
            shell.podiumBasePadTop,
            shell.podiumValuePadH,
            0,
          ),
          color: face,
          child: entry == null
              ? null
              : Column(
                  children: [
                    Text(
                      entry.name,
                      style: styles.name,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      entry.value,
                      style: styles.value,
                      textAlign: TextAlign.center,
                    ),
                    if (entry.detail != null)
                      Text(
                        entry.detail!,
                        style: styles.detail,
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
        ),
      ),
    );
    final column = ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          head,
          SizedBox(height: shell.podiumGap),
          block,
        ],
      ),
    );
    if (entry == null) return column;
    return Semantics(
      container: true,
      label: l10n.leaderRowLabel(rank, entry.name, _spokenValue(entry)),
      child: column,
    );
  }

  BorderRadius _baseRadius(IyShellLook shell) => BorderRadius.vertical(
    top: Radius.circular(shell.podiumBaseRadiusTop),
    bottom: Radius.circular(shell.podiumBaseRadiusBottom),
  );
}

class _DashedRing extends CustomPainter {
  const _DashedRing(this.color, this.width);

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    final rect = (Offset.zero & size).deflate(width / 2);
    const dashes = 16;
    const sweep = math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * 2 * sweep, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRing old) =>
      old.color != color || old.width != width;
}
