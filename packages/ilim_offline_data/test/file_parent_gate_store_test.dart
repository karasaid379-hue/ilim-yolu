// Veritabanı açılamadığında ebeveyn kapısının kalıcı durumu.
import 'dart:io';
import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late File file;
  late FileParentGateStore store;

  setUp(() {
    file = File.fromUri(tempDirectory().uri.resolve('alt/kapi.json'));
    store = FileParentGateStore(file);
  });

  test('dosya yoksa başlangıç; yazılan durum yeni örnekte okunur; başlangıca '
      'dönünce dosya silinir', () async {
    expect(await store.parentGate(), ParentGateRecord.initial);
    await store.saveParentGate(ParentGateRecord.initial);
    expect(file.existsSync(), isFalse);

    const locked = ParentGateRecord(failures: 3, lockedOut: true);
    await store.saveParentGate(locked);
    expect(await FileParentGateStore(file).parentGate(), locked);

    await store.saveParentGate(ParentGateRecord.initial);
    expect(file.existsSync(), isFalse);
  });

  test('okunamayan durum kilitli sayılır', () async {
    file.parent.createSync(recursive: true);
    for (final content in [
      'bozuk{',
      '{}',
      '{"failures":-1,"locked":false}',
      '[1]',
    ]) {
      file.writeAsStringSync(content);
      expect(
        await store.parentGate(),
        const ParentGateRecord(
          failures: ParentGateLogic.maxFailures,
          lockedOut: true,
        ),
        reason: content,
      );
    }
    // UTF-8 olmayan bayt.
    file.writeAsBytesSync([0xff, 0xfe]);
    expect((await store.parentGate()).lockedOut, isTrue);
  });

  test('uygulama yeniden açılınca bekleme sıfırlanmaz', () async {
    var elapsed = Duration.zero;
    ParentGateLogic logic() => ParentGateLogic(
      settings: FileParentGateStore(file),
      random: Random(1),
      elapsed: () => elapsed,
    );
    final first = logic();
    await first.begin();
    for (var i = 0; i < ParentGateLogic.maxFailures; i++) {
      await first.submit('0');
    }

    final second = logic();
    await second.begin();

    expect(second.isLocked, isTrue);
    elapsed += ParentGateLogic.lockDuration;
    await second.refresh();
    expect(second.isLocked, isFalse);
  });

  test('görsel ayarlar bu depoda tutulmaz', () async {
    await store.saveVisualQualityPreference(VisualQualityPreference.high);
    await store.saveAutoVisualQuality(VisualQuality.balanced);
    await store.saveAutoQualityCeiling(
      AutoQualityCeiling(
        tier: VisualQuality.balanced,
        since: DateTime.utc(2026),
      ),
    );
    expect(await store.visualQualityPreference(), VisualQualityPreference.auto);
    expect(await store.autoVisualQuality(), isNull);
    expect(await store.autoQualityCeiling(), isNull);
  });
}
