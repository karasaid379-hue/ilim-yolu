import 'package:flutter/painting.dart';
import 'package:ilim_ui/ilim_ui.dart';

import 'contrast_pairs.dart';

/// Kabuk bileşenlerinin (avatar, alt gezinme, kürsü, sıralama satırı, Akıllı
/// Rehber) metin/zemin çiftleri. Gövde metni ≥ 4.5 (yüksek kontrast 7), büyük
/// metin ≥ 3.0 (yüksek kontrast 4.5), bileşen simgeleri ≥ 3.0. Eşik
/// düşürülmez; geçmeyen çift token düzeltmesi ister.
Color _flat(IyBoxLook look, Color base) =>
    overlayColor(look.fill, base).withAlpha(255);

/// [palette] için kabuk çiftleri; [highContrast] doğruysa yüksek kontrast
/// tokenları ve eşikleriyle.
List<Pair> shellPairs(IyPalette palette, {bool highContrast = false}) {
  final c = IyColors.forPalette(palette, highContrast: highContrast);
  final s = IyShellLook.forPalette(palette, highContrast: highContrast);
  final glass = IyGlass.forPalette(palette, highContrast: highContrast);
  final cam = palette.isCam;
  final pairs = <Pair>[];

  // Zeminler. Cam'da yüzeyler yarı saydamdır: ekranın en açık yeri (bgTop)
  // üstüne bindirilir; kötü durum budur.
  final screen = {'bgTop': c.bgTop, 'bgMid': c.bgMid, 'bgBottom': c.bgBottom};

  Color glassOver(GlassSpec spec, Color base, {Color? scrim}) {
    var top = spec.fillTop;
    if (scrim != null) top = Color.alphaBlend(scrim, top);
    return overlayColor(top, base).withAlpha(255);
  }

  // Alt sayfa: dolgunun açık ucu, ekran karartmasının üstünde.
  Color sheetBase(Color screenColor) {
    final dimmed = overlayColor(s.sheetScrim, screenColor);
    // Açık uç `sheetFill`dir (gece de gündüz de); koyu uç ayrıca `sheetFillEnd`
    // ile denenir.
    return overlayColor(s.sheetFill, dimmed).withAlpha(255);
  }

  for (final entry in screen.entries) {
    final n = entry.key;
    final sheet = cam ? sheetBase(entry.value) : s.sheetFill;
    final sheetEnd = cam
        ? overlayColor(
            s.sheetFillEnd,
            overlayColor(s.sheetScrim, entry.value),
          ).withAlpha(255)
        : s.sheetFillEnd;
    for (final (tag, base) in [('açık uç', sheet), ('koyu uç', sheetEnd)]) {
      pairs
        ..add(Pair('text / sayfa $tag ($n)', c.text, base))
        ..add(Pair('textMuted / sayfa $tag ($n)', c.textMuted, base))
        ..add(
          Pair(
            'kaynak cihaz / sayfa $tag ($n)',
            s.sourceDeviceText,
            overlayColor(s.sourceDeviceFill, base),
          ),
        )
        ..add(
          Pair(
            'kaynak çevrimiçi / sayfa $tag ($n)',
            s.sourceOnlineText,
            overlayColor(s.sourceOnlineFill, base),
          ),
        );
      if (s.headIconSize > 0) {
        final head = s.headIconBox.isGlass
            ? glassOver(glass.subtle, base)
            : overlayColor(s.headIconBox.fill, base);
        pairs.add(
          Pair(
            'baş simge / sayfa $tag ($n)',
            s.headIconColor,
            head,
            kind: PairKind.ui,
          ),
        );
      }

      // Kart (panel) ve içindekiler.
      final panel = s.panelBox.isGlass
          ? glassOver(glass.surface, base)
          : _flat(s.panelBox, base);
      pairs
        ..add(Pair('text / kart $tag ($n)', c.text, panel))
        ..add(Pair('textMuted / kart $tag ($n)', c.textMuted, panel))
        ..add(
          Pair(
            'yardım gövdesi / kart $tag ($n)',
            cam || palette == IyPalette.modern ? c.textMuted : c.text,
            panel,
          ),
        )
        ..add(Pair('rapor bağlantısı / kart $tag ($n)', s.reportLink, panel))
        ..add(Pair('teşekkür / kart $tag ($n)', s.thanksText, panel))
        ..add(
          Pair(
            'not metni / kart $tag ($n)',
            s.noteText,
            overlayColor(s.noteFill, panel),
          ),
        )
        ..add(
          Pair(
            'not simgesi / kart $tag ($n)',
            s.noteIcon,
            overlayColor(s.noteFill, panel),
            kind: PairKind.ui,
          ),
        )
        ..add(
          Pair(
            'kayıtlı ayar / kart $tag ($n)',
            s.savedText,
            overlayColor(s.savedFill, panel),
          ),
        );

      final rowsBase = s.rowsBox.isGlass
          ? glassOver(glass.subtle, panel)
          : _flat(s.rowsBox, panel);
      pairs
        ..add(Pair('text / satırlar $tag ($n)', c.text, rowsBase))
        ..add(
          Pair('satır etiketi / satırlar $tag ($n)', s.rowsLabelText, rowsBase),
        )
        ..add(
          Pair(
            'kayıtlı ayar / satırlar $tag ($n)',
            s.savedText,
            overlayColor(s.savedFill, rowsBase),
          ),
        );

      final tries = s.triesBox.isGlass
          ? glassOver(glass.subtle, panel)
          : _flat(s.triesBox, panel);
      pairs.add(Pair('text / örnek istek $tag ($n)', c.text, tries));

      if (s.rulingIconSize > 0) {
        final ruling = s.rulingIconBox.isGlass
            ? glassOver(glass.subtle, panel)
            : _flat(s.rulingIconBox, panel);
        pairs.add(
          Pair(
            'hüküm simgesi / kart $tag ($n)',
            s.rulingIconColor,
            ruling,
            kind: PairKind.ui,
          ),
        );
      }

      // Giriş çubuğu, örnek çipler, gönder ve kapat.
      final input = s.inputBox.isGlass
          ? glassOver(glass.subtle, base)
          : _flat(s.inputBox, base);
      pairs
        ..add(Pair('text / giriş $tag ($n)', c.text, input))
        ..add(Pair('ipucu / giriş $tag ($n)', c.textMuted, input));
      final chip = s.chipBox.isGlass
          ? glassOver(glass.subtle, base)
          : _flat(s.chipBox, base);
      pairs.add(Pair('text / örnek çip $tag ($n)', c.text, chip));
      final close = s.iconButtonBox.isGlass
          ? glassOver(glass.subtle, base)
          : _flat(s.iconButtonBox, base);
      pairs.add(
        Pair('simge / kapat $tag ($n)', c.text, close, kind: PairKind.ui),
      );
      final send = s.sendBox.isGlass
          ? glassOver(
              glass.tinted,
              base,
              scrim: IyComponents.textScrim(
                palette,
                highContrast: highContrast,
              ),
            )
          : _flat(s.sendBox, base);
      pairs.add(
        Pair('gönder simgesi $tag ($n)', s.sendIcon, send, kind: PairKind.ui),
      );
      final start = s.readyStartBox.isGlass
          ? glassOver(
              glass.tinted,
              panel,
              scrim: IyComponents.textScrim(
                palette,
                highContrast: highContrast,
              ),
            )
          : _flat(s.readyStartBox, panel);
      pairs.add(
        Pair(
          'Başla / düğme $tag ($n)',
          s.readyStartText,
          Color.alphaBlend(s.readyStartScrim, start),
        ),
      );
      final change = s.readyChangeBox.isGlass
          ? glassOver(glass.subtle, panel)
          : _flat(s.readyChangeBox, panel);
      pairs.add(Pair('Değiştir / düğme $tag ($n)', s.readyChangeText, change));
      if (s.readyBadgeSize > 0) {
        final badge = s.readyBadgeBox.isGlass
            ? glassOver(
                glass.tinted,
                panel,
                scrim: IyComponents.textScrim(
                  palette,
                  highContrast: highContrast,
                ),
              )
            : _flat(s.readyBadgeBox, panel);
        pairs.add(
          Pair(
            'onay simgesi $tag ($n)',
            s.readyBadgeIcon,
            badge,
            kind: PairKind.ui,
          ),
        );
      }
    }
  }

  if (palette == IyPalette.oyun) {
    pairs
      ..add(Pair('balon metni', c.text, s.balloonFill))
      // Nur'un alevi süstür (maskot ekran okuyucudan gizli); çizgisi sınanır.
      ..add(
        Pair(
          'Nur çizgisi / sarı yüz',
          c.text,
          s.nurBox.fill,
          kind: PairKind.ui,
        ),
      );
  }

  // Alt gezinme.
  for (final entry in screen.entries) {
    final navBase = cam
        ? glassOver(glass.surface, entry.value)
        : (s.navBox.fill.a > 0 ? s.navBox.fill : c.bgMid);
    final selected = s.navSelectedBox.isGlass
        ? glassOver(glass.subtle, navBase)
        : overlayColor(s.navSelectedBox.fill, navBase).withAlpha(255);
    pairs
      ..add(Pair('gezinme seçili / ${entry.key}', s.navSelectedText, selected))
      ..add(
        Pair(
          'gezinme seçili değil / ${entry.key}',
          s.navUnselectedText,
          navBase,
        ),
      );
  }

  // Sıralama satırı ve kürsü.
  for (final entry in screen.entries) {
    final card = cam
        ? glassOver(glass.surface, entry.value)
        : _flat(
            IyBoxLook(
              kind: IyBoxKind.plain,
              fill: c.surface,
              fillEnd: c.surface,
              border: s.rowDivider,
              borderWidth: 0,
              edge: s.rowDivider,
              edgeDepth: 0,
              radius: 0,
            ),
            c.bgMid,
          );
    pairs
      ..add(Pair('sıra / kart (${entry.key})', c.textMuted, card))
      ..add(Pair('ad / kart (${entry.key})', c.text, card));
    final me = s.meBox.isGlass
        ? glassOver(
            glass.tinted,
            entry.value,
            scrim: IyComponents.textScrim(palette, highContrast: highContrast),
          )
        : _flat(s.meBox, entry.value);
    pairs
      ..add(Pair('kendi satırı ad / ${entry.key}', c.text, me))
      ..add(Pair('kendi satırı sıra / ${entry.key}', s.meRankText, me))
      ..add(Pair('kendi satırı alt metin / ${entry.key}', s.meSubText, me));
    if (IyPodium.shownIn(palette)) {
      for (final (rank, face) in [
        (1, s.medal1Face),
        (2, s.medal2Face),
        (3, s.medal3Face),
      ]) {
        final base = palette == IyPalette.oyun
            ? face
            : overlayColor(
                face.withValues(alpha: s.podiumFillAlphaTop),
                entry.value,
              ).withAlpha(255);
        if (palette == IyPalette.camDay) {
          // Açık blok açık zeminden ayrışmaz; koyu madalya kenarı çerçeve
          // olur (arayüz 3:1).
          pairs.add(
            Pair(
              'kürsü kenarı $rank / ${entry.key}',
              switch (rank) {
                1 => s.medal1Edge,
                2 => s.medal2Edge,
                _ => s.medal3Edge,
              },
              entry.value,
              kind: PairKind.ui,
            ),
          );
        }
        pairs.add(
          Pair(
            'kürsü sırası $rank / ${entry.key}',
            c.text,
            base,
            kind: PairKind.largeText,
          ),
        );
      }
      if (palette == IyPalette.oyun) {
        pairs
          ..add(Pair('kürsü adı ve değeri / 1. kaide', c.text, s.medal1Face))
          ..add(Pair('kürsü adı ve değeri / 2. kaide', c.text, s.medal2Face))
          ..add(Pair('kürsü adı ve değeri / 3. kaide', c.text, s.medal3Face));
      } else {
        pairs
          ..add(Pair('kürsü adı / ${entry.key}', c.text, entry.value))
          ..add(Pair('kürsü değeri / ${entry.key}', c.gold, entry.value));
      }
    }
  }
  if (palette == IyPalette.modern) {
    for (final (rank, face) in [
      (1, s.medal1Face),
      (2, s.medal2Face),
      (3, s.medal3Face),
    ]) {
      pairs.add(Pair('madalya sırası $rank', c.text, face));
    }
    pairs.add(Pair('sıra (satır) / kart', c.textMuted, c.surface));
  }
  return [for (final p in pairs) p.withHighContrast(highContrast)];
}
