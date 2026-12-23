import 'dart:math' as math;

import 'package:ilim_core/ilim_core.dart' show trUpper;
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_arabic.dart';
import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_depth.dart';
import 'iy_pressable.dart';
import 'iy_surface.dart';

/// Soru kartı (tuval `*-Soru.dc.html`): konu ve zorluk etiketi, soru metni
/// ve isteğe bağlı "Soruyu sesli oku" düğmesi.
///
/// - Oyun: beyaz 3B kart, iki ayrı hap (konu turkuaz, zorluk sarı).
/// - Cam: cam kart (Yüksek kalitede `IyGlassBackdrop.questionCard`), tek
///   soluk cam hap "Konu · Orta".
/// - Modern: kartsız metin, büyük harfli "KONU · ORTA". Etiket ve soru
///   metni yatayda ortalıdır (kullanıcı kararı 2026-12-16; tuvaldeki sola
///   yaslı Modern düzenden bilinçli sapma). Sesli oku düğmesi sağda kalır,
///   solda aynı genişlikte boşluk bırakılır: etiket kartın tam ortasındadır.
///
/// Kart soru metnini kırpmaz; uzun metinde uzar. Hadis künyesi bu karta
/// girmez (A4 karar 7; kaynak A5 açıklama ekranında). Sesli oku düğmesi
/// yalnızca [onReadAloud] verilince çizilir (cihazda sesli okuma yeteneği
/// yoksa hiç görünmez); dokunma hedefi en az 48 dp'dir.
class IyQuestionCard extends StatelessWidget {
  /// Kart kurar. [topic] ve [difficulty] ARB'den gelen görünen adlardır.
  const IyQuestionCard({
    required this.topic,
    required this.difficulty,
    required this.text,
    this.onReadAloud,
    super.key,
  });

  /// Konu adı.
  final String topic;

  /// Zorluk adı.
  final String difficulty;

  /// Soru metni.
  final String text;

  /// "Soruyu sesli oku"; `null` ise düğme yoktur.
  final VoidCallback? onReadAloud;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final c = iy.colors;
    final l10n = AppLocalizations.of(context);
    final modern = palette == IyPalette.modern;

    final question = Text(
      text,
      style: iyWithArabic(iy.type.question.copyWith(color: c.text)),
      textAlign: modern ? TextAlign.center : null,
      textDirection: iyTextDirection(text),
    );

    final Widget tags;
    switch (palette) {
      case IyPalette.oyun:
        final o = c.oyun!;
        Widget chip(String label, Color fill) => DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: iy.radii.chipRadius,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: IyDetail.questionChipPadX,
              vertical: iy.spacing.xxs,
            ),
            child: Text(
              label,
              style: iy.type.body.copyWith(
                fontSize: IyDetail.questionChipSizeOyun,
                fontWeight: FontWeight.w900,
                color: c.text,
                height: 1.2,
                letterSpacing: 0,
              ),
            ),
          ),
        );
        tags = Wrap(
          spacing: iy.spacing.xs,
          runSpacing: iy.spacing.xs,
          children: [chip(topic, o.turquoise), chip(difficulty, o.yellow)],
        );
      case IyPalette.camNight:
      case IyPalette.camDay:
        tags = IySurface(
          kind: IySurfaceKind.soft,
          radius: iy.radii.chipRadius,
          padding: const EdgeInsets.symmetric(
            horizontal: IyDetail.questionChipPadX,
            vertical: IyDetail.questionChipPadYCam,
          ),
          child: Text(
            l10n.questionTopicDifficulty(topic, difficulty),
            style: iy.type.body.copyWith(
              fontSize: IyDetail.questionChipSizeCam,
              fontWeight: FontWeight.w700,
              color: palette == IyPalette.camNight
                  ? IyDetail.questionChipTextCamNight
                  : c.accentStrong,
              height: 1.2,
              letterSpacing: 0,
            ),
          ),
        );
      case IyPalette.modern:
        tags = Text(
          trUpper(l10n.questionTopicDifficulty(topic, difficulty)),
          style: iy.type.body.copyWith(
            fontSize: IyDetail.questionChipSizeModern,
            fontWeight: FontWeight.w800,
            letterSpacing: IyDetail.questionChipTrackingModern,
            color: c.accent,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        );
    }

    final readAloud = onReadAloud == null
        ? null
        : IyReadAloudButton(
            onPressed: onReadAloud!,
            label: l10n.questionReadAloud,
          );
    final Widget header;
    if (modern) {
      // Düğmenin karşısında aynı genişlikte boşluk: etiket ortada kalır.
      final side = math.max(iy.spacing.minTarget, IyDetail.readAloudSize);
      header = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (readAloud != null) SizedBox(width: side + iy.spacing.s),
          Expanded(child: Center(child: tags)),
          if (readAloud != null) ...[
            SizedBox(width: iy.spacing.s),
            SizedBox(width: side, child: readAloud),
          ],
        ],
      );
    } else {
      header = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Align(alignment: Alignment.centerLeft, child: tags),
          ),
          if (readAloud != null) ...[SizedBox(width: iy.spacing.s), readAloud],
        ],
      );
    }

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: IyDetail.questionCardGap),
        question,
      ],
    );

    switch (palette) {
      case IyPalette.oyun:
        return IySurface(
          radius: BorderRadius.circular(IyDetail.questionCardRadiusOyun),
          depth: IyDetail.questionCardDepthOyun,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight:
                  IyDetail.questionCardMinHeightOyun -
                  IyDetail.questionCardDepthOyun,
              minWidth: double.infinity,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                IyDetail.questionCardPadXOyun,
                iy.spacing.l,
                IyDetail.questionCardPadXOyun,
                iy.spacing.xl,
              ),
              child: body,
            ),
          ),
        );
      case IyPalette.camNight:
      case IyPalette.camDay:
        return IySurface(
          radius: BorderRadius.circular(IyDetail.questionCardRadiusCam),
          backdrop: IyGlassBackdrop.questionCard,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: IyDetail.questionCardMinHeightCam,
              minWidth: double.infinity,
            ),
            child: Padding(padding: EdgeInsets.all(iy.spacing.xl), child: body),
          ),
        );
      case IyPalette.modern:
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: IyDetail.questionCardMinHeightModern,
            minWidth: double.infinity,
          ),
          child: body,
        );
    }
  }
}

