/// Oluşturucunun görünüm ve erişilebilirlik kuralları: kapalı düğmeler,
/// başlıklar, ekran okuyucu duyuruları, görünür alana kaydırma ve yapışkan
/// başlık.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_features/src/profile/avatar/composer_widgets.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/composer.dart';
import '../support/fakes.dart';
import '../support/harness.dart';

const Size _wide = Size(1600, 7000);
const Size _phone = Size(390, 844);

Future<ComposerResult> _open(
  WidgetTester tester, {
  AvatarSpec? start,
  Size size = _wide,
  double textScale = 1,
  IyPalette palette = IyPalette.camNight,
  bool reduceMotion = true,
}) async {
  await pumpApp(
    tester,
    size: size,
    textScale: textScale,
    palette: palette,
    profile: sampleProfile(),
    reduceMotion: reduceMotion,
    overrides: [avatarRandomProvider.overrideWithValue(Random(7))],
  );
  return openComposer(tester, start: start);
}

CharacterSpec _starter(String figure) => avatarStarterCharacter(figure);

/// Ekran okuyucuya giden duyurular.
List<String> _announcements(WidgetTester tester) {
  final messages = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger
    ..setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
      message,
    ) async {
      if (message case {
        'type': 'announce',
        'data': {'message': final String text},
      }) {
        messages.add(text);
      }
      return null;
    });
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return messages;
}

/// [finder] altında ya da üstünde soluklaştırma var mı (kendi ekranı içinde).
bool _faded(WidgetTester tester, Finder finder) => tester
    .widgetList<Opacity>(
      find.descendant(of: finder, matching: find.byType(Opacity)),
    )
    .any((o) => o.opacity < 1);

/// [finder]'ın ekranda bütünüyle görünüp görünmediği.
void _expectOnScreen(WidgetTester tester, Finder finder, {double top = 0}) {
  final rect = tester.getRect(finder);
  expect(rect.top, greaterThanOrEqualTo(top), reason: '$finder $rect');
  expect(rect.bottom, lessThanOrEqualTo(_phone.height), reason: '$rect');
}

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(composerScrollKey),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

