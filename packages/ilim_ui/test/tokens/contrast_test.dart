import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// Bir metin/zemin çifti. [large] büyük metin ve arayüz bileşenleri için 3.0,
/// aksi halde 4.5 eşiği uygulanır.
class _Pair {
  const _Pair(this.name, this.fg, this.bg, {this.large = false, this.backdrop});

  final String name;
  final Color fg;
  final Color bg;
  final bool large;

  /// [bg] yarı saydamsa altındaki zemin.
  final Color? backdrop;

  double get ratio =>
      contrastRatio(fg, bg, backdrop: backdrop ?? const Color(0xFF000000));
  double get threshold => large ? kLargeContrast : kBodyContrast;
}

List<_Pair> _pairs(IyPalette palette) {
  final c = IyColors.forPalette(palette);
  final glass = IyGlass.forPalette(palette);
  final pairs = <_Pair>[];
  final backgrounds = {
    'bgTop': c.bgTop,
    'bgMid': c.bgMid,
    'bgBottom': c.bgBottom,
  };
  backgrounds.forEach((n, bg) {
    pairs.add(_Pair('onBackground / $n', c.onBackground, bg));
    if (palette.isCam) {
      pairs.add(_Pair('textMuted / $n', c.textMuted, bg, backdrop: bg));
    }
  });
  if (palette.isCam) {
    // Cam yüzey: üst dolgu zemin üzerine bindirilir. Kötü durum, zeminin en
    // açık yeri (gündüzde bgTop, gecede aurora açık mavisi bile bgTop'tan
    // koyudur); yüzey dolgusu en yüksek alfa ile (fillTop) hesaplanır.
    for (final entry in backgrounds.entries) {
      final fill = overlayColor(glass.surface.fillTop, entry.value);
      pairs
        ..add(_Pair('text / surface(fillTop) on ${entry.key}', c.text, fill))
        ..add(
          _Pair(
            'textMuted / surface(fillTop) on ${entry.key}',
            c.textMuted,
            fill,
          ),
        );
    }
    final fillTinted = overlayColor(
      Color.alphaBlend(IyComponents.textScrim(palette), glass.tinted.fillTop),
      c.bgMid,
    );
    pairs.add(_Pair('text / tinted(fillTop) on bgMid', c.text, fillTinted));
    pairs.add(_Pair('onAccent / accent', c.onAccent, c.accent));
    if (palette == IyPalette.camNight) {
      pairs.add(_Pair('accent / bgMid (metin)', c.accent, c.bgMid));
      pairs.add(_Pair('gold / bgMid (büyük)', c.gold, c.bgMid, large: true));
      for (final (n, fill) in [('success', c.success), ('error', c.error)]) {
        pairs.add(
          _Pair('text / $n pill on bgMid', c.text, overlayColor(fill, c.bgMid)),
        );
      }
    } else {
      pairs.add(_Pair('accentStrong / bgMid (metin)', c.accentStrong, c.bgMid));
      pairs.add(
        _Pair('accent / bgMid (simge)', c.accent, c.bgMid, large: true),
      );
      pairs.add(_Pair('gold / bgMid', c.gold, c.bgMid));
      pairs.add(
        _Pair('success / bgMid (simge)', c.success, c.bgMid, large: true),
      );
      pairs.add(_Pair('error / bgMid (simge)', c.error, c.bgMid, large: true));
    }
  } else {
    pairs
      ..add(_Pair('text / surface', c.text, c.surface))
      ..add(_Pair('textMuted / surface', c.textMuted, c.surface))
      ..add(_Pair('onAccent / accent', c.onAccent, c.accent))
      ..add(_Pair('onAccent / accentStrong', c.onAccent, c.accentStrong));
  }
  if (palette == IyPalette.oyun) {
    final o = c.oyun!;
    pairs
      ..add(_Pair('textMuted / surface', c.textMuted, c.surface))
      ..add(_Pair('textMuted / surfaceSoft', c.textMuted, c.surfaceSoft))
      ..add(_Pair('text / surfaceSoft', c.text, c.surfaceSoft))
      ..add(_Pair('beyaz / correct', const Color(0xFFFFFFFF), o.correct))
      ..add(_Pair('beyaz / wrong', const Color(0xFFFFFFFF), o.wrong))
      ..add(_Pair('text / green (düğme)', c.text, o.green))
      ..add(_Pair('text / yellow (düğme)', c.text, o.yellow))
      ..add(_Pair('text / turquoise', c.text, o.turquoise))
      ..add(_Pair('text / pink', c.text, o.pink))
      ..add(_Pair('text / goldMid', c.text, o.goldMid))
      ..add(_Pair('beyaz / bg', c.onBackground, c.bgTop));
    for (var i = 0; i < o.streakLadder.length; i++) {
      pairs.add(_Pair('text / streakLadder[$i]', c.text, o.streakLadder[i]));
    }
  }
  if (palette == IyPalette.modern) {
    final m = c.modern!;
    pairs
      ..add(_Pair('text / accentSoft', c.text, m.accentSoft))
      ..add(_Pair('accent / surface (metin)', c.accent, c.surface))
      ..add(_Pair('accent / bg (metin)', c.accent, c.bgTop))
      ..add(_Pair('accentStrong / accentSoft', c.accentStrong, m.accentSoft))
      ..add(_Pair('success / successSoft', c.success, m.successSoft))
      ..add(_Pair('error / errorSoft', c.error, m.errorSoft))
      ..add(_Pair('gold / warningSoft', c.gold, m.warningSoft))
      ..add(
        _Pair('warning / surface (simge)', c.warning, c.surface, large: true),
      )
      ..add(_Pair('border / bg (bileşen)', c.border, c.bgTop, large: true));
  }
  _componentPairs(palette, c, glass, pairs);
  _fieldAndRingPairs(palette, c, pairs);
  _scorePairs(palette, c, glass, pairs);
  return pairs;
}

