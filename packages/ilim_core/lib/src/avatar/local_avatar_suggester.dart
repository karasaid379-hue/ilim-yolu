/// Yerel (kural tabanlı) avatar önerisi ve kurucu doldurma (B6-A6; plan §5.4).
///
/// - [LocalAvatarSuggester.neutral]: tercih yok; nötr adaylar.
/// - [LocalAvatarSuggester.fromPreferences]: yapılandırılmış seçicilerden
///   ([AvatarPreferences]) kural tabanlı öneri. **İmzada `String` yoktur**
///   (serbest metin bu yola girmez; testle kilitlenir).
/// - [LocalAvatarSuggester.fillDistinct]: kabul edilmiş (ör. YZ) önerileri
///   tamamlar: her çift en az iki puanlanan alanda farklı olur
///   ([AvatarDistinctness]).
///
/// Öneri **hiçbir zaman uydurulmaz**: farklı aday yoksa az öneri döner.
///
/// Çeşitlilik: önce kıyafeti (amblemde motifi) üçlüdekilerden farklı adaylar
/// denenir, bulunmazsa katı olmayan sıraya dönülür. Her sıradaki öneri
/// uğraş listesini bir kaydırır; böylece uğraşlar önerilere dağılır. `round`
/// tur sayacıdır: aynı tercihlerle sıradaki farklı üçlüyü belirlenimci olarak
/// verir, adaylar tükenince başa döner.
///
/// Karakter önerisi kişi türü seçilmeden üretilmez: `resolvedLocal` `null` ise
/// karakter için liste boştur ([LocalAvatarSuggester.fillDistinct]
/// `figureRequired` nedeniyle reddeder). Amblem kişi türü istemez.
///
/// Aday havuzu, kataloğun YZ taslağına açık parçalarının (kaldırılmamış,
/// cihazda kalmayan) tamamı üzerinde, tercihleri öne alan sabit bir sırayla
/// gezilir. Gezinti eksiksizdir: puanlanan her alanında en az 3 değer bulunan
/// bir katalogda, birbirinden en az 2 puan farklı 1 ya da 2 öneri her zaman
/// üçüncüye tamamlanabilir (her alanda üçüncü bir değer seçilebildiği için);
/// bu, deterministik kombinasyon testiyle de denetlenir.
library;

import '../user/theme.dart' show AvatarKind;
import 'avatar_catalog.dart';
import 'avatar_codec.dart' show kAvatarMaxAccessories;
import 'avatar_local_fields.dart';
import 'avatar_merger.dart';
import 'avatar_preferences.dart';
import 'avatar_spec.dart';
import 'avatar_suggestion.dart';
import 'avatar_validator.dart';

/// Yerel öneri üretici.
final class LocalAvatarSuggester {
  /// [catalog] kataloğuyla çalışan üretici.
  const LocalAvatarSuggester(this.catalog);

  /// Aday havuzunun dayandığı katalog.
  final AvatarCatalog catalog;

  /// Nötr yerel adaylar (tercih yok). Karakter için [resolvedLocal] gerekir.
  List<AvatarSuggestion> neutral(
    AvatarKind kind, {
    ResolvedLocalAvatar? resolvedLocal,
  }) => fromPreferences(kind, const AvatarPreferences(), resolvedLocal);

  /// Tercihlerden kural tabanlı en çok 3 farklı öneri. [resolvedLocal]
  /// cihazda kalan alanlardır; tercihten gelen parçalar bunlarla
  /// uyumsuzsa aday atlanır. [round] kaçıncı üçlünün istendiğidir.
  List<AvatarSuggestion> fromPreferences(
    AvatarKind kind,
    AvatarPreferences preferences,
    ResolvedLocalAvatar? resolvedLocal, {
    int round = 0,
  }) {
    final shown = <AvatarSuggestion>[];
    var result = const <AvatarSuggestion>[];
    for (var i = 0; i <= round; i++) {
      result = _collect(
        kind: kind,
        preferences: preferences,
        local: resolvedLocal,
        taken: const [],
        shown: shown,
      );
      // Tükendi: baştan başlanır.
      if (shown.isNotEmpty &&
          result.length < AvatarDistinctness.kSuggestionCount) {
        shown.clear();
        result = _collect(
          kind: kind,
          preferences: preferences,
          local: resolvedLocal,
          taken: const [],
        );
      }
      shown.addAll(result);
    }
    return result;
  }

