import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_button.dart';
import '../foundation/iy_glyph.dart';
import '../foundation/iy_scroll_boundary.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_result.dart';
import 'iy_result_summary.dart';
import 'iy_screen_title.dart';

/// Başlık, kayan içerik ve altta duran eylemler.
///
/// Büyük metinde ya da kısa ekranda eylemler de kayan içeriğin sonuna geçer:
/// sabit alan içeriği boğmaz ve hiçbir şey taşmaz.
class IyPinnedActions extends StatelessWidget {
  /// Düzen. [sheet] ise içerik ve eylemler alta yaslı, üst köşesi yuvarlak
  /// yüzey üstündedir; [topRule] içeriğin üstüne koyu çizgi çeker.
  const IyPinnedActions({
    required this.header,
    required this.children,
    this.actions,
    this.sheet = false,
    this.topRule = false,
    this.lazySpacing,
    super.key,
  });

  /// Sabit başlık.
  final Widget header;

  /// Kayan içerik.
  final List<Widget> children;

  /// Eylemler.
  final Widget? actions;

  /// Yaprak görünümü.
  final bool sheet;

  /// Üst çizgi.
  final bool topRule;

  /// Verilirse [children] tembel listedir (yalnızca görünenler kurulur) ve
  /// araları bu kadardır; uzayabilen içerik içindir. Verilmezse hepsi
  /// baştan kurulur ve araları sayfa boşluğudur.
  final double? lazySpacing;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final gutter = iy.spacing.xl;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final gap = iy.spacing.m;
    // Çizgili kipte kenar boşluğu çizginin dışındadır; iki kez verilmez.
    final inset = topRule ? 0.0 : gutter;
    return LayoutBuilder(
      builder: (context, constraints) {
        final pinned =
            actions != null &&
            scale <= IyDetail.pinnedActionsMaxScale &&
            constraints.maxHeight >= IyDetail.pinnedActionsMinHeight;
        final lazy = lazySpacing;
        Widget body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: lazy != null
                  ? CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(inset, 0, inset, gap),
                          sliver: SliverList.builder(
                            // Kalıcı sınır yerine yalnız kaydırırken: [IyScrollBoundary].
                            addRepaintBoundaries: false,
                            itemCount:
                                children.length +
                                (!pinned && actions != null ? 1 : 0),
                            itemBuilder: (context, i) => i == children.length
                                ? Padding(
                                    padding: EdgeInsets.only(top: gap),
                                    child: actions,
                                  )
                                : Padding(
                                    padding: EdgeInsets.only(
                                      top: i == 0 ? 0 : lazy,
                                    ),
                                    child: IyScrollBoundary(child: children[i]),
                                  ),
                          ),
                        ),
                      ],
                    )
                  : SingleChildScrollView(
                      child: IyScrollBoundary(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(inset, 0, inset, gap),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: gap,
                            children: [...children, if (!pinned) ?actions],
                          ),
                        ),
                      ),
                    ),
            ),
            if (pinned)
              Padding(
                padding: EdgeInsets.fromLTRB(inset, gap, inset, gap),
                child: actions,
              ),
          ],
        );
        if (topRule) {
          body = Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: iy.colors.text, width: 1.5),
                ),
              ),
              child: body,
            ),
          );
        }
        if (sheet) {
          body = DecoratedBox(
            decoration: BoxDecoration(
              color: iy.colors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(IyDetail.reviewSheetRadius),
              ),
            ),
            child: body,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, gap, gutter, gap),
              child: header,
            ),
            Expanded(child: body),
          ],
        );
      },
    );
  }
}

/// Sonuç ekranının düzeni: temaya göre başlık, puan gövdesi ve bölümler.
/// Modern: genel puan, istatistik, rozet, süre grafiği; tur kurulumu toplamın
/// üstündedir. Cam: genel puan, istatistik, rozet; kurulum başlığın altında.
/// Oyun: istatistik, genel puan, rozet; kurulum yazılmaz. Süre grafiği yalnız
/// Modern'dedir.
class IyResultLayout extends StatelessWidget {
  /// Düzen.
  const IyResultLayout({
    required this.title,
    required this.setup,
    required this.close,
    required this.breakdown,
    required this.capacity,
    required this.headline,
    required this.stats,
    required this.ranking,
    required this.actions,
    this.badges = const [],
    this.hadith,
    this.chart,
    this.scoreList,
    this.animate = true,
    super.key,
  });

  /// Başlık.
  final String title;

  /// "Karışık · Orta · 10 soru".
  final String setup;

  /// Kapatma düğmesi.
  final Widget close;

  /// Puan satırları.
  final ScoreBreakdown breakdown;