void main() {
  testWidgets('Kıyafet ve Renk karolarında aksesuar çizilmez', (tester) async {
    await _open(
      tester,
      start: _starter('figure.kiz').copyWith(accessoryIds: ['acc.fidan']),
    );
    for (final id in ['outfit.tisort', 'pal.gri']) {
      final art = tester.widget<ComposerPartArt>(
        find.descendant(
          of: find.byKey(ValueKey(id)),
          matching: find.byType(ComposerPartArt),
        ),
      );
      expect((art.spec as CharacterSpec).accessoryIds, isEmpty, reason: id);
    }
  });

  group('kapalı düğmeler soluklaştırılmaz, taslak renklerini alır', () {
    for (final palette in IyPalette.values) {
      testWidgets(palette.name, (tester) async {
        await _open(tester, palette: palette, size: _phone);
        final next = find.byKey(composerContinueKey);
        expect(tester.widget<IyButton>(next).offLook, isNotNull);
        expect(_faded(tester, next), isFalse);

        await chooseFigure(tester, 'figure.kiz');
        final undo = find.byKey(composerUndoKey);
        expect(tester.widget<ComposerAction>(undo).onPressed, isNull);
        expect(_faded(tester, undo), isFalse);
        final iy = IyTheme.of(tester.element(undo));
        final label = tester.widget<Text>(
          find.descendant(of: undo, matching: find.text('Geri al')),
        );
        expect(label.style!.color, IyComposerLook.of(iy).actionOffText);
      });
    }

    testWidgets('Oyun yapışkan başlığında kapalı Geri al ayrılır', (
      tester,
    ) async {
      await _open(
        tester,
        palette: IyPalette.oyun,
        size: _phone,
        start: _starter('figure.kiz'),
      );
      _position(tester).jumpTo(600);
      await settle(tester);
      final undo = find.byKey(composerUndoKey);
      final random = find.byKey(composerRandomKey);
      Color ink(Finder of, String text) => tester
          .widget<Text>(find.descendant(of: of, matching: find.text(text)))
          .style!
          .color!;
      expect(ink(undo, 'Geri al'), isNot(ink(random, 'Rastgele')));
      expect(ink(undo, 'Geri al'), const Color(0xFF35506E));
    });
  });

  testWidgets('Modern başlıklar serif (display) yazı ailesindedir', (
    tester,
  ) async {
    await _open(tester, palette: IyPalette.modern);
    String family(String text) =>
        tester.widget<Text>(find.text(text).first).style!.fontFamily!;
    final serif = IyTheme.of(tester.element(find.text('Avatarınız kim olsun?')))
        .type
        .displayFamily;
    expect(family('Avatarınız kim olsun?'), contains(serif));
    await chooseFigure(tester, 'figure.kiz');
    expect(family('Kıyafet'), contains(serif));
    expect(family('Avatarınızı kurun'), contains(serif));
  });

  group('ekran okuyucu', () {
    testWidgets('öneri sayısı duyurulur; uygulandı tek kez', (tester) async {
      final handle = tester.ensureSemantics();
      final said = _announcements(tester);
      await _open(tester, start: _starter('figure.kiz'));
      await tapKey(tester, const ValueKey('oner-baslik'));
      await tapKey(tester, const ValueKey('oner'));
      expect(said.last, '3 öneri hazır.');
      // Kart etiketi avatarın özetini okur.
      expect(
        find.bySemanticsLabel(RegExp(r'^Öneri 1\. .*Ten: ')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Öneriler'), findsOneWidget);
      said.clear();
      await tapKey(tester, const ValueKey('oner-uygula-0'));
      expect(said, ['Öneri uygulandı.']);
      final live = find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.liveRegion ?? false),
      );
      expect(
        find.descendant(of: live, matching: find.text('Öneri uygulandı.')),
        findsNothing,
      );
      handle.dispose();
    });

    testWidgets('önizleme ten, yüz, saç, saç rengi ve sakalı söyler', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester, start: _starter('figure.erkek'));
      final label = tester.getSemantics(find.byKey(composerPreviewKey)).label;
      for (final part in [
        'Ten: ',
        'Yüz: ',
        'Saç: ',
        'Saç rengi: ',
        'Sakal: ',
      ]) {
        expect(label, contains(part));
      }
      handle.dispose();
    });

    testWidgets('Rastgele, Geri al ve adım değişimi duyurulur', (tester) async {
      final said = _announcements(tester);
      await _open(tester);
      said.clear();
      await chooseFigure(tester, 'figure.kiz');
      expect(said.last, 'Avatarını kur');
      await tapKey(tester, composerRandomKey);
      expect(said.last, 'Rastgele avatar hazır.');
      await tapKey(tester, composerUndoKey);
      expect(said.last, 'Son değişiklik geri alındı.');
      await tapKey(tester, composerFigureKey);
      expect(said.last, 'Kişiyi değiştir');
    });

    testWidgets('kişi kartı yalnız işaretli (checked) durumunu taşır', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await tapKey(tester, const ValueKey('figure.kiz'));
      final flags = tester
          .getSemantics(find.byKey(const ValueKey('figure.kiz')))
          .flagsCollection;
      expect(flags.isChecked.name, 'isTrue');
      expect(flags.isSelected.name, 'none');
      handle.dispose();
    });
  });

  group('uyarı kutuları görünür alana gelir ve duyurulur', () {
    testWidgets('el çakışması', (tester) async {
      final said = _announcements(tester);
      await _open(
        tester,
        size: _phone,
        start: _starter('figure.kiz').copyWith(accessoryIds: ['acc.fidan']),
      );
      await tapKey(tester, const ValueKey('tumu-accessory'));
      said.clear();
      await tapPart(tester, 'acc.alet');
      final box = find.byKey(const ValueKey('el-uyarisi'));
      expect(box, findsOneWidget);
      _expectOnScreen(tester, box, top: IyComposerSizes.stickyHeight);
      expect(said.single, startsWith('Bir elde yalnız bir şey tutulur.'));
    });

    testWidgets('el çakışması: hareket açıkken kayarak gelir', (tester) async {
      // Döngüsel zemin animasyonu testte durmaz: çerçeveler elle ilerletilir.
      Future<void> frames() async {
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await pumpApp(
        tester,
        palette: IyPalette.modern,
        profile: sampleProfile(),
        reduceMotion: false,
        settleFirst: false,
      );
      unawaited(
        showAvatarComposer(
          tester.element(find.byType(Scaffold).first),
          start: _starter('figure.kiz').copyWith(accessoryIds: ['acc.fidan']),
        ),
      );
      await frames();
      Future<void> tap(Key key) async {
        await tester.ensureVisible(find.byKey(key));
        await frames();
        await tester.tap(find.byKey(key));
        await frames();
      }

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('tumu-accessory')),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(composerScrollKey),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tap(const ValueKey('tumu-accessory'));
      await tap(const ValueKey('acc.alet'));
      _expectOnScreen(
        tester,
        find.byKey(const ValueKey('el-uyarisi')),
        top: IyComposerSizes.stickyHeight,
      );
    });

    testWidgets('iki aksesuar sınırı', (tester) async {
      final said = _announcements(tester);
      await _open(
        tester,
        size: _phone,
        start: _starter('figure.kiz')
            .copyWith(accessoryIds: ['acc.gozluk', 'acc.atki']),
      );
      await tapKey(tester, const ValueKey('tumu-accessory'));
      for (var i = 0; i < 2; i++) {
        said.clear();
        await tapPart(tester, 'acc.alet');
        final box = find.byKey(const ValueKey('aksesuar-siniri'));
        _expectOnScreen(tester, box, top: IyComposerSizes.stickyHeight);
        expect(said, hasLength(1), reason: '$i');
      }
    });

    testWidgets('Kişi değişti', (tester) async {
      final said = _announcements(tester);
      await _open(tester, size: _phone, start: _starter('figure.kiz'));
      _position(tester).jumpTo(1400);
      await settle(tester);
      await tapKey(tester, composerFigureKey);
      said.clear();
      await chooseFigure(tester, 'figure.erkek');
      final box = find.byKey(const ValueKey('kisi-degisti'));
      expect(box, findsOneWidget);
      _expectOnScreen(tester, box, top: IyComposerSizes.stickyHeight);
      expect(said.any((m) => m.contains('Erkek')), isTrue, reason: '$said');
    });
  });

  testWidgets('yapışkan başlığa geçişte önizleme ve geri kırpılmaz', (
    tester,
  ) async {
    await _open(tester, size: _phone, start: _starter('figure.kiz'));
    final top = tester.getRect(find.byKey(composerScrollKey)).top;
    for (var offset = 0.0; offset <= 260; offset += 20) {
      _position(tester).jumpTo(offset);
      await tester.pump();
      for (final key in [composerBackKey, composerPreviewKey]) {
        final rect = tester.getRect(find.byKey(key));
        expect(
          rect.top,
          greaterThanOrEqualTo(top),
          reason: '$key kaydırma $offset: $rect',
        );
      }
    }
  });

  testWidgets('Oyun: beyaz kart üstündeki düğmeler kart rengini alır', (
    tester,
  ) async {
    await _open(tester, palette: IyPalette.oyun, start: _starter('figure.kiz'));
    await tapKey(tester, const ValueKey('oner-baslik'));
    expect(
      tester.widget<IyButton>(find.byKey(const ValueKey('oner'))).onCard,
      isTrue,
    );
  });

  testWidgets('Cam: kişi adımındaki cihaz notu scrim üstündedir', (
    tester,
  ) async {
    await _open(tester);
    expect(
      find.ancestor(
        of: find.text('Bu seçimler cihazında kalır.'),
        matching: find.byType(CamZeminTextScrim),
      ),
      findsOneWidget,
    );
  });

  group('metin kontrastı', () {
    for (final palette in IyPalette.values) {
      for (final scale in goldenTextScales) {
        testWidgets('${palette.name} $scale', (tester) async {
          final handle = tester.ensureSemantics();
          await _open(tester, palette: palette, textScale: scale, size: _phone);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await chooseFigure(tester, 'figure.kadin');
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });
}
