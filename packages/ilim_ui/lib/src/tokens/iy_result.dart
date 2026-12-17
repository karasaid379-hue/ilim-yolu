/// Sonuç, inceleme ve rozet görünümünün palet değerleri
/// (`design/canvas-kaynak/A5-*-Sonuc/Yanlislar.dc.html`). Cam gündüz tuvalde
/// yoktur: değerleri aynı yerleşimin açık zemindeki okunur karşılıklarıdır.
library;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

import '../foundation/css_values.dart';
import 'iy_palette.dart';

/// Yuvarlak cevap simgesinin dolgu, çizgi ve simge rengi.
@immutable
final class IyReviewDot {
  /// Simge görünümü.
  const IyReviewDot(this.fill, this.border, this.ink);

  /// Dolgu, çerçeve ve simge.
  final Color fill, border, ink;
}

/// İnceleme cevap şeridinin dolgusu, çerçevesi ve metin rengi. Metin, dolgu
/// üstünde en az 4.5:1 karşıtlıktadır.
@immutable
final class IyReviewBand {
  /// Şerit görünümü.
  const IyReviewBand(this.fill, this.edge, this.ink);

  /// Dolgu, çerçeve ve metin.
  final Color fill, edge, ink;
}

/// Madalya renkleri.
@immutable
final class IyMedalLook {
  /// Görünüm.
  const IyMedalLook({
    required this.rim,
    required this.rimEdge,
    required this.disc,
    required this.discEdge,
    required this.ink,
    required this.ribbon,
  });

  /// Dış halkanın degradesi (üstten alta).
  final List<Color> rim;

  /// Dış halkanın çizgisi.
  final Color rimEdge;

  /// İç disk ve çizgisi.
  final Color disc, discEdge;

  /// Simge ve sayı.
  final Color ink;

  /// Kurdele (Oyun ve Modern); Cam'da yoktur.
  final Color? ribbon;
}

/// Palete göre sonuç görünümü.
@immutable
final class IyResultLook {
  const IyResultLook._({
    required this.correctInk,
    required this.wrongInk,
    required this.lateInk,
    required this.bonusInk,
    required this.correctMark,
    required this.wrongMark,
    required this.lateMark,
    required this.streakMark,
    required this.timeMark,
    required this.correctDot,
    required this.wrongDot,
    required this.lateDot,
    required this.correctBand,
    required this.wrongBand,
    required this.lateBand,
    required this.medal,
  });

  /// Paletin görünümü.
  factory IyResultLook.of(IyPalette palette) => switch (palette) {
    IyPalette.oyun => _oyun,
    IyPalette.camNight => _camNight,
    IyPalette.camDay => _camDay,
    IyPalette.modern => _modern,
  };

  /// Yüzey ya da zemin üstündeki doğru, yanlış, süre ve bonus metni.
  final Color correctInk, wrongInk, lateInk, bonusInk;

  /// İstatistik ve grafik işaretleri.
  final Color correctMark, wrongMark, lateMark, streakMark, timeMark;

  /// İnceleme satırının yuvarlak simgeleri.
  final IyReviewDot correctDot, wrongDot, lateDot;

  /// İnceleme cevap şeritleri.
  final IyReviewBand correctBand, wrongBand, lateBand;

  /// Rozet madalyası.
  final IyMedalLook medal;

  static Color _c(String css) => parseCssColor(css);

  static final _goldRim = [_c('#FFF3CF'), _c('#F6D27E'), _c('#D9A032')];

  static final _oyun = IyResultLook._(
    correctInk: _c('#0F5F2F'),
    wrongInk: _c('#C8303D'),
    lateInk: _c('#0B2545'),
    bonusInk: _c('#0B2545'),
    correctMark: _c('#3CCF6E'),
    wrongMark: _c('#C8303D'),
    lateMark: _c('#C9DEF0'),
    streakMark: _c('#FF8A1F'),
    timeMark: _c('#5AA9F5'),
    correctDot: IyReviewDot(_c('#178543'), _c('#178543'), _c('#FFFFFF')),
    wrongDot: IyReviewDot(_c('#C8303D'), _c('#C8303D'), _c('#FFFFFF')),
    lateDot: IyReviewDot(_c('#FFCF3D'), _c('#FFCF3D'), _c('#0B2545')),
    correctBand: IyReviewBand(_c('#E3F5EA'), _c('#178543'), _c('#0F5F2F')),
    wrongBand: IyReviewBand(_c('#FDECEE'), _c('#C8303D'), _c('#8E1B27')),
    lateBand: IyReviewBand(_c('#FFF3C9'), _c('#D9A032'), _c('#0B2545')),
    medal: IyMedalLook(
      rim: [_c('#FFCF3D'), _c('#FFCF3D')],
      rimEdge: _c('#0B2545'),
      disc: _c('#FFF7C9'),
      discEdge: _c('#FFF7C9'),
      ink: _c('#0B2545'),
      ribbon: _c('#C8303D'),
    ),
  );

