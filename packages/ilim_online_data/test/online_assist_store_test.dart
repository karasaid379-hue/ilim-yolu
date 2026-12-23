import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:test/test.dart';

/// Profil başına ayar, onay sürümü ve kurulum kimliği (ADR 0023 §2).
void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('cevrimici_ayar_'));
  tearDown(() => dir.deleteSync(recursive: true));

  File file() => File(
    '${dir.path}${Platform.pathSeparator}${OnlineAssistStore.defaultFileName}',
  );

  test('dosya yokken kapalı', () async {
    final store = OnlineAssistStore(dir);
    expect(await store.read('p1'), OnlineAssistSettings.off);
    expect(file().existsSync(), isFalse, reason: 'okuma dosya yazmaz');
  });

  test('profil başına açma ve onay sürümü', () async {
    final store = OnlineAssistStore(dir);
    await store.enable(
      'p1',
      disclosureVersion: 1,
      providerName: kGeminiProviderDisplayName,
    );
    expect(
      await store.read('p1'),
      const OnlineAssistSettings(
        enabled: true,
        acceptedDisclosureVersion: 1,
        acceptedProviderName: kGeminiProviderDisplayName,
      ),
    );
    expect(await store.read('p2'), OnlineAssistSettings.off);
    // Yeni örnek aynı dosyayı okur.
    expect((await OnlineAssistStore(dir).read('p1')).enabled, isTrue);
  });

  test('onay sürümü 1 den küçük olamaz', () {
    expect(
      () => OnlineAssistStore(dir).enable(
        'p1',
        disclosureVersion: 0,
        providerName: kGeminiProviderDisplayName,
      ),
      throwsArgumentError,
    );
  });

  test('kurulum kimliği rastgele, kalıcı ve sunucu biçimine uygun', () async {
    final store = OnlineAssistStore(dir);
    final id = await store.installId();
    expect(id, matches(RegExp(r'^[A-Za-z0-9_-]{16,128}$')));
    expect(await store.installId(), id);
    expect(await OnlineAssistStore(dir).installId(), id);
    final other = Directory.systemTemp.createTempSync('cevrimici_ayar_');
    addTearDown(() => other.deleteSync(recursive: true));
    expect(await OnlineAssistStore(other).installId(), isNot(id));
  });

  test('kapatınca onay silinir ve kimlik yenilenir', () async {
    final store = OnlineAssistStore(dir);
    await store.enable(
      'p1',
      disclosureVersion: 1,
      providerName: kGeminiProviderDisplayName,
    );
    await store.enable(
      'p2',
      disclosureVersion: 1,
      providerName: kGeminiProviderDisplayName,
    );
    final before = await store.installId();
    await store.disable('p1');
    expect(await store.read('p1'), OnlineAssistSettings.off);
    expect((await store.read('p2')).enabled, isTrue);
    expect(await store.installId(), isNot(before));
  });

  group('bozuk dosya: kapalı', () {
    for (final (name, content) in [
      ('JSON değil', '{bozuk'),
      ('dizi', '[]'),
      ('şema yok', '{"profiles":{}}'),
      ('yanlış şema', '{"schema":2,"profiles":{}}'),
      ('yanlış kimlik', '{"schema":1,"installId":"kisa","profiles":{}}'),
      (
        'yanlış tür',
        '{"schema":1,"profiles":{"p1":{"enabled":"evet","disclosureVersion":1}}}',
      ),
      (
        'eksi sürüm',
        '{"schema":1,"profiles":{"p1":{"enabled":true,"disclosureVersion":-1}}}',
      ),
    ]) {
      test(name, () async {
        file().writeAsStringSync(content);
        final store = OnlineAssistStore(dir);
        expect(await store.read('p1'), OnlineAssistSettings.off);
        // Yazma bozuk dosyanın yerine geçerli dosya koyar.
        await store.enable(
          'p1',
          disclosureVersion: 1,
          providerName: kGeminiProviderDisplayName,
        );
        expect((await store.read('p1')).enabled, isTrue);
      });
    }
  });

  test('dosyada ad, yaş ya da metin yok; yalnız beklenen alanlar', () async {
    final store = OnlineAssistStore(dir, random: Random(1));
    await store.enable(
      'p1',
      disclosureVersion: 1,
      providerName: kGeminiProviderDisplayName,
    );
    final json = jsonDecode(file().readAsStringSync()) as Map<String, Object?>;
    expect(json.keys.toSet(), {'schema', 'installId', 'profiles'});
    final profile =
        (json['profiles']! as Map<String, Object?>)['p1']!
            as Map<String, Object?>;
    expect(profile.keys.toSet(), {
      'enabled',
      'disclosureVersion',
      'providerName',
    });
    // Ad yalnız sağlayıcı etiketidir (yönetici kararı 2026-12-20).
    expect(profile['providerName'], kGeminiProviderDisplayName);
  });

  group('onay sağlayıcının görünen adıyla saklanır (2026-12-20)', () {
    test('ad kalıcıdır; yeni onay adı değiştirir', () async {
      final store = OnlineAssistStore(dir);
      await store.enable(
        'p1',
        disclosureVersion: 2,
        providerName: kSelfHostedProviderDisplayName,
      );
      expect(
        (await OnlineAssistStore(dir).read('p1')).acceptedProviderName,
        kSelfHostedProviderDisplayName,
      );
      await store.enable(
        'p1',
        disclosureVersion: 2,
        providerName: kGeminiProviderDisplayName,
      );
      expect(
        (await OnlineAssistStore(dir).read('p1')).acceptedProviderName,
        kGeminiProviderDisplayName,
      );
    });

    test('ad saklanmamış eski kayıt okunur; ad null (yeniden onay)', () async {
      final id = 'a' * 22;
      file().writeAsStringSync(
        '{"schema":1,"installId":"$id","profiles":'
        '{"p1":{"enabled":true,"disclosureVersion":2}}}',
      );
      final store = OnlineAssistStore(dir);
      expect(
        await store.read('p1'),
        const OnlineAssistSettings(enabled: true, acceptedDisclosureVersion: 2),
      );
      expect((await store.read('p1')).acceptedProviderName, isNull);
      // Kurulum kimliği korunur (dosya bozuk sayılmaz).
      expect(await store.installId(), id);
    });

    for (final (name, provider) in [
      ('sayı', '1'),
      ('boş', '""'),
      ('yalnız boşluk', '"  "'),
      ('çok uzun', '"${'x' * 101}"'),
    ]) {
      test('geçersiz ad dosyayı bozuk yapar: $name', () async {
        file().writeAsStringSync(
          '{"schema":1,"profiles":{"p1":{"enabled":true,'
          '"disclosureVersion":2,"providerName":$provider}}}',
        );
        expect(
          await OnlineAssistStore(dir).read('p1'),
          OnlineAssistSettings.off,
        );
      });
    }

    final stores = <String, OnlineAssistSettingsStore Function()>{
      'dosya': () => OnlineAssistStore(dir),
      'bellek': MemoryOnlineAssistStore.new,
    };
    for (final MapEntry(key: name, value: create) in stores.entries) {
      test('$name: boş ya da çok uzun ad reddedilir', () {
        final store = create();
        for (final bad in ['', '   ', 'x' * 101]) {
          expect(
            () => store.enable('p1', disclosureVersion: 2, providerName: bad),
            throwsArgumentError,
            reason: bad,
          );
        }
      });
    }
  });

  test('eşzamanlı işlemler sırayla yapılır', () async {
    final store = OnlineAssistStore(dir);
    await Future.wait([
      for (var i = 0; i < 10; i++)
        store.enable(
          'p$i',
          disclosureVersion: 1,
          providerName: kGeminiProviderDisplayName,
        ),
    ]);
    for (var i = 0; i < 10; i++) {
      expect((await store.read('p$i')).enabled, isTrue, reason: 'p$i');
    }
  });

  group('iki uygulama aynı kuralları izler', () {
    final stores = <String, OnlineAssistSettingsStore Function()>{
      'dosya': () => OnlineAssistStore(dir),
      'bellek': MemoryOnlineAssistStore.new,
    };
    for (final MapEntry(key: name, value: create) in stores.entries) {
      test('$name: aç, oku, kapat; kimlik kapatınca yenilenir', () async {
        final store = create();
        expect(await store.read('p1'), OnlineAssistSettings.off);
        await store.enable(
          'p1',
          disclosureVersion: 2,
          providerName: kGeminiProviderDisplayName,
        );
        expect(
          await store.read('p1'),
          const OnlineAssistSettings(
            enabled: true,
            acceptedDisclosureVersion: 2,
            acceptedProviderName: kGeminiProviderDisplayName,
          ),
        );
        final id = await store.installId();
        expect(await store.installId(), id);
        await store.disable('p1');
        expect(await store.read('p1'), OnlineAssistSettings.off);
        expect(await store.installId(), isNot(id));
        expect(
          () => store.enable(
            'p1',
            disclosureVersion: 0,
            providerName: kGeminiProviderDisplayName,
          ),
          throwsArgumentError,
        );
      });
    }

    test('bellek deposu kapatma sayısını tutar', () async {
      final store = MemoryOnlineAssistStore();
      await store.disable('p1');
      await store.disable('p2');
      expect(store.disableCount, 2);
    });
  });
}
