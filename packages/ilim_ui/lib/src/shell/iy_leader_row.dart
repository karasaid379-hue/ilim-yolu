import 'dart:math' as math;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import 'iy_avatar.dart';
import 'iy_box.dart';

FontWeight _w(double v) => FontWeight.values[v.round() ~/ 100 - 1];

/// Sıralama listesinin bir satırı: sıra, avatar, ad, ikinci satır ve değer.
///
/// [isMe] kullanıcının kendi satırıdır: Oyun'da sarı 3B şerit, Cam'da renkli
/// cam, Modern'de vurgu çerçeveli kutu; ad sonuna "(sen)" ("(siz)" Modern'de)
/// eklenir. Modern'de ilk üç sıra madalya rozetiyle gösterilir. Satırın
/// çevresindeki kartı ([IySurface]) çağıran kurar; [showDivider] satır altı
/// çizgisini açar.
class IyLeaderRow extends StatelessWidget {
  /// Satır kurar.
  const IyLeaderRow({
    required this.rank,
    required this.name,
    required this.value,
    required this.avatar,
    this.detail,
    this.isMe = false,
    this.showDivider = true,
    super.key,
  });

  /// Sıra (1'den başlar).
  final int rank;

  /// Takma ad (gerçek isim değil).
  final String name;

  /// Puan ya da süre metni.
  final String value;

  /// İkinci satır (ör. "Filiz · 52 tur").
  final String? detail;

  /// Avatar.
  final AvatarSource avatar;

  /// Kullanıcının kendi satırı mı.
  final bool isMe;

  /// Satır altı çizgisi (listenin son satırında kapatın).
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    final c = iy.colors;
    final l10n = AppLocalizations.of(context);
    final palette = iy.palette;
    final modern = palette == IyPalette.modern;

    final shownName = isMe
        ? '$name ${modern ? l10n.leaderMeSuffixFormal : l10n.leaderMeSuffix}'
        : name;
    final rankText = isMe ? l10n.leaderMeRank(rank) : '$rank';
    final numberFont = modern ? iy.type.body : iy.type.display;

    final medal = modern && !isMe && rank <= 3
        ? switch (rank) {
            1 => s.medal1Face,
            2 => s.medal2Face,
            _ => s.medal3Face,
          }
        : null;

    final rankStyle = numberFont.copyWith(
      color: isMe
          ? s.meRankText
          : (medal != null
                ? c.text
                : (palette == IyPalette.camNight
                      ? IyDetail.leaderRankCam
                      : c.textMuted)),
      fontSize: isMe ? s.meRankSize : s.rowRankSize,
      fontWeight: _w(s.rowRankWeight),
      height: 1,
      // Tuvalde harf aralığı tanımlı değil (Cam display -1 miras alınmaz).
      letterSpacing: 0,
    );
    final Widget rankWidget = modern && !isMe
        ? DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: medal),
            child: SizedBox.square(
              dimension: s.rowRankBadge,
              child: Center(child: Text(rankText, style: rankStyle)),
            ),
          )
        : (isMe
              ? ConstrainedBox(
                  constraints: BoxConstraints(minWidth: s.meRankMinWidth),
                  child: Text(rankText, style: rankStyle, softWrap: false),
                )
              : SizedBox(
                  width: s.rowRankWidth,
                  child: Text(rankText, style: rankStyle),
                ));

    final nameStyle = iy.type.body.copyWith(
      color: c.text,
      fontSize: s.rowNameSize,
      fontWeight: _w(isMe ? s.meNameWeight : s.rowNameWeight),
      height: 1.2,
    );
    final subStyle = iy.type.body.copyWith(
      color: isMe ? s.meSubText : c.textMuted,
      fontSize: s.rowSubSize,
      fontWeight: _w(isMe && palette == IyPalette.oyun ? 800 : s.rowSubWeight),
      height: 1.2,
    );
    final valueStyle = numberFont.copyWith(
      color: c.text,
      fontSize: isMe ? s.meValueSize : s.rowValueSize,
      fontWeight: _w(s.rowValueWeight),
      letterSpacing: 0,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final avatarSize = isMe
        ? (palette == IyPalette.oyun
              ? IyDetail.leaderMeAvatarSizeOyun
              : IyDetail.leaderMeAvatarSize)
        : s.rowAvatarSize;
    final valueText = Text(value, style: valueStyle);

    // Büyük metin ölçeğinde ad sütunu, adın en uzun sözcüğünü tutamayacak kadar
    // daralırsa (sözcük ortasından bölünürdü) değer adın altına iner; ad
    // sütunu satırın kalan genişliğinin tamamını alır.
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final scaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);
        double width(String text, TextStyle style) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final w = painter.width;
          painter.dispose();
          return w;
        }

        double longestWord(String text, TextStyle style) => text
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .fold(0, (m, w) => math.max(m, width(w, style)));

        final rankWidth = modern && !isMe
            ? s.rowRankBadge
            : (isMe
                  ? math.max(s.meRankMinWidth, width(rankText, rankStyle))
                  : s.rowRankWidth);
        final nameRoom =
            constraints.maxWidth -
            rankWidth -
            avatarSize -
            3 * s.rowGap -
            width(value, valueStyle);
        final wordNeed = math.max(
          longestWord(shownName, nameStyle),
          detail == null ? 0.0 : longestWord(detail!, subStyle),
        );
        final stacked = constraints.hasBoundedWidth && wordNeed > nameRoom;

        return Row(
          children: [
            rankWidget,
            SizedBox(width: s.rowGap),
            IyAvatar(
              source: avatar,
              size: avatarSize,
              borderColor: isMe && modern
                  ? IyDetail.leaderMeAvatarBorderModern
                  : null,
            ),
            SizedBox(width: s.rowGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(shownName, style: nameStyle),
                  if (detail != null) Text(detail!, style: subStyle),
                  if (stacked) valueText,
                ],
              ),
            ),
            if (!stacked) ...[SizedBox(width: s.rowGap), valueText],
          ],
        );
      },
    );

    final label = l10n.leaderRowLabel(
      rank,
      shownName,
      detail == null ? value : '$value, $detail',
    );

    if (isMe) {
      return Semantics(
        container: true,
        label: label,
        child: ExcludeSemantics(
          child: IyBox(
            look: s.meBox,
            // Dikey pay: metin büyüyüp en küçük yüksekliği aşınca satır metinle
            // birlikte uzar ve metin kenara yaslanmaz. Kutunun en küçük
            // yüksekliği pay dahil meMinHeight kalır (IyBox payı dışa ekler).
            minHeight: s.meMinHeight - 2 * iy.spacing.xs,
            padding: EdgeInsets.symmetric(
              horizontal: s.mePadH,
              vertical: iy.spacing.xs,
            ),
            alignment: Alignment.center,
            child: content,
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: showDivider
                ? Border(
                    bottom: BorderSide(
                      color: s.rowDivider,
                      width: s.rowDividerWidth,
                    ),
                  )
                : null,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: s.rowMinHeight),
            child: Align(
              alignment: Alignment.center,
              // Dikey pay: metin büyüyüp en küçük yüksekliği aşınca ayırıcı
              // çizgilere yaslanmaz.
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: iy.spacing.xs),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