  static final _camNight = IyResultLook._(
    correctInk: _c('#D9FFE7'),
    wrongInk: _c('#FFD0D0'),
    lateInk: _c('#FFF3C4'),
    bonusInk: _c('#FFE7A3'),
    correctMark: _c('#4ADE80'),
    wrongMark: _c('#F87171'),
    lateMark: _c('#FACC15'),
    streakMark: _c('#F6D27E'),
    timeMark: _c('#8FD8FF'),
    correctDot: IyReviewDot(
      _c('rgba(74,222,128,0.28)'),
      _c('rgba(190,255,215,0.85)'),
      _c('#D9FFE7'),
    ),
    wrongDot: IyReviewDot(
      _c('rgba(248,113,113,0.30)'),
      _c('rgba(255,200,205,0.85)'),
      _c('#FFE1E1'),
    ),
    lateDot: IyReviewDot(
      _c('rgba(250,204,21,0.20)'),
      _c('rgba(250,204,21,0.75)'),
      _c('#FFF3C4'),
    ),
    correctBand: IyReviewBand(
      _c('rgba(74,222,128,0.28)'),
      _c('rgba(190,255,215,0.85)'),
      _c('#D9FFE7'),
    ),
    wrongBand: IyReviewBand(
      _c('rgba(248,113,113,0.30)'),
      _c('rgba(255,200,205,0.85)'),
      _c('#FFD0D0'),
    ),
    lateBand: IyReviewBand(
      _c('rgba(250,204,21,0.20)'),
      _c('rgba(250,204,21,0.75)'),
      _c('#FFF3C4'),
    ),
    medal: IyMedalLook(
      rim: _goldRim,
      rimEdge: _c('#FFF3CF'),
      disc: _c('#07304D'),
      discEdge: _c('#FFF3CF'),
      ink: _c('#FFE7A3'),
      ribbon: null,
    ),
  );

  static final _camDay = IyResultLook._(
    correctInk: _c('#14643F'),
    wrongInk: _c('#A3261B'),
    lateInk: _c('#6B4F00'),
    bonusInk: _c('#6B4F00'),
    correctMark: _c('#1B7F53'),
    wrongMark: _c('#C0392B'),
    lateMark: _c('#8A6100'),
    streakMark: _c('#8A6100'),
    timeMark: _c('#1E5AA8'),
    correctDot: IyReviewDot(
      _c('rgba(27,127,83,0.16)'),
      _c('#1B7F53'),
      _c('#14643F'),
    ),
    wrongDot: IyReviewDot(
      _c('rgba(192,57,43,0.14)'),
      _c('#C0392B'),
      _c('#A3261B'),
    ),
    lateDot: IyReviewDot(
      _c('rgba(224,161,0,0.20)'),
      _c('#8A6100'),
      _c('#6B4F00'),
    ),
    correctBand: IyReviewBand(
      _c('rgba(27,127,83,0.16)'),
      _c('#1B7F53'),
      _c('#14643F'),
    ),
    wrongBand: IyReviewBand(
      _c('rgba(192,57,43,0.14)'),
      _c('#C0392B'),
      _c('#A3261B'),
    ),
    lateBand: IyReviewBand(
      _c('rgba(224,161,0,0.20)'),
      _c('#8A6100'),
      _c('#6B4F00'),
    ),
    medal: IyMedalLook(
      rim: _goldRim,
      rimEdge: _c('#8A6100'),
      disc: _c('#FFFFFF'),
      discEdge: _c('#B07F00'),
      ink: _c('#6B4F00'),
      ribbon: null,
    ),
  );

  static final _modern = IyResultLook._(
    correctInk: _c('#14643F'),
    wrongInk: _c('#A3261B'),
    lateInk: _c('#6B4F00'),
    bonusInk: _c('#6B4F00'),
    correctMark: _c('#197A4F'),
    wrongMark: _c('#C0392B'),
    lateMark: _c('#E0A100'),
    streakMark: _c('#E0A100'),
    timeMark: _c('#0E7C86'),
    correctDot: IyReviewDot(_c('#FFFFFF'), _c('#FFFFFF'), _c('#14643F')),
    wrongDot: IyReviewDot(_c('#FFFFFF'), _c('#FFFFFF'), _c('#A3261B')),
    lateDot: IyReviewDot(_c('#FFFFFF'), _c('#FFFFFF'), _c('#6B4F00')),
    correctBand: IyReviewBand(_c('#E7F4EC'), _c('#197A4F'), _c('#14643F')),
    wrongBand: IyReviewBand(_c('#FBEBE9'), _c('#C0392B'), _c('#A3261B')),
    lateBand: IyReviewBand(_c('#FFF4D4'), _c('#E0A100'), _c('#6B4F00')),
    medal: IyMedalLook(
      rim: [_c('#FFFFFF'), _c('#FFFFFF')],
      rimEdge: _c('#B07F00'),
      disc: _c('#FFFFFF'),
      discEdge: _c('#B07F00'),
      ink: _c('#6B4F00'),
      ribbon: _c('#0E7C86'),
    ),
  );
}