  /// [accepted] önerilerinden birbirinden yeterince farklı olanları korur ve
  /// eksikleri tercihlerden ve nötr adaylardan tamamlar.
  ///
  /// Durum: kabul edilen en az bir `ai` önerisi varsa 3 öneri `complete`,
  /// daha azı `partial`; hiç `ai` önerisi yoksa `fallbackLocal` ([reason]
  /// ile); hiçbir öneri kurulamazsa `rejected`. Karakterde kişi türü
  /// seçilmemişse ([resolvedLocal] `null`) sonuç `rejected` +
  /// [AvatarSuggestReason.figureRequired] olur.
  AvatarSuggestionResult fillDistinct(
    List<AvatarSuggestion> accepted,
    AvatarKind kind,
    AvatarPreferences preferences,
    ResolvedLocalAvatar? resolvedLocal, {
    AvatarSuggestReason? reason,
  }) {
    if (kind == AvatarKind.character && resolvedLocal == null) {
      return const AvatarSuggestionResult.rejected(
        AvatarSuggestReason.figureRequired,
      );
    }
    final kept = <AvatarSuggestion>[];
    for (final item in accepted) {
      if (kept.length == AvatarDistinctness.kSuggestionCount) break;
      if (item.spec.kind != kind) continue;
      if (AvatarDistinctness.isDistinctFromAll(item.spec.scored, [
        for (final k in kept) k.spec.scored,
      ])) {
        kept.add(item);
      }
    }
    final added = _collect(
      kind: kind,
      preferences: preferences,
      local: resolvedLocal,
      taken: kept,
    );
    final all = [...kept, ...added];
    if (all.isEmpty) {
      return AvatarSuggestionResult.rejected(
        reason ?? AvatarSuggestReason.unavailable,
      );
    }
    final aiCount = kept
        .where((s) => s.source == AvatarSuggestionSource.ai)
        .length;
    final AvatarSuggestStatus status;
    if (aiCount == 0) {
      status = AvatarSuggestStatus.fallbackLocal;
    } else if (all.length == AvatarDistinctness.kSuggestionCount) {
      status = AvatarSuggestStatus.complete;
    } else {
      status = AvatarSuggestStatus.partial;
    }
    return AvatarSuggestionResult(
      status: status,
      suggestions: List.unmodifiable(all),
      reason: aiCount == 0 ? reason : null,
    );
  }

  // -------------------------------------------------------------------------

