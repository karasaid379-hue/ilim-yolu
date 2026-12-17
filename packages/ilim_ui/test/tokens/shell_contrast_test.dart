import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// Kabuk bileşenlerinin (avatar, alt gezinme, kürsü, sıralama satırı, Akıllı
/// Rehber) metin/zemin çiftleri. Gövde metni ≥ 4.5, büyük metin ve bileşen
/// simgeleri ≥ 3.0. Eşik düşürülmez; geçmeyen çift token düzeltmesi ister.
class _Pair {
  const _Pair(this.name, this.fg, this.bg, {this.large = false});

  final String name;
  final Color fg;
  final Color bg;
  final bool large;

  double get ratio => contrastRatio(fg, bg);
  double get threshold => large ? kLargeContrast : kBodyContrast;
}

Color _flat(IyBoxLook look, Color base) =>
    overlayColor(look.fill, base).withAlpha(255);

List<_Pair> _pairs(IyPalette palette) {
  final c = IyColors.forPalette(palette);
  final s = IyShellLook.forPalette(palette);
  final glass = IyGlass.forPalette(palette);
  final cam = palette.isCam;
  final pairs = <_Pair>[];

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
        ..add(_Pair('text / sayfa $tag ($n)', c.text, base))
        ..add(_Pair('textMuted / sayfa $tag ($n)', c.textMuted, base))
        ..add(
          _Pair(
            'kaynak cihaz / sayfa $tag ($n)',
            s.sourceDeviceText,
            overlayColor(s.sourceDeviceFill, base),
          ),
        )
        ..add(
          _Pair(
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
          _Pair(
            'baş simge / sayfa $tag ($n)',
            s.headIconColor,
            head,
            large: true,
          ),
        );
      }

      // Kart (panel) ve içindekiler.
      final panel = s.panelBox.isGlass
          ? glassOver(glass.surface, base)
          : _flat(s.panelBox, base);
      pairs
        ..add(_Pair('text / kart $tag ($n)', c.text, panel))
        ..add(_Pair('textMuted / kart $tag ($n)', c.textMuted, panel))
        ..add(
          _Pair(
            'yardım gövdesi / kart $tag ($n)',
            cam || palette == IyPalette.modern ? c.textMuted : c.text,
            panel,
          ),
        )
        ..add(_Pair('rapor bağlantısı / kart $tag ($n)', s.reportLink, panel))
        ..add(_Pair('teşekkür / kart $tag ($n)', s.thanksText, panel))
        ..add(
          _Pair(
            'not metni / kart $tag ($n)',
            s.noteText,
            overlayColor(s.noteFill, panel),
          ),
        )
        ..add(
          _Pair(
            'not simgesi / kart $tag ($n)',
            s.noteIcon,
            overlayColor(s.noteFill, panel),
            large: true,
          ),
        )
        ..add(
          _Pair(
            'kayıtlı ayar / kart $tag ($n)',
            s.savedText,
            overlayColor(s.savedFill, panel),
          ),
        );

      final rowsBase = s.rowsBox.isGlass
          ? glassOver(glass.subtle, panel)
          : _flat(s.rowsBox, panel);
      pairs
        ..add(_Pair('text / satırlar $tag ($n)', c.text, rowsBase))
        ..add(
          _Pair(
            'satır etiketi / satırlar $tag ($n)',
            s.rowsLabelText,
            rowsBase,
          ),
        )
        ..add(
          _Pair(
            'kayıtlı ayar / satırlar $tag ($n)',
            s.savedText,
            overlayColor(s.savedFill, rowsBase),
          ),
        );

      final tries = s.triesBox.isGlass
          ? glassOver(glass.subtle, panel)
          : _flat(s.triesBox, panel);
      pairs.add(_Pair('text / örnek istek $tag ($n)', c.text, tries));

      if (s.rulingIconSize > 0) {
        final ruling = s.rulingIconBox.isGlass
            ? glassOver(glass.subtle, panel)
            : _flat(s.rulingIconBox, panel);
        pairs.add(
          _Pair(
            'hüküm simgesi / kart $tag ($n)',
            s.rulingIconColor,
            ruling,
            large: true,
          ),
        );
      }

      // Giriş çubuğu, örnek çipler, gönder ve kapat.
      final input = s.inputBox.isGlass
          ? glassOver(glass.subtle, base)
          : _flat(s.inputBox, base);
      pairs
        ..add(_Pair('text / giriş $tag ($n)', c.text, input))
        ..add(_Pair('ipucu / giriş $tag ($n)', c.textMuted, input));
      final chip = s.chipBox.isGlass
          ? glassOver(glass.subtle, base)
          : _flat(s.chipBox, base);
      pairs.add(_Pair('text / örnek çip $tag ($n)', c.text, chip));
      final close = s.iconButtonBox.isGlass
          ? glassOver(glass.subtle, base)
          : _flat(s.iconButtonBox, base);
      pairs.add(_Pair('simge / kapat $tag ($n)', c.text, close, large: true));
      final send = s.sendBox.isGlass
          ? glassOver(
              glass.tinted,
              base,
              scrim: IyComponents.textScrim(palette),
            )
          : _flat(s.sendBox, base);
      pairs.add(
        _Pair('gönder simgesi $tag ($n)', s.sendIcon, send, large: true),
      );
      final start = s.readyStartBox.isGlass
          ? glassOver(
              glass.tinted,
              panel,
              scrim: IyComponents.textScrim(palette),
            )
          : _flat(s.readyStartBox, panel);
      pairs.add(
        _Pair(
          'Başla / düğme $tag ($n)',
          s.readyStartText,
          Color.alphaBlend(s.readyStartScrim, start),
        ),
      );
      final change = s.readyChangeBox.isGlass
          ? glassOver(glass.subtle, panel)
          : _flat(s.readyChangeBox, panel);
      pairs.add(_Pair('Değiştir / düğme $tag ($n)', s.readyChangeText, change));
      if (s.readyBadgeSize > 0) {
        final badge = s.readyBadgeBox.isGlass
            ? glassOver(
                glass.tinted,
                panel,
                scrim: IyComponents.textScrim(palette),
              )
            : _flat(s.readyBadgeBox, panel);
        pairs.add(
          _Pair('onay simgesi $tag ($n)', s.readyBadgeIcon, badge, large: true),
        );
      }
    }
  }

  if (palette == IyPalette.oyun) {
    pairs
      ..add(_Pair('balon metni', c.text, s.balloonFill))
      // Nur'un alevi süstür (maskot ekran okuyucudan gizli); çizgisi sınanır.
      ..add(
        _Pair('Nur çizgisi / sarı yüz', c.text, s.nurBox.fill, large: true),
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
      ..add(_Pair('gezinme seçili / ${entry.key}', s.navSelectedText, selected))
      ..add(
        _Pair(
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
      ..add(_Pair('sıra / kart (${entry.key})', c.textMuted, card))
      ..add(_Pair('ad / kart (${entry.key})', c.text, card));
    final me = s.meBox.isGlass
        ? glassOver(
            glass.tinted,
            entry.value,
            scrim: IyComponents.textScrim(palette),
          )
        : _flat(s.meBox, entry.value);
    pairs
      ..add(_Pair('kendi satırı ad / ${entry.key}', c.text, me))
      ..add(_Pair('kendi satırı sıra / ${entry.key}', s.meRankText, me))
      ..add(_Pair('kendi satırı alt metin / ${entry.key}', s.meSubText, me));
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
        pairs.add(
          _Pair('kürsü sırası $rank / ${entry.key}', c.text, base, large: true),
        );
      }
      if (palette == IyPalette.oyun) {
        pairs
          ..add(_Pair('kürsü adı ve değeri / 1. kaide', c.text, s.medal1Face))
          ..add(_Pair('kürsü adı ve değeri / 2. kaide', c.text, s.medal2Face))
          ..add(_Pair('kürsü adı ve değeri / 3. kaide', c.text, s.medal3Face));
      } else {
        pairs
          ..add(_Pair('kürsü adı / ${entry.key}', c.text, entry.value))
          ..add(_Pair('kürsü değeri / ${entry.key}', c.gold, entry.value));
      }
    }
  }
  if (palette == IyPalette.modern) {
    for (final (rank, face) in [
      (1, s.medal1Face),
      (2, s.medal2Face),
      (3, s.medal3Face),
    ]) {
      pairs.add(_Pair('madalya sırası $rank', c.text, face));
    }
    pairs.add(_Pair('sıra (satır) / kart', c.textMuted, c.surface));
  }
  return pairs;
}

void main() {
  for (final palette in IyPalette.values) {
    test('kabuk çiftleri · ${palette.name}', () {
      final failing = <String>[];
      for (final p in _pairs(palette)) {
        if (p.ratio < p.threshold) {
          failing.add(
            '${p.name}: ${p.ratio.toStringAsFixed(2)} < ${p.threshold}',
          );
        }
      }
      expect(failing, isEmpty, reason: failing.join('\n'));
    });
  }
}
