import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:test/test.dart';

import 'support/avatar_fakes.dart';

const _text = 'Öğretmenim, kitap okumayı severim.';

/// Deponun çağrı sırasını yazan sarmalayıcı.
final class _LoggingStore implements AvatarConsentStore {
  _LoggingStore(this.log);

  final List<String> log;
  final MemoryAvatarConsentStore inner = MemoryAvatarConsentStore();

  /// Silinmesi hata veren profiller.
  final Set<String> broken = {};

  @override
  Future<AvatarConsentRecord?> read(String profileKey) =>
      inner.read(profileKey);

  @override
  Future<void> save(String profileKey, AvatarConsentRecord record) =>
      inner.save(profileKey, record);

  @override
  Future<void> remove(String profileKey) {
    log.add('remove');
    if (broken.contains(profileKey)) {
      return Future.error(const FileSystemException('yazılamadı'));
    }
    return inner.remove(profileKey);
  }

  @override
  Future<Set<String>> profileKeys() => inner.profileKeys();

  @override
  Future<String> installId() => inner.installId();

  @override
  Future<void> renewInstallId() {
    log.add('renew');
    return inner.renewInstallId();
  }
}

/// Onay akışı (plan §3.2 istemci tarafı).
void main() {
  group('açma', () {
    for (final age in <int?>[null, 6, 17]) {
      test('yaş $age: politika dahil çağrı yok', () async {
        final rig = AvatarRig();
        final offer = await rig.consent.offer(age: age);
        expect(
          (offer as AvatarOfferRefused).reason,
          AvatarOfferRefusal.ineligible,
        );
        expect(
          await rig.consent.accept(
            profileKey: 'p1-1',
            age: age,
            shown: avatarPolicy(),
          ),
          AvatarAcceptResult.failed,
        );
        expect(rig.transport.calls, 0);
      });
    }

    test('kapalı, desteklenmeyen ve ulaşılamayan politika', () async {
      Future<AvatarOfferRefusal> refusal(AvatarPolicy policy) async {
        final rig = AvatarRig()..transport.policyValue = policy;
        return (await rig.consent.offer(age: 30) as AvatarOfferRefused).reason;
      }

      expect(
        await refusal(avatarPolicy(enabled: false)),
        AvatarOfferRefusal.disabled,
      );
      expect(
        await refusal(avatarPolicy(disclosureVersion: 2)),
        AvatarOfferRefusal.unsupported,
      );
      expect(
        await refusal(
          avatarPolicy(
            providerId: 'fake',
            providerDisplayName: kFakeProviderDisplayName,
          ),
        ),
        AvatarOfferRefusal.unsupported,
        reason: 'sahte sağlayıcı yayın yapısında gösterilmez',
      );
      final rig = AvatarRig()
        ..transport.before = (_) async => throw Exception('ağ yok');
      expect(
        (await rig.consent.offer(age: 30) as AvatarOfferRefused).reason,
        AvatarOfferRefusal.unreachable,
      );
    });

    test('sahte sağlayıcı yalnız debug listesinde', () {
      expect(clientAvatarProviders(debug: true), contains('fake'));
      expect(clientAvatarProviders(debug: false).keys, ['anthropic']);
    });

    test(
      'kabul işlemi gösterilen değerleri taşır ve onay kaydedilir',
      () async {
        final rig = AvatarRig();
        expect(
          await rig.consent.accept(
            profileKey: 'p1-1',
            age: 30,
            shown: avatarPolicy(),
          ),
          AvatarAcceptResult.accepted,
        );
        final acceptance = rig.transport.acceptances.single;
        expect(acceptance.disclosureVersion, kClientAvatarDisclosureVersion);
        expect(
          acceptance.processingPolicyVersion,
          kClientAvatarProcessingPolicyVersion,
        );
        expect(acceptance.providerId, 'anthropic');
        expect(acceptance.installId, await rig.store.installId());
        expect(await rig.store.read('p1-1'), currentRecord);
        expect(rig.consent.hasGrant('p1-1'), isTrue);
      },
    );

    for (final (status, result) in [
      (AvatarApiStatus.disabled, AvatarAcceptResult.disabled),
      (AvatarApiStatus.disclosureOutdated, AvatarAcceptResult.outdated),
      (AvatarApiStatus.badRequest, AvatarAcceptResult.failed),
    ]) {
      test('yetki ${status.name}: onay kaydedilmez', () async {
        final rig = AvatarRig()..transport.grantStatus = status;
        expect(
          await rig.consent.accept(
            profileKey: 'p1-1',
            age: 30,
            shown: avatarPolicy(),
          ),
          result,
        );
        expect(await rig.store.read('p1-1'), isNull);
        expect(rig.consent.hasGrant('p1-1'), isFalse);
      });
    }
  });

  group('geri çekme (§3.2)', () {
    test(
      'sıra: dinleyici, kayıt silme, iptal (eski kimlik), yeni kimlik',
      () async {
        final log = <String>[];
        final rig = AvatarRig(store: _LoggingStore(log));
        await rig.consented();
        await rig.suggest(_text);
        final oldId = await rig.store.installId();
        rig.consent.addListener((key) => log.add('listener:$key'));
        rig.transport.before = (call) async => log.add(call);
        await rig.consent.withdraw('p1-1');
        expect(log, ['listener:p1-1', 'remove', 'revoke', 'renew']);
        final revoke = rig.transport.revokes.single;
        expect(revoke.installId, oldId);
        expect(revoke.consentGrant, 'yetki-1');
        expect(await rig.store.installId(), isNot(oldId));
        expect(rig.consent.hasGrant('p1-1'), isFalse);
      },
    );

    test('geri çekmeden sonra hiçbir istek çıkmaz', () async {
      final rig = AvatarRig();
      await rig.consented();
      await rig.consent.withdraw('p1-1');
      final outcome = await rig.suggest(_text);
      expect(rig.transport.calls, 0);
      expect(outcome.result.reason, AvatarSuggestReason.consentRequired);
    });

    test('kayıt silinemezse de iptal ve yeni kimlik yürür; hata sonunda '
        'bildirilir ve onay bu oturumda geri gelmez', () async {
      final log = <String>[];
      final store = _LoggingStore(log);
      final rig = AvatarRig(store: store);
      await rig.consented();
      await rig.suggest(_text);
      final oldId = await rig.store.installId();
      store.broken.add('p1-1');
      rig.consent.addListener((key) => log.add('listener:$key'));
      rig.transport.before = (call) async => log.add(call);
      await expectLater(
        rig.consent.withdraw('p1-1'),
        throwsA(isA<FileSystemException>()),
      );
      expect(log, ['listener:p1-1', 'remove', 'revoke', 'renew']);
      expect(rig.transport.revokes.single.installId, oldId);
      expect(await rig.store.installId(), isNot(oldId));
      expect(rig.consent.hasGrant('p1-1'), isFalse);
      expect(rig.consent.removalFailed('p1-1'), isTrue);
      // Depodaki kayıt durur ama bellekte onay yoktur.
      expect(await rig.store.read('p1-1'), currentRecord);
      expect(await rig.consent.record('p1-1'), isNull);
      final calls = rig.transport.calls;
      expect(
        (await rig.suggest(_text)).result.reason,
        AvatarSuggestReason.consentRequired,
      );
      expect(rig.transport.calls, calls);
      // Yeniden deneme kaydı siler.
      store.broken.clear();
      await rig.consent.withdraw('p1-1');
      expect(rig.consent.removalFailed('p1-1'), isFalse);
      expect(await rig.store.read('p1-1'), isNull);
    });

    test('iptal çağrısı başarısız olsa da yerel iptal geçerlidir', () async {
      final rig = AvatarRig();
      await rig.consented();
      await rig.suggest(_text);
      rig.transport.before = (call) async {
        if (call == 'revoke') throw Exception('ağ yok');
      };
      await rig.consent.withdraw('p1-1');
      expect(await rig.consent.record('p1-1'), isNull);
    });

    test('süren istek geri çekilirse sonucu gösterilmez', () async {
      final rig = AvatarRig();
      await rig.consented();
      final gate = Completer<void>();
      rig.transport.before = (call) async {
        if (call == 'suggest') await gate.future;
      };
      final pending = rig.suggest(_text);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await rig.consent.withdraw('p1-1');
      gate.complete();
      final outcome = await pending;
      expect(outcome.result.suggestions, isEmpty);
      expect(outcome.result.reason, AvatarSuggestReason.consentRequired);
    });

    test(
      'politika beklerken geri çekilirse öneri ve yetki çağrısı yok',
      () async {
        final rig = AvatarRig();
        await rig.consented();
        final gate = Completer<void>();
        rig.transport.before = (call) async {
          if (call == 'policy') await gate.future;
        };
        final pending = rig.suggest(_text);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await rig.consent.withdraw('p1-1');
        gate.complete();
        await pending;
        expect(rig.transport.suggestCalls, 0);
      },
    );
  });

  group('uygunluk kaybı', () {
    test('hiç onayı olmayan 18 altı profiller için çağrı yok', () async {
      final rig = AvatarRig();
      await rig.consent.revokeIneligible([
        (profileKey: 'a', age: 8),
        (profileKey: 'b', age: null),
      ]);
      expect(rig.transport.calls, 0);
    });

    test('yaşı düşen profilin onayı ve yetkisi geri çekilir; yalnız iptal '
        'çağrılır', () async {
      final rig = AvatarRig();
      await rig.consented();
      await rig.consented('p2-2');
      await rig.suggest(_text);
      rig.transport.log.clear();
      await rig.consent.revokeIneligible([
        (profileKey: 'p1-1', age: 17),
        (profileKey: 'p2-2', age: 40),
      ]);
      expect(rig.transport.log, ['revoke']);
      expect(await rig.store.read('p1-1'), isNull);
      expect(await rig.store.read('p2-2'), isNotNull);
    });

    test('bellekte yetki yoksa yalnız yerel silme (ağ yok)', () async {
      final rig = AvatarRig();
      await rig.consented();
      await rig.consent.revokeIneligible([(profileKey: 'p1-1', age: 12)]);
      expect(rig.transport.calls, 0);
      expect(await rig.store.read('p1-1'), isNull);
    });

    test('bir profilin hatası ötekilerin geri çekilmesini durdurmaz', () async {
      final store = _LoggingStore([]);
      final rig = AvatarRig(store: store);
      await rig.consented();
      await rig.consented('p2-2');
      await rig.consented('p3-3');
      store.broken.add('p1-1');
      await expectLater(
        rig.consent.revokeIneligible([
          (profileKey: 'p1-1', age: 12),
          (profileKey: 'p2-2', age: 12),
          (profileKey: 'p3-3', age: null),
        ]),
        throwsA(isA<FileSystemException>()),
      );
      expect(await rig.store.read('p2-2'), isNull);
      expect(await rig.store.read('p3-3'), isNull);
      expect(await rig.consent.record('p1-1'), isNull);
    });

    test('silinen profilin onay kaydı kalmaz', () async {
      final rig = AvatarRig();
      await rig.consented();
      await rig.consent.revokeIneligible([(profileKey: 'p2-2', age: 30)]);
      expect(await rig.store.profileKeys(), isEmpty);
    });

    test('cihazdaki yetişkin profilin onayı durur', () async {
      final rig = AvatarRig();
      await rig.consented();
      final before = await rig.store.profileKeys();
      await rig.consent.revokeIneligible([
        for (final key in before) (profileKey: key, age: 30),
      ]);
      expect(await rig.store.profileKeys(), before);
    });
  });

  group('yz_avatar.json', () {
    late Directory directory;

    setUp(() => directory = Directory.systemTemp.createTempSync('yz_avatar'));
    tearDown(() => directory.deleteSync(recursive: true));

    File file() =>
        File('${directory.path}${Platform.pathSeparator}yz_avatar.json');

    test('yalnız sürümler, sağlayıcı ve kurulum kimliği', () async {
      final store = FileAvatarConsentStore(directory);
      await store.save('p1-1', currentRecord);
      final json = jsonDecode(file().readAsStringSync()) as Map;
      expect(json.keys, {'schema', 'installId', 'profiles'});
      expect((json['profiles'] as Map)['p1-1'], {
        'disclosureVersion': 1,
        'processingPolicyVersion': 1,
        'providerId': 'anthropic',
        'providerDisplayName': 'Anthropic Claude',
      });
      final reopened = FileAvatarConsentStore(directory);
      expect(await reopened.read('p1-1'), currentRecord);
      await reopened.remove('p1-1');
      expect(await reopened.read('p1-1'), isNull);
    });

    test('bozuk dosyada onay yoktur', () async {
      file().writeAsStringSync('{"schema":1,"profiles":{"p1-1":true}}');
      expect(await FileAvatarConsentStore(directory).read('p1-1'), isNull);
      file().writeAsStringSync('bozuk');
      expect(await FileAvatarConsentStore(directory).read('p1-1'), isNull);
    });

    test('Akıllı Rehber onayı avatar için geçmez (K6)', () async {
      final rehber = OnlineAssistStore(directory);
      await rehber.enable(
        'p1-1',
        disclosureVersion: kClientDisclosureVersion,
        providerName: kAnthropicProviderDisplayName,
      );
      expect(await FileAvatarConsentStore(directory).read('p1-1'), isNull);
    });
  });

  test('kayıt değişimi bildirilir: onay ve geri çekme', () async {
    final rig = AvatarRig();
    var changes = 0;
    void listener() => changes++;
    rig.consent.addChangeListener(listener);
    await rig.consent.accept(
      profileKey: 'p1-1',
      age: 30,
      shown: avatarPolicy(),
    );
    expect(changes, 1);
    await rig.consent.withdraw('p1-1');
    expect(changes, 2);
    rig.consent.removeChangeListener(listener);
    await rig.consent.accept(
      profileKey: 'p1-1',
      age: 30,
      shown: avatarPolicy(),
    );
    expect(changes, 2);
  });
}
