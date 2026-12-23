import 'dart:math' as math;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_surface.dart';
import '../foundation/iy_visual_settings.dart';
import '../score/iy_score_bar.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_motion.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_result.dart';
import 'iy_star_row.dart';

/// Sonuç ekranının gövdesi: büyük toplam, puan barı, döküm ve altında gelen
/// bölümler, temanın düzeniyle. Puan sırayla açılır: brüt sayım, ceza, seri
/// bonusu damlası, toplam.
///
/// - Cam: yıldızlar, hale içinde büyük toplam, yan yana döküm.
/// - Oyun: ışınlı altın madalyon ve yıldız yayı; döküm, istatistik ve diğer
///   bölümler tek beyaz kartta.
/// - Modern: büyük serif toplam, satır satır döküm.
///
/// Hesap yapmaz: bütün değerler [breakdown] ve [ScoreReveal]'den gelir.
/// "Hareketi azalt" açıkken değerler ilk karede son hâlindedir. Ekran
/// okuyucu her zaman son değerleri okur.
class IyResultSummary extends StatefulWidget {
  /// Gövde.
  const IyResultSummary({
    required this.breakdown,
    required this.capacity,
    required this.headline,
    required this.stats,
    this.kicker,
    this.sections = const [],
    this.leadSections = 1,
    this.animate = true,
    super.key,
  });

  /// Puan satırları.
  final ScoreBreakdown breakdown;

  /// Bar kapasitesi.
  final int capacity;

  /// "10 sorudan 8 doğru"; ekranda yazılmaz, yalnız ekran okuyucu toplamla
  /// birlikte okur.
  final String headline;

  /// İstatistik şeridi.
  final Widget stats;

  /// Toplamın üstündeki küçük satır (Modern'de tur kurulumu).
  final String? kicker;

  /// Dökümün altındaki bölümler, sırayla. Cam ve Modern'de istatistik şeridi
  /// ilk bölümden sonra gelir.
  final List<Widget> sections;

  /// Cam ve Modern'de istatistik şeridinden önce gelen bölüm sayısı.
  final int leadSections;

  /// Açılış (sayım, ceza, damla) oynar mı; değilse son durum anında çizilir.
  final bool animate;

  /// Açılışın toplam süresi (sayım, ceza, damla); arkasından gelen genel
  /// puana aktarım bundan sonra başlar.
  static Duration revealDuration(IyMotion motion) =>
      motion.countUp +
      motion.pop +
      motion.bonusDropFall +
      motion.bonusDropSplash;

  @override
  State<IyResultSummary> createState() => _IyResultSummaryState();
}

