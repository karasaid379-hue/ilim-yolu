import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

/// Sahte kare süresi kaynağı: kareleri test verir; her kare kendi anıyla
/// (motorun saati gibi, [now]'dan ilerler).
final class FakeFrameSource implements FrameTimingSource {
  void Function(List<TimedFrame> frames)? _onFrames;
  int starts = 0;

  /// Son verilen karenin anı.
  Duration now = Duration.zero;

  bool get running => _onFrames != null;

  @override
  void start(void Function(List<TimedFrame> frames) onFrames) {
    starts++;
    _onFrames = onFrames;
  }

  @override
  void stop() => _onFrames = null;

  /// [count] kareyi tek toplu bildirimde verir; kareler [step] arayla.
  void emit(
    FrameSample sample,
    int count, {
    Duration step = const Duration(microseconds: 16667),
  }) => _onFrames?.call([
    for (var i = 0; i < count; i++) TimedFrame(sample, now += step),
  ]);
}

/// "Otomatik" görsel kalite: ölçüm yalnız Otomatik'te, Cam'da ve cam opak
/// değilken çalışır; kare sürelerine göre kademe değişir, kaydedilir ve
/// ekrana yansır; inilince tavan kalıcı kaydedilir.
void main() {
  const fast = FrameSample(buildMicros: 1000, rasterMicros: 2000);
  const slow = FrameSample(buildMicros: 1000, rasterMicros: 40000);

  Future<(Harness, FakeFrameSource)> open(
    WidgetTester tester, {
    FakeDeviceSettings? device,
    String location = appearancePath,
    Profile? profile,
    bool reduceTransparency = false,
  }) async {
    final source = FakeFrameSource();
    final app = await pumpApp(
      tester,
      profile: profile ?? sampleProfile(),
      deviceSettings: device,
      initialLocation: location,
      reduceTransparency: reduceTransparency,
      overrides: [frameTimingSourceProvider.overrideWithValue(source)],
    );
    return (app, source);
  }

  /// Isınmayı geçirir ve [sample]'dan [count] kare verir.
  Future<void> run(
    WidgetTester tester,
    FakeFrameSource source,
    FrameSample sample, {
    int count = 300,
  }) async {
    source
      ..emit(sample, 1) // ısınma burada başlar
      ..now += const Duration(seconds: 4)
      ..emit(sample, count);
    await tester.pump();
    await tester.pump();
  }

  VisualQuality quality(WidgetTester tester) =>
      IyVisualSettings.of(tester.element(find.byType(AppearanceScreen)))
          .quality;

  Future<void> setAppearance(Harness app, AppearancePrefs prefs) => app
      .container
      .read(activeProfileProvider.notifier)
      .save(
        app.container.read(activeProfileProvider)!.copyWith(appearance: prefs),
      );

  testWidgets('Otomatik varsayılandır; Dengeli\'den başlar ve ölçer', (
    tester,
  ) async {
    final (app, source) = await open(tester);
    expect(app.deviceSettings.preference, VisualQualityPreference.auto);
    expect(source.running, isTrue);
    expect(quality(tester), VisualQuality.balanced);
    expect(
      find.text('Bu cihazın performansına göre seçilir. Şu an: Dengeli.'),
      findsOneWidget,
    );
  });

  testWidgets('hızlı cihaz Yüksek\'e çıkar; kademe kaydedilir', (tester) async {
    final (app, source) = await open(tester);
    await run(tester, source, fast);

    expect(quality(tester), VisualQuality.high);
    expect(app.deviceSettings.autoQuality, VisualQuality.high);
    expect(app.deviceSettings.ceiling, isNull, reason: 'iniş yok');
    expect(
      find.text('Bu cihazın performansına göre seçilir. Şu an: Yüksek.'),
      findsOneWidget,
    );
  });

  testWidgets('her kare kendi anıyla sayılır: ısınmayı aşan tek toplu '
      'bildirim de karar verir', (tester) async {
    final (_, source) = await open(tester);
    // 500 kare tek bildirimde, 1/60 sn arayla (≈ 8,3 sn): ilk 3 sn ısınma,
    // kalan ≈ 320 kare sayılır. Toplu tek anla sayılsaydı hepsi ısınmada
    // kalırdı.
    source.emit(fast, 500);
    await tester.pump();
    await tester.pump();
    expect(quality(tester), VisualQuality.high);
  });

  testWidgets('yavaş cihaz iner; tavan kalıcı kaydedilir, oturumda geri '
      'çıkmaz', (tester) async {
    final device = FakeDeviceSettings()..autoQuality = VisualQuality.high;
    final (app, source) = await open(tester, device: device);
    expect(quality(tester), VisualQuality.high);

    await run(tester, source, slow);
    expect(quality(tester), VisualQuality.balanced);
    expect(app.deviceSettings.autoQuality, VisualQuality.balanced);
    expect(
      app.deviceSettings.ceiling,
      AutoQualityCeiling(tier: VisualQuality.balanced, since: testNow),
    );
    expect(app.deviceSettings.ceiling!.since.isUtc, isTrue);

    source
      ..now += const Duration(seconds: 10)
      ..emit(fast, 2000);
    await tester.pump();
    expect(quality(tester), VisualQuality.balanced);
  });

  testWidgets('açılışta geçerli tavan: Yüksek kayıtlı olsa da tavandan '
      'başlanır ve yükselmez', (tester) async {
    final device = FakeDeviceSettings()
      ..autoQuality = VisualQuality.high
      ..ceiling = AutoQualityCeiling(
        tier: VisualQuality.balanced,
        since: testNow.subtract(const Duration(days: 6)),
      );
    final (_, source) = await open(tester, device: device);
    expect(quality(tester), VisualQuality.balanced);
    await run(tester, source, fast, count: 2000);
    expect(quality(tester), VisualQuality.balanced);
  });

  testWidgets('tavanın bekleme süresi (7 gün) dolunca yeniden denenir', (
    tester,
  ) async {
    final device = FakeDeviceSettings()
      ..autoQuality = VisualQuality.balanced
      ..ceiling = AutoQualityCeiling(
        tier: VisualQuality.balanced,
        since: testNow.subtract(const Duration(days: 7)),
      );
    final (_, source) = await open(tester, device: device);
    await run(tester, source, fast);
    expect(quality(tester), VisualQuality.high);
  });

  testWidgets('cihaz saati geri alınınca tavan kalır; süresi bugünden '
      'başlar', (tester) async {
    final device = FakeDeviceSettings()
      ..autoQuality = VisualQuality.high
      ..ceiling = AutoQualityCeiling(
        tier: VisualQuality.balanced,
        since: testNow.add(const Duration(days: 300)),
      );
    final (app, source) = await open(tester, device: device);
    expect(
      app.deviceSettings.ceiling,
      AutoQualityCeiling(tier: VisualQuality.balanced, since: testNow),
    );
    await run(tester, source, fast);
    expect(quality(tester), VisualQuality.balanced);
  });

  testWidgets('kare bütçesi ekranın o anki hızındandır: 60\'tan 120 Hz\'e '
      'geçince yeni bütçe uygulanır', (tester) async {
    tester.view.display.refreshRate = 60;
    addTearDown(tester.view.display.resetRefreshRate);
    final device = FakeDeviceSettings()..autoQuality = VisualQuality.high;
    final (_, source) = await open(tester, device: device);
    // 10 ms: 60 Hz bütçesine sığar, 120 Hz bütçesini aşar.
    const mid = FrameSample(buildMicros: 1000, rasterMicros: 10000);
    await run(tester, source, mid, count: 600);
    expect(quality(tester), VisualQuality.high);

    tester.view.display.refreshRate = 120;
    source.emit(mid, 600);
    await tester.pump();
    await tester.pump();
    expect(quality(tester), VisualQuality.balanced);
  });

  testWidgets('el ile seçimde ölçüm durur; Otomatik\'e dönünce yerleşme '
      'süresinden sonra sürer', (tester) async {
    final (app, source) = await open(tester);
    // Isınma başlar ve geçer (kare yok, yalnızca an).
    source
      ..emit(fast, 1)
      ..now += const Duration(seconds: 4);

    final battery = find.byKey(
      appearanceQualityKey(VisualQualityPreference.batterySaver),
    );
    await tester.ensureVisible(battery);
    await tester.tap(battery);
    await settle(tester);
    expect(source.running, isFalse);
    expect(quality(tester), VisualQuality.batterySaver);

    // Durmuşken gelen kareler (kaynak bağlı değil) hiçbir şey değiştirmez.
    await run(tester, source, fast);
    expect(app.deviceSettings.autoQuality, isNull);

    await tester.tap(
      find.byKey(appearanceQualityKey(VisualQualityPreference.auto)),
    );
    await settle(tester);
    expect(source.running, isTrue);
    expect(source.starts, 2);
    expect(quality(tester), VisualQuality.balanced);

    // Dönüşten sonraki ilk 2 sn (yerleşme) sayılmaz: 300 kare 1,5 sn'ye
    // sığar, karar verilmez.
    source.emit(fast, 300, step: const Duration(milliseconds: 5));
    await tester.pump();
    expect(quality(tester), VisualQuality.balanced);

    source.emit(fast, 300);
    await tester.pump();
    await tester.pump();
    expect(quality(tester), VisualQuality.high);
  });

  testWidgets('el ile seçim kayıtlıysa açılışta ölçüm başlamaz', (
    tester,
  ) async {
    final device = FakeDeviceSettings()
      ..preference = VisualQualityPreference.high
      ..autoQuality = VisualQuality.batterySaver;
    final (_, source) = await open(tester, device: device);
    expect(source.starts, 0);
    expect(quality(tester), VisualQuality.high);
    expect(
      find.text(
        'En iyi görüntü; güçlü cihazlar içindir. Takılma olursa Otomatik’i seç.',
      ),
      findsOneWidget,
    );
  });

  for (final (name, age) in [('Oyun', 8), ('Modern', 38)]) {
    testWidgets('$name temasında ölçülmez; Yüksek öğrenilmez', (tester) async {
      final (app, source) = await open(
        tester,
        profile: sampleProfile(age: age),
      );
      expect(app.container.read(appThemeProvider), isNot(AppTheme.cam));
      expect(source.starts, 0);
      await run(tester, source, fast);
      expect(app.deviceSettings.autoQuality, isNull);
    });
  }

  testWidgets('şeffaflığı azalt (opak cam) açıkken ölçülmez; kapanınca '
      'yeniden başlar', (tester) async {
    final (app, source) = await open(tester);
    expect(source.starts, 1);

    await setAppearance(app, const AppearancePrefs(reduceTransparency: true));
    await settle(tester);
    expect(source.running, isFalse);
    await run(tester, source, fast);
    expect(app.deviceSettings.autoQuality, isNull);

    await setAppearance(app, const AppearancePrefs());
    await settle(tester);
    expect(source.running, isTrue);
    expect(source.starts, 2);
  });

  testWidgets('platformun yüksek kontrastı açıkken ölçülmez', (tester) async {
    final (_, source) = await open(tester, reduceTransparency: true);
    expect(source.starts, 0);
  });

  testWidgets('Modern siz diliyle konuşur', (tester) async {
    final device = FakeDeviceSettings()
      ..preference = VisualQualityPreference.high;
    await pumpApp(
      tester,
      palette: IyPalette.modern,
      profile: sampleProfile(age: 38),
      deviceSettings: device,
      initialLocation: appearancePath,
    );
    expect(
      find.text(
        'En iyi görüntü; güçlü cihazlar içindir. Takılma olursa Otomatik’i '
        'seçin.',
      ),
      findsOneWidget,
    );
  });
}
