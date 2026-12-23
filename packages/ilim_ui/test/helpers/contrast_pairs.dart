import 'package:flutter/painting.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// Çiftin türü; eşiği belirler.
enum PairKind {
  /// Gövde metni (normal 4.5:1, yüksek kontrast 7:1).
  body,

  /// Büyük metin (≥ 18 pt ya da ≥ 14 pt kalın; normal 3:1, yüksek kontrast
  /// 4.5:1).
  largeText,

  /// Arayüz bileşeni, simge ve kenar (3:1; her iki kipte).
  ui,
}

/// Bir metin/zemin çifti. [kind] eşiği seçer ([threshold]).
class Pair {
  const Pair(
    this.name,
    this.fg,
    this.bg, {
    this.kind = PairKind.body,
    this.backdrop,
    this.highContrast = false,
  });

  final String name;
  final Color fg;
  final Color bg;
  final PairKind kind;

  /// Yüksek kontrast eşikleri mi uygulanır.
  final bool highContrast;

  /// [bg] yarı saydamsa altındaki zemin.
  final Color? backdrop;

  /// Aynı çift, [value] eşikleriyle.
  Pair withHighContrast(bool value) =>
      Pair(name, fg, bg, kind: kind, backdrop: backdrop, highContrast: value);

  double get ratio =>
      contrastRatio(fg, bg, backdrop: backdrop ?? const Color(0xFF000000));

  double get threshold => switch (kind) {
    PairKind.body => highContrast ? 7.0 : kBodyContrast,
    PairKind.largeText => highContrast ? kBodyContrast : kLargeContrast,
    PairKind.ui => kLargeContrast,
  };
}

