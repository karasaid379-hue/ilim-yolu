import 'dart:io';

import 'package:ilim_server/src/assistant/assistant_runtime.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/paths.dart';

/// Varlık eksikse: geliştirme/testte uç kapalı (stderr kodu), staging ve
/// production'da sunucu başlamaz (ADR 0024 §10).
void main() {
  late Directory root;

  setUpAll(() async => root = await serverRoot());

  test('depodaki varlıklar eksiksiz', () {
    expect(() => AssistantRuntime.verifyAssets(root), returnsNormally);
  });

  group('eksik varlık', () {
    late Directory temp;

    setUp(() {
      temp = Directory.systemTemp.createTempSync('rehber_varlik_');
      // Depodaki varlıkları kopyala, sonra birini sil.
      for (final dir in ['assets', 'prompts']) {
        _copy(Directory(p.join(root.path, dir)), p.join(temp.path, dir));
      }
    });

    tearDown(() => temp.deleteSync(recursive: true));

    test('kopya eksiksizken geçer', () {
      expect(() => AssistantRuntime.verifyAssets(temp), returnsNormally);
    });

    for (final missing in [
      ['assets', 'guard', 'uygunsuz-tr.txt'],
      ['assets', 'katalog', 'index.json'],
      ['prompts', 'SURUMLER.json'],
    ]) {
      test('${missing.join('/')} yoksa hata', () {
        File(p.joinAll([temp.path, ...missing])).deleteSync();
        expect(() => AssistantRuntime.verifyAssets(temp), throwsA(anything));
      });
    }
  });

  group('kurulumun paylaşılması (kod incelemesi küçük 13)', () {
    tearDown(() => AssistantRuntime.install(null));

    test('düşen kurulum saklanmaz; sonraki istek yeniden dener', () async {
      AssistantRuntime.install(null);
      var builds = 0;
      await expectLater(
        AssistantRuntime.obtainWith(() async {
          builds++;
          throw StateError('geçici');
        }),
        throwsStateError,
      );
      // Eşzamanlı olmayan ikinci istek yeniden kurar.
      final runtime = await buildTestRuntime(provider: FakeLlmProvider());
      final got = await AssistantRuntime.obtainWith(() async {
        builds++;
        return runtime;
      });
      expect(got, same(runtime));
      expect(builds, 2);
      expect(AssistantRuntime.current, same(runtime));
      // Kurulu çalışma zamanı yeniden kurulmaz.
      await AssistantRuntime.obtainWith(() async {
        builds++;
        return runtime;
      });
      expect(builds, 2);
    });

    test('eşzamanlı istekler tek kurulumu paylaşır; eşzamanlı hata da '
        'saklanmaz', () async {
      AssistantRuntime.install(null);
      var builds = 0;
      Future<AssistantRuntime> failing() async {
        builds++;
        await Future<void>.delayed(Duration.zero);
        throw StateError('geçici');
      }

      final a = AssistantRuntime.obtainWith(failing);
      final b = AssistantRuntime.obtainWith(failing);
      await expectLater(a, throwsStateError);
      await expectLater(b, throwsStateError);
      expect(builds, 1);
      // Senkron hata da aynı biçimde.
      await expectLater(
        AssistantRuntime.obtainWith(() => throw StateError('senkron')),
        throwsStateError,
      );
      final runtime = await buildTestRuntime(provider: FakeLlmProvider());
      expect(
        await AssistantRuntime.obtainWith(() async => runtime),
        same(runtime),
      );
    });
  });

  test('yalnız staging ve production kurulum hatasında durur', () {
    expect(AssistantRuntime.startupFailureIsFatal('production'), isTrue);
    expect(AssistantRuntime.startupFailureIsFatal('staging'), isTrue);
    expect(AssistantRuntime.startupFailureIsFatal('development'), isFalse);
    expect(AssistantRuntime.startupFailureIsFatal('test'), isFalse);
    expect(
      AssistantRuntime.startupFailureIsFatal('bilinmeyen'),
      isTrue,
      reason: 'tanınmayan kip uzak sayılır',
    );
  });
}

void _copy(Directory from, String to) {
  Directory(to).createSync(recursive: true);
  for (final entity in from.listSync()) {
    final name = p.basename(entity.path);
    if (entity is Directory) {
      _copy(entity, p.join(to, name));
    } else if (entity is File) {
      entity.copySync(p.join(to, name));
    }
  }
}
