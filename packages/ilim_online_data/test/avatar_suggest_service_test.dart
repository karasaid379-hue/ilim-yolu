import 'dart:async';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

import 'support/avatar_fakes.dart';

const _text = 'Öğretmenim, kitap okumayı ve bahçeyle uğraşmayı severim.';

/// Öneri hizmeti (plan §2.2, §5, §8.5).
void main() {
  group('§2.2 yaş ve çocuk işareti (sahte API, çağrı sayacı)', () {
    Future<AvatarRig> consented() async {
      final rig = AvatarRig();
      await rig.consented();
      return rig;
    }

    test('18+ "Öğretmenim." ve "Hemşireyim.": sağlayıcıya gider', () async {
      for (final text in ['Öğretmenim.', 'Hemşireyim.']) {
        final rig = await consented();
        final outcome = await rig.suggest(text);
        expect(rig.transport.suggestCalls, 1, reason: text);
        expect(outcome.result.status, AvatarSuggestStatus.complete);
      }
    });

    for (final age in <int?>[null, 4, 8, 14, 17]) {
      test('yaş $age: politika dahil hiçbir ağ çağrısı yok', () async {
        final rig = await consented();
        final outcome = await rig.suggest('Öğretmenim.', age: age);
        expect(rig.transport.calls, 0);
        expect(outcome.result.reason, AvatarSuggestReason.disabled);
        expect(outcome.result.suggestions, isEmpty);
      });
    }

    test('18 yaş sınırı açık', () async {
      final rig = await consented();
      await rig.suggest('Öğretmenim.', age: 18);
      expect(rig.transport.suggestCalls, 1);
    });

    for (final text in [
      'Üniversitede 3. sınıftayım, kitap okurum.',
      'Lisedeyim.',
      '3. sınıftayım.',
      'Tıp fakültesinde 5. sınıf öğrencisiyim.',
      'Öğretmenimle kitap okuyoruz.',
      'Oğlum 8 yaşında, ben kitap okurum.',
    ]) {
      test('çocuk işareti değil: "$text"', () async {
        final rig = await consented();
        final outcome = await rig.suggest(text);
        // Kimi metinler başka kurallara takılabilir; çocuk işareti olmamalı.
        expect(outcome.result.reason, isNot(AvatarSuggestReason.childSignal));
      });
    }

    for (final text in [
      '12 yaşındayım, futbol oynarım.',
      'İlkokuldayım, resim yaparım.',
      '3. sınıf öğrencisiyim.',
      '4. sınıf öğrencisiyim.',
      '10. sınıf öğrencisiyim.',
    ]) {
      test('çocuk işareti: ağ çağrısı yok, yerel öneri: "$text"', () async {
        final rig = await consented();
        final outcome = await rig.suggest(text);
        expect(rig.transport.calls, 0);
        expect(outcome.result.reason, AvatarSuggestReason.childSignal);
        expect(outcome.result.status, AvatarSuggestStatus.fallbackLocal);
        expect(outcome.result.suggestions, hasLength(3));
      });
    }
  });

  group('cihaz koruması', () {
    test('kişisel bilgi: çağrı yok, öneri yok, yalnız kategori', () async {
      final rig = AvatarRig();
      await rig.consented();
      final outcome = await rig.suggest('Arkadaşım Ahmet ile kitap okuyorum.');
      expect(rig.transport.calls, 0);
      expect(outcome.result.reason, AvatarSuggestReason.pii);
      expect(outcome.result.suggestions, isEmpty);
      expect(outcome.piiCategories, isNotEmpty);
    });

    test('200 karakterden uzun metin gönderilmez', () async {
      final rig = AvatarRig();
      await rig.consented();
      final outcome = await rig.suggest('kitap ' * 40);
      expect(rig.transport.calls, 0);
      expect(outcome.result.reason, AvatarSuggestReason.tooLong);
    });

    for (final text in ['İmamım, hafızım.', '', '   ', 've bir de.']) {
      test('gönderilecek metin yok: "$text"', () async {
        final rig = AvatarRig();
        await rig.consented();
        final outcome = await rig.suggest(text);
        expect(rig.transport.calls, 0);
        expect(outcome.result.reason, AvatarSuggestReason.nothingToSend);
        expect(outcome.result.status, AvatarSuggestStatus.fallbackLocal);
        expect(outcome.result.suggestions, hasLength(3));
      });
    }

    test('hassas sözcükler gönderilmez, cihazda uygulanır', () async {
      final rig = AvatarRig();
      await rig.consented();
      final outcome = await rig.suggest(
        'Başörtülüyüm, namaz kılarım, kitap okumayı severim.',
      );
      final sent = rig.transport.requests.single.text.toLowerCase();
      expect(sent, isNot(contains('rtü')));
      expect(sent, isNot(contains('namaz')));
      expect(sent, contains('kitap'));
      expect(outcome.keptOnDevice, isTrue);
      for (final suggestion in outcome.result.suggestions) {
        expect(
          (suggestion.spec as CharacterSpec).headwearId,
          'headwear.basortusu',
        );
      }
    });
  });

  group('onay', () {
    test('yerel onay yoksa hiçbir çağrı yapılmaz', () async {
      final rig = AvatarRig();
      final outcome = await rig.suggest(_text);
      expect(rig.transport.calls, 0);
      expect(outcome.result.reason, AvatarSuggestReason.consentRequired);
    });

    test('başka profilin onayı sayılmaz', () async {
      final rig = AvatarRig();
      await rig.consented('p2-2');
      final outcome = await rig.suggest(_text);
      expect(rig.transport.calls, 0);
      expect(outcome.result.reason, AvatarSuggestReason.consentRequired);
    });

    test('kişi türü yoksa öneri ve çağrı yok; amblem istemez', () async {
      final rig = AvatarRig();
      await rig.consented();
      final character = await rig.suggest(_text, figure: null);
      expect(character.result.reason, AvatarSuggestReason.figureRequired);
      expect(rig.transport.calls, 0);
      rig.transport.suggestValue = AvatarSuggestResponse(
        status: AvatarApiStatus.providerUnavailable,
      );
      final emblem = await rig.suggest(
        _text,
        figure: null,
        kind: AvatarKind.emblem,
      );
      expect(rig.transport.requests.single.kind, AvatarKindDto.emblem);
      expect(emblem.result.suggestions, hasLength(3));
    });

    test(
      'yetki bellekte yeniden kullanılır, süresi dolunca yenilenir',
      () async {
        var now = Duration.zero;
        final rig = AvatarRig(
          startTimer: () {
            final start = now;
            return () => now - start;
          },
        );
        await rig.consented();
        await rig.suggest(_text);
        await rig.suggest(_text);
        expect(rig.transport.grantCalls, 1);
        expect(rig.transport.policyCalls, 2);
        now += const Duration(minutes: 15);
        await rig.suggest(_text);
        expect(rig.transport.grantCalls, 2);
      },
    );

    test('profil değişince öteki profilin yetkisi silinir', () async {
      final rig = AvatarRig();
      await rig.consented();
      await rig.consented('p2-2');
      await rig.suggest(_text);
      expect(rig.consent.hasGrant('p1-1'), isTrue);
      await rig.suggest(_text, profileKey: 'p2-2');
      expect(rig.consent.hasGrant('p1-1'), isFalse);
      expect(rig.consent.hasGrant('p2-2'), isTrue);
    });

    for (final status in [
      AvatarApiStatus.consentRequired,
      AvatarApiStatus.consentInvalid,
    ]) {
      test('${status.name}: yetki bir kez yenilenip yeniden denenir', () async {
        final rig = AvatarRig();
        await rig.consented();
        rig.transport.suggestQueue.add(AvatarSuggestResponse(status: status));
        final outcome = await rig.suggest(_text);
        expect(rig.transport.grantCalls, 2);
        expect(rig.transport.suggestCalls, 2);
        expect(rig.transport.requests.last.consentGrant, 'yetki-2');
        expect(outcome.result.status, AvatarSuggestStatus.complete);
      });

      test(
        '${status.name} sürerse ikinci denemeden sonra yerel öneri',
        () async {
          final rig = AvatarRig();
          await rig.consented();
          rig.transport.suggestValue = AvatarSuggestResponse(status: status);
          final outcome = await rig.suggest(_text);
          expect(rig.transport.suggestCalls, 2);
          expect(outcome.result.reason, AvatarSuggestReason.consentInvalid);
          expect(outcome.result.status, AvatarSuggestStatus.fallbackLocal);
        },
      );
    }

    test('politika değiştiyse onay silinir ve öneri gönderilmez', () async {
      for (final policy in [
        avatarPolicy(disclosureVersion: 2),
        avatarPolicy(processingPolicyVersion: 2),
        avatarPolicy(providerId: 'baska', providerDisplayName: 'Başka'),
        avatarPolicy(providerDisplayName: 'Başka Ad'),
      ]) {
        final rig = AvatarRig();
        await rig.consented();
        rig.transport.policyValue = policy;
        final outcome = await rig.suggest(_text);
        expect(outcome.result.reason, AvatarSuggestReason.disclosureOutdated);
        expect(rig.transport.suggestCalls, 0);
        expect(rig.transport.grantCalls, 0);
        expect(await rig.store.read('p1-1'), isNull);
      }
    });

    test('politika kapalıysa disabled; onay kaydı durur', () async {
      final rig = AvatarRig();
      await rig.consented();
      rig.transport.policyValue = avatarPolicy(enabled: false);
      final outcome = await rig.suggest(_text);
      expect(outcome.result.reason, AvatarSuggestReason.disabled);
      expect(rig.transport.suggestCalls, 0);
      expect(await rig.store.read('p1-1'), isNotNull);
    });
  });

  group('durum kodları', () {
    const local = <AvatarApiStatus, AvatarSuggestReason>{
      AvatarApiStatus.rejectedChildSignal: AvatarSuggestReason.childSignal,
      AvatarApiStatus.nothingToSend: AvatarSuggestReason.nothingToSend,
      AvatarApiStatus.rejectedInappropriate: AvatarSuggestReason.inappropriate,
      AvatarApiStatus.rejectedOffTopic: AvatarSuggestReason.offTopic,
      AvatarApiStatus.catalogUnsupported:
          AvatarSuggestReason.catalogUnsupported,
      AvatarApiStatus.invalidOutput: AvatarSuggestReason.invalidOutput,
      AvatarApiStatus.busy: AvatarSuggestReason.unavailable,
      AvatarApiStatus.providerUnavailable: AvatarSuggestReason.unavailable,
      AvatarApiStatus.badRequest: AvatarSuggestReason.unavailable,
      AvatarApiStatus.rateLimited: AvatarSuggestReason.rateLimited,
      AvatarApiStatus.budgetExhausted: AvatarSuggestReason.budgetExhausted,
    };
    const rejected = <AvatarApiStatus, AvatarSuggestReason>{
      AvatarApiStatus.rejectedPii: AvatarSuggestReason.pii,
      AvatarApiStatus.rejectedSensitive: AvatarSuggestReason.sensitive,
      AvatarApiStatus.rejectedTooLong: AvatarSuggestReason.tooLong,
      AvatarApiStatus.disabled: AvatarSuggestReason.disabled,
      AvatarApiStatus.disclosureOutdated:
          AvatarSuggestReason.disclosureOutdated,
    };

    test('her durum kodu bir davranışa bağlı', () {
      expect({
        ...local.keys,
        ...rejected.keys,
        AvatarApiStatus.ok,
        AvatarApiStatus.consentRequired,
        AvatarApiStatus.consentInvalid,
      }, AvatarApiStatus.values.toSet());
    });

    for (final MapEntry(key: status, value: reason) in local.entries) {
      test('${status.name}: neden ve 3 yerel öneri', () async {
        final rig = AvatarRig();
        await rig.consented();
        rig.transport.suggestValue = AvatarSuggestResponse(status: status);
        final outcome = await rig.suggest(_text);
        expect(outcome.result.reason, reason);
        expect(outcome.result.status, AvatarSuggestStatus.fallbackLocal);
        expect(outcome.result.suggestions, hasLength(3));
        expect(
          outcome.result.suggestions.map((s) => s.source),
          everyElement(isNot(AvatarSuggestionSource.ai)),
        );
        expect(rig.transport.suggestCalls, 1, reason: 'yeniden deneme yok');
      });
    }

    for (final MapEntry(key: status, value: reason) in rejected.entries) {
      test('${status.name}: yalnız neden, öneri yok', () async {
        final rig = AvatarRig();
        await rig.consented();
        rig.transport.suggestValue = AvatarSuggestResponse(status: status);
        final outcome = await rig.suggest(_text);
        expect(outcome.result.reason, reason);
        expect(outcome.result.suggestions, isEmpty);
      });
    }

    test('ağ hatası: yerel öneri', () async {
      final rig = AvatarRig();
      await rig.consented();
      rig.transport.before = (call) async {
        if (call == 'suggest') throw Exception('koptu');
      };
      final outcome = await rig.suggest(_text);
      expect(outcome.result.reason, AvatarSuggestReason.unavailable);
      expect(outcome.result.suggestions, hasLength(3));
    });
  });

  group('süre (plan §8.5)', () {
    test('bütçe 10 sn, en az kalan süre 1,5 sn', () {
      final rig = AvatarRig();
      expect(rig.service.budget, const Duration(seconds: 10));
      expect(rig.service.minimumCall, const Duration(milliseconds: 1500));
    });

    test('yanıt gelmezse zaman aşımı ve yerel öneri', () async {
      final rig = AvatarRig(
        budget: const Duration(milliseconds: 200),
        minimumCall: const Duration(milliseconds: 10),
      );
      await rig.consented();
      rig.transport.before = (call) async {
        if (call == 'suggest') await Completer<void>().future;
      };
      final watch = Stopwatch()..start();
      final outcome = await rig.suggest(_text);
      expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
      expect(outcome.result.reason, AvatarSuggestReason.timeout);
      expect(outcome.result.suggestions, hasLength(3));
    });

    test('politika bütçeyi tüketirse sonraki çağrı yapılmaz', () async {
      var now = Duration.zero;
      final rig = AvatarRig(
        startTimer: () {
          final start = now;
          return () => now - start;
        },
      );
      await rig.consented();
      rig.transport.before = (call) async {
        if (call == 'policy') now += const Duration(milliseconds: 8600);
      };
      final outcome = await rig.suggest(_text);
      expect(rig.transport.log, ['policy']);
      expect(outcome.result.reason, AvatarSuggestReason.timeout);
    });
  });

  group('taslaklar', () {
    test('tam 3 YZ önerisi complete; cihazdaki alanlar değişmez', () async {
      final rig = AvatarRig();
      await rig.consented();
      final existing = CharacterSpec(
        figureId: 'figure.kadin',
        hairColorId: 'haircolor.kizil',
        skinToneId: 'skin.t5',
        hairId: 'hair.dalgali',
        headwearId: 'headwear.basortusu',
        facialHairId: 'beard.yok',
        faceId: 'face.sakin',
        outfitId: 'outfit.tisort',
        backgroundId: 'bg.duz',
        paletteId: 'pal.gri',
      );
      final outcome = await rig.suggest(_text, existing: existing);
      expect(outcome.result.status, AvatarSuggestStatus.complete);
      for (final suggestion in outcome.result.suggestions) {
        final spec = suggestion.spec as CharacterSpec;
        expect(suggestion.source, AvatarSuggestionSource.ai);
        expect(spec.skinToneId, 'skin.t5');
        expect(spec.hairId, 'hair.dalgali');
        expect(spec.hairColorId, 'haircolor.kizil');
        expect(spec.headwearId, 'headwear.basortusu');
        expect(spec.facialHairId, 'beard.yok');
        expect(spec.faceId, 'face.sakin');
      }
    });

    test('geçersiz taslak atılır, eksik yerel adayla tamamlanır', () async {
      final rig = AvatarRig();
      await rig.consented();
      rig.transport.suggestValue = AvatarSuggestResponse(
        status: AvatarApiStatus.ok,
        drafts: [threeDrafts[0], '{"skinToneId":"skin.t1"}', 'bozuk'],
      );
      final outcome = await rig.suggest(_text);
      expect(outcome.result.status, AvatarSuggestStatus.complete);
      expect(outcome.result.suggestions, hasLength(3));
      expect(
        outcome.result.suggestions.where(
          (s) => s.source == AvatarSuggestionSource.ai,
        ),
        hasLength(1),
      );
    });

    test('hiç geçerli taslak yoksa yerel öneri', () async {
      final rig = AvatarRig();
      await rig.consented();
      rig.transport.suggestValue = AvatarSuggestResponse(
        status: AvatarApiStatus.ok,
        drafts: ['[]'],
      );
      final outcome = await rig.suggest(_text);
      expect(outcome.result.status, AvatarSuggestStatus.fallbackLocal);
      expect(outcome.result.reason, AvatarSuggestReason.invalidOutput);
    });
  });
}