class _IyResultSummaryState extends State<IyResultSummary>
    with SingleTickerProviderStateMixin {
  late final AnimationController _count = AnimationController(vsync: this);
  bool _started = false;
  bool _landed = false;
  bool _dropping = false;

  /// Sayaç denetleyicisinde brüt sayımın bittiği nokta (kalanı ceza).
  double _grossEnd = 1;

  @override
  void initState() {
    super.initState();
    _count.addStatusListener((status) {
      if (status == AnimationStatus.completed) _startDrop();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animate || IyVisualSettings.of(context).reduceMotion) {
      _started = true;
      _landed = true;
      _dropping = false;
      _count.value = 1;
      return;
    }
    if (_started) return;
    _started = true;
    final motion = IyTheme.of(context).motion;
    final penalty = widget.breakdown.penalty > 0 ? motion.pop : Duration.zero;
    final total = motion.countUp + penalty;
    _grossEnd = motion.countUp.inMicroseconds / total.inMicroseconds;
    _count
      ..duration = total
      ..forward();
  }

  void _startDrop() {
    if (_landed || !mounted) return;
    setState(() {
      if (widget.breakdown.bonus > 0) {
        _dropping = true;
      } else {
        _landed = true;
      }
    });
  }

  void _onDropLanded() {
    if (!mounted) return;
    setState(() {
      _landed = true;
      _dropping = false;
    });
  }

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _count,
    builder: (context, _) => _content(context),
  );

  Widget _content(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final b = widget.breakdown;
    final t = _count.value;
    final reveal = ScoreReveal.at(
      b,
      gross: t / _grossEnd,
      penalty: t >= 1 ? 1 : (t - _grossEnd) / (1 - _grossEnd),
      bonusLanded: _landed,
    );
    final geometry = ScoreBarGeometry(
      rawScore: reveal.raw,
      streakBonus: reveal.bonus,
      capacity: widget.capacity,
    );
    final spoken = b.overflowed
        ? l10n.scoreValueOverflowing(b.total)
        : l10n.scoreValue(b.total);
    final stars = IyStarRow(
      lit: geometry.stars,
      label: l10n.roundStarsLabel(geometry.stars),
      large: true,
    );
    final total = l10n.scoreValue(geometry.total);
    final bar = Semantics(
      container: true,
      label: l10n.scoreLabel,
      value: spoken,
      child: ExcludeSemantics(
        child: IyScoreBar(
          rawScore: reveal.raw,
          streakBonus: reveal.bonus,
          capacity: widget.capacity,
          pendingDrop: _dropping ? b.bonus : null,
          onDropLanded: _onDropLanded,
          showHeader: false,
        ),
      ),
    );
    final overflow = geometry.isOverflowing
        ? Center(
            child: Semantics(
              liveRegion: true,
              child: IyOverflowTag(text: l10n.resultOverflow),
            ),
          )
        : null;

    // Toplam: ekran okuyucu son değeri etiketiyle birlikte okur.
    Widget hero(Widget visual) => Semantics(
      container: true,
      label: '${l10n.resultTotal}: $spoken. ${widget.headline}',
      child: ExcludeSemantics(child: visual),
    );

    final children = switch (iy.palette) {
      IyPalette.camNight || IyPalette.camDay => [
        _CamHero(
          stars: stars,
          total: hero(_camTotal(context, total, overflowed: b.overflowed)),
        ),
        bar,
        ?overflow,
        IySurface(
          kind: IySurfaceKind.soft,
          radius: BorderRadius.circular(iy.radii.tile),
          padding: EdgeInsets.symmetric(
            horizontal: iy.spacing.m,
            vertical: iy.spacing.m,
          ),
          child: _breakdownRow(context, reveal, signedPenalty: false),
        ),
        ...widget.sections.take(widget.leadSections),
        widget.stats,
        ...widget.sections.skip(widget.leadSections),
      ],
      IyPalette.oyun => [
        _OyunHero(stars: stars, total: hero(_oyunTotal(context, total))),
        bar,
        ?overflow,
        IySurface(
          padding: EdgeInsets.symmetric(
            horizontal: iy.spacing.l,
            vertical: iy.spacing.s,
          ),
          child: _divided(context, [
            _breakdownRow(context, reveal, signedPenalty: true),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: iy.spacing.xs,
              children: [widget.stats],
            ),
            ...widget.sections,
          ]),
        ),
      ],
      IyPalette.modern => [
        _modernHero(context, total, overflowing: overflow != null),
        bar,
        _breakdownList(context, reveal, total),
        ...widget.sections.take(widget.leadSections),
        widget.stats,
        ...widget.sections.skip(widget.leadSections),
      ],
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.palette.isCam ? iy.spacing.l : iy.spacing.m,
      children: children,
    );
  }

  Widget _divided(BuildContext context, List<Widget> parts) {
    final iy = IyTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, part) in parts.indexed) ...[
          if (i > 0)
            Divider(height: 2, thickness: 2, color: iy.colors.surfaceSoft),
          Padding(
            padding: EdgeInsets.symmetric(vertical: iy.spacing.s),
            child: part,
          ),
        ],
      ],
    );
  }

  Widget _camTotal(
    BuildContext context,
    String total, {
    required bool overflowed,
  }) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            total,
            style: iy.type.display.copyWith(
              fontSize: IyDetail.resultHeroSizeCam,
              height: 1.06,
              color: overflowed ? IyResultLook.of(iy.palette).bonusInk : c.text,
              shadows: [
                Shadow(
                  color: (overflowed ? c.gold : c.accentStrong).withValues(
                    alpha: 0.45,
                  ),
                  blurRadius: iy.spacing.xxl,
                ),
              ],
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _oyunTotal(BuildContext context, String total) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          total,
          style: iy.type.display.copyWith(
            fontSize: IyDetail.resultHeroSizeOyun,
            height: 1,
            color: c.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _modernHero(
    BuildContext context,
    String total, {
    required bool overflowing,
  }) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final kicker = widget.kicker;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: iy.spacing.xs,
      children: [
        if (kicker != null)
          Text(
            trUpper(kicker),
            textAlign: TextAlign.center,
            semanticsLabel: kicker.replaceAll(' · ', ', '),
            style: iy.type.caption.copyWith(
              color: c.accent,
              fontWeight: FontWeight.w800,
              letterSpacing: IyDetail.screenSubtitleTrackingModern,
              height: 1.4,
            ),
          ),
        // Ekran okuyucu toplamı dökümün "Toplam" satırından okur.
        ExcludeSemantics(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              total,
              style: iy.type.display.copyWith(
                fontSize: IyDetail.resultHeroSizeModern,
                height: 1,
                color: c.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: iy.spacing.s,
          children: [
            Text(
              l10n.roundEndPointsUnit,
              style: iy.type.label.copyWith(color: c.textMuted),
            ),
            if (overflowing)
              Semantics(
                liveRegion: true,
                child: IyOverflowTag(text: l10n.resultOverflow),
              ),
          ],
        ),
      ],
    );
  }

  /// Cam ve Oyun: "brüt − ceza + bonus", yan yana sütunlar.
  Widget _breakdownRow(
    BuildContext context,
    ScoreReveal reveal, {
    required bool signedPenalty,
  }) {
    // Büyük metinde sütunlar satırlara döner.
    if (MediaQuery.textScalerOf(context).scale(1) >
        IyDetail.breakdownRowMaxScale) {
      return _breakdownList(context, reveal, null);
    }
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final look = IyResultLook.of(iy.palette);
    final b = widget.breakdown;

    Widget column(String value, String label, String spoken, Color? ink) =>
        Expanded(
          child: Semantics(
            container: true,
            label: '$label: $spoken',
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: iy.type.title.copyWith(
                        fontSize: IyDetail.breakdownValueSize,
                        height: 1.2,
                        color: ink ?? c.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: iy.type.caption.copyWith(
                      fontSize: IyDetail.breakdownLabelSize,
                      height: 1.2,
                      color: ink ?? c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    Widget sign(String value) => ExcludeSemantics(
      child: Text(
        value,
        style: iy.type.title.copyWith(
          fontSize: IyDetail.breakdownValueSize,
          height: 1.2,
          color: c.textMuted,
        ),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: iy.spacing.xs,
      children: [
        column(
          l10n.scoreValue(reveal.gross),
          l10n.resultCorrectPoints,
          l10n.scoreValue(b.gross),
          null,
        ),
        // Eksi puan açık olsa da ceza yoksa sütun yazılmaz.
        if (b.showPenalty && b.penalty > 0) ...[
          if (!signedPenalty) sign('−'),
          column(
            signedPenalty
                ? l10n.resultPenaltyValue(reveal.penalty)
                : l10n.scoreValue(reveal.penalty),
            l10n.resultPenalty,
            l10n.resultPenaltyValue(b.penalty),
            look.wrongInk,
          ),
        ],
        sign('+'),
        column(
          l10n.scoreValue(reveal.bonus),
          l10n.resultStreakBonus,
          l10n.resultPointsValue(b.bonus),
          iy.palette.isCam ? look.bonusInk : null,
        ),
      ],
    );
  }

  /// Satır satır döküm (Modern; büyük metinde bütün temalar). [total]
  /// verilirse toplam satırı da yazılır.
  Widget _breakdownList(
    BuildContext context,
    ScoreReveal reveal,
    String? total,
  ) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final look = IyResultLook.of(iy.palette);
    final b = widget.breakdown;
    final style = iy.type.body.copyWith(
      fontSize: IyDetail.resultLineSize,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: c.text,
    );

    Widget line(String label, String shown, String spoken, {Color? ink}) =>
        Semantics(
          container: true,
          label: '$label: $spoken',
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: IyDetail.resultLineHeight,
              ),
              child: Row(
                spacing: iy.spacing.s,
                children: [
                  Expanded(
                    child: Text(label, style: style.copyWith(color: ink)),
                  ),
                  Text(shown, style: style.copyWith(color: ink)),
                ],
              ),
            ),
          ),
        );

    final rows = [
      line(
        l10n.resultCorrectPoints,
        l10n.scoreValue(reveal.gross),
        l10n.scoreValue(b.gross),
      ),
      if (b.showPenalty && b.penalty > 0)
        line(
          l10n.resultPenalty,
          l10n.resultPenaltyValue(reveal.penalty),
          l10n.resultPenaltyValue(b.penalty),
          ink: look.wrongInk,
        ),
      line(
        l10n.resultStreakBonus,
        l10n.resultPointsValue(reveal.bonus),
        l10n.resultPointsValue(b.bonus),
        ink: look.bonusInk,
      ),
      if (total != null)
        line(l10n.resultTotal, total, l10n.scoreValue(b.total)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) Divider(height: 1, color: c.border),
          row,
        ],
      ],
    );
  }
}

