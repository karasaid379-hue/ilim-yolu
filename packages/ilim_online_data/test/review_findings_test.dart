/// B6 kod incelemesi bulguları, istemci tarafı. Ağ yok: sahte taşıma.
library;

import 'dart:async';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:test/test.dart';

import 'support/avatar_fakes.dart';

const _text = 'Öğretmenim, kitap okumayı ve bahçeyle uğraşmayı severim.';

const _childTexts = [
  'Ortaokul öğrencisiyim',
  'İlkokul öğrencisiyim',
  'Ortaokulda okuyorum',
  'İlkokula gidiyorum',
  'Anaokuluna gidiyorum',
  '5. sınıfa gidiyorum',
  'dördüncü sınıfta okuyorum',
];

void main() {
  group('çocuk işareti: ağ çağrısı yok', () {
    for (final text in _childTexts) {
      test('avatar: "$text"', () async {
        final rig = AvatarRig();
        await rig.consented();
        final outcome = await rig.suggest('$text, kitap okurum.');
        expect(rig.transport.calls, 0);
        expect(outcome.result.reason, AvatarSuggestReason.childSignal);
      });

      test('Rehber: "$text"', () {
        final outcome = PiiScrubber().scrub('$text, namazdan soru sor');
        expect(outcome, isA<ScrubBlocked>());
        expect((outcome as ScrubBlocked).reason, ScrubBlockReason.childSignal);
      });
    }
  });

  group('köken ve cinsiyet beyanı gönderilmez', () {
    for (final (text, hidden) in [
      ('Kürt biriyim, kitap okumayı severim.', 'kürt'),
      ('Çingeneyim, kitap okumayı severim.', 'çingene'),
      ('Ben kadın bir aşçıyım.', 'kadın'),
      ('Bayan öğretmenim.', 'bayan'),
    ]) {
      test(text, () async {
        final rig = AvatarRig();
        await rig.consented();
        await rig.suggest(text);
        for (final request in rig.transport.requests) {
          expect(request.text.toLowerCase(), isNot(contains(hidden)));
        }
      });
    }

    test('"Kendi atölyemi kurdum" kırpılmadan gider', () async {
      const text = 'Kendi atölyemi kurdum, ahşap oymayı severim.';
      final rig = AvatarRig();
      await rig.consented();
      final outcome = await rig.suggest(text);
      expect(rig.transport.requests.single.text, text);
      expect(outcome.keptOnDevice, isFalse);
    });
  });

  group('satır sonu ". " olur', () {
    for (final (raw, sent) in [
      ('Öğretmenim\nYelken yaparım', 'Öğretmenim. Yelken yaparım'),
      ('Öğretmenim\r\n\r\nYelken yaparım', 'Öğretmenim. Yelken yaparım'),
      ('Öğretmenim.\nYelken yaparım', 'Öğretmenim. Yelken yaparım'),
      ('Öğretmenim,\nYelken yaparım\n', 'Öğretmenim. Yelken yaparım'),
      ('Öğretmenim\u2028Yelken yaparım', 'Öğretmenim. Yelken yaparım'),
    ]) {
      test(sent, () async {
        final rig = AvatarRig();
        await rig.consented();
        await rig.suggest(raw);
        expect(rig.transport.requests.single.text, sent);
      });
    }

    for (final text in [
      'Öğretmenim\nAhmet',
      'Benim adım\nkurgu, kitap okurum.',
      'Soyadım:\nKurgu, kitap okurum.',
      'kitap okurum 0500\n000 00 01',
    ]) {
      test('satıra bölünmüş kişisel bilgi gönderilmez: $text', () async {
        final rig = AvatarRig();
        await rig.consented();
        final outcome = await rig.suggest(text);
        expect(rig.transport.calls, 0);
        expect(outcome.result.reason, AvatarSuggestReason.pii);
      });
    }
  });

  group('"öğretmenim" sonrası konu adları bozulmadan gider', () {
    for (final text in [
      'Öğretmenim Fatiha suresinden 10 soru',
      'Öğretmenim ali imran suresinden 10 soru',
      'öğretmenim bilal habeşi soruları',
    ]) {
      test(text, () {
        final outcome = PiiScrubber().scrub(text);
        expect(outcome, isA<ScrubClean>());
        expect((outcome as ScrubClean).text, text);
      });
    }

    test('öğretmenin adı yine silinir', () {
      final outcome = PiiScrubber().scrub('Öğretmenim Ahmet 10 soru hazırla');
      expect((outcome as ScrubClean).text, 'Öğretmenim 10 soru hazırla');
    });
  });

  group('eskiyen onay: sunucu iptali süre bütçesini aşmaz', () {
    Future<AvatarRig> withHeldGrant(Future<void> Function() onRevoke) async {
      final rig = AvatarRig();
      await rig.consented();
      await rig.suggest(_text);
      expect(rig.consent.hasGrant('p1-1'), isTrue);
      rig.transport.policyValue = avatarPolicy(disclosureVersion: 2);
      rig.transport.before = (call) async {
        if (call == 'revoke') await onRevoke();
      };
      return rig;
    }

    test('yanıt vermeyen iptal beklenmez; yerel geri çekme kesin', () async {
      final rig = await withHeldGrant(() => Completer<void>().future);
      final outcome = await rig
          .suggest(_text)
          .timeout(const Duration(seconds: 2));
      expect(outcome.result.reason, AvatarSuggestReason.disclosureOutdated);
      expect(await rig.store.read('p1-1'), isNull);
      expect(await rig.consent.record('p1-1'), isNull);
      expect(rig.consent.hasGrant('p1-1'), isFalse);
      expect(rig.transport.revokeCalls, 1);
    });

    test('hata veren iptal yutulur', () async {
      final rig = await withHeldGrant(() async => throw StateError('kapalı'));
      final outcome = await rig.suggest(_text);
      expect(outcome.result.reason, AvatarSuggestReason.disclosureOutdated);
      expect(await rig.store.read('p1-1'), isNull);
      expect(rig.transport.revokeCalls, 1);
    });

    test('sunucunun "bilgilendirme eskidi" yanıtında da beklenmez', () async {
      final rig = AvatarRig();
      await rig.consented();
      rig.transport.suggestValue = AvatarSuggestResponse(
        status: AvatarApiStatus.disclosureOutdated,
      );
      rig.transport.before = (call) async {
        if (call == 'revoke') await Completer<void>().future;
      };
      final outcome = await rig
          .suggest(_text)
          .timeout(const Duration(seconds: 2));
      expect(outcome.result.reason, AvatarSuggestReason.disclosureOutdated);
      expect(await rig.store.read('p1-1'), isNull);
    });
  });
}