/// [palette] için bütün metin/zemin çiftleri; [highContrast] doğruysa
/// yüksek kontrast tokenları ve eşikleriyle.
List<Pair> contrastPairs(IyPalette palette, {bool highContrast = false}) {
  final c = IyColors.forPalette(palette, highContrast: highContrast);
  final glass = IyGlass.forPalette(palette, highContrast: highContrast);
  final pairs = <Pair>[];
  final backgrounds = {
    'bgTop': c.bgTop,
    'bgMid': c.bgMid,
    'bgBottom': c.bgBottom,
  };
  backgrounds.forEach((n, bg) {
    pairs.add(Pair('onBackground / $n', c.onBackground, bg));
    if (palette.isCam) {
      pairs.add(Pair('textMuted / $n', c.textMuted, bg, backdrop: bg));
    }
  });
  if (palette.isCam) {
    // Cam yüzey: üst dolgu zemin üzerine bindirilir. Kötü durum, zeminin en
    // açık yeri (gündüzde bgTop, gecede aurora açık mavisi bile bgTop'tan
    // koyudur); yüzey dolgusu en yüksek alfa ile (fillTop) hesaplanır.
    for (final entry in backgrounds.entries) {
      final fill = overlayColor(glass.surface.fillTop, entry.value);
      pairs
        ..add(Pair('text / surface(fillTop) on ${entry.key}', c.text, fill))
        ..add(
          Pair(
            'textMuted / surface(fillTop) on ${entry.key}',
            c.textMuted,
            fill,
          ),
        );
    }
    final fillTinted = overlayColor(
      Color.alphaBlend(
        IyComponents.textScrim(palette, highContrast: highContrast),
        glass.tinted.fillTop,
      ),
      c.bgMid,
    );
    pairs.add(Pair('text / tinted(fillTop) on bgMid', c.text, fillTinted));
    pairs.add(Pair('onAccent / accent', c.onAccent, c.accent));
    if (palette == IyPalette.camNight) {
      pairs.add(Pair('accent / bgMid (metin)', c.accent, c.bgMid));
      pairs.add(
        Pair('gold / bgMid (büyük)', c.gold, c.bgMid, kind: PairKind.largeText),
      );
      for (final (n, fill) in [('success', c.success), ('error', c.error)]) {
        pairs.add(
          Pair('text / $n pill on bgMid', c.text, overlayColor(fill, c.bgMid)),
        );
      }
    } else {
      pairs.add(Pair('accentStrong / bgMid (metin)', c.accentStrong, c.bgMid));
      pairs.add(
        Pair('accent / bgMid (simge)', c.accent, c.bgMid, kind: PairKind.ui),
      );
      pairs.add(Pair('gold / bgMid', c.gold, c.bgMid));
      pairs.add(
        Pair('success / bgMid (simge)', c.success, c.bgMid, kind: PairKind.ui),
      );
      pairs.add(
        Pair('error / bgMid (simge)', c.error, c.bgMid, kind: PairKind.ui),
      );
    }
  } else {
    pairs
      ..add(Pair('text / surface', c.text, c.surface))
      ..add(Pair('textMuted / surface', c.textMuted, c.surface))
      ..add(Pair('onAccent / accent', c.onAccent, c.accent))
      ..add(
        Pair(
          highContrast && palette == IyPalette.oyun
              ? 'beyaz / accentStrong (kaydırıcı dolgusu)'
              : 'onAccent / accentStrong',
          // Oyun yüksek kontrastta accentStrong koyu bir tondur (kaydırıcı ve
          // odak halkası beyaz kart üstünde ≥ 3:1 olsun diye); üstündeki metin
          // beyazdır.
          highContrast && palette == IyPalette.oyun
              ? const Color(0xFFFFFFFF)
              : c.onAccent,
          c.accentStrong,
        ),
      );
  }
  if (palette == IyPalette.oyun) {
    final o = c.oyun!;
    pairs
      ..add(Pair('textMuted / surface', c.textMuted, c.surface))
      ..add(Pair('textMuted / surfaceSoft', c.textMuted, c.surfaceSoft))
      ..add(Pair('text / surfaceSoft', c.text, c.surfaceSoft))
      ..add(Pair('beyaz / correct', const Color(0xFFFFFFFF), o.correct))
      ..add(Pair('beyaz / wrong', const Color(0xFFFFFFFF), o.wrong))
      ..add(Pair('text / green (düğme)', c.text, o.green))
      ..add(Pair('text / yellow (düğme)', c.text, o.yellow))
      ..add(Pair('text / turquoise', c.text, o.turquoise))
      ..add(Pair('text / pink', c.text, o.pink))
      ..add(Pair('text / goldMid', c.text, o.goldMid))
      ..add(Pair('beyaz / bg', c.onBackground, c.bgTop));
    if (!highContrast) {
      // Desen çizgisi ve noktası zemini açar; üstündeki küçük beyaz metin
      // (süre yan yazısı, sayaç, etiketler) en kötü yerde de ≥ 4.5:1.
      pairs
        ..add(
          Pair(
            'beyaz / bg + desen çizgisi',
            c.onBackground,
            overlayColor(IyOyunDesenTokens.stroke, c.bgTop),
          ),
        )
        ..add(
          Pair(
            'beyaz / bg + desen noktası',
            c.onBackground,
            overlayColor(IyOyunDesenTokens.dot, c.bgTop),
          ),
        );
    } else {
      // Süre çubuğunun 2 dp izi çerçevesi (onBackground) koyu zeminden
      // ayrışır (yüzey kenarı #061A33 zeminden ≈1.4:1 verirdi).
      pairs.add(
        Pair(
          'süre izi çerçevesi / zemin',
          c.onBackground,
          c.bgTop,
          kind: PairKind.ui,
        ),
      );
    }
    for (var i = 0; i < o.streakLadder.length; i++) {
      pairs.add(Pair('text / streakLadder[$i]', c.text, o.streakLadder[i]));
    }
  }
  if (palette == IyPalette.modern) {
    final m = c.modern!;
    pairs
      ..add(Pair('text / accentSoft', c.text, m.accentSoft))
      ..add(Pair('accent / surface (metin)', c.accent, c.surface))
      ..add(Pair('accent / bg (metin)', c.accent, c.bgTop))
      ..add(Pair('accentStrong / accentSoft', c.accentStrong, m.accentSoft))
      ..add(Pair('success / successSoft', c.success, m.successSoft))
      ..add(Pair('error / errorSoft', c.error, m.errorSoft))
      ..add(Pair('gold / warningSoft', c.gold, m.warningSoft))
      ..add(
        Pair(
          'warning / surface (simge)',
          c.warning,
          c.surface,
          kind: PairKind.ui,
        ),
      )
      ..add(
        Pair('border / bg (bileşen)', c.border, c.bgTop, kind: PairKind.ui),
      );
  }
  _componentPairs(palette, c, glass, pairs, highContrast);
  _fieldAndRingPairs(palette, c, pairs, highContrast);
  _scorePairs(palette, c, glass, pairs, highContrast);
  return [for (final p in pairs) p.withHighContrast(highContrast)];
}

