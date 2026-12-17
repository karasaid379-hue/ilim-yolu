import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/accessibility_channel.dart';
import 'package:ilim_yolu/bootstrap.dart';

import 'support.dart';

/// iOS "şeffaflığı azalt" kanalının Dart tarafı (sahte kanalla). Swift tarafı
/// (`ios/Runner/AppDelegate.swift`) Windows'ta derlenemez; macOS/cihazda
/// doğrulanır.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const codec = StandardMethodCodec();

  /// iOS'un yaptığı gibi: Dart'a "ayar değişti" bildirimi gönderir.
  Future<void> platformNotifies(String channel, {required bool enabled}) {
    return messenger.handlePlatformMessage(
      channel,
      codec.encodeMethodCall(
        MethodCall(reduceTransparencyChangedMethod, enabled),
      ),
      (_) {},
    );
  }

  void mock(
    String channel,
    Future<Object?>? Function(MethodCall call)? handler,
  ) {
    messenger.setMockMethodCallHandler(MethodChannel(channel), handler);
    addTearDown(
      () => messenger.setMockMethodCallHandler(MethodChannel(channel), null),
    );
  }

  group('AccessibilityChannel', () {
    test('kanal adı ve yöntemler iOS koduyla aynıdır', () {
      expect(accessibilityChannelName, 'ilim/accessibility');
      expect(reduceTransparencyMethod, 'reduceTransparency');
      expect(reduceTransparencyChangedMethod, 'reduceTransparencyChanged');
    });

    test('iOS değeri döndürür', () async {
      final calls = <String>[];
      mock('test/acc', (call) async {
        calls.add(call.method);
        return true;
      });
      final channel = AccessibilityChannel(
        channel: const MethodChannel('test/acc'),
      );

      expect(await channel.reduceTransparency(), isTrue);
      expect(calls, [reduceTransparencyMethod]);
    });

    test('kanal kayıtlı değilse (Android) false; çökme yok', () async {
      final channel = AccessibilityChannel(
        channel: const MethodChannel('test/yok'),
      );

      expect(await channel.reduceTransparency(), isFalse);
    });

    test('kanal hata verirse false', () async {
      mock('test/hata', (call) async {
        throw PlatformException(code: 'hata', message: 'C:/gizli/yol');
      });
      final channel = AccessibilityChannel(
        channel: const MethodChannel('test/hata'),
      );

      expect(await channel.reduceTransparency(), isFalse);
    });

    test('boş yanıt false sayılır', () async {
      mock('test/bos', (call) async => null);
      final channel = AccessibilityChannel(
        channel: const MethodChannel('test/bos'),
      );

      expect(await channel.reduceTransparency(), isFalse);
    });

    test('değişim bildirimi dinleyiciye gelir; yanlış tür ve yöntem yok '
        'sayılır; dinleme bırakılabilir', () async {
      final channel = AccessibilityChannel(
        channel: const MethodChannel('test/dinle'),
      );
      final values = <bool>[];
      channel.listen(({required enabled}) => values.add(enabled));

      await platformNotifies('test/dinle', enabled: true);
      await messenger.handlePlatformMessage(
        'test/dinle',
        codec.encodeMethodCall(
          const MethodCall(reduceTransparencyChangedMethod, 'x'),
        ),
        (_) {},
      );
      await messenger.handlePlatformMessage(
        'test/dinle',
        codec.encodeMethodCall(const MethodCall('baska', true)),
        (_) {},
      );
      await platformNotifies('test/dinle', enabled: false);
      channel.stopListening();
      await platformNotifies('test/dinle', enabled: true);

      expect(values, [true, false]);
    });
  });

  group('platformReduceTransparencyOverride', () {
    ProviderContainer containerFor(AccessibilityChannel channel) {
      final container = ProviderContainer(
        overrides: [
          accessibilityChannelProvider.overrideWithValue(channel),
          platformReduceTransparencyOverride,
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('açılışta sorulur, sonra iOS bildirimiyle güncellenir', () async {
      mock('test/saglayici', (call) async => true);
      final container = containerFor(
        AccessibilityChannel(channel: const MethodChannel('test/saglayici')),
      );
      final seen = <bool>[];
      container.listen(
        platformReduceTransparencyProvider,
        (_, value) => seen.add(value),
        fireImmediately: true,
      );
      expect(seen, [false], reason: 'sorgu bitene kadar false');

      await Future<void>.delayed(Duration.zero);
      expect(container.read(platformReduceTransparencyProvider), isTrue);

      await platformNotifies('test/saglayici', enabled: false);
      expect(container.read(platformReduceTransparencyProvider), isFalse);
      expect(seen, [false, true, false]);
    });

    test('kanal yoksa false kalır', () async {
      final container = containerFor(
        AccessibilityChannel(channel: const MethodChannel('test/yok2')),
      );
      container.listen(platformReduceTransparencyProvider, (_, _) {});

      await Future<void>.delayed(Duration.zero);

      expect(container.read(platformReduceTransparencyProvider), isFalse);
    });

    test('bildirim sorgudan önce gelirse eski sorgu onu ezmez', () async {
      mock('test/yaris', (call) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return true;
      });
      final container = containerFor(
        AccessibilityChannel(channel: const MethodChannel('test/yaris')),
      );
      container.listen(platformReduceTransparencyProvider, (_, _) {});

      await platformNotifies('test/yaris', enabled: false);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(container.read(platformReduceTransparencyProvider), isFalse);
    });
  });

  testWidgets('uygulama: iOS şeffaflığı azaltıyorsa cam yüzeyler opak olur', (
    tester,
  ) async {
    reduceMotion(tester);
    mock(accessibilityChannelName, (call) async => true);

    await bootstrap(
      modules: const [],
      data: factoryFor(memoryEnvironment()),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(ProfileCreateScreen));
    expect(IyVisualSettings.of(context).glassMode, GlassMode.opaque);
    final container = ProviderScope.containerOf(context);
    expect(container.read(platformReduceTransparencyProvider), isTrue);
  });

  testWidgets('uygulama: kanal yokken (Android) cam saydam kalır', (
    tester,
  ) async {
    reduceMotion(tester);

    await bootstrap(
      modules: const [],
      data: factoryFor(memoryEnvironment()),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(ProfileCreateScreen));
    final container = ProviderScope.containerOf(context);
    expect(container.read(platformReduceTransparencyProvider), isFalse);
    expect(IyVisualSettings.of(context).glassMode, isNot(GlassMode.opaque));
  });
}
