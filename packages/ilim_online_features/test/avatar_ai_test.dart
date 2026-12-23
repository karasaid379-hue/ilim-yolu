/// Yapay zekâ avatarı arayüzü (B6-E3): 18+ kapısı ve çağrı sayacı, onay
/// akışı, her durum kodu, cihazda kalanlar, profil değişiminde temizlik,
/// alan ayarları ve erişilebilirlik.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_features/ilim_online_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../ilim_features/test/support/text_contrast.dart';
import 'support/avatar_harness.dart';

const _text = 'Öğretmenim, kitap okumayı ve bahçeyle uğraşmayı severim.';

Finder get _field => find.descendant(
  of: find.byKey(avatarAiTextKey),
  matching: find.byType(TextField),
);

String _fieldText(WidgetTester tester) =>
    tester.widget<TextField>(_field).controller!.text;

/// Listelenen öneri avatarları. Formda seçili avatar ilk yerel öneriyle aynı
/// olabildiğinden satırlar "Uygula" düğmesiyle sayılmaz.
Finder get _rows => find.descendant(
  of: find.byType(AvatarAiTab),
  matching: find.byType(IyAvatar),
);

String? _message(WidgetTester tester) {
  final finder = find.byKey(avatarAiMessageKey);
  return finder.evaluate().isEmpty ? null : tester.widget<Text>(finder).data;
}

/// Onaylı profil, kadın avatar seçili, "Yapay zekâ" sekmesi açık.
Future<(AvatarUi, PickerHostState)> _ready(
  WidgetTester tester, {
  IyPalette palette = IyPalette.camNight,
  double textScale = 1,
}) async {
  final ui = AvatarUi();
  await ui.consented();
  final host = await pumpPicker(
    tester,
    ui,
    selected: composedWoman(),
    palette: palette,
    textScale: textScale,
    size: const Size(390, 2600),
  );
  return (ui, host);
}