  /// [taken] ile birlikte en çok 3 olacak kadar yeni öneri. [shown] önceki
  /// turlarda gösterilenlerdir; yeni öneriler onlardan da yeterince farklıdır.
  List<AvatarSuggestion> _collect({
    required AvatarKind kind,
    required AvatarPreferences preferences,
    required ResolvedLocalAvatar? local,
    required List<AvatarSuggestion> taken,
    List<AvatarSuggestion> shown = const [],
  }) {
    if (kind == AvatarKind.character && local == null) return const [];
    final merger = AvatarDraftMerger(catalog);
    final result = <AvatarSuggestion>[];
    final scored = [
      for (final t in shown) t.spec.scored,
      for (final t in taken) t.spec.scored,
    ];
    final primaries = {for (final t in taken) _primary(t.spec)};
    final palettes = _palettes(preferences);
    final wanted = AvatarDistinctness.kSuggestionCount - taken.length;
    if (wanted <= 0) return result;

    final hobbies = preferences.hobbies;
    final pools = <int, Iterable<_Candidate>>{};
    Iterable<_Candidate> candidatesFor(int index) {
      final offset = hobbies.isEmpty ? 0 : index % hobbies.length;
      return pools.putIfAbsent(offset, () {
        final rotated = AvatarPreferences(
          hobbies: [...hobbies.skip(offset), ...hobbies.take(offset)],
          colors: preferences.colors,
          style: preferences.style,
        );
        return kind == AvatarKind.character
            ? _characterCandidates(
                rotated,
                // Cihazdaki parçayla uyumsuz aksesuar aday bile olmaz.
                (id) => !merger.conflictsWithLocal(id, local!),
              )
            : _emblemCandidates(rotated);
      });
    }

    AvatarSuggestion? next(int index, {required bool freshPrimary}) {
      for (final candidate in candidatesFor(index)) {
        if (freshPrimary && primaries.contains(candidate.primary)) continue;
        if (!AvatarDistinctness.isDistinctFromAll(
          candidate.scoredFields,
          scored,
        )) {
          continue;
        }
        final palette = palettes.paletteFor(index);
        final spec = merger.merge(candidate.build(palette.id), local);
        if (spec == null) continue;
        final derived =
            !preferences.isEmpty &&
            (candidate.preferenceDerived || palette.preferred);
        return AvatarSuggestion(
          spec: spec,
          source: derived
              ? AvatarSuggestionSource.ruleBased
              : AvatarSuggestionSource.localDefault,
        );
      }
      return null;
    }

    while (result.length < wanted) {
      final index = taken.length + result.length;
      final found =
          next(index, freshPrimary: true) ?? next(index, freshPrimary: false);
      if (found == null) break;
      result.add(found);
      scored.add(found.spec.scored);
      primaries.add(_primary(found.spec));
    }
    return result;
  }

  /// Önerileri birbirinden ilk bakışta ayıran parça.
  String _primary(AvatarSpec spec) => switch (spec) {
    CharacterSpec(:final outfitId) => outfitId,
    EmblemSpec(:final motifId) => motifId,
  };

  // --- Adaylar -------------------------------------------------------------

  Iterable<_Candidate> _characterCandidates(
    AvatarPreferences preferences,
    bool Function(String accessoryId) wearable,
  ) sync* {
    final outfits = _ordered(AvatarSlot.outfit, _preferredOutfits(preferences));
    final backgrounds = _ordered(
      AvatarSlot.background,
      _preferredBackgrounds(preferences),
    );
    final preferredAccessories = [
      for (final id in _preferredAccessories(preferences))
        if (wearable(id)) id,
    ];
    final accessorySets = _accessorySets(preferredAccessories, wearable);
    final preferredOutfits = _preferredOutfits(preferences).toSet();
    final preferredBackgrounds = _preferredBackgrounds(preferences).toSet();
    final preferredAccessoryIds = preferredAccessories.toSet();
    for (final outfit in outfits) {
      for (final set in accessorySets) {
        for (final background in backgrounds) {
          yield _Candidate(
            primary: outfit,
            scoredFields: AvatarScoredFields.character(
              outfit: outfit,
              accessories: set,
              background: background,
            ),
            preferenceDerived:
                preferredOutfits.contains(outfit) ||
                preferredBackgrounds.contains(background) ||
                set.any(preferredAccessoryIds.contains),
            build: (palette) => CharacterDraft(
              outfitId: outfit,
              accessoryIds: set,
              backgroundId: background,
              paletteId: palette,
            ),
          );
        }
      }
    }
  }

  Iterable<_Candidate> _emblemCandidates(AvatarPreferences preferences) sync* {
    final preferredMotifs = _preferredMotifs(preferences);
    final motifs = _ordered(AvatarSlot.motif, preferredMotifs);
    final patterns = _ordered(AvatarSlot.pattern, const []);
    final frames = _ordered(AvatarSlot.frame, const []);
    final preferred = preferredMotifs.toSet();
    for (final motif in motifs) {
      for (final pattern in patterns) {
        for (final frame in frames) {
          yield _Candidate(
            primary: motif,
            scoredFields: AvatarScoredFields.emblem(
              motif: motif,
              pattern: pattern,
              frame: frame,
            ),
            preferenceDerived: preferred.contains(motif),
            build: (palette) => EmblemDraft(
              motifId: motif,
              patternId: pattern,
              frameId: frame,
              paletteId: palette,
            ),
          );
        }
      }
    }
  }