  /// Bar kapasitesi.
  final int capacity;

  /// "10 sorudan 8 doğru".
  final String headline;

  /// İstatistik şeridi.
  final Widget stats;

  /// Genel puan kartı ya da "Sıralamaya girmez"; eski turda kart yoktur.
  final Widget? ranking;

  /// Yeni rozetler.
  final List<Widget> badges;

  /// Hadis künyeleri.
  final Widget? hadith;

  /// Süre grafiği.
  final Widget? chart;

  /// "Soru soru puan" bölümü; hadis künyesinin üstünde, dört temada.
  final Widget? scoreList;

  /// Eylemler.
  final Widget actions;

  /// Açılış animasyonu oynar mı.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final palette = IyTheme.of(context).palette;
    final modern = palette == IyPalette.modern;
    return IyPinnedActions(
      header: IyScreenTitle(
        title: title,
        subtitle: palette.isCam ? setup : null,
        prominent: true,
        trailing: close,
      ),
      actions: actions,
      children: [
        IyResultSummary(
          breakdown: breakdown,
          capacity: capacity,
          headline: headline,
          stats: stats,
          kicker: modern ? setup : null,
          animate: animate,
          leadSections: ranking == null ? 0 : 1,
          sections: [
            ?ranking,
            ...badges,
            if (modern) ?chart,
            ?scoreList,
            ?hadith,
          ],
        ),
      ],
    );
  }
}

/// Sonuç ekranının düğmeleri: birincil eylem ve altında iki ikincil eylem.
/// Büyük metinde ikincil düğmeler alt alta dizilir. Modern'de ikinciller
/// çizgiyle ayrılmış bağlantılardır.
class IyResultActions extends StatelessWidget {
  /// Düğmeler. [primaryLabel] ve [reviewLabel] yoksa o düğme gösterilmez;
  /// inceleme yoksa Oyun'da yerine [noReviewNote] yazılır.
  const IyResultActions({
    required this.leaderboardLabel,
    required this.onLeaderboard,
    this.primaryLabel,
    this.onPrimary,
    this.reviewLabel,
    this.onReview,
    this.noReviewNote,
    super.key,
  });

  /// Birincil düğme ("Tekrar oyna").
  final String? primaryLabel;

  /// Birincil eylem.
  final VoidCallback? onPrimary;

  /// "Yanlışları incele".
  final String? reviewLabel;

  /// İnceleme eylemi.
  final VoidCallback? onReview;

  /// "Bu yarışmada yanlışın yok."
  final String? noReviewNote;

  /// "Sıralamaya bak".
  final String leaderboardLabel;

  /// Sıralama eylemi.
  final VoidCallback onLeaderboard;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final modern = palette == IyPalette.modern;
    final gap = iy.spacing.m;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >
        IyDetail.pinnedActionsMaxScale;
    final review = reviewLabel;
    final note = noReviewNote;
    final secondary = [
      if (review != null)
        IyButton(
          label: review,
          onPressed: onReview,
          variant: modern ? IyButtonVariant.text : IyButtonVariant.secondary,
        )
      else if (note != null && palette == IyPalette.oyun)
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.surfaceSoft,
            borderRadius: BorderRadius.circular(iy.radii.button),
          ),
          child: Padding(
            padding: EdgeInsets.all(iy.spacing.s),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: iy.spacing.s,
              children: [
                IyGlyphIcon(
                  IyGlyph.check,
                  size: IyDetail.resultIconSize,
                  color: IyResultLook.of(palette).correctDot.fill,
                  strokeWidth: 3.6,
                ),
                Flexible(
                  child: Text(
                    note,
                    style: iy.type.label.copyWith(color: c.text, height: 1.2),
                  ),
                ),
              ],
            ),
          ),
        ),
      IyButton(
        label: leaderboardLabel,
        onPressed: onLeaderboard,
        variant: modern ? IyButtonVariant.text : IyButtonVariant.accent,
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: modern ? iy.spacing.xs : gap,
      children: [
        if (primaryLabel != null)
          IyButton(
            label: primaryLabel!,
            onPressed: onPrimary,
            size: IyButtonSize.medium,
            leading: palette.isCam
                ? IyGlyphIcon(
                    IyGlyph.refresh,
                    size: IyDetail.resultIconSize,
                    color: c.text,
                    strokeWidth: 2.2,
                  )
                : null,
          ),
        if (stacked)
          ...secondary
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: modern ? 0 : gap,
              children: [
                for (final (i, button) in secondary.indexed) ...[
                  if (modern && i > 0)
                    VerticalDivider(width: 1, color: c.border),
                  Expanded(child: button),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