void main() {
  group('18+ kapısı', () {
    for (final (name, age, key) in [
      ('17 yaş', 17, avatarProfileKey),
      ('12 yaş', 12, avatarProfileKey),
      ('yaş bilinmiyor', null, avatarProfileKey),
      ('kaydedilmemiş profil', 30, null),
    ]) {
      testWidgets('$name: sekme yok, hiçbir ağ çağrısı yok', (tester) async {
        final ui = AvatarUi();
        await ui.consented();
        await pumpPicker(tester, ui, age: age, profileKey: key);
        expect(find.text('Yapay zekâ'), findsNothing);
        expect(find.byType(AvatarAiTab), findsNothing);
        expect(ui.transport.calls, 0);
      });
    }

    testWidgets('sekme açıklaması yalnız kaydedilmemiş 18+ profilde', (
      tester,
    ) async {
      final ui = AvatarUi();
      await tester.pumpWidget(const SizedBox.shrink());
      final context = tester.element(find.byType(SizedBox));
      String? note(int? age, String? key) => ui.module.avatarTabNote(
        context,
        AvatarTabRequest(
          age: age,
          profileKey: key,
          selected: null,
          onSelected: (_) {},
        ),
      );
      expect(
        note(30, null),
        'Yapay zekâ önerisi, profili kaydettikten sonra profil düzenleme '
        'ekranında açılır.',
      );
      expect(note(17, null), isNull);
      expect(note(null, null), isNull);
      expect(note(30, avatarProfileKey), isNull);
      expect(ui.transport.calls, 0);
    });

    testWidgets('yaş 18 altına düşünce açık sekme kaybolur', (tester) async {
      final (ui, host) = await _ready(tester);
      host.show(age: 16, profileKey: avatarProfileKey);
      await tester.pumpAndSettle();
      expect(find.byType(AvatarAiTab), findsNothing);
      expect(find.text('Yapay zekâ'), findsNothing);
      expect(ui.transport.calls, 0);
    });

    testWidgets('18 altında bölüm çizilmez; çağrı yok', (tester) async {
      final ui = AvatarUi();
      await pumpSection(
        tester,
        ui,
        profile: const ModuleProfile(key: avatarProfileKey, age: 17),
      );
      expect(find.byKey(avatarAiSectionKey), findsNothing);
      expect(ui.transport.calls, 0);
    });

    test('modül başlangıçta ve 18 altında çağrı yapmaz', () async {
      final ui = AvatarUi();
      expect(ui.module.routes, isEmpty);
      expect(ui.module.intentParser, isNull);
      expect(ui.transport.calls, 0);
    });
  });

  group('onay akışı', () {
    testWidgets('açılışta yalnız cihaz okunur; ağ çağrısı yok', (tester) async {
      final ui = AvatarUi();
      await pumpPicker(tester, ui);
      expect(find.byKey(avatarAiEnableKey), findsOneWidget);
      expect(find.byKey(avatarAiTextKey), findsNothing);
      expect(ui.transport.calls, 0);
    });

    testWidgets('bilgilendirme sağlayıcıyı ve onaylı cümleleri gösterir; '
        'Vazgeç hiçbir şey kaydetmez', (tester) async {
      final ui = AvatarUi();
      await pumpPicker(tester, ui);
      await tester.tap(find.byKey(avatarAiEnableKey));
      await tester.pumpAndSettle();
      expect(find.byType(AvatarAiConsentDialog), findsOneWidget);
      for (final line in [
        'Hizmet',
        'İlim Yolu',
        'Yapay zekâ sağlayıcısı',
        'Anthropic Claude',
        'Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ '
            'sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini '
            'yazma.',
        'Anthropic Claude, kötüye kullanımı önlemek için gönderilen metni bir '
            'süre saklayabilir; sağlayıcının yetkili çalışanları bu metni '
            'inceleyebilir.',
        'Metin yurt dışında işlenir.',
        'Veri işleme politikası sürümü: 1.',
      ]) {
        expect(find.text(line), findsOneWidget, reason: line);
      }
      expect(find.textContaining('saklanmaz'), findsNothing);
      await tester.ensureVisible(find.byKey(avatarAiCancelKey));
      await tester.tap(find.byKey(avatarAiCancelKey));
      await tester.pumpAndSettle();
      expect(await ui.store.read(avatarProfileKey), isNull);
      expect(ui.transport.grantCalls, 0);
      expect(find.byKey(avatarAiTextKey), findsNothing);
    });

    testWidgets('onaylanınca kayıt yazılır ve form açılır', (tester) async {
      final ui = AvatarUi();
      await pumpPicker(tester, ui);
      await tester.tap(find.byKey(avatarAiEnableKey));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(avatarAiAcceptKey));
      await tester.tap(find.byKey(avatarAiAcceptKey));
      await tester.pumpAndSettle();
      expect(await ui.store.read(avatarProfileKey), currentRecord);
      expect(ui.transport.grantCalls, 1);
      expect(ui.transport.suggestCalls, 0);
      expect(find.byKey(avatarAiTextKey), findsOneWidget);
    });

    for (final (name, setup, expected) in [
      (
        'özellik kapalı',
        (FakeAvatarTransport t) => t.policyValue = avatarPolicy(enabled: false),
        'şu anda kapalı',
      ),
      (
        'sunucuya ulaşılamıyor',
        (FakeAvatarTransport t) => t.policyError = StateError('ağ yok'),
        'açılamıyor',
      ),
      (
        'bilinmeyen sağlayıcı',
        (FakeAvatarTransport t) =>
            t.policyValue = avatarPolicy(providerDisplayName: 'Başka Model'),
        'açılamıyor',
      ),
    ]) {
      testWidgets('$name: diyalog açılmaz, not görünür', (tester) async {
        final ui = AvatarUi();
        setup(ui.transport);
        await pumpPicker(tester, ui);
        await tester.tap(find.byKey(avatarAiEnableKey));
        await tester.pumpAndSettle();
        expect(find.byType(AvatarAiConsentDialog), findsNothing);
        expect(_message(tester), contains(expected));
        expect(await ui.store.read(avatarProfileKey), isNull);
        expect(ui.transport.grantCalls, 0);
      });
    }
  });

  group('form', () {
    testWidgets('alan: saklanmaz, klavye öğrenmez ve düzeltmez, 200 sınır', (
      tester,
    ) async {
      await _ready(tester);
      final field = tester.widget<TextField>(_field);
      expect(field.restorationId, isNull);
      expect(field.enableIMEPersonalizedLearning, isFalse);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.maxLength, 200);
      await tester.enterText(_field, 'a' * 260);
      await tester.pumpAndSettle();
      expect(_fieldText(tester), hasLength(200));
      expect(find.text('200/200'), findsOneWidget);
    });

    testWidgets('kişi türü mevcut avatardan seçili gelir ve gönderilmez', (
      tester,
    ) async {
      final (ui, _) = await _ready(tester);
      final woman = tester
          .widgetList<IyChip>(find.byType(IyChip))
          .singleWhere((chip) => chip.label == 'Kadın');
      expect(woman.selected, isTrue);
      // Kişi türünün altında yalnız yönlendirme; zorunlu uyarılar alanın
      // altındaki kilitli kutuda, her biri bir kez.
      for (final line in [
        'Ten, saç, başlık ve sakalı “Elle oluştur” sekmesinden '
            'değiştirebilirsin.',
        'Ne iş yaptığını ve neyle uğraşmayı sevdiğini anlat.',
        'Adını, yaşını, okul ya da işyeri adını, adresini, sağlık bilgini, '
            'ailenin ya da arkadaşlarının adlarını yazma.',
        'Kız/erkek, başörtüsü, takke, ten rengi gibi seçimler cihazında '
            'kalır.',
        'Otomatik kontroller her şeyi yakalayamayabilir.',
      ]) {
        expect(find.text(line), findsOneWidget, reason: line);
      }
      await suggestWith(tester, _text);
      expect(
        ui.transport.requests.single.toJson().toString(),
        isNot(contains('figure')),
      );
    });

    testWidgets('kişi türü seçilmeden öneri istenmez', (tester) async {
      final ui = AvatarUi();
      await ui.consented();
      await pumpPicker(tester, ui);
      await suggestWith(tester, _text);
      expect(_message(tester), contains('kim olacağını seç'));
      expect(ui.transport.calls, 0);
    });

    testWidgets('örnekler başlangıç ekler; öneri üretmez ve korumadan geçer', (
      tester,
    ) async {
      final (ui, _) = await _ready(tester);
      for (final (button, rest) in [
        ('Ne iş yaparsın?', 'öğretmenlik'),
        ('Boş vaktinde ne yaparsın?', 'kitap okurum'),
        ('Hangi renkleri seversin?', 'yeşil ve mavi'),
      ]) {
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();
        final controller = tester.widget<TextField>(_field).controller!;
        controller.text = '${controller.text}$rest';
      }
      expect(
        _fieldText(tester),
        'İşim öğretmenlik. Boş vaktimde kitap okurum. '
        'Sevdiğim renkler yeşil ve mavi',
      );
      expect(ui.transport.calls, 0);
      await tester.ensureVisible(find.byKey(avatarAiSuggestKey));
      await tester.tap(find.byKey(avatarAiSuggestKey));
      await tester.pumpAndSettle();
      expect(ui.transport.suggestCalls, 1);
    });

    testWidgets('her tercih seçicisi Türkçe ad gösterir', (tester) async {
      await _ready(tester);
      await tester.tap(find.byKey(avatarAiPrefsKey));
      await tester.pumpAndSettle();
      final labels = [
        for (final chip in tester.widgetList<IyChip>(find.byType(IyChip)))
          chip.label,
      ];
      // Öneri türü (2) + kişi türü (4) + uğraş + renk + tarz; kimlik sızmaz.
      expect(
        labels,
        hasLength(
          2 +
              4 +
              AvatarHobby.values.length +
              AvatarColor.values.length +
              AvatarStyle.values.length,
        ),
      );
      expect(labels.where((label) => label.contains('.')), isEmpty);
    });
  });

  group('öneriler', () {
    testWidgets('üç öneri kaynağıyla listelenir; yalnız "Seç" forma yazar', (
      tester,
    ) async {
      final (ui, host) = await _ready(tester);
      await suggestWith(tester, _text);
      expect(find.byKey(avatarAiApplyKey(2)), findsOneWidget);
      // Sekme adı + ortak kaynak etiketi (bir kez).
      expect(find.text('Yapay zekâ'), findsNWidgets(2));
      expect(find.text('Seç'), findsNWidgets(3));
      expect(find.textContaining('Kaydet’e dokununca'), findsOneWidget);
      expect(_message(tester), isNull);
      expect(host.picked, isEmpty);
      await tester.tap(find.byKey(avatarAiApplyKey(1)));
      await tester.pumpAndSettle();
      expect(host.picked.single, isA<ComposedAvatar>());
      expect(find.text('Seçildi'), findsOneWidget);
      expect(find.byKey(avatarAiApplyKey(1)), findsNothing);
      expect(ui.transport.suggestCalls, 1);
    });

    testWidgets(
      'kişisel bilgi: sınıf söylenir, parça gösterilmez, gönderilmez',
      (tester) async {
        final (ui, host) = await _ready(tester);
        await suggestWith(tester, 'Kitap okurum, numaram 0500 000 00 01.');
        expect(_message(tester), contains('kişisel bilgi'));
        expect(_message(tester), contains('telefon numarası'));
        expect(_message(tester), isNot(contains('0500')));
        expect(find.byKey(avatarAiApplyKey(0)), findsNothing);
        expect(ui.transport.calls, 0);
        expect(host.picked, isEmpty);
      },
    );

    testWidgets('çocuk işareti: ağ yok, neden ve yerel öneri', (tester) async {
      final (ui, _) = await _ready(tester);
      await suggestWith(tester, '12 yaşındayım, kitap okurum.');
      expect(_message(tester), contains('küçük yaşta'));
      expect(_message(tester), contains('bu cihazda hazırlandı'));
      expect(_rows, findsNWidgets(3));
      expect(ui.transport.calls, 0);
    });

    testWidgets('görünüş sözcüğü gönderilmez; not görünür', (tester) async {
      final (ui, _) = await _ready(tester);
      await suggestWith(tester, 'Başörtülüyüm, kitap okumayı severim.');
      expect(
        ui.transport.requests.single.text.toLowerCase(),
        isNot(contains('örtü')),
      );
      expect(find.textContaining('gönderilmedi; görünüşle'), findsOneWidget);
    });

    // Sunucunun her durum kodu: iletinin parçası ve yerel öneri var mı.
    const expected = <AvatarApiStatus, (String, bool)>{
      AvatarApiStatus.consentRequired: ('alınamadı', true),
      AvatarApiStatus.consentInvalid: ('alınamadı', true),
      AvatarApiStatus.rejectedTooLong: ('en fazla 200', false),
      AvatarApiStatus.rejectedPii: ('kişisel bilgi', false),
      AvatarApiStatus.rejectedSensitive: ('hassas', false),
      AvatarApiStatus.rejectedChildSignal: ('küçük yaşta', true),
      AvatarApiStatus.nothingToSend: ('bir şey kalmadı', true),
      AvatarApiStatus.rejectedInappropriate: ('üretilemedi', true),
      AvatarApiStatus.rejectedOffTopic: ('ilgili görünmüyor', true),
      AvatarApiStatus.rateLimited: ('sınıra ulaşıldı', true),
      AvatarApiStatus.budgetExhausted: ('sınıra ulaşıldı', true),
      AvatarApiStatus.catalogUnsupported: ('alınamadı', true),
      AvatarApiStatus.invalidOutput: ('alınamadı', true),
      AvatarApiStatus.busy: ('alınamadı', true),
      AvatarApiStatus.providerUnavailable: ('alınamadı', true),
      AvatarApiStatus.badRequest: ('alınamadı', true),
    };

    test('tabloda her durum var', () {
      expect({
        ...expected.keys,
        // Ayrı testlerde.
        AvatarApiStatus.ok,
        AvatarApiStatus.disabled,
        AvatarApiStatus.disclosureOutdated,
      }, AvatarApiStatus.values.toSet());
    });

    for (final MapEntry(key: status, value: (part, hasLocal))
        in expected.entries) {
      testWidgets('durum ${status.name}', (tester) async {
        final (ui, host) = await _ready(tester);
        ui.transport.suggestValue = AvatarSuggestResponse(status: status);
        final before = host.selected;
        await suggestWith(tester, _text);
        expect(_message(tester), contains(part));
        expect(_rows, hasLocal ? findsNWidgets(3) : findsNothing);
        expect(find.text('Yapay zekâ'), findsOneWidget, reason: 'yalnız sekme');
        expect(host.picked, isEmpty);
        expect(host.selected, before);
        expect(_fieldText(tester), _text);
      });
    }

    testWidgets('durum disabled: sekme kapalı', (tester) async {
      final (ui, _) = await _ready(tester);
      ui.transport.suggestValue = AvatarSuggestResponse(
        status: AvatarApiStatus.disabled,
      );
      await suggestWith(tester, _text);
      expect(_message(tester), contains('şu anda kapalı'));
      expect(find.byKey(avatarAiTextKey), findsNothing);
    });

    testWidgets('durum disclosureOutdated: politika yeniden sorulur ve '
        'bilgilendirme gösterilir', (tester) async {
      final (ui, _) = await _ready(tester);
      ui.transport.suggestValue = AvatarSuggestResponse(
        status: AvatarApiStatus.disclosureOutdated,
      );
      await suggestWith(tester, _text);
      expect(find.byType(AvatarAiConsentDialog), findsOneWidget);
      expect(ui.transport.policyCalls, 2);
      expect(await ui.store.read(avatarProfileKey), isNull);
      await tester.ensureVisible(find.byKey(avatarAiCancelKey));
      await tester.tap(find.byKey(avatarAiCancelKey));
      await tester.pumpAndSettle();
      expect(_message(tester), contains('Bilgilendirme güncellendi'));
      expect(find.byKey(avatarAiTextKey), findsNothing);
    });

    testWidgets('zaman aşımı: dönen gösterge yok, neden ve yerel öneri', (
      tester,
    ) async {
      final (ui, _) = await _ready(tester);
      ui.transport.suggestDelay = const Duration(seconds: 12);
      await tester.enterText(_field, _text);
      await tester.tap(find.byKey(avatarAiSuggestKey));
      await tester.pump();
      await tester.pump();
      expect(find.text('Öneriler hazırlanıyor…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      expect(_message(tester), contains('zamanında yanıt vermedi'));
      expect(_rows, findsNWidgets(3));
      await tester.pump(const Duration(seconds: 2));
    });
  });

  group('yerleşim', () {
    Finder chip(String label) => find.widgetWithText(IyChip, label);

    testWidgets('tür ve kişi türü hapları eşit iki sütun; iç segment yok', (
      tester,
    ) async {
      await _ready(tester);
      expect(find.text('Ne önerilsin?'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AvatarAiTab),
          matching: find.byWidgetPredicate((w) => w is IySegmented),
        ),
        findsNothing,
      );
      final rects = [
        for (final label in [
          'Karakter',
          'Amblem',
          'Kız çocuk',
          'Erkek çocuk',
          'Kadın',
          'Erkek',
        ])
          tester.getRect(chip(label).last),
      ];
      for (final rect in rects) {
        expect(rect.width, moreOrLessEquals(rects.first.width));
        expect(rect.height, greaterThanOrEqualTo(44));
      }
      for (var i = 0; i < rects.length; i += 2) {
        expect(rects[i].top, rects[i + 1].top);
        expect(rects[i].left, rects.first.left);
      }
    });

    testWidgets('Amblem seçilince kişi türü kalkar; yeniden dokunmak '
        'seçimi kaldırmaz', (tester) async {
      await _ready(tester);
      for (var i = 0; i < 2; i++) {
        await tester.tap(chip('Amblem'));
        await tester.pumpAndSettle();
        expect(tester.widget<IyChip>(chip('Amblem')).selected, isTrue);
        expect(find.text('Avatarın kim olsun?'), findsNothing);
      }
    });

    for (final (scale, columns) in [(1.0, true), (1.6, false)]) {
      testWidgets('sonuçlar ×$scale: ${columns ? 'sütun' : 'satır'}', (
        tester,
      ) async {
        await _ready(tester, textScale: scale);
        await suggestWith(tester, _text);
        final avatars = [
          for (var i = 0; i < 3; i++) tester.getRect(_rows.at(i)),
        ];
        final buttons = [
          for (var i = 0; i < 3; i++)
            tester.getRect(find.byKey(avatarAiApplyKey(i))),
        ];
        for (var i = 0; i < 3; i++) {
          expect(buttons[i].height, greaterThanOrEqualTo(44));
          if (columns) {
            expect(avatars[i].top, avatars.first.top);
            expect(buttons[i].top, greaterThan(avatars[i].bottom));
            expect(buttons[i].width, moreOrLessEquals(buttons.first.width));
            expect(
              buttons[i].center.dx,
              moreOrLessEquals(avatars[i].center.dx, epsilon: 1),
            );
          } else {
            expect(avatars[i].left, avatars.first.left);
            expect(buttons[i].left, greaterThan(avatars[i].right));
          }
        }
        // Seçilen öneri sütun/satır yerinde kalır.
        await tester.tap(find.byKey(avatarAiApplyKey(1)));
        await tester.pumpAndSettle();
        expect(find.text('Seçildi'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: ×2.0, 360×640 sekme taşmaz', (
        tester,
      ) async {
        final ui = AvatarUi();
        await ui.consented();
        await pumpPicker(
          tester,
          ui,
          selected: composedWoman(),
          palette: palette,
          textScale: 2,
          size: const Size(360, 640),
        );
        await tester.ensureVisible(find.byKey(avatarAiPrefsKey));
        await tester.tap(find.byKey(avatarAiPrefsKey));
        await tester.pumpAndSettle();
        await suggestWith(tester, _text);
        expect(find.byKey(avatarAiApplyKey(2)), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      for (final (scale, size) in [
        (1.6, const Size(390, 844)),
        (2.0, const Size(360, 640)),
      ]) {
        testWidgets('${palette.name}: bilgilendirme ×$scale '
            '${size.width.round()}×${size.height.round()}: düğmeler sabit, '
            'eşit ve ekranda', (tester) async {
          final ui = AvatarUi();
          await pumpPicker(
            tester,
            ui,
            palette: palette,
            textScale: scale,
            size: size,
          );
          await tester.ensureVisible(find.byKey(avatarAiEnableKey));
          await tester.tap(find.byKey(avatarAiEnableKey));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // Kaydırmadan ulaşılır.
          final accept = find.byKey(avatarAiAcceptKey);
          final cancel = find.byKey(avatarAiCancelKey);
          expect(accept.hitTestable(), findsOneWidget);
          expect(cancel.hitTestable(), findsOneWidget);
          expect(tester.getSize(accept), tester.getSize(cancel));
          expect(tester.getRect(cancel).bottom, lessThanOrEqualTo(size.height));
          final dialog = find.byType(AvatarAiConsentDialog);
          expect(
            find.descendant(of: dialog, matching: find.byType(Scrollbar)),
            findsOneWidget,
          );
          // Metnin sonu kaydırılınca okunur; düğmeler yerinde kalır.
          final before = tester.getRect(accept);
          final last = find.textContaining('Profil ekranından kapatabilirsin');
          await tester.ensureVisible(last);
          await tester.pumpAndSettle();
          expect(last.hitTestable(), findsOneWidget);
          expect(tester.getRect(accept), before);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('temizlik', () {
    testWidgets('istek sürerken tür değişirse eski sonuç listelenmez', (
      tester,
    ) async {
      final (ui, _) = await _ready(tester);
      ui.transport.suggestDelay = const Duration(seconds: 3);
      await tester.enterText(_field, _text);
      await tester.tap(find.byKey(avatarAiSuggestKey));
      await tester.pump();
      // Seçicinin "Amblem" sekmesinden sonraki, formdaki tür seçimi.
      await tester.tap(find.text('Amblem').last);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(_rows, findsNothing);
      expect(find.text('Öneriler hazırlanıyor…'), findsNothing);
      expect(_fieldText(tester), _text);
    });

    testWidgets('profil değişince metin ve öneriler taşınmaz', (tester) async {
      final (ui, host) = await _ready(tester);
      await ui.consented('p2-2');
      await suggestWith(tester, _text);
      host.show(age: 30, profileKey: 'p2-2');
      await tester.pumpAndSettle();
      expect(_fieldText(tester), isEmpty);
      expect(_rows, findsNothing);
      expect(ui.module.consent.hasGrant(avatarProfileKey), isFalse);
    });

    testWidgets('onaysız profile geçince form kapanır', (tester) async {
      final (ui, host) = await _ready(tester);
      await suggestWith(tester, _text);
      host.show(age: 30, profileKey: 'p3-3');
      await tester.pumpAndSettle();
      expect(find.byKey(avatarAiEnableKey), findsOneWidget);
      expect(find.byKey(avatarAiTextKey), findsNothing);
      expect(ui.transport.suggestCalls, 1);
    });

    testWidgets('onay geri çekilince metin ve öneriler silinir', (
      tester,
    ) async {
      final (ui, _) = await _ready(tester);
      await suggestWith(tester, _text);
      await ui.module.consent.withdraw(avatarProfileKey);
      await tester.pumpAndSettle();
      expect(find.byKey(avatarAiTextKey), findsNothing);
      expect(_rows, findsNothing);
      expect(find.byKey(avatarAiEnableKey), findsOneWidget);
    });
  });

  group('profil bölümü', () {
    testWidgets('açma bilgilendirme ister; kapatma geri çeker', (tester) async {
      final ui = AvatarUi();
      await pumpSection(tester, ui);
      expect(ui.transport.calls, 0);
      await tester.tap(find.byKey(avatarAiSwitchKey));
      await tester.pumpAndSettle();
      expect(find.byType(AvatarAiConsentDialog), findsOneWidget);
      await tester.ensureVisible(find.byKey(avatarAiAcceptKey));
      await tester.tap(find.byKey(avatarAiAcceptKey));
      await tester.pumpAndSettle();
      expect(
        tester.widget<IySwitch>(find.byKey(avatarAiSwitchKey)).value,
        isTrue,
      );
      await tester.tap(find.byKey(avatarAiSwitchKey));
      await tester.pumpAndSettle();
      expect(await ui.store.read(avatarProfileKey), isNull);
      expect(ui.transport.revokeCalls, 1);
      expect(
        tester.widget<IySwitch>(find.byKey(avatarAiSwitchKey)).value,
        isFalse,
      );
    });

    testWidgets('kayıt silinemezse uyarı görünür, anahtar açık kalır ve '
        'yeniden denenir', (tester) async {
      final ui = AvatarUi();
      await ui.consented();
      await pumpSection(tester, ui);
      IySwitch toggle() =>
          tester.widget<IySwitch>(find.byKey(avatarAiSwitchKey));
      expect(toggle().value, isTrue);
      ui.store.failRemove = true;
      await tester.tap(find.byKey(avatarAiSwitchKey));
      await tester.pumpAndSettle();
      expect(find.text('Kapatılamadı, yeniden dene.'), findsOneWidget);
      expect(toggle().value, isTrue);
      // Dosyada kayıt dursa da bu oturumda onay yoktur.
      expect(await ui.module.consent.record(avatarProfileKey), isNull);
      ui.store.failRemove = false;
      await tester.tap(find.byKey(avatarAiSwitchKey));
      await tester.pumpAndSettle();
      expect(find.text('Kapatılamadı, yeniden dene.'), findsNothing);
      expect(toggle().value, isFalse);
      expect(await ui.store.read(avatarProfileKey), isNull);
    });

    testWidgets('sekmeden verilen onay bölüme yansır', (tester) async {
      final ui = AvatarUi();
      await pumpSection(tester, ui);
      await ui.module.consent.accept(
        profileKey: avatarProfileKey,
        age: 30,
        shown: avatarPolicy(),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<IySwitch>(find.byKey(avatarAiSwitchKey)).value,
        isTrue,
      );
    });

    testWidgets('yaşı 18 altına düşen profilin onayı silinir', (tester) async {
      final ui = AvatarUi();
      await ui.consented();
      await ui.consented('p2-2');
      final harness = await pumpSection(tester, ui);
      harness.setDeviceProfiles(const [
        adultProfile,
        ModuleProfile(key: 'p2-2', age: 15),
      ]);
      await tester.pumpAndSettle();
      expect(await ui.store.read('p2-2'), isNull);
      expect(await ui.store.read(avatarProfileKey), currentRecord);
    });

    testWidgets('özellik kapalıysa açılmaz, not görünür', (tester) async {
      final ui = AvatarUi()
        ..transport.policyValue = avatarPolicy(enabled: false);
      await pumpSection(tester, ui);
      await tester.tap(find.byKey(avatarAiSwitchKey));
      await tester.pumpAndSettle();
      expect(find.byKey(avatarAiSectionNoticeKey), findsOneWidget);
      expect(find.byType(AvatarAiConsentDialog), findsNothing);
    });
  });

  group('erişilebilirlik', () {
    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: dokunma hedefi, etiket ve kontrast', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _ready(tester, palette: palette);
        await tester.tap(find.byKey(avatarAiPrefsKey));
        await tester.pumpAndSettle();
        await suggestWith(tester, _text);
        await expectAccessibilityGuidelines(tester);
        handle.dispose();
      });
    }

    testWidgets('bilgilendirme ×1.6 kayar; düğmeler ulaşılır', (tester) async {
      final ui = AvatarUi();
      await pumpPicker(tester, ui, textScale: 1.6, size: const Size(390, 844));
      await tester.ensureVisible(find.byKey(avatarAiEnableKey));
      await tester.tap(find.byKey(avatarAiEnableKey));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(avatarAiCancelKey));
      await tester.pumpAndSettle();
      expect(find.byKey(avatarAiAcceptKey).hitTestable(), findsOneWidget);
      expect(find.byKey(avatarAiCancelKey).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
