import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_features/src/common/controls.dart' show IlimBackButton;
import 'package:ilim_features/src/common/labels.dart' show spellNumber;
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

/// Ebeveyn kapısı (K14): yazıyla sorulan rastgele çarpma, 3 yanlışta 30 sn
/// bekleme, bekleme yeniden açılışta sürer.
/// Okuma ya da yazması düşürülebilen ayar deposu.
final class _FailingSettings extends FakeDeviceSettings {
  bool failRead = false;
  bool failWrite = false;

  @override
  Future<ParentGateRecord> parentGate() async {
    if (failRead) throw StateError('kukla');
    return super.parentGate();
  }

  @override
  Future<void> saveParentGate(ParentGateRecord record) async {
    if (failWrite) throw StateError('kukla');
    await super.saveParentGate(record);
  }
}

void main() {
  Future<Harness> openGate(
    WidgetTester tester, {
    int seed = 1,
    ManualElapsed? elapsed,
    FakeDeviceSettings? deviceSettings,
  }) async {
    final app = await pumpApp(
      tester,
      profile: sampleProfile(),
      initialLocation: profilePath,
      deviceSettings: deviceSettings,
      overrides: gateOverrides(seed: seed, elapsed: elapsed?.call),
    );
    await tester.ensureVisible(find.byKey(profileAddKey));
    await tester.tap(find.byKey(profileAddKey));
    await settle(tester);
    return app;
  }

  ParentGateLogic logicOf(Harness app) =>
      app.container.read(parentGateLogicProvider);

  Future<void> answer(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(parentGateAnswerKey), text);
    await tester.pump();
    await tester.tap(find.byKey(parentGateConfirmKey));
    await settle(tester);
  }

  Future<void> answerWrong(WidgetTester tester, Harness app) =>
      answer(tester, '${logicOf(app).question!.answer + 1}');

  bool confirmEnabled(WidgetTester tester) =>
      tester.widget<IyButton>(find.byKey(parentGateConfirmKey)).onPressed !=
      null;

  testWidgets('soru tohumlu rastgelelikle seçilir ve yazıyla sorulur', (
    tester,
  ) async {
    await openGate(tester, seed: 42);
    final expected = ParentGateQuestion.random(Random(42));

    expect(find.byType(ParentGateDialog), findsOneWidget);
    expect(find.text('Bir büyüğün onayı gerekiyor'), findsOneWidget);
    expect(find.text('Yeni profil eklemek için'), findsOneWidget);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ParentGateDialog)),
    );
    expect(
      find.text(
        l10n.parentGateQuestion(
          spellNumber(l10n, expected.left),
          spellNumber(l10n, expected.right),
        ),
      ),
      findsOneWidget,
    );
    // Rakamla yazılmaz.
    expect(find.textContaining('${expected.left}'), findsNothing);
    expect(confirmEnabled(tester), isFalse);
  });

  testWidgets('kapı kaydı okunamazsa hata ve yeniden dene; kapı açılmaz', (
    tester,
  ) async {
    final settings = _FailingSettings()..failRead = true;
    final app = await openGate(tester, deviceSettings: settings);

    expect(find.text('Soru hazırlanamadı.'), findsOneWidget);
    expect(find.byKey(parentGateAnswerKey), findsNothing);
    expect(find.byKey(parentGateConfirmKey), findsNothing);
    expect(tester.takeException(), isNull);

    settings.failRead = false;
    await tester.tap(find.byKey(parentGateRetryKey));
    await settle(tester);

    expect(find.text('Soru hazırlanamadı.'), findsNothing);
    expect(find.byKey(parentGateAnswerKey), findsOneWidget);
    expect(logicOf(app).question, isNotNull);
    expect(app.location, profilePath);
  });

  testWidgets('bekleme biterken kayıt yazılamazsa hata ve yeniden dene', (
    tester,
  ) async {
    final elapsed = ManualElapsed();
    final settings = _FailingSettings();
    final app = await openGate(
      tester,
      elapsed: elapsed,
      deviceSettings: settings,
    );
    for (var i = 0; i < ParentGateLogic.maxFailures; i++) {
      await answerWrong(tester, app);
    }

    settings.failWrite = true;
    elapsed.now += ParentGateLogic.lockDuration;
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);

    expect(find.text('Soru hazırlanamadı.'), findsOneWidget);
    expect(find.byKey(parentGateConfirmKey), findsNothing);
    expect(tester.takeException(), isNull);

    settings.failWrite = false;
    await tester.tap(find.byKey(parentGateRetryKey));
    await settle(tester);

    expect(find.byKey(parentGateAnswerKey), findsOneWidget);
    expect(app.location, profilePath);
  });

  testWidgets('farklı tohum farklı soru verir', (tester) async {
    final a = ParentGateQuestion.random(Random(1));
    final b = ParentGateQuestion.random(Random(2));
    expect(a, isNot(b));
    final app = await openGate(tester, seed: 2);
    expect(logicOf(app).question, b);
  });

  testWidgets('doğru cevap profil oluşturmayı açar; yeni profil etkin olur', (
    tester,
  ) async {
    final app = await openGate(tester);

    await answer(tester, '${logicOf(app).question!.answer}');

    expect(find.byType(ParentGateDialog), findsNothing);
    expect(app.location, profileCreatePath);
    expect(find.byType(IlimBackButton), findsOneWidget);
    await tester.enterText(find.byKey(profileNameFieldKey), 'Fidan');
    await tester.enterText(find.byKey(profileAgeFieldKey), '6');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester);
    await tester.tap(find.byKey(profileStartKey));
    await settle(tester);

    expect(app.location, homePath);
    expect(app.container.read(activeProfileProvider)?.name, 'Fidan');
    expect(await app.profiles.all(), hasLength(2));
    expect(app.deviceSettings.gate, ParentGateRecord.initial);
  });

  testWidgets('kapıdan sonra profil oluşturmadan geri dönülebilir', (
    tester,
  ) async {
    final app = await openGate(tester);
    await answer(tester, '${logicOf(app).question!.answer}');

    await tester.tap(find.byType(IlimBackButton));
    await settle(tester);

    expect(app.location, profilePath);
    expect(await app.profiles.all(), hasLength(1));
  });

  testWidgets('yanlış cevap duyurulur, yeni soru gelir, sayaç kalıcı', (
    tester,
  ) async {
    final app = await openGate(tester);
    final first = logicOf(app).question;

    await answerWrong(tester, app);

    expect(find.byType(ParentGateDialog), findsOneWidget);
    const message = 'Cevap yanlış. Tekrar deneyin. 2 deneme hakkı kaldı.';
    expect(find.text(message), findsOneWidget);
    final live = tester.getSemantics(find.text(message));
    expect(live.label, message);
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.liveRegion == true,
      ),
      findsWidgets,
    );
    expect(logicOf(app).question, isNot(first));
    expect(app.deviceSettings.gate, const ParentGateRecord(failures: 1));
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      isEmpty,
    );
  });

  testWidgets('Vazgeç kapıyı kapatır; işlem yapılmaz', (tester) async {
    final app = await openGate(tester);
    await tester.tap(find.byKey(parentGateCancelKey));
    await settle(tester);
    expect(find.byType(ParentGateDialog), findsNothing);
    expect(app.location, profilePath);
  });

  testWidgets('3 yanlışta 30 sn bekleme; bitince yeni soru', (tester) async {
    final elapsed = ManualElapsed();
    final app = await openGate(tester, elapsed: elapsed);

    for (var i = 0; i < 3; i++) {
      await answerWrong(tester, app);
    }

    expect(
      find.text('Çok fazla yanlış deneme. 30 saniye bekleyin.'),
      findsOneWidget,
    );
    expect(find.byKey(parentGateAnswerKey), findsNothing);
    expect(confirmEnabled(tester), isFalse);
    expect(
      app.deviceSettings.gate,
      const ParentGateRecord(failures: 3, lockedOut: true),
    );

    elapsed.now = const Duration(seconds: 10);
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('Çok fazla yanlış deneme. 20 saniye bekleyin.'),
      findsOneWidget,
    );
    // Ekran okuyucu geri sayımı her saniye değil, bir kez duyurur.
    expect(
      tester
          .getSemantics(
            find.text('Çok fazla yanlış deneme. 20 saniye bekleyin.'),
          )
          .label,
      'Çok fazla yanlış deneme. 30 saniye bekleyin.',
    );

    elapsed.now = const Duration(seconds: 30);
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(find.textContaining('saniye bekleyin'), findsNothing);
    expect(find.byKey(parentGateAnswerKey), findsOneWidget);
    expect(app.deviceSettings.gate, ParentGateRecord.initial);

    await answer(tester, '${logicOf(app).question!.answer}');
    expect(app.location, profileCreatePath);
  });

  testWidgets('kapı kapatılıp açılınca bekleme sürer', (tester) async {
    final elapsed = ManualElapsed();
    final app = await openGate(tester, elapsed: elapsed);
    for (var i = 0; i < 3; i++) {
      await answerWrong(tester, app);
    }
    await tester.tap(find.byKey(parentGateCancelKey));
    await settle(tester);

    elapsed.now = const Duration(seconds: 12);
    await tester.tap(find.byKey(profileAddKey));
    await settle(tester);

    expect(
      find.text('Çok fazla yanlış deneme. 18 saniye bekleyin.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(parentGateCancelKey));
    await settle(tester);
  });

  testWidgets('uygulama yeniden açılınca bekleme tam baştan sürer', (
    tester,
  ) async {
    // Önceki açılışta 3 yanlış yapılmış ve uygulama kapatılmış.
    final device = FakeDeviceSettings()
      ..gate = const ParentGateRecord(failures: 3, lockedOut: true);
    final elapsed = ManualElapsed()..now = const Duration(minutes: 5);

    await openGate(tester, elapsed: elapsed, deviceSettings: device);

    expect(
      find.text('Çok fazla yanlış deneme. 30 saniye bekleyin.'),
      findsOneWidget,
    );
    expect(find.byKey(parentGateAnswerKey), findsNothing);
    await tester.tap(find.byKey(parentGateCancelKey));
    await settle(tester);
  });

  testWidgets('varsayılan kapı (kurulmamış) her işlemi reddeder', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      profile: sampleProfile(),
      initialLocation: profilePath,
    );
    await tester.ensureVisible(find.byKey(profileAddKey));
    await tester.tap(find.byKey(profileAddKey));
    await settle(tester);
    expect(find.byType(ParentGateDialog), findsNothing);
    expect(app.location, profilePath);
  });

  test('sayılar yazıyla', () {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    expect(spellNumber(l10n, 10), 'on');
    expect(spellNumber(l10n, 17), 'on yedi');
    expect(spellNumber(l10n, 40), 'kırk');
    expect(spellNumber(l10n, 63), 'altmış üç');
    expect(spellNumber(l10n, 99), 'doksan dokuz');
    expect(spellNumber(l10n, 4), 'dört');
    expect(() => spellNumber(l10n, 100), throwsRangeError);
  });
}