/// Sesli okuma düğmesi: görünen çap 40 dp, dokunma hedefi 48 × 48 dp.
///
/// Simge yalnızca [speaking] iken dolu durdur karesi olur ve düğmenin zemini
/// temanın vurgu rengine döner (Oyun turkuaz, Cam vurgu, Modern yumuşak
/// vurgu; yüksek kontrastta 2 dp çerçeve): okuma sürdüğü yalnız simge
/// biçimine bağlı kalmaz. Eylemin adı [label]
/// ile ekran okuyucuya verilir ("Soruyu sesli oku", "Okumayı durdur",
/// "Tekrar dinle"). Kart başlığında ve tur ekranının okuma yuvasında kullanılır.
class IyReadAloudButton extends StatelessWidget {
  /// Düğme kurar.
  const IyReadAloudButton({
    required this.onPressed,
    required this.label,
    this.speaking = false,
    super.key,
  });

  /// Dokunulunca.
  final VoidCallback onPressed;

  /// Ekran okuyucu etiketi (ARB'den gelir).
  final String label;

  /// Şu an okunuyor mu (simge durdura döner).
  final bool speaking;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final c = iy.colors;
    const size = IyDetail.readAloudSize;
    const circle = BorderRadius.all(Radius.circular(size / 2));
    final glyph = speaking ? IyGlyph.stop : IyGlyph.speaker;
    // Okunurken zemin vurgu rengine döner; simge onun üstünde ≥ 3:1'dir.
    final Color restIcon = palette == IyPalette.oyun ? c.bgMid : c.text;

    Widget face(IyPressState state) {
      switch (palette) {
        case IyPalette.oyun:
          return IyDepth(
            decoration: BoxDecoration(
              color: speaking ? c.oyun!.turquoise : c.surfaceSoft,
              borderRadius: circle,
            ),
            edge: speaking
                ? c.oyun!.turquoiseShadow
                : c.oyun!.surfaceSoftShadow,
            depth: IyDetail.readAloudDepthOyun,
            pressed: state.pressed,
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: IyGlyphIcon(
                  glyph,
                  size: IyDetail.readAloudIconSize,
                  color: speaking ? c.text : restIcon,
                  strokeWidth: IyDetail.readAloudStrokeOyun,
                ),
              ),
            ),
          );
        case IyPalette.camNight:
        case IyPalette.camDay:
          return IySurface(
            kind: speaking ? IySurfaceKind.selected : IySurfaceKind.soft,
            radius: circle,
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: IyGlyphIcon(
                  glyph,
                  size: IyDetail.readAloudIconSize,
                  color: speaking ? c.accent : c.text,
                  strokeWidth: IyDetail.readAloudStrokeCam,
                ),
              ),
            ),
          );
        case IyPalette.modern:
          return DecoratedBox(
            decoration: BoxDecoration(
              color: speaking ? c.modern!.accentSoft : c.surface,
              borderRadius: BorderRadius.circular(
                IyDetail.readAloudRadiusModern,
              ),
              border: Border.all(
                color: speaking ? c.accentStrong : c.border,
                width: iy.hairline,
              ),
            ),
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: IyGlyphIcon(
                  glyph,
                  size: IyDetail.readAloudIconSize,
                  color: speaking ? c.accentStrong : c.text,
                  strokeWidth: IyDetail.readAloudStrokeModern,
                ),
              ),
            ),
          );
      }
    }

    return SizedBox.square(
      dimension: math.max(iy.spacing.minTarget, size),
      child: IyPressable(
        onPressed: onPressed,
        semanticLabel: label,
        focusRadius: circle,
        builder: (context, state) => Center(child: face(state)),
      ),
    );
  }
}