/// P4 bileşen çiftleri: şık kutusu, geri bildirim hapı, düğme, hap, segment,
/// metin alanı, büyük başlat düğmesi, geri sayım ve süre çubuğu.
void _componentPairs(
  IyPalette palette,
  IyColors c,
  IyGlass glass,
  List<Pair> pairs,
  bool highContrast,
) {
  final comp = IyComponents.forPalette(palette, highContrast: highContrast);
  // Cam yüzeyler yarı saydam: zeminin her üç noktasında denenir.
  final bases = palette.isCam
      ? {'bgTop': c.bgTop, 'bgMid': c.bgMid, 'bgBottom': c.bgBottom}
      : {'bg': c.bgTop};

  final scrim = IyComponents.textScrim(palette, highContrast: highContrast);
  // Sönük şıklarda saydamlık yalnız dolgu ve çerçeveye uygulanır; metin ayrı
  // (daha yüksek) bir saydamlıkla çizilir. Çift, gerçek bileşenin görünümünden
  // (IyTileLook.faded) kurulur: önce sönük dolgu zemine, sonra metin o dolgunun
  // üstüne bindirilir.
  void look(
    String name,
    IyTileLook raw, {
    double opacity = 1,
    double textOpacity = 1,
  }) {
    final scrimmed =
        name.startsWith('şık boşta') ||
            name.startsWith('şık sönük') ||
            name.startsWith('şık okuma')
        ? raw
        : raw.scrimmed(scrim);
    final l = scrimmed.faded(opacity: opacity, textOpacity: textOpacity);
    bases.forEach((baseName, base) {
      for (final (part, fill) in [('üst', l.fill), ('alt', l.fillEnd)]) {
        final flat = overlayColor(fill, base);
        pairs.add(
          Pair(
            '$name metin / $part dolgu on $baseName',
            overlayColor(l.text, flat),
            flat,
          ),
        );
      }
    });
  }

  look('şık boşta', comp.answerIdle);
  look('şık doğru', comp.answerCorrect);
  look('şık yanlış', comp.answerWrong);
  look('şık doğruyu göster', comp.answerReveal);
  look(
    'şık sönük',
    comp.answerDim,
    opacity: comp.dimOpacity,
    textOpacity: comp.dimTextOpacity,
  );
  look(
    'şık okuma',
    comp.answerIdle,
    opacity: comp.readingOpacity,
    textOpacity: comp.readingTextOpacity,
  );
  look('hap doğru', comp.feedbackCorrect);
  look('hap yanlış', comp.feedbackWrong);
  look('hap süre doldu', comp.feedbackLate);

  // Süre çubuğu: dolgu, izin üstünde (arayüz 3:1).
  final trackBase = overlayColor(comp.timerTrack, c.bgMid);
  pairs
    ..add(
      Pair('süre dolgusu / iz', comp.timerFill, trackBase, kind: PairKind.ui),
    )
    ..add(
      Pair(
        'süre dolgusu (az) / iz',
        comp.timerLowFill,
        trackBase,
        kind: PairKind.ui,
      ),
    );

  if (palette == IyPalette.oyun) {
    final o = c.oyun!;
    pairs
      ..add(Pair('hap seçili metin / turkuaz', c.text, o.turquoise))
      ..add(Pair('hap seçili değil metin / yumuşak', c.text, c.surfaceSoft))
      ..add(Pair('düğme birincil metin / yeşil', c.text, o.green))
      ..add(Pair('düğme ikincil metin / yüzey', c.text, c.surface))
      ..add(Pair('sayı ayarlayıcı glifi / sarı', c.text, o.yellow))
      ..add(
        Pair(
          'segment seçili metin / turkuaz',
          comp.segmentedSelectedText,
          comp.segmentedSelectedFill,
        ),
      )
      ..add(
        Pair(
          'segment seçili değil / iz',
          comp.segmentedUnselectedText,
          comp.segmentedTrack,
        ),
      )
      ..add(Pair('alan metin / dolgu', c.text, comp.fieldFill))
      ..add(Pair('alan sayı metin / dolgu', c.text, comp.fieldFillNumeric))
      ..add(Pair('başlat etiketi / yeşil', c.text, o.green))
      ..add(
        Pair(
          'geri sayım rakamı / altın',
          c.text,
          o.goldMid,
          kind: PairKind.largeText,
        ),
      )
      ..add(Pair('süre yan yazısı / zemin', c.onBackground, c.bgTop))
      ..add(Pair('şık harfi / mavi', comp.keyText, o.blue))
      ..add(Pair('şık harfi / sarı', comp.keyText, o.yellow))
      ..add(Pair('şık harfi / yeşil', comp.keyText, o.green))
      ..add(Pair('şık harfi / pembe', comp.keyText, o.pink));
  } else if (palette == IyPalette.modern) {
    pairs
      ..add(Pair('hap seçili metin / vurgu', c.onAccent, c.accent))
      ..add(Pair('hap seçili değil metin / yüzey', c.text, c.surface))
      ..add(Pair('düğme ikincil metin / yüzey', c.text, c.surface))
      ..add(
        Pair(
          'segment seçili metin / beyaz',
          comp.segmentedSelectedText,
          comp.segmentedSelectedFill,
        ),
      )
      ..add(
        Pair(
          'segment seçili değil / iz',
          comp.segmentedUnselectedText,
          comp.segmentedTrack,
        ),
      )
      ..add(Pair('alan metin / dolgu', c.text, comp.fieldFill))
      ..add(
        Pair(
          'başlat etiketi / vurgu',
          c.onAccent,
          c.accent,
          kind: PairKind.largeText,
        ),
      )
      ..add(
        Pair(
          'başlat etiketi / açık uç',
          c.onAccent,
          comp.startHighlight,
          kind: PairKind.largeText,
        ),
      )
      ..add(Pair('başlat altyazısı / vurgu', c.onAccent, c.accent))
      ..add(
        Pair(
          'geri sayım rakamı / zemin',
          c.text,
          c.bgTop,
          kind: PairKind.largeText,
        ),
      )
      ..add(Pair('şık harfi / yüzey', comp.keyText, c.surface))
      ..add(Pair('süre yan yazısı / zemin', c.onBackground, c.bgTop));
  } else {
    // Cam: yarı saydam yüzeyler zeminin üç noktasında denenir.
    bases.forEach((n, base) {
      final soft = overlayColor(glass.subtle.fillTop, base);
      final tinted = overlayColor(
        Color.alphaBlend(
          IyComponents.textScrim(palette, highContrast: highContrast),
          glass.tinted.fillTop,
        ),
        base,
      );
      final orb = overlayColor(glass.orb.stops[2], base);
      pairs
        ..add(Pair('düğme ikincil metin / soluk cam on $n', c.text, soft))
        ..add(Pair('düğme birincil metin / renkli cam on $n', c.text, tinted))
        ..add(Pair('hap seçili değil metin / soluk cam on $n', c.text, soft))
        ..add(
          Pair(
            'segment seçili metin / seçili dolgu on $n',
            comp.segmentedSelectedText,
            overlayColor(comp.segmentedSelectedFill, base),
          ),
        )
        ..add(
          Pair(
            'segment seçili değil metin / iz on $n',
            comp.segmentedUnselectedText,
            overlayColor(comp.segmentedTrack, base),
            backdrop: base,
          ),
        )
        ..add(
          Pair(
            'alan metin / dolgu on $n',
            c.text,
            overlayColor(comp.fieldFill, base),
          ),
        )
        ..add(
          Pair(
            'geri sayım rakamı / cam on $n',
            c.text,
            overlayColor(glass.surface.fillTop, base),
            kind: PairKind.largeText,
          ),
        )
        ..add(
          Pair(
            'başlat etiketi / küre on $n',
            c.text,
            orb,
            kind: PairKind.largeText,
          ),
        )
        ..add(
          Pair(
            'başlat altyazısı / küre on $n',
            c.textMuted,
            orb,
            backdrop: base,
          ),
        )
        ..add(
          Pair(
            'şık harfi / harf rozeti on $n',
            comp.keyText,
            overlayColor(
              comp.keyFill,
              overlayColor(comp.answerIdle.fill, base),
            ),
            backdrop: base,
          ),
        )
        ..add(
          Pair(
            'şık harfi doğru / rozet on $n',
            comp.keyCorrectText,
            overlayColor(comp.keyResultFill, base),
          ),
        )
        ..add(
          Pair(
            'şık harfi yanlış / rozet on $n',
            comp.keyWrongText,
            overlayColor(comp.keyResultFill, base),
          ),
        );
    });
    pairs.add(Pair('süre yan yazısı / zemin', c.onBackground, c.bgMid));
  }
}