  /// [slot] kimlikleri: önce [preferred] (katalogda ve sunulanlardaysa),
  /// sonra varsayılan, sonra katalog sırası. Yinelenen yok.
  List<String> _ordered(AvatarSlot slot, List<String> preferred) {
    final available = catalog.draftIdsIn(slot);
    final result = <String>[];
    void add(String id) {
      if (available.contains(id) && !result.contains(id)) result.add(id);
    }

    for (final id in [...preferred, catalog.defaultFor(slot), ...available]) {
      add(id);
    }
    return result;
  }

  /// Aksesuar kümeleri: tercih kombinasyonu, tercih tekilleri, boş küme, öteki
  /// tekiller, geçerli ikililer (aynı katman grubundan iki parça olmaz).
  List<List<String>> _accessorySets(
    List<String> preferred,
    bool Function(String accessoryId) wearable,
  ) {
    final available = [
      for (final part in catalog.offeredIn(AvatarSlot.accessory))
        if (!part.deviceOnly && wearable(part.id)) part,
    ];
    String? groupOf(String id) {
      for (final part in available) {
        if (part.id == id) return part.layerGroup;
      }
      return null;
    }

    final usable = [
      for (final id in preferred)
        if (groupOf(id) != null) id,
    ];
    final sets = <List<String>>[];
    final seen = <String>{};
    void add(List<String> ids) {
      final sorted = ([...ids]..sort());
      if (seen.add(sorted.join(','))) sets.add(sorted);
    }

    if (usable.isNotEmpty) {
      final combo = [usable.first];
      for (final id in usable.skip(1)) {
        if (combo.length < kAvatarMaxAccessories &&
            combo.every((c) => groupOf(c) != groupOf(id))) {
          combo.add(id);
        }
      }
      add(combo);
      for (final id in usable) {
        add([id]);
      }
    }
    add(const []);
    for (final part in available) {
      add([part.id]);
    }
    for (var i = 0; i < available.length; i++) {
      for (var j = i + 1; j < available.length; j++) {
        if (available[i].layerGroup != available[j].layerGroup) {
          add([available[i].id, available[j].id]);
        }
      }
    }
    return sets;
  }

  _PalettePlan _palettes(AvatarPreferences preferences) {
    final available = catalog.draftIdsIn(AvatarSlot.palette);
    final preferred = [
      for (final color in preferences.colors)
        if (available.contains(_colorPalette[color])) _colorPalette[color]!,
    ];
    return _PalettePlan(
      preferred: preferred.toSet().toList(),
      fallback: catalog.defaultFor(AvatarSlot.palette),
    );
  }

  List<String> _preferredOutfits(AvatarPreferences preferences) => [
    if (preferences.style != null) ..._styleOutfits[preferences.style]!,
    for (final hobby in preferences.hobbies) ..._hobbyOutfits[hobby]!,
  ];

  List<String> _preferredBackgrounds(AvatarPreferences preferences) => [
    for (final hobby in preferences.hobbies) ..._hobbyBackgrounds[hobby]!,
  ];

  List<String> _preferredAccessories(AvatarPreferences preferences) => [
    for (final hobby in preferences.hobbies) ..._hobbyAccessories[hobby]!,
  ];

  List<String> _preferredMotifs(AvatarPreferences preferences) => [
    for (final hobby in preferences.hobbies) ..._hobbyMotifs[hobby]!,
  ];
}

final class _Candidate {
  const _Candidate({
    required this.primary,
    required this.scoredFields,
    required this.preferenceDerived,
    required this.build,
  });

  final String primary;
  final AvatarScoredFields scoredFields;
  final bool preferenceDerived;
  final AvatarDraft Function(String paletteId) build;
}

final class _PalettePlan {
  const _PalettePlan({required this.preferred, required this.fallback});

  final List<String> preferred;
  final String fallback;