/// Cam: yıldızlar, toplam ve başlık, okunurluk halesi üstünde.
class _CamHero extends StatelessWidget {
  const _CamHero({required this.stars, required this.total});

  final Widget stars, total;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final halo = iy.colors.bgBottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: 0.75,
          colors: [
            halo.withValues(alpha: IyDetail.heroHaloAlpha),
            halo.withValues(alpha: 0),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: iy.spacing.xs,
        children: [stars, total],
      ),
    );
  }
}

/// Oyun: ışın demeti, altın madalyon içinde toplam ve üstünde yıldız yayı.
class _OyunHero extends StatelessWidget {
  const _OyunHero({required this.stars, required this.total});

  final Widget stars, total;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    final medal = IyResultLook.of(IyPalette.camNight).medal;
    return SizedBox(
      height: IyDetail.heroAreaHeight,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -IyDetail.heroRaysSize / 7,
            child: IgnorePointer(
              child: CustomPaint(
                size: const Size.square(IyDetail.heroRaysSize),
                painter: _RaysPainter(
                  c.onBackground.withValues(alpha: IyDetail.heroRaysAlpha),
                ),
              ),
            ),
          ),
          Positioned(
            top: IyDetail.heroAreaHeight - IyDetail.heroDiscSize - iy.spacing.s,
            child: Container(
              width: IyDetail.heroDiscSize,
              height: IyDetail.heroDiscSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: medal.rim,
                ),
                border: Border.all(color: c.text, width: 3),
              ),
              child: Container(
                width: IyDetail.heroInnerSize,
                height: IyDetail.heroInnerSize,
                padding: EdgeInsets.fromLTRB(
                  iy.spacing.m,
                  iy.spacing.xl,
                  iy.spacing.m,
                  iy.spacing.m,
                ),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surface,
                ),
                child: FittedBox(fit: BoxFit.scaleDown, child: total),
              ),
            ),
          ),
          stars,
        ],
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final reach = size.shortestSide / 2;
    final paint = Paint()..color = color;
    const half = math.pi / 34;
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      canvas.drawPath(
        Path()..addPolygon([
          center,
          center + Offset.fromDirection(angle - half, reach),
          center + Offset.fromDirection(angle + half, reach),
        ], true),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.color != color;
}