/// Metin alanı etiketi ve ipucu, geri sayım halkası (arayüz 3:1).
/// Puan barı ve seri rozeti: "Puan" etiketi kartta, "Taştı" etiketi ve
/// rozet metni kendi dolgularında. Cam'da yarı saydam dolgular kart camı ve
/// zemin üzerine bindirilir (her zemin tonu ayrı).
void _scorePairs(
  IyPalette palette,
  IyColors c,
  IyGlass glass,
  List<Pair> pairs,
  bool highContrast,
) {
  final look = IyScoreLook.forPalette(palette, highContrast: highContrast);
  final cards = <String, Color>{
    if (palette.isCam)
      for (final (n, bg) in [
        ('bgTop', c.bgTop),
        ('bgMid', c.bgMid),
        ('bgBottom', c.bgBottom),
      ]) ...{
        'kart(üst) on $n': overlayColor(glass.surface.fillTop, bg),
        'kart(alt) on $n': overlayColor(glass.surface.fillBottom, bg),
      }
    else
      'kart': c.surface,
  };
  cards.forEach((n, card) {
    pairs.add(Pair('puan sayısı / $n', c.text, card));
    if (look.header.labelSize > 0) {
      pairs.add(Pair('"Puan" etiketi / $n', look.header.labelColor, card));
    }
    for (var i = 0; i < look.tag.fill.length; i++) {
      pairs.add(
        Pair(
          '"Taştı" / dolgu[$i] on $n',
          look.tag.text,
          overlayColor(look.tag.fill[i], card),
        ),
      );
    }
    final b = look.badge;
    final fills = <String, (Color, List<Color>)>{
      'x2–x5': (b.text, b.fill),
      'x6': (b.textMax, b.fillMax),
      if (b.ladder)
        for (var i = 0; i < c.oyun!.streakLadder.length - 1; i++)
          'x${i + 2} seviye': (b.text, [c.oyun!.streakLadder[i]]),
    };
    fills.forEach((level, entry) {
      final (text, colors) = entry;
      for (var i = 0; i < colors.length; i++) {
        pairs.add(
          Pair(
            'seri rozeti $level / dolgu[$i] on $n',
            text,
            overlayColor(colors[i], card),
          ),
        );
      }
    });
  });

  // Puan barı v4 (metin dışı, 3:1): eşik işaretinin durumu renk ve biçimle
  // ayrılır; sönük kontur ve ulaşılmış işaret arka plana, ham puan dolgusu
  // opak ize (şeffaflığı azalt) karşı.
  final star = look.star;
  final bar = look.bar;
  final (bgName, markerBg) = switch (palette) {
    IyPalette.oyun => ('iz', bar.track),
    IyPalette.modern => ('bg', c.bgTop),
    _ => ('bgMid', c.bgMid),
  };
  pairs
    ..add(
      Pair(
        'eşik işareti sönük kontur / $bgName',
        star.off,
        markerBg,
        kind: PairKind.ui,
        backdrop: markerBg,
      ),
    )
    ..add(
      Pair(
        'eşik işareti ulaşılmış / $bgName',
        star.outlineWidth > 0 && star.outline.a > 0 ? star.outline : star.on[0],
        markerBg,
        kind: PairKind.ui,
        backdrop: markerBg,
      ),
    )
    ..add(
      Pair(
        'ham puan dolgusu (orta) / opak iz',
        bar.raw[bar.raw.length ~/ 2],
        bar.trackSolid,
        kind: PairKind.ui,
      ),
    );
}

