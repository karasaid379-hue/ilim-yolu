import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// tokens.json'un her yaprağı bir Dart değerine eşlenmiş olmalı ve değerler
/// birebir aynı olmalıdır.
void main() {
  final json = jsonDecode(
    File('../../design/tokens/ilim-yolu.tokens.json').readAsStringSync(),
  ) as Map<String, Object?>;

  final leaves = <String, Object?>{};
  void flatten(String path, Object? node) {
    if (node is Map<String, Object?>) {
      node.forEach((k, v) => flatten(path.isEmpty ? k : '$path.$k', v));
    } else if (node is List<Object?>) {
      for (var i = 0; i < node.length; i++) {
        flatten('$path.$i', node[i]);
      }
    } else {
      leaves[path] = node;
    }
  }

  flatten('', json);
  // Üst veri anahtarları token değildir.
  leaves.remove(r'$description');
  leaves.remove('version');
  // `$aciklama`: tuvalden sapmayı belgeleyen açıklamalar; token değildir.
  leaves.removeWhere((path, _) => path.endsWith(r'$aciklama'));
  // Tema adları (themes.*.name) tasarım belgesindeki etikettir. Kullanıcıya
  // görünen tema adı kodda değil ARB'de tutulur.
  leaves.removeWhere(
    (path, _) => RegExp(r'^themes\.\w+\.name$').hasMatch(path),
  );

  final night = IyColors.forPalette(IyPalette.camNight);
  final day = IyColors.forPalette(IyPalette.camDay);
  final oyun = IyColors.forPalette(IyPalette.oyun);
  final modern = IyColors.forPalette(IyPalette.modern);
  final camGlass = IyGlass.forPalette(IyPalette.camNight);
  final camShadows = IyShadows.forPalette(IyPalette.camNight);
  final oyunShadows = IyShadows.forPalette(IyPalette.oyun);
  final modernShadows = IyShadows.forPalette(IyPalette.modern);
  const spacing = IySpacing();
  const motion = IyMotion();

  final mapped = <String, Object?>{};

  void typeEntries(String p, IyType t, {required bool arabic}) {
    mapped['$p.fonts.display'] = t.displayFamily;
    mapped['$p.fonts.body'] = t.bodyFamily;
    if (arabic) mapped['$p.fonts.arabic'] = t.arabicFamily;
    final styles = {
      'display': t.display,
      'title': t.title,
      'question': t.question,
      'body': t.body,
      'label': t.label,
      'caption': t.caption,
    };
    styles.forEach((name, s) {
      mapped['$p.type.$name.size'] = s.fontSize;
      mapped['$p.type.$name.weight'] = s.fontWeight!.value;
      if (s.letterSpacing != null) {
        mapped['$p.type.$name.tracking'] = s.letterSpacing;
      }
      if (s.height != null) mapped['$p.type.$name.lineHeight'] = s.height;
    });
  }

  void radii(String p, IyRadii r, List<String> keys) {
    final all = {
      'chip': r.chip,
      'button': r.button,
      'card': r.card,
      'cardLarge': r.cardLarge,
      'field': r.field,
      'tile': r.tile,
    };
    for (final k in keys) {
      mapped['$p.radius.$k'] = all[k];
    }
  }

  // shared
  // shared.avatar (B6): birleşik avatar renkleri.
  IyAvatarColors.hairColors.forEach((id, c) {
    mapped['shared.avatar.hairColors.$id'] = c;
  });
  mapped['shared.avatar.eyeWhite'] = IyAvatarColors.eyeWhite;
  IyAvatarColors.skins.forEach((id, c) {
    mapped['shared.avatar.skin.$id.base'] = c.base;
    mapped['shared.avatar.skin.$id.detail'] = c.detail;
  });
  IyAvatarColors.palettes.forEach((id, c) {
    mapped['shared.avatar.palette.$id.primary'] = c.primary;
    mapped['shared.avatar.palette.$id.secondary'] = c.secondary;
    mapped['shared.avatar.palette.$id.accent'] = c.accent;
    mapped['shared.avatar.palette.$id.backdrop'] = c.backdrop;
    mapped['shared.avatar.palette.$id.backdropAlt'] = c.backdropAlt;
  });

  final brand = night.brand;
  mapped.addAll({
    'shared.brand.inci': brand.inci,
    'shared.brand.acikMavi': brand.acikMavi,
    'shared.brand.turkuaz': brand.turkuaz,
    'shared.brand.zumrut': brand.zumrut,
    'shared.brand.kobalt': brand.kobalt,
    'shared.spacing.xxs': spacing.xxs,
    'shared.spacing.xs': spacing.xs,
    'shared.spacing.s': spacing.s,
    'shared.spacing.m': spacing.m,
    'shared.spacing.l': spacing.l,
    'shared.spacing.xl': spacing.xl,
    'shared.spacing.xxl': spacing.xxl,
    'shared.spacing.xxxl': spacing.xxxl,
    'shared.touch.minTarget': spacing.minTarget,
    'shared.touch.answerMinHeight': spacing.answerMinHeight,
    'shared.motion.micro': motion.micro.inMilliseconds,
    'shared.motion.feedbackIn': motion.feedbackIn.inMilliseconds,
    'shared.motion.pop': motion.pop.inMilliseconds,
    'shared.motion.flash': motion.flash.inMilliseconds,
    'shared.motion.feedbackHold': motion.feedbackHold.inMilliseconds,
    'shared.motion.countdownStep': motion.countdownStep.inMilliseconds,
    // Okuma evresi karar 1 (2026-12-15): 3 sn – 20 sn (sabit 2,5 sn kalktı).
    'shared.motion.readingMin': motion.readingMin.inMilliseconds,
    'shared.motion.readingMax': motion.readingMax.inMilliseconds,
    'shared.motion.pointsRise': motion.pointsRise.inMilliseconds,
    'shared.motion.pointsRiseModern': motion.pointsRiseModern.inMilliseconds,
    'shared.motion.countUp': motion.countUp.inMilliseconds,
    'shared.motion.transfer': motion.transfer.inMilliseconds,
    'shared.motion.streakPop': motion.streakPop.inMilliseconds,
    'shared.motion.streakFade': motion.streakFade.inMilliseconds,
    'shared.motion.bonusDropFall': motion.bonusDropFall.inMilliseconds,
    'shared.motion.bonusDropSplash': motion.bonusDropSplash.inMilliseconds,
    'shared.motion.overflowPulse': motion.overflowPulse.inMilliseconds,
    'shared.motion.scoreFill': motion.scoreFill.inMilliseconds,
    'shared.motion.starBurst': motion.starBurst.inMilliseconds,
    'shared.motion.starPop': motion.starPop.inMilliseconds,
    'shared.motion.fullSweep': motion.fullSweep.inMilliseconds,
    'shared.motion.overflowShift': motion.overflowShift.inMilliseconds,
    'shared.motion.leadFade': motion.leadFade.inMilliseconds,
    'shared.motion.overflowSpill': motion.overflowSpill.inMilliseconds,
    'shared.motion.pressSlide': motion.pressSlide.inMilliseconds,
    'shared.motion.switchSlide': motion.switchSlide.inMilliseconds,
    'shared.motion.countdownStarSpin': motion.countdownStarSpin.inMilliseconds,
    'shared.motion.assistantPulse': motion.assistantPulse.inMilliseconds,
    'shared.motion.mascotCycle': motion.mascotCycle.inMilliseconds,
    'shared.motion.startBreathOyun': motion.startBreathOyun.inMilliseconds,
    'shared.motion.startBreathCam': motion.startBreathCam.inMilliseconds,
    'shared.motion.startBreathModern': motion.startBreathModern.inMilliseconds,
    'shared.detail.focusRadius': IyDetail.focusRadius,
    'shared.detail.glassRimWidth': IyDetail.glassRimWidth,
    'shared.detail.glassSheenOffset': IyDetail.glassSheenOffset,
    'shared.detail.glassSheenSoftness': IyDetail.glassSheenSoftness,
    'shared.detail.focusRingWidth': IyDetail.focusRingWidth,
    'shared.detail.disabledOpacity': IyDetail.disabledOpacity,
    'shared.detail.pressScale': IyDetail.pressScale,
    'shared.detail.pressDepthFraction': IyDetail.pressDepthFraction,
    'shared.detail.textButtonLabelSizeOyun': IyDetail.textButtonLabelSizeOyun,
    'shared.detail.segmentedMinWidth': IyDetail.segmentedMinWidth,
    'shared.detail.answerCorrectScaleCam': IyDetail.answerCorrectScaleCam,
    'shared.detail.answerPopFromOyun': IyDetail.answerPopFromOyun,
    'shared.detail.answerPopFromCam': IyDetail.answerPopFromCam,
    'shared.detail.answerKeyLabelSize': IyDetail.answerKeyLabelSize,
    'shared.detail.answerKeyLabelSizeModern': IyDetail.answerKeyLabelSizeModern,
    'shared.detail.answerKeyBorderWidth': IyDetail.answerKeyBorderWidth,
    'shared.detail.answerKeyBorderWidthModern':
        IyDetail.answerKeyBorderWidthModern,
    'shared.detail.answerResultIconSize': IyDetail.answerResultIconSize,
    'shared.detail.answerPadExtra': IyDetail.answerPadExtra,
    'shared.detail.answerWrongMsOyun': IyDetail.answerWrongMsOyun,
    'shared.detail.answerWrongMsCam': IyDetail.answerWrongMsCam,
    'shared.detail.answerWrongMsModern': IyDetail.answerWrongMsModern,
    'shared.detail.answerCorrectMsOyun': IyDetail.answerCorrectMsOyun,
    'shared.detail.answerCorrectMsCam': IyDetail.answerCorrectMsCam,
    'shared.detail.startBob': IyDetail.startBob,
    'shared.detail.startBottomExtra': IyDetail.startBottomExtra,
    'shared.detail.startShadowDrop': IyDetail.startShadowDrop,
    'shared.detail.startShadowBlur': IyDetail.startShadowBlur,
    'shared.detail.startHalo': IyDetail.startHalo,
    'shared.detail.startHaloPad': IyDetail.startHaloPad,
    'shared.detail.startHaloOpacity': IyDetail.startHaloOpacity,
    'shared.detail.startHaloScaleFrom': IyDetail.startHaloScaleFrom,
    'shared.detail.startHaloScaleSpan': IyDetail.startHaloScaleSpan,
    'shared.detail.startBreathScaleCam': IyDetail.startBreathScaleCam,
    'shared.detail.startBreathScaleModern': IyDetail.startBreathScaleModern,
    'shared.detail.startOrbBorderWidth': IyDetail.startOrbBorderWidth,
    'shared.detail.startHighlightTop': IyDetail.startHighlightTop,
    'shared.detail.startHighlightSide': IyDetail.startHighlightSide,
    'shared.detail.startHighlightHeight': IyDetail.startHighlightHeight,
    'shared.detail.startModernInset': IyDetail.startModernInset,
    'shared.detail.startModernShadowDrop': IyDetail.startModernShadowDrop,
    'shared.detail.startSubtitleSize': IyDetail.startSubtitleSize,
    'shared.detail.startRingStroke': IyDetail.startRingStroke,
    'shared.detail.countdownLabelSizeOyun': IyDetail.countdownLabelSizeOyun,
    'shared.detail.countdownLabelSizeCam': IyDetail.countdownLabelSizeCam,
    'shared.detail.countdownLabelSizeModern': IyDetail.countdownLabelSizeModern,
    'shared.detail.countdownNumberSpacingModern':
        IyDetail.countdownNumberSpacingModern,
    'shared.detail.countdownTextGlowBlur': IyDetail.countdownTextGlowBlur,
    'shared.detail.countdownTextGlowAlpha': IyDetail.countdownTextGlowAlpha,
    'shared.detail.countdownOrbGlowBlur': IyDetail.countdownOrbGlowBlur,
    'shared.detail.countdownOrbGlowAlpha': IyDetail.countdownOrbGlowAlpha,
    'shared.detail.countdownRingWidth': IyDetail.countdownRingWidth,
    'shared.detail.countdownRingWidthModern': IyDetail.countdownRingWidthModern,
    'shared.detail.countdownRingInset': IyDetail.countdownRingInset,
    'shared.detail.countdownRingInsetModern': IyDetail.countdownRingInsetModern,
    'shared.detail.countdownRingTrackAlpha': IyDetail.countdownRingTrackAlpha,
    'shared.detail.timerGlowBlur': IyDetail.timerGlowBlur,
    'shared.detail.assistantTailRadius': IyDetail.assistantTailRadius,
    'shared.detail.readyStackGapModern': IyDetail.readyStackGapModern,
    'shared.detail.readyPlaySizeModern': IyDetail.readyPlaySizeModern,
    'shared.detail.readyPlayGapModern': IyDetail.readyPlayGapModern,
    'shared.detail.readyOkHeightModern': IyDetail.readyOkHeightModern,
    'shared.detail.readyOkRadiusModern': IyDetail.readyOkRadiusModern,
    'shared.detail.readySuggestHeightModern': IyDetail.readySuggestHeightModern,
    'shared.detail.noteIconStrokeOyun': IyDetail.noteIconStrokeOyun,
    'shared.detail.noteIconStroke': IyDetail.noteIconStroke,
    'shared.detail.rulingGlyphSizeModern': IyDetail.rulingGlyphSizeModern,
    'shared.detail.rulingGlyphStrokeModern': IyDetail.rulingGlyphStrokeModern,
    'shared.detail.sheetExamplesGapModern': IyDetail.sheetExamplesGapModern,
    'shared.detail.sendStrokeOyun': IyDetail.sendStrokeOyun,
    'shared.detail.sendStrokeCam': IyDetail.sendStrokeCam,
    'shared.detail.sendStrokeModern': IyDetail.sendStrokeModern,
    'shared.detail.leaderRankCam': IyDetail.leaderRankCam,
    'shared.detail.leaderMeAvatarSizeOyun': IyDetail.leaderMeAvatarSizeOyun,
    'shared.detail.leaderMeAvatarSize': IyDetail.leaderMeAvatarSize,
    'shared.detail.profileCardAvatarSize': IyDetail.profileCardAvatarSize,
    'shared.detail.profileRowAvatarSize': IyDetail.profileRowAvatarSize,
    'shared.detail.profileRowGlyphSize': IyDetail.profileRowGlyphSize,
    'shared.detail.noteGlyphSize': IyDetail.noteGlyphSize,
    'shared.detail.mutedSettingOpacity': IyDetail.mutedSettingOpacity,
    'shared.detail.profileSmallGlyphSize': IyDetail.profileSmallGlyphSize,
    'shared.detail.leaderMeAvatarBorderModern':
        IyDetail.leaderMeAvatarBorderModern,
    'shared.detail.pickerSelectedScale': IyDetail.pickerSelectedScale,
    'shared.detail.pickerShadowOyun': IyDetail.pickerShadowOyun,
    'shared.detail.pickerBadgeSizeOyun': IyDetail.pickerBadgeSizeOyun,
    'shared.detail.pickerBadgeOffsetOyun': IyDetail.pickerBadgeOffsetOyun,
    'shared.detail.pickerBadgeBorderOyun': IyDetail.pickerBadgeBorderOyun,
    'shared.detail.pickerBadgeGlyphOyun': IyDetail.pickerBadgeGlyphOyun,
    'shared.detail.pickerBadgeStrokeOyun': IyDetail.pickerBadgeStrokeOyun,
    'shared.detail.pickerRingAlphaCam': IyDetail.pickerRingAlphaCam,
    'shared.detail.pickerRingSpreadCam': IyDetail.pickerRingSpreadCam,
    'shared.detail.pickerGlowAlphaCam': IyDetail.pickerGlowAlphaCam,
    'shared.detail.pickerGlowBlurCam': IyDetail.pickerGlowBlurCam,
    'shared.detail.pickerRingGapModern': IyDetail.pickerRingGapModern,
    'shared.detail.pickerRingWidthModern': IyDetail.pickerRingWidthModern,
    'shared.detail.pickerFillCam': IyDetail.pickerFillCam,
    'shared.detail.pickerHeadingGap': IyDetail.pickerHeadingGap,
    'shared.detail.pickerTabsGap': IyDetail.pickerTabsGap,
    'shared.detail.segCompactHeightCam': IyDetail.segCompactHeightCam,
    'shared.detail.segCompactRadiusCam': IyDetail.segCompactRadiusCam,
    'shared.detail.segCompactLabelSizeCam': IyDetail.segCompactLabelSizeCam,
    'shared.detail.segCompactTrackRadiusCam': IyDetail.segCompactTrackRadiusCam,
    'shared.detail.segCompactTrackPadCam': IyDetail.segCompactTrackPadCam,
    'shared.detail.segCompactTrackGapCam': IyDetail.segCompactTrackGapCam,
    'shared.detail.segCompactPadXCam': IyDetail.segCompactPadXCam,
    'shared.detail.segCompactSelectedFillCam':
        IyDetail.segCompactSelectedFillCam,
    'shared.detail.segCompactUnselectedCam': IyDetail.segCompactUnselectedCam,
    'shared.detail.selectedGlowCam': IyDetail.selectedGlowCam,
    'shared.detail.countdownSubDepthOyun': IyDetail.countdownSubDepthOyun,
    'shared.detail.countdownGapOyun': IyDetail.countdownGapOyun,
    'shared.detail.countdownGapCam': IyDetail.countdownGapCam,
    'shared.detail.countdownGapModern': IyDetail.countdownGapModern,
    'shared.detail.countdownLabelShadowOyun': IyDetail.countdownLabelShadowOyun,
    'shared.detail.countdownSubPillPadX': IyDetail.countdownSubPillPadX,
    'shared.detail.countdownSubPillPadYOyun': IyDetail.countdownSubPillPadYOyun,
    'shared.detail.countdownSubPillPadYCam': IyDetail.countdownSubPillPadYCam,
    'shared.detail.countdownSubSizeOyun': IyDetail.countdownSubSizeOyun,
    'shared.detail.countdownSubSizeCam': IyDetail.countdownSubSizeCam,
    'shared.detail.countdownSubSizeModern': IyDetail.countdownSubSizeModern,
    'shared.detail.countdownSubCam': IyDetail.countdownSubCam,
    'shared.detail.countdownTextGlowAlphaLast':
        IyDetail.countdownTextGlowAlphaLast,
    'shared.detail.countdownDotSize': IyDetail.countdownDotSize,
    'shared.detail.countdownDotGap': IyDetail.countdownDotGap,
    'shared.detail.countdownDotOffAlpha': IyDetail.countdownDotOffAlpha,
    'shared.detail.countdownDotGlowBlur': IyDetail.countdownDotGlowBlur,
    'shared.detail.countdownDotGlowAlpha': IyDetail.countdownDotGlowAlpha,
    'shared.detail.countdownOrbInset': IyDetail.countdownOrbInset,
    'shared.detail.countdownPolygonTurnMs': IyDetail.countdownPolygonTurnMs,
    'shared.detail.countdownPolygonRadius': IyDetail.countdownPolygonRadius,
    'shared.detail.countdownPolygonStrokeHatem':
        IyDetail.countdownPolygonStrokeHatem,
    'shared.detail.countdownPolygonStrokeStar':
        IyDetail.countdownPolygonStrokeStar,
    'shared.detail.countdownPolygonStarTurnDeg':
        IyDetail.countdownPolygonStarTurnDeg,
    'shared.detail.countdownPolygonHatemColor':
        IyDetail.countdownPolygonHatemColor,
    'shared.detail.countdownPolygonStarColor':
        IyDetail.countdownPolygonStarColor,
    'shared.detail.countdownNumMsModern': IyDetail.countdownNumMsModern,
    'shared.detail.countdownNumPopAt': IyDetail.countdownNumPopAt,
    'shared.detail.countdownNumFromModern': IyDetail.countdownNumFromModern,
    'shared.detail.answerColorMs': IyDetail.answerColorMs,
    'shared.detail.feedbackSlideDistance': IyDetail.feedbackSlideDistance,
    'shared.detail.answerCrossSizeOyun': IyDetail.answerCrossSizeOyun,
    'shared.detail.answerTickSizeCam': IyDetail.answerTickSizeCam,
    'shared.detail.answerCrossSizeCam': IyDetail.answerCrossSizeCam,
    'shared.detail.answerTickSizeModern': IyDetail.answerTickSizeModern,
    'shared.detail.answerCrossSizeModern': IyDetail.answerCrossSizeModern,
    'shared.detail.answerIconStrokeOyun': IyDetail.answerIconStrokeOyun,
    'shared.detail.answerIconStrokeCam': IyDetail.answerIconStrokeCam,
    'shared.detail.answerIconStrokeModern': IyDetail.answerIconStrokeModern,
    'shared.detail.answerIconGapOyun': IyDetail.answerIconGapOyun,
    'shared.detail.answerKeyLabelSizeOyun': IyDetail.answerKeyLabelSizeOyun,
    'shared.detail.answerKeyLabelSizeCam': IyDetail.answerKeyLabelSizeCam,
    'shared.detail.feedbackTickSizeOyun': IyDetail.feedbackTickSizeOyun,
    'shared.detail.feedbackCrossSizeOyun': IyDetail.feedbackCrossSizeOyun,
    'shared.detail.feedbackTickSizeCam': IyDetail.feedbackTickSizeCam,
    'shared.detail.feedbackCrossSizeCam': IyDetail.feedbackCrossSizeCam,
    'shared.detail.feedbackClockSizeCam': IyDetail.feedbackClockSizeCam,
    'shared.detail.feedbackClockStrokeCam': IyDetail.feedbackClockStrokeCam,
    'shared.detail.feedbackTickSizeModern': IyDetail.feedbackTickSizeModern,
    'shared.detail.feedbackCrossSizeModern': IyDetail.feedbackCrossSizeModern,
    'shared.detail.feedbackLateLabelSizeOyun':
        IyDetail.feedbackLateLabelSizeOyun,
    'shared.detail.feedbackPadXOyunOk': IyDetail.feedbackPadXOyunOk,
    'shared.detail.feedbackPadXOyun': IyDetail.feedbackPadXOyun,
    'shared.detail.feedbackPadXModern': IyDetail.feedbackPadXModern,
    'shared.detail.feedbackInModernMs': IyDetail.feedbackInModernMs,
    'shared.detail.tileShadowIdleCam': IyDetail.tileShadowIdleCam,
    'shared.detail.tileGlowCorrectCam': IyDetail.tileGlowCorrectCam,
    'shared.detail.tileGlowRevealCam': IyDetail.tileGlowRevealCam,
    'shared.detail.tileGlowWrongCam': IyDetail.tileGlowWrongCam,
    'shared.detail.pillGlowCorrectCam': IyDetail.pillGlowCorrectCam,
    'shared.detail.pillGlowWrongCam': IyDetail.pillGlowWrongCam,
    'shared.detail.timerSecondsWidthOyun': IyDetail.timerSecondsWidthOyun,
    'shared.detail.timerSecondsWidthCam': IyDetail.timerSecondsWidthCam,
    'shared.detail.timerSecondsWidthModern': IyDetail.timerSecondsWidthModern,
    'shared.detail.timerGap': IyDetail.timerGap,
    'shared.detail.timerClockSizeOyun': IyDetail.timerClockSizeOyun,
    'shared.detail.timerClockGlyphSizeOyun': IyDetail.timerClockGlyphSizeOyun,
    'shared.detail.timerClockStrokeOyun': IyDetail.timerClockStrokeOyun,
    'shared.detail.timerClockDepthOyun': IyDetail.timerClockDepthOyun,
    'shared.detail.timerTrackInsetOyun': IyDetail.timerTrackInsetOyun,
    'shared.detail.timerColorMs': IyDetail.timerColorMs,
    'shared.detail.fieldLabelCam': IyDetail.fieldLabelCam,
    'shared.detail.fieldPadXOyun': IyDetail.fieldPadXOyun,
    'shared.detail.fieldLabelGapModern': IyDetail.fieldLabelGapModern,
    'shared.detail.stepperGlyphSizeOyun': IyDetail.stepperGlyphSizeOyun,
    'shared.detail.stepperGlyphSizeCam': IyDetail.stepperGlyphSizeCam,
    'shared.detail.stepperGlyphSizeModern': IyDetail.stepperGlyphSizeModern,
    'shared.detail.stepperGlyphCam': IyDetail.stepperGlyphCam,
    'shared.detail.stepperGapCam': IyDetail.stepperGapCam,
    'shared.detail.segmentedPadX': IyDetail.segmentedPadX,
    'shared.detail.segmentedPadXFill': IyDetail.segmentedPadXFill,
    'shared.detail.segDarkHeight': IyDetail.segDarkHeight,
    'shared.detail.segDarkRadius': IyDetail.segDarkRadius,
    'shared.detail.segDarkLabelSize': IyDetail.segDarkLabelSize,
    'shared.detail.segDarkTrackRadius': IyDetail.segDarkTrackRadius,
    'shared.detail.segDarkTrackPad': IyDetail.segDarkTrackPad,
    'shared.detail.segDarkCompactHeight': IyDetail.segDarkCompactHeight,
    'shared.detail.segDarkCompactRadius': IyDetail.segDarkCompactRadius,
    'shared.detail.segDarkCompactLabelSize': IyDetail.segDarkCompactLabelSize,
    'shared.detail.segDarkCompactTrackRadius':
        IyDetail.segDarkCompactTrackRadius,
    'shared.detail.segDarkCompactPadX': IyDetail.segDarkCompactPadX,
    'shared.detail.segScopeHeight': IyDetail.segScopeHeight,
    'shared.detail.segScopeRadius': IyDetail.segScopeRadius,
    'shared.detail.segScopeLabelSize': IyDetail.segScopeLabelSize,
    'shared.detail.segScopeTrackRadius': IyDetail.segScopeTrackRadius,
    'shared.detail.segScopeTrackPad': IyDetail.segScopeTrackPad,
    'shared.detail.segScopeTrackGap': IyDetail.segScopeTrackGap,
    'shared.detail.segScopeTrack': IyDetail.segScopeTrack,
    'shared.detail.segUnderlineHeight': IyDetail.segUnderlineHeight,
    'shared.detail.segUnderlineCompactHeight':
        IyDetail.segUnderlineCompactHeight,
    'shared.detail.segUnderlineLabelSize': IyDetail.segUnderlineLabelSize,
    'shared.detail.segUnderlineCompactLabelSize':
        IyDetail.segUnderlineCompactLabelSize,
    'shared.detail.segUnderlineGap': IyDetail.segUnderlineGap,
    'shared.detail.segUnderlinePadX': IyDetail.segUnderlinePadX,
    'shared.detail.segUnderlineThickness': IyDetail.segUnderlineThickness,
    'shared.detail.chipFilterLabelSize': IyDetail.chipFilterLabelSize,
    'shared.detail.chipChevronSize': IyDetail.chipChevronSize,
    'shared.detail.chipCheckSizeOyun': IyDetail.chipCheckSizeOyun,
    'shared.detail.chipCheckStrokeOyun': IyDetail.chipCheckStrokeOyun,
    'shared.detail.chipCheckSizeModern': IyDetail.chipCheckSizeModern,
    'shared.detail.chipCheckStrokeModern': IyDetail.chipCheckStrokeModern,
    'shared.detail.glassGradientAngle': IyDetail.glassGradientAngle,
    'shared.detail.popCurveOyun0': IyDetail.popCurveOyun0,
    'shared.detail.popCurveOyun1': IyDetail.popCurveOyun1,
    'shared.detail.popCurveOyun2': IyDetail.popCurveOyun2,
    'shared.detail.popCurveOyun3': IyDetail.popCurveOyun3,
    'shared.detail.popPeakOyun': IyDetail.popPeakOyun,
    'shared.detail.popSettleOyun': IyDetail.popSettleOyun,
    'shared.detail.popCurveCam0': IyDetail.popCurveCam0,
    'shared.detail.popCurveCam1': IyDetail.popCurveCam1,
    'shared.detail.popCurveCam2': IyDetail.popCurveCam2,
    'shared.detail.popCurveCam3': IyDetail.popCurveCam3,
    'shared.detail.popPeakCam': IyDetail.popPeakCam,
    'shared.detail.startGapOyun': IyDetail.startGapOyun,
    'shared.detail.startGapCam': IyDetail.startGapCam,
    'shared.detail.startGapModern': IyDetail.startGapModern,
    'shared.detail.chipCheckSizeCam': IyDetail.chipCheckSizeCam,
    'shared.detail.chipCheckStrokeCam': IyDetail.chipCheckStrokeCam,
    'shared.detail.startPlayIconOyun': IyDetail.startPlayIconOyun,
    'shared.detail.startPlayIconCam': IyDetail.startPlayIconCam,
    'shared.detail.startPlayIconModern': IyDetail.startPlayIconModern,
    'shared.detail.homeTaglineTracking': IyDetail.homeTaglineTracking,
    'shared.detail.homeStatValueSizeModern': IyDetail.homeStatValueSizeModern,
    'shared.detail.welcomeTitleSizeOyun': IyDetail.welcomeTitleSizeOyun,
    'shared.detail.welcomeTitleSizeCam': IyDetail.welcomeTitleSizeCam,
    'shared.detail.welcomeTitleSizeModern': IyDetail.welcomeTitleSizeModern,
    'shared.detail.brandLabelSize': IyDetail.brandLabelSize,
    'shared.detail.selectedTintAlpha': IyDetail.selectedTintAlpha,
    'shared.detail.ageBandTintAlpha': IyDetail.ageBandTintAlpha,
    'shared.detail.ageFieldWidth': IyDetail.ageFieldWidth,
    'shared.detail.parentGateAnswerWidth': IyDetail.parentGateAnswerWidth,
    'shared.detail.settingsHeadingSizeOyun': IyDetail.settingsHeadingSizeOyun,
    'shared.detail.settingsHeadingTracking': IyDetail.settingsHeadingTracking,
    'shared.detail.dialogMaxWidth': IyDetail.dialogMaxWidth,
    'shared.detail.sliderTrackHeight': IyDetail.sliderTrackHeight,
    'shared.detail.sliderTrackHeightOyun': IyDetail.sliderTrackHeightOyun,
    'shared.detail.sliderThumb': IyDetail.sliderThumb,
    'shared.detail.sliderThumbOyun': IyDetail.sliderThumbOyun,
    'shared.detail.startOrbRadiusCam': IyDetail.startOrbRadiusCam,
    'shared.detail.startOrbRadiusModern': IyDetail.startOrbRadiusModern,
    'shared.detail.startRingInsetModern': IyDetail.startRingInsetModern,
    'shared.detail.startLabelCam': IyDetail.startLabelCam,
    'shared.detail.startSubtitleCam': IyDetail.startSubtitleCam,
    'shared.detail.startInsetBottomCam': IyDetail.startInsetBottomCam,
    'shared.detail.startInsetTopCam': IyDetail.startInsetTopCam,
    'shared.detail.startInsetHighlightModern':
        IyDetail.startInsetHighlightModern,
    'shared.detail.textButtonCamNight': IyDetail.textButtonCamNight,
    'shared.detail.textButtonLabelSize': IyDetail.textButtonLabelSize,
    'shared.detail.buttonMediumHeight': IyDetail.buttonMediumHeight,
    'shared.detail.buttonMediumRadius': IyDetail.buttonMediumRadius,
    'shared.detail.buttonMediumDepthOyun': IyDetail.buttonMediumDepthOyun,
    'shared.detail.buttonMediumLabelSizeOyun':
        IyDetail.buttonMediumLabelSizeOyun,
    'shared.detail.sheenPeriodMs': IyDetail.sheenPeriodMs,
    'shared.detail.sheenHold': IyDetail.sheenHold,
    'shared.detail.sheenFrom': IyDetail.sheenFrom,
    'shared.detail.sheenTo': IyDetail.sheenTo,
    'shared.detail.sheenWidth': IyDetail.sheenWidth,
    'shared.detail.sheenSkewDeg': IyDetail.sheenSkewDeg,
    'shared.detail.sheenAngleDeg': IyDetail.sheenAngleDeg,
    'shared.detail.sheenColor': IyDetail.sheenColor,
    'shared.detail.answerShakeOyun.0': IyDetail.answerShakeOyun[0],
    'shared.detail.answerShakeOyun.1': IyDetail.answerShakeOyun[1],
    'shared.detail.answerShakeOyun.2': IyDetail.answerShakeOyun[2],
    'shared.detail.answerShakeOyun.3': IyDetail.answerShakeOyun[3],
    'shared.detail.answerShakeCam.0': IyDetail.answerShakeCam[0],
    'shared.detail.answerShakeCam.1': IyDetail.answerShakeCam[1],
    'shared.detail.answerShakeCam.2': IyDetail.answerShakeCam[2],
    'shared.detail.answerShakeModern.0': IyDetail.answerShakeModern[0],
    'shared.detail.answerShakeModern.1': IyDetail.answerShakeModern[1],
    'shared.detail.startOrbStops.0': IyDetail.startOrbStops[0],
    'shared.detail.startOrbStops.1': IyDetail.startOrbStops[1],
    'shared.detail.startOrbStops.2': IyDetail.startOrbStops[2],
    'shared.detail.startOrbStops.3': IyDetail.startOrbStops[3],
    'shared.detail.startOrbStops.4': IyDetail.startOrbStops[4],
    // A4 P5: tur bileşenleri (IyScreenFlash, IyPointsRise, IyReadingPill,
    // IyQuestionCard, IyRoundOverlay).
    'shared.detail.flashPeakCam': IyDetail.flashPeakCam,
    'shared.detail.flashPeakModern': IyDetail.flashPeakModern,
    'shared.detail.flashCenterYCam': IyDetail.flashCenterYCam,
    'shared.detail.flashStopCam': IyDetail.flashStopCam,
    'shared.detail.flashCorrectCam': IyDetail.flashCorrectCam,
    'shared.detail.flashWrongCam': IyDetail.flashWrongCam,
    'shared.detail.flashRingModern': IyDetail.flashRingModern,
    'shared.detail.flashGlowModern': IyDetail.flashGlowModern,
    'shared.detail.flashRingCorrectModern': IyDetail.flashRingCorrectModern,
    'shared.detail.flashGlowCorrectModern': IyDetail.flashGlowCorrectModern,
    'shared.detail.flashRingWrongModern': IyDetail.flashRingWrongModern,
    'shared.detail.flashGlowWrongModern': IyDetail.flashGlowWrongModern,
    'shared.detail.risePeak': IyDetail.risePeak,
    'shared.detail.riseFromCam': IyDetail.riseFromCam,
    'shared.detail.riseToCam': IyDetail.riseToCam,
    'shared.detail.riseFromOyun': IyDetail.riseFromOyun,
    'shared.detail.riseToOyun': IyDetail.riseToOyun,
    'shared.detail.riseFromModern': IyDetail.riseFromModern,
    'shared.detail.riseToModern': IyDetail.riseToModern,
    'shared.detail.riseScaleFromOyun': IyDetail.riseScaleFromOyun,
    'shared.detail.riseScalePeakOyun': IyDetail.riseScalePeakOyun,
    'shared.detail.riseSizeCam': IyDetail.riseSizeCam,
    'shared.detail.riseSizeOyun': IyDetail.riseSizeOyun,
    'shared.detail.riseSizeModern': IyDetail.riseSizeModern,
    'shared.detail.riseColorCamNight': IyDetail.riseColorCamNight,
    'shared.detail.riseOutlineOyun': IyDetail.riseOutlineOyun,
    'shared.detail.riseOutlineWidthOyun': IyDetail.riseOutlineWidthOyun,
    'shared.detail.readingPillRadius': IyDetail.readingPillRadius,
    'shared.detail.readingPillPadX': IyDetail.readingPillPadX,
    'shared.detail.readingPillDepthOyun': IyDetail.readingPillDepthOyun,
    'shared.detail.readingPillButtonGap': IyDetail.readingPillButtonGap,
    'shared.detail.readingPillStackBelow': IyDetail.readingPillStackBelow,
    'shared.detail.readingTitleSize': IyDetail.readingTitleSize,
    'shared.detail.readingIconSize': IyDetail.readingIconSize,
    'shared.detail.readingIconStroke': IyDetail.readingIconStroke,
    'shared.detail.readingBarWidth': IyDetail.readingBarWidth,
    'shared.detail.readingBarHeight': IyDetail.readingBarHeight,
    'shared.detail.questionCardMinHeightOyun':
        IyDetail.questionCardMinHeightOyun,
    'shared.detail.questionCardMinHeightCam': IyDetail.questionCardMinHeightCam,
    'shared.detail.questionCardMinHeightModern':
        IyDetail.questionCardMinHeightModern,
    'shared.detail.questionCardRadiusOyun': IyDetail.questionCardRadiusOyun,
    'shared.detail.questionCardRadiusCam': IyDetail.questionCardRadiusCam,
    'shared.detail.questionCardDepthOyun': IyDetail.questionCardDepthOyun,
    'shared.detail.questionCardPadXOyun': IyDetail.questionCardPadXOyun,
    'shared.detail.questionCardGap': IyDetail.questionCardGap,
    'shared.detail.questionChipSizeOyun': IyDetail.questionChipSizeOyun,
    'shared.detail.questionChipSizeCam': IyDetail.questionChipSizeCam,
    'shared.detail.questionChipSizeModern': IyDetail.questionChipSizeModern,
    'shared.detail.questionChipTrackingModern':
        IyDetail.questionChipTrackingModern,
    'shared.detail.questionChipPadX': IyDetail.questionChipPadX,
    'shared.detail.questionChipPadYCam': IyDetail.questionChipPadYCam,
    'shared.detail.questionChipTextCamNight': IyDetail.questionChipTextCamNight,
    'shared.detail.readAloudSize': IyDetail.readAloudSize,
    'shared.detail.readAloudIconSize': IyDetail.readAloudIconSize,
    'shared.detail.readAloudStrokeOyun': IyDetail.readAloudStrokeOyun,
    'shared.detail.readAloudStrokeCam': IyDetail.readAloudStrokeCam,
    'shared.detail.readAloudStrokeModern': IyDetail.readAloudStrokeModern,
    'shared.detail.readAloudDepthOyun': IyDetail.readAloudDepthOyun,
    'shared.detail.readAloudRadiusModern': IyDetail.readAloudRadiusModern,
    'shared.detail.overlayScrimCamNight': IyDetail.overlayScrimCamNight,
    'shared.detail.overlayScrimCamDay': IyDetail.overlayScrimCamDay,
    'shared.detail.overlayScrimOyun': IyDetail.overlayScrimOyun,
    'shared.detail.overlayScrimModern': IyDetail.overlayScrimModern,
    'shared.detail.overlayPadOyun': IyDetail.overlayPadOyun,
    'shared.detail.overlayCardRadiusOyun': IyDetail.overlayCardRadiusOyun,
    'shared.detail.overlayCardRadiusCam': IyDetail.overlayCardRadiusCam,
    'shared.detail.overlaySheetRadiusModern': IyDetail.overlaySheetRadiusModern,
    'shared.detail.overlayCardDepthOyun': IyDetail.overlayCardDepthOyun,
    'shared.detail.overlaySheetPadTopModern': IyDetail.overlaySheetPadTopModern,
    'shared.detail.overlaySheetPadBottomModern':
        IyDetail.overlaySheetPadBottomModern,
    'shared.detail.overlayGap': IyDetail.overlayGap,
    'shared.detail.overlayTitleSizeOyun': IyDetail.overlayTitleSizeOyun,
    'shared.detail.overlayDialogTitleSizeOyun':
        IyDetail.overlayDialogTitleSizeOyun,
    'shared.detail.overlayTitleSizeCam': IyDetail.overlayTitleSizeCam,
    'shared.detail.overlayTitleSizeModern': IyDetail.overlayTitleSizeModern,
    'shared.detail.overlayTitleTrackingModern':
        IyDetail.overlayTitleTrackingModern,
    'shared.detail.overlayCountsSize': IyDetail.overlayCountsSize,
    'shared.detail.overlayCountsCamNight': IyDetail.overlayCountsCamNight,
    'shared.detail.overlayScoreSizeOyun': IyDetail.overlayScoreSizeOyun,
    'shared.detail.overlayScoreSizeCam': IyDetail.overlayScoreSizeCam,
    'shared.detail.overlayScoreSizeModern': IyDetail.overlayScoreSizeModern,
    'shared.detail.overlayScoreUnitSize': IyDetail.overlayScoreUnitSize,
    'shared.detail.overlayScoreUnitSizeModern':
        IyDetail.overlayScoreUnitSizeModern,
    'shared.detail.overlayScoreUnitCamNight': IyDetail.overlayScoreUnitCamNight,
    'shared.detail.overlayStarSizeOyun': IyDetail.overlayStarSizeOyun,
    'shared.detail.overlayStarSizeCam': IyDetail.overlayStarSizeCam,
    'shared.detail.overlayStarSizeModern': IyDetail.overlayStarSizeModern,
    'shared.detail.overlayStarStroke': IyDetail.overlayStarStroke,
    'shared.detail.overlayStarOffTopOyun': IyDetail.overlayStarOffTopOyun,
    'shared.detail.overlayStarOffBottomOyun': IyDetail.overlayStarOffBottomOyun,
    'shared.detail.roundGapModern': IyDetail.roundGapModern,
    'shared.detail.roundDotsGapModern': IyDetail.roundDotsGapModern,
    'shared.detail.resultDotHeight': IyDetail.resultDotHeight,
    'shared.detail.resultDotBreak': IyDetail.resultDotBreak,
    'shared.detail.resultDotStroke': IyDetail.resultDotStroke,
    'shared.detail.roundSlotHeightOyun': IyDetail.roundSlotHeightOyun,
    'shared.detail.roundSlotHeightCam': IyDetail.roundSlotHeightCam,
    'shared.detail.roundSlotHeightModern': IyDetail.roundSlotHeightModern,
    'shared.detail.roundAnswerGap': IyDetail.roundAnswerGap,
    'shared.detail.roundCounterPadYCam': IyDetail.roundCounterPadYCam,
    'shared.detail.roundCounterSizeOyun': IyDetail.roundCounterSizeOyun,
    'shared.detail.roundCounterSizeCam': IyDetail.roundCounterSizeCam,
    'shared.detail.roundCounterSizeModern': IyDetail.roundCounterSizeModern,
    'shared.detail.roundCounterDepthOyun': IyDetail.roundCounterDepthOyun,
    'shared.detail.roundInfoTextSize': IyDetail.roundInfoTextSize,
    'shared.detail.roundInfoTextSizeOyun': IyDetail.roundInfoTextSizeOyun,
    'shared.detail.roundInfoIconSize': IyDetail.roundInfoIconSize,
    'shared.detail.roundInfoIconStroke': IyDetail.roundInfoIconStroke,
    'shared.detail.roundInfoIconGap': IyDetail.roundInfoIconGap,
    'shared.detail.roundInfoLineGap': IyDetail.roundInfoLineGap,
    'shared.detail.roundInfoPadX': IyDetail.roundInfoPadX,
    'shared.detail.roundInfoPadY': IyDetail.roundInfoPadY,
    'shared.detail.roundInfoRadiusOyun': IyDetail.roundInfoRadiusOyun,
    'shared.detail.roundInfoRadiusCam': IyDetail.roundInfoRadiusCam,
    'shared.detail.roundInfoDepthOyun': IyDetail.roundInfoDepthOyun,
    'shared.detail.roundInfoPadTopModern': IyDetail.roundInfoPadTopModern,
    'shared.detail.roundScoreRadiusOyun': IyDetail.roundScoreRadiusOyun,
    'shared.detail.roundScoreRadiusCam': IyDetail.roundScoreRadiusCam,
    'shared.detail.roundScoreDepthOyun': IyDetail.roundScoreDepthOyun,
    'shared.detail.roundScorePadTopCam': IyDetail.roundScorePadTopCam,
    'shared.detail.roundScorePadBottom': IyDetail.roundScorePadBottom,
    'shared.detail.roundScorePadTopModern': IyDetail.roundScorePadTopModern,
    'shared.score.barCapacityPerQuestion': IyScoreTokens.barCapacityPerQuestion,
    'shared.score.showMaxScore': IyScoreTokens.showMaxScore,
    'shared.score.showPercent': IyScoreTokens.showPercent,
    'shared.score.fullAtCapacity': IyScoreTokens.fullAtCapacity,
    'shared.score.overflowLayer': IyScoreTokens.overflowLayer,
    'shared.score.segmentTicks': IyScoreTokens.segmentTicks,
    'shared.score.thresholdIcon': IyScoreTokens.thresholdIcon,
    'shared.score.overflowSpillCount': IyScoreTokens.overflowSpillCount,
    'shared.score.overflowSpillDistance': IyScoreTokens.overflowSpillDistance,
    'shared.score.overflowSpillSize': IyScoreTokens.overflowSpillSize,
  });
  for (final (name, c) in [
    ('easeStandard', motion.easeStandard),
    ('easeSpring', motion.easeSpring),
    ('easeDrop', motion.easeDrop),
    ('easeFill', motion.easeFill),
    ('easeOverflow', motion.easeOverflow),
  ]) {
    mapped['shared.motion.$name.0'] = c.a;
    mapped['shared.motion.$name.1'] = c.b;
    mapped['shared.motion.$name.2'] = c.c;
    mapped['shared.motion.$name.3'] = c.d;
  }
  for (var i = 0; i < IyScoreTokens.starThresholds.length; i++) {
    mapped['shared.score.starThresholds.$i'] = IyScoreTokens.starThresholds[i];
  }
  for (var i = 0; i < IyScoreTokens.streakBadges.length; i++) {
    mapped['shared.score.streakBadges.$i'] = IyScoreTokens.streakBadges[i];
  }
  for (var i = 0; i < 3; i++) {
    final maxAge = (json['shared']! as Map<String, Object?>)['ageTheme']!;
    final rule = (maxAge as List<Object?>)[i]! as Map<String, Object?>;
    final age = (rule['maxAge']! as num).toInt();
    mapped['shared.ageTheme.$i.maxAge'] = age;
    mapped['shared.ageTheme.$i.theme'] = AppTheme.forAge(age).name;
  }

  // cam
  typeEntries(
    'themes.cam',
    IyType.forPalette(IyPalette.camNight),
    arabic: true,
  );
  radii('themes.cam', IyRadii.forPalette(IyPalette.camNight), [
    'chip',
    'button',
    'card',
    'cardLarge',
    'field',
  ]);
  final cam = night.cam!;
  {
    const p = 'themes.cam.color';
    mapped.addAll({
      '$p.bgTop': night.bgTop,
      '$p.bgMid': night.bgMid,
      '$p.bgBottom': night.bgBottom,
      '$p.lamp': cam.lamp,
      '$p.text': night.text,
      '$p.textMuted': night.textMuted,
      '$p.accent': night.accent,
      '$p.accentStrong': night.accentStrong,
      '$p.gold': night.gold,
      '$p.scoreLiquid': night.scoreLiquid,
      '$p.scoreBonus': night.scoreBonus,
      '$p.overflowGlow': night.overflowGlow,
      '$p.motifStar': cam.motifStar,
      '$p.success': night.success,
      '$p.successBorder': night.successBorder,
      '$p.error': night.error,
      '$p.errorBorder': night.errorBorder,
      '$p.warning': night.warning,
      '$p.latticeLine': cam.latticeLine,
      '$p.lightWave': cam.lightWave,
      '$p.nurStarLight': cam.nurStarLight,
      '$p.nurStarMid': cam.nurStarMid,
      '$p.nurStarDark': cam.nurStarDark,
      '$p.scoreOverflowLayer': cam.scoreOverflowLayer,
    });
    for (var i = 0; i < cam.aurora.length; i++) {
      mapped['$p.aurora.$i'] = cam.aurora[i];
    }
  }
  {
    const p = 'themes.cam.glass';
    final s = camGlass.surface;
    final u = camGlass.subtle;
    final t = camGlass.tinted;
    final sel = camGlass.selected;
    mapped.addAll({
      '$p.selected.fillTop': sel.fillTop,
      '$p.selected.fillBottom': sel.fillBottom,
      '$p.selected.border': sel.border,
      '$p.selected.blur': sel.blur,
      '$p.selected.saturate': sel.saturate,
      '$p.selected.highlight': sel.highlight,
      '$p.surface.fillTop': s.fillTop,
      '$p.surface.fillBottom': s.fillBottom,
      '$p.surface.border': s.border,
      '$p.surface.blur': s.blur,
      '$p.surface.saturate': s.saturate,
      '$p.surface.highlight': s.highlight,
      '$p.surface.shadow': camShadows.card.single,
      '$p.subtle.fill': u.fillTop,
      '$p.subtle.border': u.border,
      '$p.subtle.blur': u.blur,
      '$p.subtle.saturate': u.saturate,
      '$p.subtle.highlight': u.highlight,
      '$p.tinted.fillTop': t.fillTop,
      '$p.tinted.fillBottom': t.fillBottom,
      '$p.tinted.border': t.border,
      '$p.tinted.blur': t.blur,
      '$p.tinted.saturate': t.saturate,
      '$p.tinted.highlight': t.highlight,
      '$p.tinted.glow': camShadows.tintedGlow.single,
      '$p.orb.border': camGlass.orb.border,
      '$p.orb.glow': camShadows.orbGlow.single,
      '$p.imitationUnderlay': camGlass.imitationUnderlay,
      '$p.realUnderlay': camGlass.realUnderlay,
    });
    for (final (name, b) in [
      ('sheet', IyGlassBackdrop.sheet),
      ('answer', IyGlassBackdrop.answer),
      ('feedback', IyGlassBackdrop.feedback),
      ('streak', IyGlassBackdrop.streak),
      ('control', IyGlassBackdrop.control),
      ('switchTrack', IyGlassBackdrop.switchTrack),
      ('orb', IyGlassBackdrop.orb),
      ('questionCard', IyGlassBackdrop.questionCard),
      ('overlay', IyGlassBackdrop.overlay),
    ]) {
      mapped['$p.backdrop.$name.blur'] = b.blur;
      mapped['$p.backdrop.$name.saturate'] = b.saturate;
    }
    for (var i = 0; i < camGlass.orb.stops.length; i++) {
      mapped['$p.orb.stops.$i'] = camGlass.orb.stops[i];
    }
  }
  {
    const p = 'themes.cam.gunduz';
    final g = IyGlass.forPalette(IyPalette.camDay).surface;
    mapped.addAll({
      '$p.bgTop': day.bgTop,
      '$p.bgMid': day.bgMid,
      '$p.bgBottom': day.bgBottom,
      '$p.latticeLine': day.cam!.latticeLine,
      '$p.lightWave': day.cam!.lightWave,
      '$p.text': day.text,
      '$p.textMuted': day.textMuted,
      '$p.glassFillTop': g.fillTop,
      '$p.glassHighlight': g.highlight,
      '$p.glassSubtleHighlight': IyGlass.forPalette(IyPalette.camDay)
          .subtle
          .highlight,
      '$p.glassFillBottom': g.fillBottom,
      '$p.glassBorder': g.border,
      '$p.nurStarOutline': day.cam!.nurStarOutline,
      '$p.accent': day.accent,
      '$p.accentStrong': day.accentStrong,
      '$p.gold': day.gold,
      '$p.success': day.success,
      '$p.error': day.error,
      '$p.warning': day.warning,
      '$p.scoreLiquid': day.scoreLiquid,
      '$p.scoreBonus': day.scoreBonus,
      '$p.overflowGlow': day.overflowGlow,
      '$p.orbBorder': IyGlass.forPalette(IyPalette.camDay).orb.border,
    });
  }

  // Cam zemini (Nur Örgüsü). Gündüz yalnızca renkleri listeler.
  {
    const p = 'themes.cam.zemin';
    mapped.addAll({
      '$p.cycle': IyNurOrguTokens.cycle,
      '$p.frameRate': IyNurOrguTokens.frameRate,
      '$p.stillAt': IyNurOrguTokens.stillAt,
      '$p.frameWidth': IyNurOrguTokens.frameWidth,
      '$p.frameHeight': IyNurOrguTokens.frameHeight,
      '$p.gradient.x2': IyNurOrguTokens.gradientX2,
      '$p.gradient.y2': IyNurOrguTokens.gradientY2,
      '$p.lattice.tile': IyNurOrguTokens.latticeTile,
      '$p.lattice.starRadius': IyNurOrguTokens.latticeStarRadius,
      '$p.lattice.nodeRadius': IyNurOrguTokens.latticeNodeRadius,
      '$p.lattice.strokeWidth': IyNurOrguTokens.latticeStrokeWidth,
      '$p.ring.duration': IyNurOrguTokens.ringDuration,
      '$p.ring.rise': IyNurOrguTokens.ringRise,
      '$p.blob.fade': IyNurOrguTokens.blobFade,
      '$p.sweep.start': IyNurOrguTokens.sweep.start,
      '$p.sweep.end': IyNurOrguTokens.sweep.end,
      '$p.sweep.fade': IyNurOrguTokens.sweep.fade,
      '$p.sweep.angle': IyNurOrguTokens.sweep.angle,
      '$p.sweep.pivot.0': IyNurOrguTokens.sweep.pivot.$1,
      '$p.sweep.pivot.1': IyNurOrguTokens.sweep.pivot.$2,
      '$p.sweep.fromX': IyNurOrguTokens.sweep.fromX,
      '$p.sweep.toX': IyNurOrguTokens.sweep.toX,
      '$p.sweep.y': IyNurOrguTokens.sweep.y,
      '$p.sweep.width': IyNurOrguTokens.sweep.width,
      '$p.sweep.height': IyNurOrguTokens.sweep.height,
      '$p.sparkleFade': IyNurOrguTokens.sparkleFade,
      '$p.nurStarTurn': IyNurOrguTokens.nurStarTurn,
      '$p.pulse.rise': IyNurOrguTokens.pulseRise,
      '$p.pulse.fall': IyNurOrguTokens.pulseFall,
      '$p.pulse.scale': IyNurOrguTokens.pulseScale,
      '$p.pulse.glowBase': IyNurOrguTokens.pulseGlowBase,
      '$p.facetStrokeWidth': IyNurOrguTokens.facetStrokeWidth,
      '$p.outlineWidth': IyNurOrguTokens.outlineWidth,
      '$p.twinkle.base': IyNurOrguTokens.twinkleBase,
      '$p.twinkle.peak': IyNurOrguTokens.twinklePeak,
      '$p.twinkle.slowdown': IyNurOrguTokens.twinkleSlowdown,
      '$p.hatem.radius': IyNurOrguTokens.hatemRadius,
      '$p.hatem.strokeWidth': IyNurOrguTokens.hatemStrokeWidth,
      '$p.vignette.cx': IyNurOrguTokens.vignetteCx,
      '$p.vignette.cy': IyNurOrguTokens.vignetteCy,
      '$p.vignette.r': IyNurOrguTokens.vignetteR,
      '$p.vignette.stop': IyNurOrguTokens.vignetteStop,
    });
    void list(String key, List<Object?> values) {
      for (var i = 0; i < values.length; i++) {
        mapped['$p.$key.$i'] = values[i];
      }
    }

    list('gradient.stops', IyNurOrguTokens.gradientStops);
    list('auroraEase', IyNurOrguTokens.auroraEase);
    list('ring.stops', IyNurOrguTokens.ringStops);
    list('blob.stops', IyNurOrguTokens.blobStops);
    list('blob.alphas', IyNurOrguTokens.blobAlphas);
    list('twinkle.keyTimes', IyNurOrguTokens.twinkleKeyTimes);
    list('pulse.ease', IyNurOrguTokens.pulseEase);
    list('hatem.opacity', IyNurOrguTokens.hatemOpacity);
    for (var i = 0; i < IyNurOrguTokens.aurora.length; i++) {
      final a = IyNurOrguTokens.aurora[i];
      mapped.addAll({
        '$p.aurora.$i.cx': a.cx,
        '$p.aurora.$i.cy': a.cy,
        '$p.aurora.$i.r': a.r,
        '$p.aurora.$i.dx': a.dx,
        '$p.aurora.$i.dy': a.dy,
        '$p.aurora.$i.period': a.period,
      });
    }
    for (var i = 0; i < IyNurOrguTokens.rings.length; i++) {
      mapped['$p.rings.$i.star'] = IyNurOrguTokens.rings[i].star;
      mapped['$p.rings.$i.start'] = IyNurOrguTokens.rings[i].start;
    }
    for (var i = 0; i < IyNurOrguTokens.paths.length; i++) {
      final w = IyNurOrguTokens.paths[i];
      mapped.addAll({
        '$p.paths.$i.from.0': w.from.$1,
        '$p.paths.$i.from.1': w.from.$2,
        '$p.paths.$i.to.0': w.to.$1,
        '$p.paths.$i.to.1': w.to.$2,
        '$p.paths.$i.start': w.start,
        '$p.paths.$i.end': w.end,
        '$p.paths.$i.radius': w.radius,
      });
    }
    for (var i = 0; i < IyNurOrguTokens.nurStars.length; i++) {
      final s = IyNurOrguTokens.nurStars[i];
      mapped.addAll({
        '$p.nurStars.$i.x': s.x,
        '$p.nurStars.$i.y': s.y,
        '$p.nurStars.$i.scale': s.scale,
        '$p.nurStars.$i.glowRadius': s.glowRadius,
        '$p.nurStars.$i.spin': s.spin,
        '$p.nurStars.$i.ringRadius': s.ringRadius,
      });
    }
    for (var i = 0; i < IyNurOrguTokens.facetStars.length; i++) {
      final s = IyNurOrguTokens.facetStars[i];
      mapped.addAll({
        '$p.facetStars.$i.x': s.x,
        '$p.facetStars.$i.y': s.y,
        '$p.facetStars.$i.scale': s.scale,
        '$p.facetStars.$i.period': s.period,
        '$p.facetStars.$i.offset': s.offset,
      });
    }
    for (var i = 0; i < IyNurOrguTokens.hatems.length; i++) {
      final h = IyNurOrguTokens.hatems[i];
      mapped.addAll({
        '$p.hatems.$i.x': h.x,
        '$p.hatems.$i.y': h.y,
        '$p.hatems.$i.period': h.period,
        '$p.hatems.$i.offset': h.offset,
      });
    }

    void looks(String prefix, IyCamZeminLook l) {
      mapped.addAll({
        '$prefix.color.latticeLit': l.latticeLit,
        '$prefix.color.glow': l.glow,
        '$prefix.color.hatem': l.hatem,
        '$prefix.color.vignette': l.vignette,
        '$prefix.color.textScrim': l.textScrim,
        '$prefix.latticeLitWidth': l.latticeLitWidth,
        '$prefix.lightGlow': l.lightGlow,
      });
      for (var i = 0; i < l.aurora.length; i++) {
        mapped['$prefix.color.aurora.$i'] = l.aurora[i];
      }
    }

    looks(p, IyCamZeminLook.night);
    looks('themes.cam.gunduz.zemin', IyCamZeminLook.day);
  }

  // Yıldızların zemine kaynaşması (kullanıcı kararı 2026-12-14).
  {
    const p = 'themes.cam.nurOrgu';
    mapped.addAll({
      '$p.starBlend': IyNurOrguTokens.starBlend,
      '$p.nurStarOpacity': IyNurOrguTokens.nurStarOpacity,
      '$p.facetStarOpacity': IyNurOrguTokens.facetStarOpacity,
      '$p.starTint.gece': IyCamZeminLook.night.starTint,
      '$p.starTint.gunduz': IyCamZeminLook.day.starTint,
    });
  }

  // shared.motifs
  {
    const n = 'shared.motifs.nurStar16';
    mapped.addAll({
      '$n.viewBox': IyNurStar16Tokens.viewBox,
      '$n.innerRadius': IyNurStar16Tokens.innerRadius,
      '$n.strokeWidth': IyNurStar16Tokens.strokeWidth,
    });
    for (var i = 0; i < IyNurStar16Tokens.tipRadii.length; i++) {
      mapped['$n.tipRadii.$i'] = IyNurStar16Tokens.tipRadii[i];
    }
    for (var i = 0; i < IyNurStar16Tokens.facets.length; i++) {
      mapped['$n.facets.$i'] = IyNurStar16Tokens.facets[i];
    }
    const f = 'shared.motifs.facetStar5';
    mapped.addAll({
      '$f.viewBox': IyFacetStar5Tokens.viewBox,
      '$f.tipRadius': IyFacetStar5Tokens.tipRadius,
      '$f.innerRadius': IyFacetStar5Tokens.innerRadius,
      '$f.strokeWidth': IyFacetStar5Tokens.strokeWidth,
    });
    for (var i = 0; i < IyFacetStar5Tokens.facets.length; i++) {
      mapped['$f.facets.$i'] = IyFacetStar5Tokens.facets[i];
    }
    mapped.addAll({
      'shared.motifs.oyunDesen.tile': IyOyunDesenTokens.tile,
      'shared.motifs.oyunDesen.radius': IyOyunDesenTokens.radius,
      'shared.motifs.oyunDesen.stroke': IyOyunDesenTokens.stroke,
      'shared.motifs.oyunDesen.strokeWidth': IyOyunDesenTokens.strokeWidth,
      'shared.motifs.oyunDesen.dot': IyOyunDesenTokens.dot,
      'shared.motifs.oyunDesen.dotRadius': IyOyunDesenTokens.dotRadius,
      'shared.motifs.oyunDesen.centerDotRadius':
          IyOyunDesenTokens.centerDotRadius,
      'shared.motifs.modernFiligran.tile': IyModernFiligranTokens.tile,
      'shared.motifs.modernFiligran.stroke': IyModernFiligranTokens.stroke,
      'shared.motifs.modernFiligran.strokeWidth':
          IyModernFiligranTokens.strokeWidth,
      'shared.motifs.modernFiligran.outerRadius':
          IyModernFiligranTokens.outerRadius,
      'shared.motifs.modernFiligran.midRadius':
          IyModernFiligranTokens.midRadius,
      'shared.motifs.modernFiligran.circleRadius':
          IyModernFiligranTokens.circleRadius,
      'shared.motifs.modernFiligran.innerRadius':
          IyModernFiligranTokens.innerRadius,
      'shared.motifs.modernFiligran.screenEdge':
          IyModernFiligranTokens.screenEdge,
      'shared.motifs.modernFiligran.screenOriginX':
          IyModernFiligranTokens.screenOrigin.dx,
      'shared.motifs.modernFiligran.screenOriginY':
          IyModernFiligranTokens.screenOrigin.dy,
    });
  }

  // oyun
  typeEntries('themes.oyun', IyType.forPalette(IyPalette.oyun), arabic: false);
  radii('themes.oyun', IyRadii.forPalette(IyPalette.oyun), [
    'chip',
    'button',
    'card',
    'tile',
  ]);
  {
    const p = 'themes.oyun.color';
    final o = oyun.oyun!;
    mapped.addAll({
      '$p.bg': oyun.bgTop,
      '$p.surface': oyun.surface,
      '$p.surfaceShadow': o.surfaceShadow,
      '$p.surfaceSoft': oyun.surfaceSoft,
      '$p.surfaceSoftShadow': o.surfaceSoftShadow,
      '$p.text': oyun.text,
      '$p.textMuted': oyun.textMuted,
      '$p.onBg': oyun.onBackground,
      '$p.green': o.green,
      '$p.greenShadow': o.greenShadow,
      '$p.yellow': o.yellow,
      '$p.yellowShadow': o.yellowShadow,
      '$p.turquoise': o.turquoise,
      '$p.turquoiseShadow': o.turquoiseShadow,
      '$p.pink': o.pink,
      '$p.pinkShadow': o.pinkShadow,
      '$p.blue': o.blue,
      '$p.orange': o.orange,
      '$p.purple': o.purple,
      '$p.purpleShadow': o.purpleShadow,
      '$p.correct': o.correct,
      '$p.correctShadow': o.correctShadow,
      '$p.wrong': o.wrong,
      '$p.wrongShadow': o.wrongShadow,
      '$p.goldTop': o.goldTop,
      '$p.goldMid': o.goldMid,
      '$p.goldBottom': o.goldBottom,
      '$p.timerLow': o.timerLow,
      '$p.scoreLiquid': oyun.scoreLiquid,
      '$p.scoreBonus': oyun.scoreBonus,
      '$p.overflowGlow': oyun.overflowGlow,
    });
    for (var i = 0; i < o.streakLadder.length; i++) {
      mapped['$p.streakLadder.$i'] = o.streakLadder[i];
    }
    mapped.addAll({
      'themes.oyun.depth.button': oyunShadows.depthButton,
      'themes.oyun.depth.buttonLarge': oyunShadows.depthButtonLarge,
      'themes.oyun.depth.card': oyunShadows.depthCard,
      'themes.oyun.depth.startButton': oyunShadows.depthStartButton,
    });
  }

  // modern
  typeEntries(
    'themes.modern',
    IyType.forPalette(IyPalette.modern),
    arabic: false,
  );
  radii('themes.modern', IyRadii.forPalette(IyPalette.modern), [
    'chip',
    'button',
    'card',
    'field',
  ]);
  {
    const p = 'themes.modern.color';
    final m = modern.modern!;
    mapped.addAll({
      '$p.bg': modern.bgTop,
      '$p.surface': modern.surface,
      '$p.border': modern.border,
      '$p.hairline': m.hairline,
      '$p.text': modern.text,
      '$p.textMuted': modern.textMuted,
      '$p.accent': modern.accent,
      '$p.accentDark': modern.accentStrong,
      '$p.accentSoft': m.accentSoft,
      '$p.success': modern.success,
      '$p.successSoft': m.successSoft,
      '$p.error': modern.error,
      '$p.errorSoft': m.errorSoft,
      '$p.warning': modern.warning,
      '$p.warningSoft': m.warningSoft,
      '$p.scoreLiquid': modern.scoreLiquid,
      '$p.scoreBonus': modern.scoreBonus,
      '$p.overflowGlow': modern.overflowGlow,
      'themes.modern.shadow.card': modernShadows.card.single,
      'themes.modern.shadow.sheet': modernShadows.sheet.single,
    });
  }

  Map<String, Object?> scoreMap(String p, IyScoreLook s) {
    final m = <String, Object?>{};
    void list(String key, List<Object?> values) {
      for (var i = 0; i < values.length; i++) {
        m['$key.$i'] = values[i];
      }
    }

    void keys(String key, List<(double, double)> values) {
      for (var i = 0; i < values.length; i++) {
        m['$key.$i.0'] = values[i].$1;
        m['$key.$i.1'] = values[i].$2;
      }
    }

    final h = s.header;
    m.addAll({
      'header.rowHeight': h.rowHeight,
      'header.rowGap': h.rowGap,
      'header.gap': h.gap,
      'header.iconSize': h.iconSize,
      'header.iconStroke': h.iconStroke,
      'header.iconStrokeWidth': h.iconStrokeWidth,
      'header.labelSize': h.labelSize,
      'header.labelWeight': h.labelWeight,
      'header.labelColor': h.labelColor,
      'header.numberSize': h.numberSize,
      'header.numberWeight': h.numberWeight,
      'header.numberFont': h.numberFont.name,
      'header.numberTabular': h.numberTabular,
    });
    list('header.iconFill', h.iconFill);
    list('header.iconStops', h.iconStops);

    final t = s.tag;
    m.addAll({
      'tag.text': t.text,
      'tag.border': t.border,
      'tag.borderWidth': t.borderWidth,
      'tag.shadow': t.shadow,
      'tag.size': t.size,
      'tag.weight': t.weight,
      'tag.font': t.font.name,
      'tag.padH': t.padH,
      'tag.padV': t.padV,
      'tag.minHeight': t.minHeight,
      'tag.upper': t.upper,
    });
    list('tag.fill', t.fill);

    final b = s.bar;
    m.addAll({
      'bar.height': b.height,
      'bar.inset': b.inset,
      'bar.track': b.track,
      'bar.trackBorder': b.trackBorder,
      'bar.trackBorderWidth': b.trackBorderWidth,
      'bar.trackInset': b.trackInset,
      'bar.trackInsetHeight': b.trackInsetHeight,
      'bar.trackSolid': b.trackSolid,
      'bar.rawEdge': b.rawEdge,
      'bar.rawGlow': b.rawGlow,
      'bar.rawGlowBlur': b.rawGlowBlur,
      'bar.bonusEdge': b.bonusEdge,
      'bar.bonusGlow': b.bonusGlow,
      'bar.bonusGlowBlur': b.bonusGlowBlur,
      'bar.edgeHeight': b.edgeHeight,
      'bar.overflowFeather': b.overflowFeather,
      'bar.overflowEdge': b.overflowEdge,
      'bar.overflowEdgeWidth': b.overflowEdgeWidth,
      'bar.pulseMin': b.pulseMin,
      'bar.pulseMax': b.pulseMax,
      'bar.pulseBlurMin': b.pulseBlurMin,
      'bar.pulseBlurMax': b.pulseBlurMax,
      'bar.leadGlow': b.leadGlow,
      'bar.leadWidth': b.leadWidth,
      'bar.leadRest': b.leadRest,
      'bar.leadSolidWidth': b.leadSolidWidth,
      'bar.frontEdge': b.frontEdge,
      'bar.frontEdgeWidth': b.frontEdgeWidth,
      'bar.highlight': b.highlight,
      'bar.highlightInset': b.highlightInset,
      'bar.highlightTop': b.highlightTop,
      'bar.highlightHeight': b.highlightHeight,
      'bar.highlightOnFill': b.highlightOnFill,
      'bar.slice': b.slice,
      'bar.sliceWidth': b.sliceWidth,
      'bar.sweep': b.sweep,
      'bar.sweepWidth': b.sweepWidth,
      'bar.sweepSkew': b.sweepSkew,
    });
    list('bar.raw', b.raw);
    list('bar.rawStops', b.rawStops);
    list('bar.bonus', b.bonus);
    list('bar.bonusStops', b.bonusStops);
    list('bar.overflow', b.overflow);
    list('bar.overflowStops', b.overflowStops);

    final st = s.star;
    m.addAll({
      'star.size': st.size,
      'star.centerY': st.centerY,
      'star.off': st.off,
      'star.offFill': st.offFill,
      'star.offWidth': st.offWidth,
      'star.outline': st.outline,
      'star.outlineWidth': st.outlineWidth,
      'star.facet': st.facet,
      'star.facetRatio': st.facetRatio,
      'star.glow': st.glow,
      'star.glowRadius': st.glowRadius,
      'star.burst': st.burst,
      'star.burstWidth': st.burstWidth,
      'star.turnDeg': st.turnDeg,
    });
    list('star.on', st.on);
    list('star.onStops', st.onStops);
    list('star.burstScale', st.burstScale);
    keys('star.popScale', st.popScale);

    final g = s.badge;
    m.addAll({
      'badge.height': g.height,
      'badge.minWidth': g.minWidth,
      'badge.padStart': g.padStart,
      'badge.padEnd': g.padEnd,
      'badge.gap': g.gap,
      'badge.textSize': g.textSize,
      'badge.textWeight': g.textWeight,
      'badge.font': g.font.name,
      'badge.tracking': g.tracking,
      'badge.text': g.text,
      'badge.textMax': g.textMax,
      'badge.ladder': g.ladder,
      'badge.border': g.border,
      'badge.borderMax': g.borderMax,
      'badge.borderWidth': g.borderWidth,
      'badge.outline': g.outline,
      'badge.outlineWidth': g.outlineWidth,
      'badge.shadow': g.shadow,
      'badge.insetHighlight': g.insetHighlight,
      'badge.starFrom': g.starFrom,
      'badge.starTo': g.starTo,
      'badge.starOpacity': g.starOpacity,
      'badge.glow': g.glow,
      'badge.glowBlurMax': g.glowBlurMax,
      'badge.halo': g.halo,
      'badge.haloScale': g.haloScale,
      'badge.haloSpin': g.haloSpin.inMilliseconds,
      'badge.maxGlow': g.maxGlow,
      'badge.maxBlurMin': g.maxBlurMin,
      'badge.maxBlurMax': g.maxBlurMax,
      'badge.maxScale': g.maxScale,
      'badge.maxSpread': g.maxSpread,
      'badge.maxCycle': g.maxCycle.inMilliseconds,
      'badge.dotSize': g.dotSize,
      'badge.dotGap': g.dotGap,
      'badge.dotTop': g.dotTop,
      'badge.dotOn': g.dotOn,
      'badge.dotOff': g.dotOff,
      'badge.dotOutline': g.dotOutline,
      'badge.dotOutlineWidth': g.dotOutlineWidth,
    });
    list('badge.fill', g.fill);
    list('badge.fillStops', g.fillStops);
    list('badge.fillMax', g.fillMax);
    list('badge.fillMaxStops', g.fillMaxStops);
    keys('badge.pop', g.pop);
    keys('badge.popTurn', g.popTurn);
    final flame = g.flame;
    if (flame != null) {
      m.addAll({
        'badge.flame.size': flame.size,
        'badge.flame.stroke': flame.stroke,
        'badge.flame.strokeWidth': flame.strokeWidth,
        'badge.flame.cycle': flame.cycle.inMilliseconds,
        'badge.flame.scale': flame.scale,
        'badge.flame.turn': flame.turn,
      });
      list('badge.flame.fill', flame.fill);
      list('badge.flame.stops', flame.stops);
    }
    final fx = g.fx;
    if (fx != null) {
      m.addAll({
        'badge.fx.kind': fx.spark ? 'spark' : 'ripple',
        'badge.fx.color': fx.color,
        'badge.fx.glow': fx.glow,
        'badge.fx.size': fx.size,
        'badge.fx.travel': fx.travel,
        'badge.fx.duration': fx.duration.inMilliseconds,
      });
      list('badge.fx.scale', fx.scale);
    }

    final d = s.drop;
    m.addAll({
      'drop.width': d.width,
      'drop.height': d.height,
      'drop.stroke': d.stroke,
      'drop.strokeWidth': d.strokeWidth,
      'drop.shine': d.shine,
      'drop.glow': d.glow,
      'drop.glowBlur': d.glowBlur,
      'drop.round': d.round,
      'drop.lift': d.lift,
      'drop.land': d.land,
      'drop.splashWidth': d.splashWidth,
      'drop.splashHeight': d.splashHeight,
      'drop.splashBorder': d.splashBorder,
      'drop.splashBorderWidth': d.splashBorderWidth,
      'drop.splashGlow': d.splashGlow,
      'drop.splashGlowBlur': d.splashGlowBlur,
      'drop.splashTop': d.splashTop,
      'drop.splashPeak': d.splashPeak,
    });
    list('drop.fill', d.fill);
    list('drop.stops', d.stops);
    list('drop.splashScale', d.splashScale);
    return {for (final e in m.entries) '$p.score.${e.key}': e.value};
  }

  Map<String, Object?> componentMap(String p, IyComponents c) {
    final m = <String, Object?>{
      'buttonHeight': c.buttonHeight,
      'buttonRadius': c.buttonRadius,
      'buttonLabelSize': c.buttonLabelSize,
      'secondaryHeight': c.secondaryHeight,
      'secondaryRadius': c.secondaryRadius,
      'chipHeight': c.chipHeight,
      'chipLabelSize': c.chipLabelSize,
      'chipDepth': c.chipDepth,
      'segmentedHeight': c.segmentedHeight,
      'segmentedRadius': c.segmentedRadius,
      'segmentedPadding': c.segmentedPadding,
      'segmentedGap': c.segmentedGap,
      'segmentedTrackRadius': c.segmentedTrackRadius,
      'segmentedLabelSize': c.segmentedLabelSize,
      'segmentedDepth': c.segmentedDepth,
      'switchWidth': c.switchWidth,
      'switchHeight': c.switchHeight,
      'switchKnob': c.switchKnob,
      'stepperButton': c.stepperButton,
      'stepperValueWidth': c.stepperValueWidth,
      'stepperValueSize': c.stepperValueSize,
      'fieldHeight': c.fieldHeight,
      'fieldRadius': c.fieldRadius,
      'fieldBorderWidth': c.fieldBorderWidth,
      'fieldTextSize': c.fieldTextSize,
      'fieldNumericTextSize': c.fieldNumericTextSize,
      'feedbackHeight': c.feedbackHeight,
      'feedbackRadius': c.feedbackRadius,
      'feedbackLabelSize': c.feedbackLabelSize,
      'timerHeight': c.timerHeight,
      'timerPadding': c.timerPadding,
      'timerLowThreshold': c.timerLowThreshold,
      'answerHeight': c.answerHeight,
      'answerRadius': c.answerRadius,
      'answerKeySize': c.answerKeySize,
      'answerLabelSize': c.answerLabelSize,
      'countdownSize': c.countdownSize,
      'countdownNumberSize': c.countdownNumberSize,
      'startSize': c.startSize,
      'startRing': c.startRing,
      'startLabelSize': c.startLabelSize,
      'readingOpacity': c.readingOpacity,
      'dimOpacity': c.dimOpacity,
      'readingTextOpacity': c.readingTextOpacity,
      'dimTextOpacity': c.dimTextOpacity,
      'fieldFill': c.fieldFill,
      'fieldBorder': c.fieldBorder,
      'fieldFillNumeric': c.fieldFillNumeric,
      'fieldBorderNumeric': c.fieldBorderNumeric,
      'fieldFocusBorder': c.fieldFocusBorder,
      'switchOnTrack': c.switchOnTrack,
      'switchOnEdge': c.switchOnEdge,
      'switchOffTrack': c.switchOffTrack,
      'switchOffEdge': c.switchOffEdge,
      'switchKnobColor': c.switchKnobColor,
      'switchKnobEnd': c.switchKnobEnd,
      'switchKnobShadow': c.switchKnobShadow,
      'switchOnGlow': c.switchOnGlow,
      'segmentedSelectedShadow': c.segmentedSelectedShadow,
      'segmentedTrack': c.segmentedTrack,
      'segmentedSelectedFill': c.segmentedSelectedFill,
      'segmentedSelectedEdge': c.segmentedSelectedEdge,
      'segmentedSelectedText': c.segmentedSelectedText,
      'segmentedUnselectedText': c.segmentedUnselectedText,
      'timerTrack': c.timerTrack,
      'timerFill': c.timerFill,
      'timerFillEnd': c.timerFillEnd,
      'timerLowFill': c.timerLowFill,
      'timerLowFillEnd': c.timerLowFillEnd,
      'timerGlow': c.timerGlow,
      'timerLowGlow': c.timerLowGlow,
      'startHighlight': c.startHighlight,
      'startRingTrack': c.startRingTrack,
      'startShadow': c.startShadow,
      'startHalo': c.startHalo,
      'keyFill': c.keyFill,
      'keyBorder': c.keyBorder,
      'keyText': c.keyText,
      'keyResultFill': c.keyResultFill,
      'keyResultBorder': c.keyResultBorder,
      'keyCorrectText': c.keyCorrectText,
      'keyWrongText': c.keyWrongText,
    };
    void looks(String group, Map<String, IyTileLook> byName) {
      byName.forEach((name, l) {
        m['$group.$name.fill'] = l.fill;
        m['$group.$name.fillEnd'] = l.fillEnd;
        m['$group.$name.border'] = l.border;
        m['$group.$name.borderWidth'] = l.borderWidth;
        m['$group.$name.edge'] = l.edge;
        m['$group.$name.text'] = l.text;
        m['$group.$name.highlight'] = l.highlight;
      });
    }

    looks('answer', {
      'idle': c.answerIdle,
      'correct': c.answerCorrect,
      'reveal': c.answerReveal,
      'wrong': c.answerWrong,
      'dim': c.answerDim,
    });
    looks('feedback', {
      'correct': c.feedbackCorrect,
      'wrong': c.feedbackWrong,
      'late': c.feedbackLate,
    });
    return {for (final e in m.entries) '$p.component.${e.key}': e.value};
  }

  // Bileşen tokenları. Gündüz yalnızca geceden farklı olanları listeler.
  mapped
    ..addAll(
      componentMap('themes.oyun', IyComponents.forPalette(IyPalette.oyun)),
    )
    ..addAll(
      componentMap('themes.cam', IyComponents.forPalette(IyPalette.camNight)),
    )
    ..addAll(
      componentMap('themes.modern', IyComponents.forPalette(IyPalette.modern)),
    )
    ..addEntries(
      componentMap(
        'themes.cam.gunduz',
        IyComponents.forPalette(IyPalette.camDay),
      ).entries.where((e) => leaves.containsKey(e.key)),
    );

  // Puan barı, seri rozeti ve bonus damlası. Gündüz yalnızca geceden farklı
  // olanları listeler.
  mapped
    ..addAll(scoreMap('themes.oyun', IyScoreLook.forPalette(IyPalette.oyun)))
    ..addAll(scoreMap('themes.cam', IyScoreLook.forPalette(IyPalette.camNight)))
    ..addAll(
      scoreMap('themes.modern', IyScoreLook.forPalette(IyPalette.modern)),
    )
    ..addEntries(
      scoreMap(
        'themes.cam.gunduz',
        IyScoreLook.forPalette(IyPalette.camDay),
      ).entries.where((e) => leaves.containsKey(e.key)),
    );

  Map<String, Object?> shellMap(String p, IyShellLook s) {
    final m = <String, Object?>{
      'avatarFill': s.avatarFill,
      'avatarBorder': s.avatarBorder,
      'avatarBorderWidth': s.avatarBorderWidth,
      'avatarSelectedRingWidth': s.avatarSelectedRingWidth,
      'pickerAvatarSize': s.pickerAvatarSize,
      'pickerGap': s.pickerGap,
      'pickerColumns': s.pickerColumns,
      'navBox.kind': s.navBox.kind.name,
      'navBox.fill': s.navBox.fill,
      'navBox.fillEnd': s.navBox.fillEnd,
      'navBox.border': s.navBox.border,
      'navBox.borderWidth': s.navBox.borderWidth,
      'navBox.edge': s.navBox.edge,
      'navBox.edgeDepth': s.navBox.edgeDepth,
      'navBox.radius': s.navBox.radius,
      'navSelectedBox.kind': s.navSelectedBox.kind.name,
      'navSelectedBox.fill': s.navSelectedBox.fill,
      'navSelectedBox.fillEnd': s.navSelectedBox.fillEnd,
      'navSelectedBox.border': s.navSelectedBox.border,
      'navSelectedBox.borderWidth': s.navSelectedBox.borderWidth,
      'navSelectedBox.edge': s.navSelectedBox.edge,
      'navSelectedBox.edgeDepth': s.navSelectedBox.edgeDepth,
      'navSelectedBox.radius': s.navSelectedBox.radius,
      'navTopBorder': s.navTopBorder,
      'navTopBorderWidth': s.navTopBorderWidth,
      'navPadding': s.navPadding,
      'navPaddingTop': s.navPaddingTop,
      'navItemPadH': s.navItemPadH,
      'navItemPadV': s.navItemPadV,
      'navItemGap': s.navItemGap,
      'navSelectedText': s.navSelectedText,
      'navUnselectedText': s.navUnselectedText,
      'navLabelSize': s.navLabelSize,
      'navSelectedWeight': s.navSelectedWeight,
      'navUnselectedWeight': s.navUnselectedWeight,
      'navIconSize': s.navIconSize,
      'navIconStroke': s.navIconStroke,
      'podiumFirstRing': s.podiumFirstRing,
      'podiumRing': s.podiumRing,
      'podiumRingBorder': s.podiumRingBorder,
      'podiumRingShadow': s.podiumRingShadow,
      'podiumGlowBlurFirst': s.podiumGlowBlurFirst,
      'podiumGlowBlur': s.podiumGlowBlur,
      'podiumGlowAlphaFirst': s.podiumGlowAlphaFirst,
      'podiumGlowAlpha': s.podiumGlowAlpha,
      'podiumRingFillAlpha': s.podiumRingFillAlpha,
      'podiumBase1': s.podiumBase1,
      'podiumBase2': s.podiumBase2,
      'podiumBase3': s.podiumBase3,
      'podiumBaseRadiusTop': s.podiumBaseRadiusTop,
      'podiumBaseRadiusBottom': s.podiumBaseRadiusBottom,
      'podiumBasePadTop': s.podiumBasePadTop,
      'podiumBaseInset': s.podiumBaseInset,
      'podiumFillAlphaTop': s.podiumFillAlphaTop,
      'podiumFillAlphaBottom': s.podiumFillAlphaBottom,
      'podiumBorderAlpha': s.podiumBorderAlpha,
      'podiumHighlight': s.podiumHighlight,
      'podiumValuePill': s.podiumValuePill,
      'podiumRankSize': s.podiumRankSize,
      'podiumNameSize': s.podiumNameSize,
      'podiumNameWeight': s.podiumNameWeight,
      'podiumNameMinHeight': s.podiumNameMinHeight,
      'podiumValueSize': s.podiumValueSize,
      'podiumValueWeight': s.podiumValueWeight,
      'podiumGap': s.podiumGap,
      'podiumValuePadH': s.podiumValuePadH,
      'podiumValuePadV': s.podiumValuePadV,
      'medal1Face': s.medal1Face,
      'medal1Edge': s.medal1Edge,
      'medal2Face': s.medal2Face,
      'medal2Edge': s.medal2Edge,
      'medal3Face': s.medal3Face,
      'medal3Edge': s.medal3Edge,
      'rowMinHeight': s.rowMinHeight,
      'rowGap': s.rowGap,
      'rowDivider': s.rowDivider,
      'rowDividerWidth': s.rowDividerWidth,
      'rowRankWidth': s.rowRankWidth,
      'rowRankSize': s.rowRankSize,
      'rowRankWeight': s.rowRankWeight,
      'rowRankBadge': s.rowRankBadge,
      'rowAvatarSize': s.rowAvatarSize,
      'rowNameSize': s.rowNameSize,
      'rowNameWeight': s.rowNameWeight,
      'rowSubSize': s.rowSubSize,
      'rowSubWeight': s.rowSubWeight,
      'rowValueSize': s.rowValueSize,
      'rowValueWeight': s.rowValueWeight,
      'meBox.kind': s.meBox.kind.name,
      'meBox.fill': s.meBox.fill,
      'meBox.fillEnd': s.meBox.fillEnd,
      'meBox.border': s.meBox.border,
      'meBox.borderWidth': s.meBox.borderWidth,
      'meBox.edge': s.meBox.edge,
      'meBox.edgeDepth': s.meBox.edgeDepth,
      'meBox.radius': s.meBox.radius,
      'meMinHeight': s.meMinHeight,
      'mePadH': s.mePadH,
      'meRankSize': s.meRankSize,
      'meRankMinWidth': s.meRankMinWidth,
      'meNameWeight': s.meNameWeight,
      'meValueSize': s.meValueSize,
      'meRankText': s.meRankText,
      'meSubText': s.meSubText,
      'sheetScrim': s.sheetScrim,
      'sheetFill': s.sheetFill,
      'sheetFillEnd': s.sheetFillEnd,
      'sheetBorderTop': s.sheetBorderTop,
      'sheetBorderTopWidth': s.sheetBorderTopWidth,
      'sheetShadow': s.sheetShadow,
      'sheetRadius': s.sheetRadius,
      'sheetPadTop': s.sheetPadTop,
      'sheetPadH': s.sheetPadH,
      'sheetPadBottom': s.sheetPadBottom,
      'sheetGap': s.sheetGap,
      'sheetItemGap': s.sheetItemGap,
      'sheetTitleGap': s.sheetTitleGap,
      'sheetHandleWidth': s.sheetHandleWidth,
      'sheetHandleHeight': s.sheetHandleHeight,
      'sheetHandle': s.sheetHandle,
      'sheetTitleSize': s.sheetTitleSize,
      'sheetTitleWeight': s.sheetTitleWeight,
      'sourceSize': s.sourceSize,
      'sourceWeight': s.sourceWeight,
      'sourcePadH': s.sourcePadH,
      'sourcePadV': s.sourcePadV,
      'sourceDeviceText': s.sourceDeviceText,
      'sourceDeviceFill': s.sourceDeviceFill,
      'sourceDeviceBorder': s.sourceDeviceBorder,
      'sourceOnlineText': s.sourceOnlineText,
      'sourceOnlineFill': s.sourceOnlineFill,
      'sourceOnlineBorder': s.sourceOnlineBorder,
      'iconButtonBox.kind': s.iconButtonBox.kind.name,
      'iconButtonBox.fill': s.iconButtonBox.fill,
      'iconButtonBox.fillEnd': s.iconButtonBox.fillEnd,
      'iconButtonBox.border': s.iconButtonBox.border,
      'iconButtonBox.borderWidth': s.iconButtonBox.borderWidth,
      'iconButtonBox.edge': s.iconButtonBox.edge,
      'iconButtonBox.edgeDepth': s.iconButtonBox.edgeDepth,
      'iconButtonBox.radius': s.iconButtonBox.radius,
      'iconButtonSize': s.iconButtonSize,
      'iconButtonGlyph': s.iconButtonGlyph,
      'iconButtonStroke': s.iconButtonStroke,
      'headIconBox.kind': s.headIconBox.kind.name,
      'headIconBox.fill': s.headIconBox.fill,
      'headIconBox.fillEnd': s.headIconBox.fillEnd,
      'headIconBox.border': s.headIconBox.border,
      'headIconBox.borderWidth': s.headIconBox.borderWidth,
      'headIconBox.edge': s.headIconBox.edge,
      'headIconBox.edgeDepth': s.headIconBox.edgeDepth,
      'headIconBox.radius': s.headIconBox.radius,
      'headIconSize': s.headIconSize,
      'headIconGlyph': s.headIconGlyph,
      'headIconColor': s.headIconColor,
      'headIconStroke': s.headIconStroke,
      'nurBox.kind': s.nurBox.kind.name,
      'nurBox.fill': s.nurBox.fill,
      'nurBox.fillEnd': s.nurBox.fillEnd,
      'nurBox.border': s.nurBox.border,
      'nurBox.borderWidth': s.nurBox.borderWidth,
      'nurBox.edge': s.nurBox.edge,
      'nurBox.edgeDepth': s.nurBox.edgeDepth,
      'nurBox.radius': s.nurBox.radius,
      'nurSize': s.nurSize,
      'nurGlyph': s.nurGlyph,
      'nurStroke': s.nurStroke,
      'nurFlame': s.nurFlame,
      'balloonFill': s.balloonFill,
      'balloonRadius': s.balloonRadius,
      'balloonTail': s.balloonTail,
      'balloonPadH': s.balloonPadH,
      'balloonPadV': s.balloonPadV,
      'balloonTextSize': s.balloonTextSize,
      'balloonTextWeight': s.balloonTextWeight,
      'panelBox.kind': s.panelBox.kind.name,
      'panelBox.fill': s.panelBox.fill,
      'panelBox.fillEnd': s.panelBox.fillEnd,
      'panelBox.border': s.panelBox.border,
      'panelBox.borderWidth': s.panelBox.borderWidth,
      'panelBox.edge': s.panelBox.edge,
      'panelBox.edgeDepth': s.panelBox.edgeDepth,
      'panelBox.radius': s.panelBox.radius,
      'panelPad': s.panelPad,
      'panelGap': s.panelGap,
      'quoteSize': s.quoteSize,
      'quoteWeight': s.quoteWeight,
      'inputBox.kind': s.inputBox.kind.name,
      'inputBox.fill': s.inputBox.fill,
      'inputBox.fillEnd': s.inputBox.fillEnd,
      'inputBox.border': s.inputBox.border,
      'inputBox.borderWidth': s.inputBox.borderWidth,
      'inputBox.edge': s.inputBox.edge,
      'inputBox.edgeDepth': s.inputBox.edgeDepth,
      'inputBox.radius': s.inputBox.radius,
      'inputHeight': s.inputHeight,
      'inputPadStart': s.inputPadStart,
      'inputPadEnd': s.inputPadEnd,
      'inputInset': s.inputInset,
      'inputInsetColor': s.inputInsetColor,
      'inputTextSize': s.inputTextSize,
      'inputTextWeight': s.inputTextWeight,
      'sendBox.kind': s.sendBox.kind.name,
      'sendBox.fill': s.sendBox.fill,
      'sendBox.fillEnd': s.sendBox.fillEnd,
      'sendBox.border': s.sendBox.border,
      'sendBox.borderWidth': s.sendBox.borderWidth,
      'sendBox.edge': s.sendBox.edge,
      'sendBox.edgeDepth': s.sendBox.edgeDepth,
      'sendBox.radius': s.sendBox.radius,
      'sendSize': s.sendSize,
      'sendGlyph': s.sendGlyph,
      'sendIcon': s.sendIcon,
      'chipBox.kind': s.chipBox.kind.name,
      'chipBox.fill': s.chipBox.fill,
      'chipBox.fillEnd': s.chipBox.fillEnd,
      'chipBox.border': s.chipBox.border,
      'chipBox.borderWidth': s.chipBox.borderWidth,
      'chipBox.edge': s.chipBox.edge,
      'chipBox.edgeDepth': s.chipBox.edgeDepth,
      'chipBox.radius': s.chipBox.radius,
      'chipPadH': s.chipPadH,
      'chipTextSize': s.chipTextSize,
      'chipTextWeight': s.chipTextWeight,
      'chipsFadeStart': s.chipsFadeStart,
      'rowsBox.kind': s.rowsBox.kind.name,
      'rowsBox.fill': s.rowsBox.fill,
      'rowsBox.fillEnd': s.rowsBox.fillEnd,
      'rowsBox.border': s.rowsBox.border,
      'rowsBox.borderWidth': s.rowsBox.borderWidth,
      'rowsBox.edge': s.rowsBox.edge,
      'rowsBox.edgeDepth': s.rowsBox.edgeDepth,
      'rowsBox.radius': s.rowsBox.radius,
      'rowsPadH': s.rowsPadH,
      'rowsPadV': s.rowsPadV,
      'rowsRowMinHeight': s.rowsRowMinHeight,
      'rowsRowPadV': s.rowsRowPadV,
      'rowsDivider': s.rowsDivider,
      'rowsDividerWidth': s.rowsDividerWidth,
      'rowsLabelText': s.rowsLabelText,
      'rowsLabelSize': s.rowsLabelSize,
      'rowsLabelWeight': s.rowsLabelWeight,
      'rowsValueSize': s.rowsValueSize,
      'rowsValueWeight': s.rowsValueWeight,
      'savedText': s.savedText,
      'savedFill': s.savedFill,
      'savedBorder': s.savedBorder,
      'savedSize': s.savedSize,
      'savedWeight': s.savedWeight,
      'savedPadH': s.savedPadH,
      'savedPadV': s.savedPadV,
      'noteFill': s.noteFill,
      'noteText': s.noteText,
      'noteIcon': s.noteIcon,
      'noteRadius': s.noteRadius,
      'notePadH': s.notePadH,
      'notePadV': s.notePadV,
      'noteSize': s.noteSize,
      'noteIconSize': s.noteIconSize,
      'noteIconTop': s.noteIconTop,
      'noteGap': s.noteGap,
      'noteWeight': s.noteWeight,
      'readyStartBox.kind': s.readyStartBox.kind.name,
      'readyStartBox.fill': s.readyStartBox.fill,
      'readyStartBox.fillEnd': s.readyStartBox.fillEnd,
      'readyStartBox.border': s.readyStartBox.border,
      'readyStartBox.borderWidth': s.readyStartBox.borderWidth,
      'readyStartBox.edge': s.readyStartBox.edge,
      'readyStartBox.edgeDepth': s.readyStartBox.edgeDepth,
      'readyStartBox.radius': s.readyStartBox.radius,
      'readyChangeBox.kind': s.readyChangeBox.kind.name,
      'readyChangeBox.fill': s.readyChangeBox.fill,
      'readyChangeBox.fillEnd': s.readyChangeBox.fillEnd,
      'readyChangeBox.border': s.readyChangeBox.border,
      'readyChangeBox.borderWidth': s.readyChangeBox.borderWidth,
      'readyChangeBox.edge': s.readyChangeBox.edge,
      'readyChangeBox.edgeDepth': s.readyChangeBox.edgeDepth,
      'readyChangeBox.radius': s.readyChangeBox.radius,
      'readyButtonHeight': s.readyButtonHeight,
      'readyStartScrim': s.readyStartScrim,
      'readyStartSize': s.readyStartSize,
      'readyStartWeight': s.readyStartWeight,
      'readyStartText': s.readyStartText,
      'readyChangeSize': s.readyChangeSize,
      'readyChangeWeight': s.readyChangeWeight,
      'readyChangeText': s.readyChangeText,
      'readyTitleSize': s.readyTitleSize,
      'readyTitleWeight': s.readyTitleWeight,
      'reviewTitleSize': s.reviewTitleSize,
      'readyBadgeBox.kind': s.readyBadgeBox.kind.name,
      'readyBadgeBox.fill': s.readyBadgeBox.fill,
      'readyBadgeBox.fillEnd': s.readyBadgeBox.fillEnd,
      'readyBadgeBox.border': s.readyBadgeBox.border,
      'readyBadgeBox.borderWidth': s.readyBadgeBox.borderWidth,
      'readyBadgeBox.edge': s.readyBadgeBox.edge,
      'readyBadgeBox.edgeDepth': s.readyBadgeBox.edgeDepth,
      'readyBadgeBox.radius': s.readyBadgeBox.radius,
      'readyBadgeSize': s.readyBadgeSize,
      'readyBadgeIcon': s.readyBadgeIcon,
      'helpTitleSize': s.helpTitleSize,
      'helpTitleWeight': s.helpTitleWeight,
      'helpBodySize': s.helpBodySize,
      'helpBodyWeight': s.helpBodyWeight,
      'helpBodyHeight': s.helpBodyHeight,
      'triesBox.kind': s.triesBox.kind.name,
      'triesBox.fill': s.triesBox.fill,
      'triesBox.fillEnd': s.triesBox.fillEnd,
      'triesBox.border': s.triesBox.border,
      'triesBox.borderWidth': s.triesBox.borderWidth,
      'triesBox.edge': s.triesBox.edge,
      'triesBox.edgeDepth': s.triesBox.edgeDepth,
      'triesBox.radius': s.triesBox.radius,
      'triesMinHeight': s.triesMinHeight,
      'triesSize': s.triesSize,
      'triesWeight': s.triesWeight,
      'rulingIconBox.kind': s.rulingIconBox.kind.name,
      'rulingIconBox.fill': s.rulingIconBox.fill,
      'rulingIconBox.fillEnd': s.rulingIconBox.fillEnd,
      'rulingIconBox.border': s.rulingIconBox.border,
      'rulingIconBox.borderWidth': s.rulingIconBox.borderWidth,
      'rulingIconBox.edge': s.rulingIconBox.edge,
      'rulingIconBox.edgeDepth': s.rulingIconBox.edgeDepth,
      'rulingIconBox.radius': s.rulingIconBox.radius,
      'rulingIconSize': s.rulingIconSize,
      'rulingIconColor': s.rulingIconColor,
      'reportSize': s.reportSize,
      'reportWeight': s.reportWeight,
      'reportLink': s.reportLink,
      'thanksText': s.thanksText,
    };
    return {for (final e in m.entries) '$p.shell.${e.key}': e.value};
  }

  mapped
    ..addAll(shellMap('themes.oyun', IyShellLook.forPalette(IyPalette.oyun)))
    ..addAll(shellMap('themes.cam', IyShellLook.forPalette(IyPalette.camNight)))
    ..addAll(
      shellMap('themes.modern', IyShellLook.forPalette(IyPalette.modern)),
    )
    ..addEntries(
      shellMap(
        'themes.cam.gunduz',
        IyShellLook.forPalette(IyPalette.camDay),
      ).entries.where((e) => leaves.containsKey(e.key)),
    );

  // highContrast (tuvalde yok, türetildi; docs/06 §5).
  mapped.addAll({
    'highContrast.targets.bodyContrast': kHighContrastBody,
    'highContrast.targets.largeTextContrast': kHighContrastLarge,
    'highContrast.targets.uiContrast': kLargeContrast,
    'highContrast.targets.borderWidth': IyDetail.highContrastBorderWidth,
    'highContrast.targets.focusRingWidth': IyDetail.highContrastFocusRingWidth,
  });
  for (final (name, palette) in [
    ('oyun', IyPalette.oyun),
    ('camGece', IyPalette.camNight),
    ('camGunduz', IyPalette.camDay),
    ('modern', IyPalette.modern),
  ]) {
    final p = 'highContrast.themes.$name';
    final c = IyColors.forPalette(palette, highContrast: true);
    final g = IyGlass.forPalette(palette, highContrast: true);
    final k = IyComponents.forPalette(palette, highContrast: true);
    mapped.addAll({
      '$p.color.bgTop': c.bgTop,
      '$p.color.bgMid': c.bgMid,
      '$p.color.bgBottom': c.bgBottom,
      '$p.color.surface': c.surface,
      '$p.color.surfaceSoft': c.surfaceSoft,
      '$p.color.border': c.border,
      '$p.color.text': c.text,
      '$p.color.textMuted': c.textMuted,
      '$p.color.onBackground': c.onBackground,
      '$p.color.accent': c.accent,
      '$p.color.accentStrong': c.accentStrong,
      '$p.color.onAccent': c.onAccent,
      '$p.color.gold': c.gold,
      '$p.color.success': c.success,
      '$p.color.successBorder': c.successBorder,
      '$p.color.error': c.error,
      '$p.color.errorBorder': c.errorBorder,
      '$p.color.warning': c.warning,
      '$p.color.scoreLiquid': c.scoreLiquid,
      '$p.color.scoreBonus': c.scoreBonus,
      '$p.color.overflowGlow': c.overflowGlow,
    });
    if (palette.isCam) {
      for (final (n, spec) in [
        ('surface', g.surface),
        ('subtle', g.subtle),
        ('tinted', g.tinted),
        ('selected', g.selected),
      ]) {
        mapped.addAll({
          '$p.glass.$n.fillTop': spec.fillTop,
          '$p.glass.$n.fillBottom': spec.fillBottom,
          '$p.glass.$n.border': spec.border,
          '$p.glass.$n.borderWidth': spec.borderWidth,
        });
      }
    }
    void look(String path, IyTileLook l) => mapped.addAll({
      '$path.fill': l.fill,
      '$path.text': l.text,
      '$path.border': l.border,
      '$path.borderWidth': l.borderWidth,
    });
    look('$p.component.answer.idle', k.answerIdle);
    look('$p.component.answer.correct', k.answerCorrect);
    look('$p.component.answer.reveal', k.answerReveal);
    look('$p.component.answer.wrong', k.answerWrong);
    look('$p.component.answer.dim', k.answerDim);
    look('$p.component.feedback.correct', k.feedbackCorrect);
    look('$p.component.feedback.wrong', k.feedbackWrong);
    look('$p.component.feedback.late', k.feedbackLate);
    mapped.addAll({
      '$p.component.timer.track': k.timerTrack,
      '$p.component.timer.fill': k.timerFill,
      '$p.component.timer.lowFill': k.timerLowFill,
      '$p.component.field.fill': k.fieldFill,
      '$p.component.field.border': k.fieldBorder,
      '$p.component.field.focusBorder': k.fieldFocusBorder,
      '$p.component.field.borderWidth': k.fieldBorderWidth,
      '$p.component.switch.onTrack': k.switchOnTrack,
      '$p.component.switch.onEdge': k.switchOnEdge,
      '$p.component.switch.offTrack': k.switchOffTrack,
      '$p.component.switch.offEdge': k.switchOffEdge,
      '$p.component.segmented.track': k.segmentedTrack,
      '$p.component.segmented.selectedFill': k.segmentedSelectedFill,
      '$p.component.segmented.selectedText': k.segmentedSelectedText,
      '$p.component.segmented.unselectedText': k.segmentedUnselectedText,
    });
  }

  for (final MapEntry(key: palette, value: colors)
      in IyComposerLook.tokenColors.entries) {
    colors.forEach((name, color) {
      mapped['composer.${palette.name}.$name'] = color;
    });
  }

  bool same(Object? jsonValue, Object? dartValue) {
    if (jsonValue is String) {
      if (dartValue is Color) {
        return parseCssColor(jsonValue) == dartValue;
      }
      if (dartValue is BoxShadow) {
        return parseCssShadow(jsonValue) == dartValue;
      }
      return jsonValue == dartValue;
    }
    if (jsonValue is num && dartValue is num) {
      return (jsonValue - dartValue).abs() < 1e-9;
    }
    return jsonValue == dartValue;
  }

  test('tokens.json her yaprağı bir Dart değerine eşlenmiş', () {
    final unmapped = leaves.keys.where((k) => !mapped.containsKey(k)).toList();
    expect(unmapped, isEmpty, reason: 'eşlenmemiş yapraklar: $unmapped');
  });

  test('eşleme tablosunda tokens.json olmayan anahtar yok', () {
    final unknown = mapped.keys.where((k) => !leaves.containsKey(k)).toList();
    expect(unknown, isEmpty, reason: 'JSON dışı anahtarlar: $unknown');
  });

  test('değerler birebir aynı', () {
    final diffs = <String>[];
    leaves.forEach((path, value) {
      if (!mapped.containsKey(path)) return;
      if (!same(value, mapped[path])) {
        diffs.add('$path: json=$value dart=${mapped[path]}');
      }
    });
    expect(diffs, isEmpty, reason: diffs.join('\n'));
  });

  test('puan barı v4: kaldırılan anahtarlar tokens.json\'da yok', () {
    // Akış, gerilme, çatlak, ayrı taşma kapsülü ve yıldız titremesi kalktı
    // (kullanıcı kararı 2026-12-14). Dart tarafında alanlar silindiği için
    // derleyici de bunları kabul etmez.
    final removed = RegExp(
      r'\.score\.(bar\.(flow\w*|strain|crack|overflowThickness|'
      r'overflowOpacityMin)|star\.(jig\w*|glowBlur))(\.|$)',
    );
    final left = leaves.keys.where(removed.hasMatch).toList();
    expect(left, isEmpty, reason: 'kalan anahtarlar: $left');
  });
}