/// P4 bileşen çiftleri: şık kutusu, geri bildirim hapı, düğme, hap, segment,
/// metin alanı, büyük başlat düğmesi, geri sayım ve süre çubuğu.
void _componentPairs(
  IyPalette palette,
  IyColors c,
  IyGlass glass,
  List<_Pair> pairs,
) {
  final comp = IyComponents.forPalette(palette);
  // Cam yüzeyler yarı saydam: zeminin her üç noktasında denenir.
  final bases = palette.isCam
      ? {'bgTop': c.bgTop, 'bgMid': c.bgMid, 'bgBottom': c.bgBottom}
      : {'bg': c.bgTop};

  final scrim = IyComponents.textScrim(palette);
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
          _Pair(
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
    ..add(_Pair('süre dolgusu / iz', comp.timerFill, trackBase, large: true))
    ..add(
      _Pair(
        'süre dolgusu (az) / iz',
        comp.timerLowFill,
        trackBase,
        large: true,
      ),
    );

  if (palette == IyPalette.oyun) {
    final o = c.oyun!;
    pairs
      ..add(_Pair('hap seçili metin / turkuaz', c.text, o.turquoise))
      ..add(_Pair('hap seçili değil metin / yumuşak', c.text, c.surfaceSoft))
      ..add(_Pair('düğme birincil metin / yeşil', c.text, o.green))
      ..add(_Pair('düğme ikincil metin / yüzey', c.text, c.surface))
      ..add(_Pair('sayı ayarlayıcı glifi / sarı', c.text, o.yellow))
      ..add(
        _Pair(
          'segment seçili metin / turkuaz',
          comp.segmentedSelectedText,
          comp.segmentedSelectedFill,
        ),
      )
      ..add(
        _Pair(
          'segment seçili değil / iz',
          comp.segmentedUnselectedText,
          comp.segmentedTrack,
        ),
      )
      ..add(_Pair('alan metin / dolgu', c.text, comp.fieldFill))
      ..add(_Pair('alan sayı metin / dolgu', c.text, comp.fieldFillNumeric))
      ..add(_Pair('başlat etiketi / yeşil', c.text, o.green))
      ..add(_Pair('geri sayım rakamı / altın', c.text, o.goldMid, large: true))
      ..add(_Pair('süre yan yazısı / zemin', c.onBackground, c.bgTop))
      ..add(_Pair('şık harfi / mavi', comp.keyText, o.blue))
      ..add(_Pair('şık harfi / sarı', comp.keyText, o.yellow))
      ..add(_Pair('şık harfi / yeşil', comp.keyText, o.green))
      ..add(_Pair('şık harfi / pembe', comp.keyText, o.pink));
  } else if (palette == IyPalette.modern) {
    pairs
      ..add(_Pair('hap seçili metin / vurgu', c.onAccent, c.accent))
      ..add(_Pair('hap seçili değil metin / yüzey', c.text, c.surface))
      ..add(_Pair('düğme ikincil metin / yüzey', c.text, c.surface))
      ..add(
        _Pair(
          'segment seçili metin / beyaz',
          comp.segmentedSelectedText,
          comp.segmentedSelectedFill,
        ),
      )
      ..add(
        _Pair(
          'segment seçili değil / iz',
          comp.segmentedUnselectedText,
          comp.segmentedTrack,
        ),
      )
      ..add(_Pair('alan metin / dolgu', c.text, comp.fieldFill))
      ..add(_Pair('başlat etiketi / vurgu', c.onAccent, c.accent, large: true))
      ..add(
        _Pair(
          'başlat etiketi / açık uç',
          c.onAccent,
          comp.startHighlight,
          large: true,
        ),
      )
      ..add(_Pair('başlat altyazısı / vurgu', c.onAccent, c.accent))
      ..add(_Pair('geri sayım rakamı / zemin', c.text, c.bgTop, large: true))
      ..add(_Pair('şık harfi / yüzey', comp.keyText, c.surface))
      ..add(_Pair('süre yan yazısı / zemin', c.onBackground, c.bgTop));
  } else {
    // Cam: yarı saydam yüzeyler zeminin üç noktasında denenir.
    bases.forEach((n, base) {
      final soft = overlayColor(glass.subtle.fillTop, base);
      final tinted = overlayColor(
        Color.alphaBlend(IyComponents.textScrim(palette), glass.tinted.fillTop),
        base,
      );
      final orb = overlayColor(glass.orb.stops[2], base);
      pairs
        ..add(_Pair('düğme ikincil metin / soluk cam on $n', c.text, soft))
        ..add(_Pair('düğme birincil metin / renkli cam on $n', c.text, tinted))
        ..add(_Pair('hap seçili değil metin / soluk cam on $n', c.text, soft))
        ..add(
          _Pair(
            'segment seçili metin / seçili dolgu on $n',
            comp.segmentedSelectedText,
            overlayColor(comp.segmentedSelectedFill, base),
          ),
        )
        ..add(
          _Pair(
            'segment seçili değil metin / iz on $n',
            comp.segmentedUnselectedText,
            overlayColor(comp.segmentedTrack, base),
            backdrop: base,
          ),
        )
        ..add(
          _Pair(
            'alan metin / dolgu on $n',
            c.text,
            overlayColor(comp.fieldFill, base),
          ),
        )
        ..add(
          _Pair(
            'geri sayım rakamı / cam on $n',
            c.text,
            overlayColor(glass.surface.fillTop, base),
            large: true,
          ),
        )
        ..add(_Pair('başlat etiketi / küre on $n', c.text, orb, large: true))
        ..add(
          _Pair(
            'başlat altyazısı / küre on $n',
            c.textMuted,
            orb,
            backdrop: base,
          ),
        )
        ..add(
          _Pair(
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
          _Pair(
            'şık harfi doğru / rozet on $n',
            comp.keyCorrectText,
            overlayColor(comp.keyResultFill, base),
          ),
        )
        ..add(
          _Pair(
            'şık harfi yanlış / rozet on $n',
            comp.keyWrongText,
            overlayColor(comp.keyResultFill, base),
          ),
        );
    });
    pairs.add(_Pair('süre yan yazısı / zemin', c.onBackground, c.bgMid));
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
  List<_Pair> pairs,
) {
  final look = IyScoreLook.forPalette(palette);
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
    pairs.add(_Pair('puan sayısı / $n', c.text, card));
    if (look.header.labelSize > 0) {
      pairs.add(_Pair('"Puan" etiketi / $n', look.header.labelColor, card));
    }
    for (var i = 0; i < look.tag.fill.length; i++) {
      pairs.add(
        _Pair(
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
          _Pair(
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
      _Pair(
        'eşik işareti sönük kontur / $bgName',
        star.off,
        markerBg,
        large: true,
        backdrop: markerBg,
      ),
    )
    ..add(
      _Pair(
        'eşik işareti ulaşılmış / $bgName',
        star.outlineWidth > 0 && star.outline.a > 0 ? star.outline : star.on[0],
        markerBg,
        large: true,
        backdrop: markerBg,
      ),
    )
    ..add(
      _Pair(
        'ham puan dolgusu (orta) / opak iz',
        bar.raw[bar.raw.length ~/ 2],
        bar.trackSolid,
        large: true,
      ),
    );
}

void _fieldAndRingPairs(IyPalette palette, IyColors c, List<_Pair> pairs) {
  final comp = IyComponents.forPalette(palette);
  final bgs = palette.isCam
      ? {'bgTop': c.bgTop, 'bgMid': c.bgMid, 'bgBottom': c.bgBottom}
      : {'bg': c.bgTop};
  final labelColor = palette == IyPalette.oyun ? c.onBackground : c.textMuted;
  bgs.forEach((n, base) {
    pairs
      ..add(
        _Pair('alan etiketi / zemin on $n', labelColor, base, backdrop: base),
      )
      ..add(
        _Pair(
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
          _Pair(
            'geri sayım halkası[$i] / zemin on $n',
            rings[i],
            base,
            large: true,
          ),
        );
      }
    }
  });
}

/// Eşiği geçemeyen bilinen çiftler. Eşik DÜŞÜRÜLMEZ; çiftler tasarım kararı
/// bekler ve rapora girer. Düzeltilince bu listeden çıkarılır (aşağıdaki
/// "bilinen açıklar hâlâ açık" testi bunu zorunlu kılar).
const _timerBar =
    'süre çubuğu; kalan saniye yan yazıda sayıyla da verilir, tuval rengi';

const _knownGaps = <String, String>{
  'modern: warning / surface (simge)':
      'E0A100 beyaz üstünde 2.27:1; simge her zaman metinle birlikte',
  'modern: border / bg (bileşen)':
      'D5E1E6 / F5F8F8 1.25:1; süs çerçevesi, kart yüzeyi ayırır',
  'oyun: süre dolgusu / iz': '1.95:1; $_timerBar',
  'oyun: süre dolgusu (az) / iz': '1.03:1; $_timerBar',
  'modern: süre dolgusu (az) / iz': '1.89:1; $_timerBar',
};

void main() {
  for (final palette in IyPalette.values) {
    group('kontrast · ${palette.name}', () {
      for (final pair in _pairs(palette)) {
        final key = '${palette.name}: ${pair.name}';
        if (_knownGaps.containsKey(key)) continue;
        test('${pair.name} ≥ ${pair.threshold}', () {
          expect(
            pair.ratio,
            greaterThanOrEqualTo(pair.threshold),
            reason: '${pair.name} oranı ${pair.ratio.toStringAsFixed(2)}',
          );
        });
      }
    });
  }

  test('bilinen açıklar hâlâ açık (düzelen çift listeden çıkarılmalı)', () {
    final all = {
      for (final p in IyPalette.values)
        for (final pair in _pairs(p)) '${p.name}: ${pair.name}': pair,
    };
    for (final key in _knownGaps.keys) {
      expect(all.containsKey(key), isTrue, reason: 'çift yok: $key');
      expect(all[key]!.ratio, lessThan(all[key]!.threshold), reason: key);
    }
  });

  test('rapor: bütün oranlar', () {
    final lines = <String>[];
    for (final p in IyPalette.values) {
      for (final pair in _pairs(p)) {
        final ok = pair.ratio >= pair.threshold;
        lines.add(
          '${ok ? 'OK  ' : 'FAIL'} ${p.name}: ${pair.name} '
          '${pair.ratio.toStringAsFixed(2)} (eşik ${pair.threshold})',
        );
      }
    }
    // ignore: avoid_print
    print(lines.join('\n'));
  });
}
