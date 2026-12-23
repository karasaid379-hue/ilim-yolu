import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'avatar_test_catalogs.dart';

AvatarSuggestion _ai(AvatarSpec spec) =>
    AvatarSuggestion(spec: spec, source: AvatarSuggestionSource.ai);

void _expectValidDistinct(
  AvatarCatalog catalog,
  List<AvatarSuggestion> suggestions,
) {
  expect(
    AvatarDistinctness.allPairsDistinct([
      for (final s in suggestions) s.spec.scored,
    ]),
    isTrue,
  );
  final validator = AvatarSpecValidator(catalog);
  for (final s in suggestions) {
    expect(validator.validateSpec(s.spec).isValid, isTrue);
  }
}

/// Test katalogları için `figure.v0`, v1 için erkek kişi türü.
ResolvedLocalAvatar _local(AvatarCatalog catalog) =>
    ResolvedLocalAvatar.defaults(
      catalog,
      figureId: catalog.contains('figure.v0') ? 'figure.v0' : 'figure.erkek',
    );

AvatarSpec _spec(AvatarCatalog catalog, AvatarDraft draft) =>
    AvatarDraftMerger(catalog).merge(draft, _local(catalog))!;

void main() {
  final catalog = AvatarCatalog.current;

  group('katalog v1 yeterliliği', () {
    test('karakter: puanlanan her alanda en az 3 değer', () {
      expect(
        catalog.draftIdsIn(AvatarSlot.outfit).length,
        greaterThanOrEqualTo(3),
      );
      expect(
        catalog.draftIdsIn(AvatarSlot.background).length,
        greaterThanOrEqualTo(3),
      );
      // Aksesuar KÜMESİ değerleri: boş küme + tekiller + geçerli ikililer.
      expect(allCharacterDrafts(catalog), isNotEmpty);
      final sets = {
        for (final d in allCharacterDrafts(catalog)) d.accessoryIds.join(','),
      };
      expect(sets.length, greaterThanOrEqualTo(3));
    });

    test('amblem: motif, desen, çerçeve en az 3 değer', () {
      expect(
        catalog.draftIdsIn(AvatarSlot.motif).length,
        greaterThanOrEqualTo(3),
      );
      expect(
        catalog.draftIdsIn(AvatarSlot.pattern).length,
        greaterThanOrEqualTo(3),
      );
      expect(
        catalog.draftIdsIn(AvatarSlot.frame).length,
        greaterThanOrEqualTo(3),
      );
    });

    for (final kind in AvatarKind.values) {
      test(
        '${kind.name}: birbirinden çift çift en az 2 farklı 3 avatar kurulabilir',
        () {
          // Her kişi türünde ayrı ayrı kurulabilmeli.
          for (final figure in catalog.partsIn(AvatarSlot.figure)) {
            final suggestions = LocalAvatarSuggester(catalog).neutral(
              kind,
              resolvedLocal: ResolvedLocalAvatar.defaults(
                catalog,
                figureId: figure.id,
              ),
            );
            expect(suggestions.length, 3, reason: figure.id);
            _expectValidDistinct(catalog, suggestions);
          }
        },
      );
    }

    for (final kind in AvatarKind.values) {
      test(
        '${kind.name}: rastgele tohumlu 1000 "1 veya 2 taslak" girdisi complete',
        () {
          final random = Random(20261221);
          final suggester = LocalAvatarSuggester(catalog);
          final local = _local(catalog);
          final drafts = kind == AvatarKind.character
              ? allCharacterDrafts(catalog)
              : allEmblemDrafts(catalog);
          const prefsPool = [
            AvatarPreferences(),
            AvatarPreferences(hobbies: [AvatarHobby.books]),
            AvatarPreferences(hobbies: [AvatarHobby.garden, AvatarHobby.music]),
            AvatarPreferences(
              colors: [AvatarColor.purple],
              style: AvatarStyle.formal,
            ),
          ];
          for (var i = 0; i < 1000; i++) {
            final count = 1 + random.nextInt(2);
            final accepted = [
              for (var k = 0; k < count; k++)
                _ai(_spec(catalog, drafts[random.nextInt(drafts.length)])),
            ];
            final prefs = prefsPool[random.nextInt(prefsPool.length)];
            final result = suggester.fillDistinct(accepted, kind, prefs, local);
            expect(
              result.status,
              AvatarSuggestStatus.complete,
              reason: 'tur $kind, tur sırası $i',
            );
            expect(result.suggestions.length, 3);
            _expectValidDistinct(catalog, result.suggestions);
            // Korunan YZ önerileri baştadır ve değişmemiştir.
            expect(result.suggestions.first, accepted.first);
          }
        },
      );
    }
  });

  group('deterministik, eksiksiz kombinasyon testi (3 değerli test kataloğu)', () {
    // Puanlanan her alanda TAM 3 değer: 3 kıyafet, 3 zemin, aksesuar kümesi
    // değeri 3 ({}, {a0}, {a1}; iki aksesuar aynı katman grubunda),
    // 3 motif, 3 desen, 3 çerçeve.
    final three = buildTestCatalog(
      outfits: 3,
      accessoryParts: 2,
      backgrounds: 3,
      motifs: 3,
      patterns: 3,
      frames: 3,
    );
    final local = _local(three);
    final suggester = LocalAvatarSuggester(three);

    test('katalog kurulumu doğru: her alanda tam 3 değer', () {
      expect(three.draftIdsIn(AvatarSlot.outfit).length, 3);
      expect(three.draftIdsIn(AvatarSlot.background).length, 3);
      expect(three.draftIdsIn(AvatarSlot.motif).length, 3);
      expect(three.draftIdsIn(AvatarSlot.pattern).length, 3);
      expect(three.draftIdsIn(AvatarSlot.frame).length, 3);
      final sets = {
        for (final d in allCharacterDrafts(three)) d.accessoryIds.join(','),
      };
      expect(sets.length, 3);
      expect(allCharacterDrafts(three).length, 27);
      expect(allEmblemDrafts(three).length, 27);
    });

    for (final kind in AvatarKind.values) {
      test('${kind.name}: bütün 1\'li taslaklar complete', () {
        final drafts = kind == AvatarKind.character
            ? allCharacterDrafts(three)
            : allEmblemDrafts(three);
        for (final a in drafts) {
          final result = suggester.fillDistinct(
            [_ai(_spec(three, a))],
            kind,
            const AvatarPreferences(),
            local,
          );
          expect(result.status, AvatarSuggestStatus.complete);
          expect(result.suggestions.length, 3);
          _expectValidDistinct(three, result.suggestions);
        }
      });

      test('${kind.name}: bütün 2\'li taslak kombinasyonları complete', () {
        final drafts = kind == AvatarKind.character
            ? allCharacterDrafts(three)
            : allEmblemDrafts(three);
        var combos = 0;
        for (final a in drafts) {
          for (final b in drafts) {
            final result = suggester.fillDistinct(
              [_ai(_spec(three, a)), _ai(_spec(three, b))],
              kind,
              const AvatarPreferences(hobbies: [AvatarHobby.books]),
              local,
            );
            expect(
              result.status,
              AvatarSuggestStatus.complete,
              reason:
                  '$kind ${AvatarCodec.encodeDraft(a)} ${AvatarCodec.encodeDraft(b)}',
            );
            expect(result.suggestions.length, 3);
            _expectValidDistinct(three, result.suggestions);
            combos++;
          }
        }
        expect(combos, 27 * 27);
      });
    }
  });

  group('2 değerli katalog', () {
    // Üç puanlanan alandan ikisi 2 değerli, biri tek değerli: birbirinden
    // 2 puan farklı en çok 2 avatar kurulabilir.
    final two = buildTestCatalog(
      outfits: 2,
      accessoryParts: 1,
      backgrounds: 1,
      motifs: 2,
      patterns: 2,
      frames: 1,
    );
    final local = _local(two);
    final suggester = LocalAvatarSuggester(two);

    for (final kind in AvatarKind.values) {
      test('${kind.name}: 1 YZ önerisi + yerel -> partial (en çok 2)', () {
        final drafts = kind == AvatarKind.character
            ? allCharacterDrafts(two)
            : allEmblemDrafts(two);
        for (final a in drafts) {
          final result = suggester.fillDistinct(
            [_ai(_spec(two, a))],
            kind,
            const AvatarPreferences(),
            local,
          );
          expect(result.status, AvatarSuggestStatus.partial);
          expect(result.suggestions.length, lessThanOrEqualTo(2));
          expect(result.suggestions.first, _ai(_spec(two, a)));
          _expectValidDistinct(two, result.suggestions);
        }
      });

      test('${kind.name}: YZ yok -> fallbackLocal ve en çok 2 öneri', () {
        final result = suggester.fillDistinct(
          const [],
          kind,
          const AvatarPreferences(),
          local,
          reason: AvatarSuggestReason.unavailable,
        );
        expect(result.status, AvatarSuggestStatus.fallbackLocal);
        expect(result.suggestions.length, 2);
        expect(result.reason, AvatarSuggestReason.unavailable);
      });
    }
  });
}