void _fieldAndRingPairs(
  IyPalette palette,
  IyColors c,
  List<Pair> pairs,
  bool highContrast,
) {
  final comp = IyComponents.forPalette(palette, highContrast: highContrast);
  final bgs = palette.isCam
      ? {'bgTop': c.bgTop, 'bgMid': c.bgMid, 'bgBottom': c.bgBottom}
      : {'bg': c.bgTop};
  final labelColor = palette == IyPalette.oyun ? c.onBackground : c.textMuted;
  bgs.forEach((n, base) {
    pairs
      ..add(
        Pair('alan etiketi / zemin on $n', labelColor, base, backdrop: base),
      )
      ..add(
        Pair(
          'alan ipucu / dolgu on $n',
          c.textMuted,
          overlayColor(comp.fieldFill, base),
          backdrop: base,
        ),
      );
    if (palette.isCam) {
      final rings = palette == IyPalette.camDay
          ? [c.accent, c.accentStrong, c.accentStrong]
          : [c.accent, c.brand.acikMavi, c.brand.inci];
      for (var i = 0; i < rings.length; i++) {
        pairs.add(
          Pair(
            'geri sayım halkası[$i] / zemin on $n',
            rings[i],
            base,
            kind: PairKind.ui,
          ),
        );
      }
    }
  });
}