  /// [index]. öneri için palet: tercih edilen renkler sırayla döner.
  ({String id, bool preferred}) paletteFor(int index) {
    if (preferred.isEmpty) return (id: fallback, preferred: false);
    return (id: preferred[index % preferred.length], preferred: true);
  }
}

const Map<AvatarColor, String> _colorPalette = {
  AvatarColor.turquoise: 'pal.turkuaz',
  AvatarColor.navy: 'pal.lacivert',
  AvatarColor.green: 'pal.yesil',
  AvatarColor.burgundy: 'pal.bordo',
  AvatarColor.purple: 'pal.mor',
  AvatarColor.orange: 'pal.turuncu',
  AvatarColor.yellow: 'pal.sari',
  AvatarColor.gray: 'pal.gri',
};

const Map<AvatarStyle, List<String>> _styleOutfits = {
  AvatarStyle.casual: ['outfit.tisort', 'outfit.kapusonlu'],
  AvatarStyle.formal: ['outfit.gomlek', 'outfit.ceket', 'outfit.takim'],
  AvatarStyle.sporty: ['outfit.spor', 'outfit.kapusonlu'],
  AvatarStyle.cozy: ['outfit.kazak', 'outfit.yelek'],
  AvatarStyle.workwear: ['outfit.onluk', 'outfit.tulum'],
};

const Map<AvatarHobby, List<String>> _hobbyOutfits = {
  AvatarHobby.books: ['outfit.kazak'],
  AvatarHobby.garden: ['outfit.onluk'],
  AvatarHobby.sports: ['outfit.spor'],
  AvatarHobby.music: ['outfit.ceket'],
  AvatarHobby.technology: ['outfit.kapusonlu'],
  AvatarHobby.art: ['outfit.gomlek'],
  AvatarHobby.cooking: ['outfit.onluk'],
  AvatarHobby.craft: ['outfit.tulum'],
  AvatarHobby.nature: ['outfit.yelek'],
  AvatarHobby.animals: ['outfit.tisort'],
};

const Map<AvatarHobby, List<String>> _hobbyBackgrounds = {
  AvatarHobby.books: ['bg.kutuphane'],
  AvatarHobby.garden: ['bg.bahce'],
  AvatarHobby.sports: ['bg.gokyuzu'],
  AvatarHobby.music: ['bg.gece'],
  AvatarHobby.technology: ['bg.gece'],
  AvatarHobby.art: ['bg.atolye'],
  AvatarHobby.cooking: ['bg.duz'],
  AvatarHobby.craft: ['bg.atolye'],
  AvatarHobby.nature: ['bg.dag', 'bg.deniz'],
  AvatarHobby.animals: ['bg.bahce'],
};

const Map<AvatarHobby, List<String>> _hobbyAccessories = {
  AvatarHobby.books: ['acc.kitap'],
  AvatarHobby.garden: ['acc.fidan'],
  AvatarHobby.sports: ['acc.top'],
  AvatarHobby.music: ['acc.kulaklik'],
  AvatarHobby.technology: ['acc.bilgisayar'],
  AvatarHobby.art: ['acc.firca'],
  AvatarHobby.cooking: ['acc.mutfak'],
  AvatarHobby.craft: ['acc.alet'],
  AvatarHobby.nature: ['acc.kamera'],
  AvatarHobby.animals: ['acc.atki'],
};

const Map<AvatarHobby, List<String>> _hobbyMotifs = {
  AvatarHobby.books: ['motif.kitap'],
  AvatarHobby.garden: ['motif.lale', 'motif.yaprak'],
  AvatarHobby.sports: <String>[],
  AvatarHobby.music: ['motif.dalga'],
  AvatarHobby.technology: <String>[],
  AvatarHobby.art: ['motif.kelebek', 'motif.lale'],
  AvatarHobby.cooking: <String>[],
  AvatarHobby.craft: <String>[],
  AvatarHobby.nature: ['motif.agac', 'motif.yaprak'],
  AvatarHobby.animals: ['motif.kedi', 'motif.kus', 'motif.kelebek'],
};
