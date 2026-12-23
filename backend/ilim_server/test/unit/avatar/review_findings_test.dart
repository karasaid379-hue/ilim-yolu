/// B6 kod incelemesi bulguları, sunucu tarafı. Sahte sağlayıcı; ağ yok.
library;

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/guard/server_pii_guard.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/avatar/consent/consent_store.dart';
import 'package:ilim_server/src/avatar/limits/counter_store.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/avatar_fixture.dart';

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
  group('çocuk işareti: sağlayıcı çağrısı yok', () {
    for (final text in _childTexts) {
      test('avatar: "$text"', () async {
        final stack = await AvatarStack.create();
        final response = await stack.suggest(text: '$text, kitap okurum.');
        expect(response.status, AvatarApiStatus.rejectedChildSignal);
        expect(stack.fake.calls, isEmpty);
      });
    }

    test('Rehber hattı: rejectedPii, sağlayıcı çağrısı yok', () async {
      final fake = FakeLlmProvider();
      final runtime = await buildTestRuntime(provider: fake);
      final catalog = await currentCatalogVersion();
      for (final text in _childTexts) {
        final outcome = await runtime.pipeline.parse(
          testRequest(
            catalogVersion: catalog,
            text: '$text, namazdan soru sor',
          ),
          testContext(),
        );
        expect(
          outcome.response.status,
          AssistantParseStatus.rejectedPii,
          reason: text,
        );
      }
      expect(fake.calls, isEmpty);
    });
  });

  group('köken ve cinsiyet beyanı reddedilir', () {
    for (final text in [
      'Kürt biriyim, kitap okumayı severim.',
      'Çingeneyim, kitap okumayı severim.',
      'Ben kadın bir aşçıyım.',
      'Bayan öğretmenim.',
    ]) {
      test(text, () async {
        final stack = await AvatarStack.create();
        final response = await stack.suggest(text: text);
        expect(response.status, AvatarApiStatus.rejectedSensitive);
        expect(stack.fake.calls, isEmpty);
      });
    }

    test('"Kendi atölyemi kurdum" kabul edilir', () async {
      final stack = await AvatarStack.create();
      final response = await stack.suggest(
        text: 'Kendi atölyemi kurdum, ahşap oymayı severim.',
      );
      expect(response.status, AvatarApiStatus.ok);
      expect(stack.fake.calls, hasLength(1));
    });
  });

  group('satır sonu', () {
    for (final text in [
      'Öğretmenim\nYelken yaparım',
      'Öğretmenim\r\n\r\nYelken yaparım',
      'Öğretmenim,\nYelken yaparım',
    ]) {
      test('kişisel bilgi sayılmaz; tek cümle yapısı korunur', () async {
        final stack = await AvatarStack.create();
        final response = await stack.suggest(text: text);
        expect(response.status, AvatarApiStatus.ok);
        expect(
          stack.fake.calls.single.userText,
          contains('\nÖğretmenim. Yelken yaparım\n'),
        );
      });
    }

    for (final text in [
      'Öğretmenim\nAhmet',
      'Benim adım\nkurgu, kitap okurum.',
      'kitap okurum 0500\n000 00 01',
    ]) {
      test('satıra bölünmüş kişisel bilgi reddedilir: $text', () async {
        final stack = await AvatarStack.create();
        final response = await stack.suggest(text: text);
        expect(response.status, AvatarApiStatus.rejectedPii);
        expect(stack.fake.calls, isEmpty);
      });
    }
  });

  test('"öğretmenim" sonrası konu adları kişisel bilgi değildir', () {
    const guard = ServerPiiGuard();
    for (final text in [
      'Öğretmenim Fatiha suresinden 10 soru',
      'Öğretmenim ali imran suresinden 10 soru',
      'öğretmenim bilal habeşi soruları',
    ]) {
      expect(guard.check(text), PiiVerdict.ok, reason: text);
    }
    expect(guard.check('Öğretmenim Ahmet 10 soru'), PiiVerdict.pii);
  });

  test(
    'gönderimden hemen önce iptal: çağrı yok, rezervasyonlar bırakılır',
    () async {
      final store = _RevokedAfterAdmission();
      final stack = await AvatarStack.create(
        consentStore: store,
        tier: LedgerTier.paid,
        assistantEnv: {'B5_DEV_SPEND_LIMIT_USD': '1'},
      );
      final response = await stack.suggest();
      expect(response.status, AvatarApiStatus.consentInvalid);
      expect(store.checks, 2);
      expect(stack.fake.calls, isEmpty);
      final today = stack.assistant!.pipeline.ledger.today;
      expect(today.providerCalls, 0);
      expect(today.openReservedNanoUsd, 0);
      expect(today.openReservedTokens, 0);
      expect(today.chargedNanoUsd, 0);
      expect(await stack.used(AvatarCounter.providerCalls), 0);
      expect(await stack.used(AvatarCounter.tokens), 0);
      expect(stack.components.concurrency.inFlight, 0);
    },
  );
}

/// İlk sorguda (kabul bölümü) geçerli, sonrakilerde iptal edilmiş.
final class _RevokedAfterAdmission implements ConsentStore {
  int checks = 0;

  @override
  bool get isShared => false;

  @override
  Future<bool> isRevoked(String grantId) async => ++checks > 1;

  @override
  Future<void> revoke(String grantId, {required DateTime expiresAt}) async {}
}
