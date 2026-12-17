import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/speech_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart' show TextField;

import '../support/assistant.dart';
import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart' show kuklaQuestions;

/// Akıllı Rehber alt sayfası: yedi kart durumu, Başla/Değiştir, yanlış
/// tekrarı bilgisi (K17), Başla'sız tur yok (K8) ve sesli komut (K13).
void main() {
  Future<Harness> open(
    WidgetTester tester, {
    int age = 19,
    FakeQuestions? questions,
    FakeRounds? rounds,
    List<Override> overrides = const [],
    IyPalette palette = IyPalette.camNight,
  }) => openAssistant(
    tester,
    age: age,
    questions: questions,
    rounds: rounds,
    overrides: overrides,
    palette: palette,
  );

  /// Turu açan düğme: yarışma ekranının `Ticker`'ı döndüğü için
  /// `pumpAndSettle` kullanılmaz.
  Future<void> tapStart(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pump();
    await tester.tap(find.text(label));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  bool startVisible() => find.text('Başla').evaluate().isNotEmpty;

  testWidgets('komut çubuğu Rehber sayfasını açar: boş kart, çipler, not', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(AssistantSheet), findsOneWidget);
    expect(find.text('Akıllı Rehber'), findsWidgets);
    expect(find.text('Cihazda çalışır'), findsOneWidget);
    expect(find.text('Namazdan 20 soru'), findsOneWidget);
    expect(find.byKey(assistantScopeNoteKey), findsOneWidget);
    expect(
      find.text(
        'Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap '
        'vermez. Dini soruların için bir hocaya veya Diyanet İşleri '
        "Başkanlığı'nın resmî kanallarına danışabilirsin.",
      ),
      findsOneWidget,
    );
    // Üretim varsayılanında mikrofon yok.
    expect(find.bySemanticsLabel('Sesle söyle'), findsNothing);
  });

  testWidgets('hazır kartı: satırlar, kayıtlı ayar etiketi; Başla turu açar', (
    tester,
  ) async {
    final app = await open(tester);
    await say(tester, 'Bana namazdan 20 soru sor');

    expect(find.text('Yarışman Hazır!'), findsOneWidget);
    expect(find.text('Sen: “Bana namazdan 20 soru sor”'), findsOneWidget);
    expect(find.text('Namaz'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('Orta'), findsOneWidget);
    expect(find.text('Klasik · 10 sn'), findsOneWidget);
    // Zorluk ve mod belirtilmedi: kayıtlı ayardan.
    expect(find.text('kayıtlı ayar'), findsNWidgets(2));
    // Kart Başla'sız turu başlatmaz (K8).
    expect(app.location, homePath);
    expect(app.container.read(pendingRoundProvider), isNull);

    await tapText(tester, 'Başla');

    expect(find.byType(AssistantSheet), findsNothing);
    expect(app.location, roundPath);
    final config = app.container.read(pendingRoundProvider)!;
    expect(config.questionCount, 20);
    expect(config.topics, SelectedTopics({'ilmihal.namaz'}));
  });

  testWidgets('az soru: kartta gerçek sayı, not ve "12 soruyla başla"', (
    tester,
  ) async {
    final app = await open(
      tester,
      questions: FakeQuestions(available: (_) => 12),
    );
    await say(tester, 'Bana namazdan 20 soru sor');

    expect(find.text('12'), findsOneWidget);
    expect(
      find.text('20 soru istedin; bu seçimde 12 soru var.'),
      findsOneWidget,
    );
    expect(find.text('12 soruyla başla'), findsOneWidget);
    await tapText(tester, '12 soruyla başla');
    expect(app.container.read(pendingRoundProvider)!.questionCount, 12);
  });

  testWidgets('0 soru: Başla yok', (tester) async {
    final app = await open(
      tester,
      questions: FakeQuestions(available: (_) => 0),
    );
    await say(tester, 'Bana namazdan 20 soru sor');

    expect(find.byKey(assistantNoQuestionsKey), findsOneWidget);
    expect(find.text('Bu seçimde soru yok'), findsOneWidget);
    expect(startVisible(), isFalse);
    expect(app.container.read(pendingRoundProvider), isNull);
  });

  testWidgets('seviye notu: uygun olmayan konu çıkarılır, öneri sunulur', (
    tester,
  ) async {
    await open(tester, age: 8);
    await say(tester, 'Sözlerden 10 soru sor');

    expect(find.byKey(assistantNoQuestionsKey), findsOneWidget);
    expect(
      find.textContaining(
        'Sözler 11 yaş ve üstü için. Bediüzzaman’ın hayatı önerilir.',
      ),
      findsOneWidget,
    );
    await tapText(tester, 'Bediüzzaman’ın hayatı · 10 soru');
    expect(find.text('Yarışman Hazır!'), findsOneWidget);
    expect(find.text('Bediüzzaman’ın hayatı'), findsOneWidget);
  });

  testWidgets('sayı düzeltilince not gösterilir', (tester) async {
    await open(tester);
    await say(tester, 'Namazdan 12 soru sor');
    expect(find.text('10'), findsOneWidget);
    expect(
      find.text("12 soru olmaz; 10 soru hazırlandı (10–50 arası, 5'er)."),
      findsOneWidget,
    );
  });

  testWidgets('süresiz turda "sıralamaya girmez" notu', (tester) async {
    await open(tester);
    await say(tester, 'Namazdan süresiz 10 soru sor');
    expect(find.text('Süresiz'), findsOneWidget);
    expect(find.text('Süresiz turlar sıralamaya girmez.'), findsOneWidget);
  });

  testWidgets('anlaşılamadı: tahmin yok, örnek istekler gönderilebilir', (
    tester,
  ) async {
    final app = await open(tester);
    await say(tester, 'asdfgh');

    expect(find.text('Tam anlayamadım'), findsOneWidget);
    expect(startVisible(), isFalse);
    await tapText(tester, '“Bana namazdan 20 soru sor.”');
    expect(find.text('Yarışman Hazır!'), findsOneWidget);
    expect(app.location, homePath);
  });

  testWidgets('anlaşılamadı: eşit uyan konular yalnızca öneri olur', (
    tester,
  ) async {
    await open(
      tester,
      overrides: [
        intentParserProvider.overrideWithValue(
          StubParser(Unclear(suggestedTopicIds: ['ilmihal.oruc'])),
        ),
      ],
    );
    await say(tester, 'belirsiz');
    expect(find.text('Tam anlayamadım'), findsOneWidget);
    expect(find.text('“Oruç konusundan 10 soru sor.”'), findsOneWidget);
    expect(startVisible(), isFalse);
  });

  testWidgets(
    'fetva reddi: yönlendirme var, kapsam notu tekrarlanmaz; Başla yok',
    (tester) async {
      await open(tester);
      await say(tester, 'Namazı kaçırırsam günah mı?');

      expect(find.text('Bu bir dinî hüküm sorusu'), findsOneWidget);
      expect(
        find.textContaining('Diyanet İşleri Başkanlığı’nın'),
        findsOneWidget,
      );
      expect(find.byKey(assistantScopeNoteKey), findsNothing);
      expect(startVisible(), isFalse);
      await tapText(tester, 'Anladım');
      expect(find.text('Bu bir dinî hüküm sorusu'), findsNothing);
    },
  );

  testWidgets('bilgi sorusu reddi: cevap yok, konu önerisi', (tester) async {
    await open(
      tester,
      overrides: [
        intentParserProvider.overrideWithValue(
          StubParser(
            Refused(
              reason: RefusalReason.knowledgeQuestion,
              suggestedTopicIds: ['ilmihal.namaz'],
            ),
          ),
        ),
      ],
    );
    await say(tester, 'Bir soru');
    expect(find.text('Sorulara cevap vermiyorum'), findsOneWidget);
    await tapText(tester, 'Namaz · 10 soru');
    expect(find.text('Yarışman Hazır!'), findsOneWidget);
    expect(find.text('Namaz'), findsOneWidget);
  });

  for (final reason in [
    RefusalReason.offTopic,
    RefusalReason.personalData,
    RefusalReason.inappropriate,
  ]) {
    testWidgets('ret (${reason.name}): kapsam dışı kartı', (tester) async {
      await open(
        tester,
        overrides: [
          intentParserProvider.overrideWithValue(
            StubParser(Refused(reason: reason)),
          ),
        ],
      );
      await say(tester, 'Bir istek');
      expect(find.text('Bunda yardımcı olamam'), findsOneWidget);
      expect(startVisible(), isFalse);
    });
  }

  testWidgets('yanlış yoksa "Tekrar edilecek yanlışın yok", kart oluşmaz', (
    tester,
  ) async {
    final app = await open(tester);
    await say(tester, 'Yanlışlarımı tekrar sor');

    expect(find.byKey(assistantReviewInfoKey), findsOneWidget);
    expect(find.text('Tekrar edilecek yanlışın yok.'), findsOneWidget);
    expect(find.text('Yarışman Hazır!'), findsNothing);
    expect(find.text('Tekrar turun hazır!'), findsNothing);
    expect(startVisible(), isFalse);
    expect(app.container.read(pendingRoundProvider), isNull);
  });

  testWidgets('yanlış varsa tekrar kartı; yetersizse gerçek sayı ve onay, '
      'onaysız tur başlamaz', (tester) async {
    final app = await open(
      tester,
      rounds: mistakeRounds(3),
      questions: FakeQuestions.fromList(kuklaQuestions(3)),
    );
    await say(tester, 'Yanlışlarımı tekrar sor');

    expect(find.text('Tekrar turun hazır!'), findsOneWidget);
    expect(find.text('Sıralamaya girmez'), findsOneWidget);
    expect(
      find.text('10 soru istedin; bu seçimde 3 soru var.'),
      findsOneWidget,
    );
    expect(app.container.read(pendingRoundProvider), isNull);

    await tapStart(tester, '3 soruyla başla');
    final config = app.container.read(pendingRoundProvider)!;
    expect(config.source, RoundSource.review);
    expect(config.questionCount, 3);
  });

  testWidgets('tekrar kartında Değiştir turu olağan tura çevirmez', (
    tester,
  ) async {
    final app = await open(
      tester,
      rounds: mistakeRounds(3),
      questions: FakeQuestions.fromList(kuklaQuestions(3)),
    );
    await say(tester, 'Yanlışlarımı tekrar sor');
    await tapText(tester, 'Değiştir');
    await tester.ensureVisible(
      find.bySemanticsLabel(RegExp('Soru sayısını artır')).first,
    );
    await tester.tap(
      find.bySemanticsLabel(RegExp('Soru sayısını artır')).first,
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(settingsSaveKey));
    await tester.tap(find.byKey(settingsSaveKey));
    await settle(tester);

    expect(find.text('Tekrar turun hazır!'), findsOneWidget);
    await tapStart(tester, '3 soruyla başla');
    final config = app.container.read(pendingRoundProvider)!;
    expect(config.source, RoundSource.review);
    expect(config.requestedCount, 15);
  });

  testWidgets('Değiştir: "bu tur için" ayarı kartı günceller, kayıtlı ayar '
      'değişmez', (tester) async {
    final app = await open(tester);
    await say(tester, 'Bana namazdan 20 soru sor');
    await tapText(tester, 'Değiştir');

    expect(app.location, settingsPath);
    expect(find.text('Bu tur için'), findsWidgets);
    await tester.ensureVisible(
      find.bySemanticsLabel(RegExp('Soru sayısını artır')).first,
    );
    await tester.tap(
      find.bySemanticsLabel(RegExp('Soru sayısını artır')).first,
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(settingsSaveKey));
    await tester.tap(find.byKey(settingsSaveKey));
    await settle(tester);

    expect(find.byType(AssistantSheet), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('kayıtlı ayar'), findsNothing);
    expect(app.profiles.saved, isEmpty);
    final session = await app.container.read(sessionSettingsProvider.future);
    expect(session.count, 10);

    await tapText(tester, 'Başla');
    expect(app.container.read(pendingRoundProvider)!.questionCount, 25);
    expect(app.container.read(roundOverrideProvider), isNull);
  });

  testWidgets('Değiştir\'den kaydetmeden dönülünce kart aynı kalır', (
    tester,
  ) async {
    final app = await open(tester);
    await say(tester, 'Bana namazdan 20 soru sor');
    await tapText(tester, 'Değiştir');
    await tester.tap(find.bySemanticsLabel('Geri'));
    await settle(tester);
    expect(app.location, homePath);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('kayıtlı ayar'), findsNWidgets(2));
  });

  testWidgets('kapatıp açınca komut ve kart silinir', (tester) async {
    await open(tester);
    await say(tester, 'Bana namazdan 20 soru sor');
    await tester.tap(find.bySemanticsLabel('Kapat'));
    await settle(tester);
    expect(find.byType(AssistantSheet), findsNothing);

    await tester.tap(find.byKey(homeAssistantKey));
    await settle(tester);
    expect(find.text('Yarışman Hazır!'), findsNothing);
    expect(find.textContaining('Bana namazdan'), findsNothing);
  });

  testWidgets('örnek çipe dokununca kart hazırlanır', (tester) async {
    await open(tester);
    await tapText(tester, 'Namazdan 20 soru');
    expect(find.text('Yarışman Hazır!'), findsOneWidget);
  });

  testWidgets('Oyun: Rehber\'in yüzü Nur, adında "Akıllı Rehber"', (
    tester,
  ) async {
    await open(tester, palette: IyPalette.oyun, age: 9);
    expect(find.byType(IyNurMascot), findsWidgets);
    expect(find.textContaining('Akıllı Rehber'), findsWidgets);
  });

  group('sesli komut (K13)', () {
    testWidgets('sahte tanıyıcı: konuş → metin alana → kendiliğinden '
        'gönderilmez → gönder → kart', (tester) async {
      final fake = FakeSpeechRecognizer(heard: 'Bana namazdan 20 soru sor');
      await open(
        tester,
        age: 9,
        overrides: [speechRecognizerProvider.overrideWithValue(fake)],
      );
      expect(find.bySemanticsLabel('Sesle söyle'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Sesle söyle'));
      await settle(tester);

      expect(fake.listenCalls.single, (
        speechLocaleTr,
        SpeechRecognizer.maxListenDuration,
      ));
      expect(assistantField(tester).text, 'Bana namazdan 20 soru sor');
      expect(find.text('Yarışman Hazır!'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Gönder'));
      await settle(tester);
      expect(find.text('Yarışman Hazır!'), findsOneWidget);
    });

    testWidgets('dinlerken dokunmak durdurur', (tester) async {
      final fake = FakeSpeechRecognizer(heard: 'oruç')..holdListening = true;
      await open(
        tester,
        overrides: [speechRecognizerProvider.overrideWithValue(fake)],
      );
      await tester.tap(find.bySemanticsLabel('Sesle söyle'));
      await tester.pump();
      expect(find.text('Dinliyorum…'), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Sesle söyle'));
      await settle(tester);
      expect(fake.stopCalls, 1);
      expect(assistantField(tester).text, 'oruç');
    });

    testWidgets('dinlerken sayfa kapanırsa tanıyıcı durdurulur', (
      tester,
    ) async {
      final fake = FakeSpeechRecognizer(heard: 'oruç')..holdListening = true;
      await open(
        tester,
        overrides: [speechRecognizerProvider.overrideWithValue(fake)],
      );
      await tester.tap(find.bySemanticsLabel('Sesle söyle'));
      await tester.pump();
      expect(fake.listenCalls, hasLength(1));
      await tester.tap(find.bySemanticsLabel('Kapat'));
      await settle(tester);
      expect(find.byType(AssistantSheet), findsNothing);
      expect(fake.stopCalls, 1);
      expect(tester.takeException(), isNull);
    });

    for (final (name, change) in [
      (
        'izin sonradan kaldırıldı',
        (FakeSpeechRecognizer f) => f.permissionState = SpeechPermission.denied,
      ),
      (
        'tanıyıcı cihaz üstü değil artık',
        (FakeSpeechRecognizer f) => f.capabilitiesValue = SpeechCapabilities(
          available: true,
          onDevice: false,
          locales: const [speechLocaleTr],
        ),
      ),
    ]) {
      testWidgets('dokununca yeniden denetlenir: $name', (tester) async {
        final fake = FakeSpeechRecognizer(heard: 'oruç');
        await open(
          tester,
          overrides: [speechRecognizerProvider.overrideWithValue(fake)],
        );
        expect(find.bySemanticsLabel('Sesle söyle'), findsOneWidget);
        change(fake);
        await tester.tap(find.bySemanticsLabel('Sesle söyle'));
        await settle(tester);
        expect(fake.listenCalls, isEmpty);
        expect(find.bySemanticsLabel('Sesle söyle'), findsNothing);
        expect(assistantField(tester).text, isEmpty);
      });
    }

    testWidgets('izin ilk dokunuşta sorulur; reddedilirse mikrofon gizlenir', (
      tester,
    ) async {
      final fake = FakeSpeechRecognizer(
        permissionState: SpeechPermission.notDetermined,
        permissionAnswer: SpeechPermission.denied,
      );
      await open(
        tester,
        overrides: [speechRecognizerProvider.overrideWithValue(fake)],
      );
      await tester.tap(find.bySemanticsLabel('Sesle söyle'));
      await settle(tester);
      expect(fake.listenCalls, isEmpty);
      expect(find.bySemanticsLabel('Sesle söyle'), findsNothing);
    });

    SpeechCapabilities serverOnly() => SpeechCapabilities(
      available: true,
      onDevice: false,
      locales: const ['tr-TR'],
    );

    for (final (name, fake, age) in [
      (
        'izin reddedilmiş',
        FakeSpeechRecognizer(permissionState: SpeechPermission.denied),
        30,
      ),
      (
        'tanıyıcı yok',
        FakeSpeechRecognizer(capabilities: SpeechCapabilities.none),
        30,
      ),
      // Sunucu tanıma yolu yok: cihaz üstü değilse her yaşta gizli.
      (
        'cihaz üstü değil (30 yaş)',
        FakeSpeechRecognizer(capabilities: serverOnly()),
        30,
      ),
      (
        'cihaz üstü değil (13 yaş)',
        FakeSpeechRecognizer(capabilities: serverOnly()),
        13,
      ),
      (
        'cihaz üstü değil (12 yaş)',
        FakeSpeechRecognizer(capabilities: serverOnly()),
        12,
      ),
      (
        'tr-TR yok',
        FakeSpeechRecognizer(
          capabilities: SpeechCapabilities(
            available: true,
            onDevice: true,
            locales: const ['en-US'],
          ),
        ),
        30,
      ),
    ]) {
      testWidgets('mikrofon gizli: $name', (tester) async {
        await open(
          tester,
          age: age,
          overrides: [speechRecognizerProvider.overrideWithValue(fake)],
        );
        expect(find.bySemanticsLabel('Sesle söyle'), findsNothing);
      });
    }

    for (final age in [8, 13, 30]) {
      testWidgets('cihaz üstü + tr-TR + izin: $age yaşında görünür', (
        tester,
      ) async {
        await open(
          tester,
          age: age,
          overrides: [
            speechRecognizerProvider.overrideWithValue(FakeSpeechRecognizer()),
          ],
        );
        expect(find.bySemanticsLabel('Sesle söyle'), findsOneWidget);
      });
    }
  });

  group('hata ve yaşam döngüsü', () {
    testWidgets('veritabanı hatası: sabit hata kartı, ham hata yok; '
        'Yeniden dene', (tester) async {
      var fail = false;
      await open(
        tester,
        questions: FakeQuestions(
          available: (_) => fail ? throw StateError('db: gizli ayrıntı') : 100,
        ),
      );
      fail = true;
      await say(tester, 'Bana namazdan 20 soru sor');

      expect(tester.takeException(), isNull);
      expect(find.byKey(assistantFailedKey), findsOneWidget);
      expect(find.text('Bir sorun oldu'), findsOneWidget);
      expect(find.textContaining('gizli ayrıntı'), findsNothing);
      expect(startVisible(), isFalse);

      fail = false;
      await tapText(tester, 'Yeniden dene');
      expect(find.byKey(assistantFailedKey), findsNothing);
      expect(find.text('Yarışman Hazır!'), findsOneWidget);
    });

    testWidgets('sayfa kapanınca denetleyici atılır; geç gelen sonuç '
        'hata vermez', (tester) async {
      final parser = HeldParser();
      final app = await open(
        tester,
        overrides: [intentParserProvider.overrideWithValue(parser)],
      );
      await tester.enterText(
        find.descendant(
          of: find.byType(IyAssistantSheet),
          matching: find.byType(TextField),
        ),
        'Bana namazdan 20 soru sor',
      );
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Gönder'));
      await tester.pump();
      expect(parser.pending, isNotNull);
      expect(app.container.read(assistantControllerProvider.exists), isTrue);

      await tester.tap(find.bySemanticsLabel('Kapat'));
      await settle(tester);
      expect(find.byType(AssistantSheet), findsNothing);
      expect(app.container.read(assistantControllerProvider.exists), isFalse);

      parser.pending!.complete(
        Parsed(
          intent: QuizIntent(
            kind: QuizIntentKind.createRound,
            topics: SelectedTopics({'ilmihal.namaz'}),
          ),
          source: IntentSource.rules,
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(app.container.read(pendingRoundProvider), isNull);
    });

    testWidgets('Başla\'sız kapanınca "bu tur için" ayarı temizlenir', (
      tester,
    ) async {
      final app = await open(tester);
      await say(tester, 'Bana namazdan 20 soru sor');
      await tapText(tester, 'Değiştir');
      await tester.ensureVisible(
        find.bySemanticsLabel(RegExp('Soru sayısını artır')).first,
      );
      await tester.tap(
        find.bySemanticsLabel(RegExp('Soru sayısını artır')).first,
      );
      await tester.pump();
      await tester.ensureVisible(find.byKey(settingsSaveKey));
      await tester.tap(find.byKey(settingsSaveKey));
      await settle(tester);
      expect(app.container.read(roundOverrideProvider), isNotNull);

      await tester.tap(find.bySemanticsLabel('Kapat'));
      await settle(tester);
      expect(find.byType(AssistantSheet), findsNothing);
      expect(app.container.read(roundOverrideProvider), isNull);
      expect(app.container.read(pendingRoundProvider), isNull);
    });
  });

  group('yapay zekâ sonucu yeniden doğrulanır', () {
    testWidgets('katalogda olmayan konu: anlaşılamadı, ham kimlik yok', (
      tester,
    ) async {
      final app = await open(
        tester,
        overrides: [
          intentParserProvider.overrideWithValue(
            StubParser(
              Parsed(
                intent: QuizIntent(
                  kind: QuizIntentKind.createRound,
                  topics: SelectedTopics({'yok.uydurma'}),
                  questionCount: 20,
                ),
                source: IntentSource.llm,
              ),
            ),
          ),
        ],
      );
      await say(tester, 'Bana bir şey sor');
      expect(find.text('Yarışman Hazır!'), findsNothing);
      expect(startVisible(), isFalse);
      expect(find.textContaining('yok.uydurma'), findsNothing);
      expect(app.container.read(pendingRoundProvider), isNull);
    });

    testWidgets('bilinmeyen önerilen kimlikler süzülür', (tester) async {
      await open(
        tester,
        overrides: [
          intentParserProvider.overrideWithValue(
            StubParser(
              Unclear(suggestedTopicIds: ['yok.uydurma', 'ilmihal.namaz']),
            ),
          ),
        ],
      );
      await say(tester, 'Bana bir şey sor');
      expect(find.textContaining('yok.uydurma'), findsNothing);
      expect(find.textContaining('Namaz'), findsWidgets);
    });

    testWidgets('bilgi sorusu reddinde bilinmeyen konu: geçersiz sonuç, '
        'anlaşılamadı', (tester) async {
      await open(
        tester,
        overrides: [
          intentParserProvider.overrideWithValue(
            StubParser(
              Refused(
                reason: RefusalReason.knowledgeQuestion,
                suggestedTopicIds: ['yok.uydurma'],
              ),
            ),
          ),
        ],
      );
      await say(tester, 'Bana bir şey sor');
      expect(find.textContaining('yok.uydurma'), findsNothing);
      expect(find.byKey(assistantScopeNoteKey), findsOneWidget);
    });
  });
}
