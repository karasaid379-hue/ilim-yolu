/// Avatar oluşturucunun durumu ve kuralları (B6-C3).
///
/// Bu denetleyici **hiçbir şeyi kaydetmez**: seçimler yalnız bellektedir;
/// ekran sonucu çağırana döndürür, kayıt profil formunun Kaydet'iyle olur.
/// Kişi türü yalnız kullanıcının seçiminden gelir; profilden tahmin edilmez.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';

/// "Rastgele"nin rastgelelik kaynağı (testler tohumlar).
final avatarRandomProvider = Provider<Random>((ref) => Random());

/// Oluşturucunun açılış bilgisi. Her ekran açılışı kendi nesnesini kurar.
final class ComposerArgs {
  /// [start] formdaki son birleşik avatar (kayıttaki ya da bu ekranda
  /// kurulan); hiç yoksa `null`. [startSelected] o avatarın formda şu an
  /// seçili olup olmadığıdır.
  ComposerArgs({this.start, AvatarCatalog? catalog, this.startSelected = true})
    : catalog = catalog ?? AvatarCatalog.current;

  /// Düzenlenen avatar.
  final AvatarSpec? start;

  /// [start] formda seçili mi.
  final bool startSelected;

  /// Kullanılan katalog.
  final AvatarCatalog catalog;
}

/// Kullanıcıya bölüm içinde söylenen durum.
sealed class ComposerNotice {
  const ComposerNotice();
}

/// Kişi türü değişti.
final class FigureChangedNotice extends ComposerNotice {
  /// [slots] başlangıç hâline dönen bölümler.
  const FigureChangedNotice(this.figureId, this.slots);

  /// Yeni kişi türü.
  final String figureId;

  /// Değişen bölümler.
  final List<AvatarSlot> slots;
}

/// İkinci el aksesuarı istendi.
final class HandConflictNotice extends ComposerNotice {
  /// Elde [currentId] varken [nextId] seçildi.
  const HandConflictNotice(this.currentId, this.nextId);

  /// Eldeki aksesuar.
  final String currentId;

  /// İstenen aksesuar.
  final String nextId;
}

/// Üçüncü aksesuar istendi.
final class AccessoryLimitNotice extends ComposerNotice {
  /// Sınır notu. Sabit değildir: her deneme yeniden gösterilip duyurulur.
  AccessoryLimitNotice();
}

/// Tek adımlık "Geri al" için saklanan hâl.
typedef ComposerSnapshot = ({CharacterSpec? character, EmblemSpec emblem});

/// Oluşturucunun durumu.
final class ComposerState {
  /// Durum.
  const ComposerState({
    required this.kind,
    required this.character,
    required this.emblem,
    this.changingFigure = false,
    this.pickedFigure,
    this.undo,
    this.notice,
    this.panelOpen = false,
    this.preferences = const AvatarPreferences(),
    this.suggestions,
    this.applied = false,
    this.keptRetired = false,
    this.round = 0,
    this.suggestedFor,
  });

  /// Karakter mi amblem mi.
  final AvatarKind kind;

  /// Karakter; kişi henüz seçilmediyse `null`.
  final CharacterSpec? character;

  /// Amblem.
  final EmblemSpec emblem;

  /// "Kişiyi değiştir" ekranı açık.
  final bool changingFigure;

  /// Kişi ekranında işaretli (henüz onaylanmamış) tür.
  final String? pickedFigure;

  /// Son değişiklikten önceki hâl.
  final ComposerSnapshot? undo;

  /// Gösterilen durum.
  final ComposerNotice? notice;

  /// "Bana öner" açık.
  final bool panelOpen;

  /// Öneri tercihleri.
  final AvatarPreferences preferences;

  /// Öneriler; henüz istenmediyse `null`.
  final List<AvatarSuggestion>? suggestions;

  /// Bir öneri uygulandı (satır notu).
  final bool applied;

  /// Kaldırılmış parça notunda "Böyle kalsın" dendi.
  final bool keptRetired;

  /// [suggestions]'ın tur sayacı.
  final int round;

  /// [suggestions]'ın istendiği tercihler.
  final AvatarPreferences? suggestedFor;

  /// Kişi seçimi adımı gösteriliyor.
  bool get onFigureStep =>
      kind == AvatarKind.character && (character == null || changingFigure);

  /// Açık sekmenin avatarı.
  AvatarSpec? get active => kind == AvatarKind.character ? character : emblem;

  /// Kopya. [undo], [notice] ve [suggestions] için "boşalt" bayrakları vardır.
  ComposerState copyWith({
    AvatarKind? kind,
    CharacterSpec? character,
    EmblemSpec? emblem,
    bool? changingFigure,
    String? pickedFigure,
    ComposerSnapshot? undo,
    bool clearUndo = false,
    ComposerNotice? notice,
    bool clearNotice = false,
    bool? panelOpen,
    AvatarPreferences? preferences,
    List<AvatarSuggestion>? suggestions,
    bool clearSuggestions = false,
    bool? applied,
    bool? keptRetired,
    int? round,
    AvatarPreferences? suggestedFor,
  }) => ComposerState(
    kind: kind ?? this.kind,
    character: character ?? this.character,
    emblem: emblem ?? this.emblem,
    changingFigure: changingFigure ?? this.changingFigure,
    pickedFigure: pickedFigure ?? this.pickedFigure,
    undo: clearUndo ? null : undo ?? this.undo,
    notice: clearNotice ? null : notice ?? this.notice,
    panelOpen: panelOpen ?? this.panelOpen,
    preferences: preferences ?? this.preferences,
    suggestions: clearSuggestions ? null : suggestions ?? this.suggestions,
    applied: applied ?? this.applied,
    keptRetired: keptRetired ?? this.keptRetired,
    round: round ?? this.round,
    suggestedFor: suggestedFor ?? this.suggestedFor,
  );
}

/// Oluşturucu denetleyicisi.
final avatarComposerProvider = NotifierProvider.autoDispose
    .family<AvatarComposer, ComposerState, ComposerArgs>(AvatarComposer.new);

/// Avatar oluşturucunun kuralları.
class AvatarComposer extends Notifier<ComposerState> {
  /// Denetleyici.
  AvatarComposer(this.args);

  /// Açılış bilgisi.
  final ComposerArgs args;

  AvatarCatalog get _catalog => args.catalog;

  /// Açılışta gösterilen hâl: tanınmayan parçalar varsayılanla çözülür.
  /// Kişi türü tanınmıyorsa `null` (kişi adımı açılır; tür uydurulmaz).
  late final AvatarSpec? _initial = switch (args.start) {
    null => null,
    CharacterSpec(:final figureId)
        when _catalog.byId(figureId)?.slot != AvatarSlot.figure =>
      null,
    final spec => resolveSpecForDisplay(spec, catalog: _catalog),
  };

  CharacterSpec? get _startCharacter => switch (_initial) {
    final CharacterSpec spec => spec,
    _ => null,
  };

  EmblemSpec get _startEmblem => switch (_initial) {
    final EmblemSpec spec => spec,
    _ => avatarStarterEmblem(_catalog),
  };

  @override
  ComposerState build() => ComposerState(
    kind: args.start?.kind ?? AvatarKind.character,
    character: _startCharacter,
    emblem: _startEmblem,
  );

  /// Kaydedilmemiş değişiklik var mı (çıkış onayı).
  bool get isDirty =>
      state.character != _startCharacter || state.emblem != _startEmblem;

  /// "Bu avatarı kullan" sonucu. Açılıştakiyle aynıysa: o avatar formda
  /// seçiliyse `null` (forma dokunulmaz), değilse açılıştaki avatarın
  /// kendisi (yeniden seçilir). Değiştirilmişse kullanılan kataloğun sürümünü
  /// taşır. Kaldırılmış parçalar kullanıcı istemeden değiştirilmez.
  AvatarSpec? result() {
    final spec = state.active;
    if (spec == null) return null;
    if (spec == _initial) return args.startSelected ? null : args.start;
    return switch (spec) {
      CharacterSpec() => spec.copyWith(catalogVersion: _catalog.version),
      EmblemSpec() => spec.copyWith(catalogVersion: _catalog.version),
    };
  }

  /// Avatarda kaldırılmış parça var ve kullanıcı henüz karar vermedi.
  bool get showRetiredNote => !state.keptRetired && retiredSwaps().isNotEmpty;

  bool _isRetired(String id) => _catalog.byId(id)?.retired ?? false;

  /// Avatardaki kaldırılmış parçalar ve yerlerine önerilenler (`to` boşsa
  /// parça çıkarılır).
  List<({String from, String? to})> retiredSwaps() {
    final spec = state.active;
    if (spec == null) return const [];
    return [
      for (final e in spec.entries)
        if (e.slot != AvatarSlot.figure && _isRetired(e.id))
          (from: e.id, to: _replacement(spec, e.slot, e.id)),
    ];
  }

  /// Önce `replacementId` (kullanılabiliyorsa), yoksa yuvanın varsayılanı;
  /// aksesuarda varsayılan "yok"tur.
  String? _replacement(AvatarSpec spec, AvatarSlot slot, String id) {
    final figure = spec is CharacterSpec ? spec.figureId : null;
    final candidate = _catalog.byId(id)?.replacementId;
    final part = candidate == null ? null : _catalog.byId(candidate);
    if (part != null &&
        part.slot == slot &&
        !part.retired &&
        (figure == null || part.allowsFigure(figure)) &&
        avatarBlockingPart(_catalog, spec, part.id) == null &&
        !_sharesLayer(spec, id, part)) {
      return part.id;
    }
    if (slot == AvatarSlot.accessory) return null;
    return _catalog.defaultFor(slot, figureId: figure);
  }

  /// [part] aksesuarı, [leaving] dışındaki takılı bir aksesuarla aynı yerde mi.
  bool _sharesLayer(AvatarSpec spec, String leaving, AvatarPart part) =>
      spec is CharacterSpec &&
      part.slot == AvatarSlot.accessory &&
      spec.accessoryIds.any(
        (id) =>
            id != leaving && _catalog.byId(id)?.layerGroup == part.layerGroup,
      );

  /// Kaldırılmış parçaları önerilenlerle değiştirir.
  void replaceRetired() {
    var next = state.active;
    if (next == null) return;
    for (final (:from, :to) in retiredSwaps()) {
      final spec = next!;
      if (spec is CharacterSpec && spec.accessoryIds.contains(from)) {
        next = spec.copyWith(
          accessoryIds: [...spec.accessoryIds.where((id) => id != from), ?to],
        );
      } else if (to != null) {
        final slot = _catalog.byId(from)!.slot;
        next = withPart(spec, slot, to) ?? spec;
      }
    }
    _apply(next!);
  }

  /// Kaldırılmış parça notunu kapatır.
  void keepRetired() => state = state.copyWith(keptRetired: true);

  void _apply(AvatarSpec next, {ComposerNotice? notice, bool applied = false}) {
    if (next == state.active) {
      state = state.copyWith(clearNotice: true, applied: applied);
      return;
    }
    final snapshot = (character: state.character, emblem: state.emblem);
    state = state.copyWith(
      character: next is CharacterSpec ? next : null,
      emblem: next is EmblemSpec ? next : null,
      undo: snapshot,
      notice: notice,
      clearNotice: notice == null,
      applied: applied,
    );
  }

  /// Karakter / Amblem sekmesi.
  void setKind(AvatarKind kind) {
    if (kind == state.kind) return;
    state = state.copyWith(
      kind: kind,
      changingFigure: false,
      clearNotice: true,
      clearSuggestions: true,
      clearUndo: true,
      applied: false,
    );
  }

  /// Kişi ekranında bir kartı işaretler (henüz uygulanmaz).
  void pickFigure(String figureId) =>
      state = state.copyWith(pickedFigure: figureId);

  /// "Kişiyi değiştir".
  void openFigureStep() => state = state.copyWith(
    changingFigure: true,
    pickedFigure: state.character?.figureId,
    clearNotice: true,
  );

  /// Kişiyi değiştirmekten vazgeçer.
  void cancelFigureStep() => state = state.copyWith(
    changingFigure: false,
    pickedFigure: state.character?.figureId,
  );

  /// "Devam et": ilk seçimde başlangıç avatarını kurar; sonradan
  /// değiştirmede uymayan parçalar yeni türün varsayılanına döner.
  void confirmFigure() {
    final figure = state.pickedFigure;
    if (figure == null) return;
    final current = state.character;
    if (current == null) {
      // Kayıtta tanınmayan bir tür varsa öteki parçalar korunur.
      final character = switch (args.start) {
        final CharacterSpec start => resolveSpecForDisplay(
          start.copyWith(figureId: figure),
          catalog: _catalog,
        ) as CharacterSpec,
        _ => avatarStarterCharacter(figure),
      };
      state = state.copyWith(
        character: character,
        changingFigure: false,
        clearUndo: true,
      );
      return;
    }
    if (figure == current.figureId) {
      state = state.copyWith(changingFigure: false);
      return;
    }
    final next = withFigure(current, figure, catalog: _catalog);
    state = state.copyWith(
      character: next,
      changingFigure: false,
      undo: (character: current, emblem: state.emblem),
      notice: FigureChangedNotice(figure, [
        if (next.hairId != current.hairId) AvatarSlot.hair,
        if (next.headwearId != current.headwearId) AvatarSlot.headwear,
        if (next.facialHairId != current.facialHairId) AvatarSlot.facialHair,
        if (next.faceId != current.faceId) AvatarSlot.face,
        if (next.hairColorId != current.hairColorId) AvatarSlot.hairColor,
        if (next.skinToneId != current.skinToneId) AvatarSlot.skinTone,
      ]),
      clearSuggestions: true,
      applied: false,
    );
  }

  /// Tek seçimli bir bölümde seçim (aksesuar için [toggleAccessory]).
  void choose(AvatarSlot slot, String id) {
    final spec = state.active;
    if (spec == null || avatarBlockingPart(_catalog, spec, id) != null) return;
    final next = withPart(spec, slot, id);
    if (next != null) _apply(next);
  }

  /// Aksesuarı takar ya da çıkarır; kurallar bozulacaksa nedeni bildirir.
  void toggleAccessory(String id) {
    final spec = state.character;
    if (spec == null) return;
    final chosen = spec.accessoryIds;
    if (chosen.contains(id)) {
      _apply(spec.copyWith(accessoryIds: chosen.where((a) => a != id)));
      return;
    }
    if (avatarBlockingPart(_catalog, spec, id) != null) return;
    final group = _catalog.byId(id)?.layerGroup;
    final same = chosen
        .where((a) => _catalog.byId(a)?.layerGroup == group)
        .firstOrNull;
    if (same != null) {
      if (group == _handGroup) {
        state = state.copyWith(notice: HandConflictNotice(same, id));
        return;
      }
      // Aynı yerdeki (ör. gözlük) parça sessizce yenisiyle değişir.
      _apply(
        spec.copyWith(accessoryIds: [...chosen.where((a) => a != same), id]),
      );
      return;
    }
    if (chosen.length >= _maxAccessories) {
      state = state.copyWith(notice: AccessoryLimitNotice());
      return;
    }
    _apply(spec.copyWith(accessoryIds: [...chosen, id]));
  }

  static const String _handGroup = 'accessory.hand';
  static const int _maxAccessories = 2;

  /// El aksesuarı uyarısının yanıtı.
  void resolveHandConflict({required bool replace}) {
    final notice = state.notice;
    final spec = state.character;
    if (notice is! HandConflictNotice || spec == null) return;
    if (!replace) {
      state = state.copyWith(clearNotice: true);
      return;
    }
    _apply(
      spec.copyWith(
        accessoryIds: [
          ...spec.accessoryIds.where((a) => a != notice.currentId),
          notice.nextId,
        ],
      ),
    );
  }

  /// Rastgele avatar (kişi türü değişmez).
  void random() {
    final random = ref.read(avatarRandomProvider);
    final spec = state.active;
    switch (spec) {
      case CharacterSpec():
        _apply(
          randomCharacterSpec(
            random,
            figureId: spec.figureId,
            catalog: _catalog,
          ),
        );
      case EmblemSpec():
        _apply(randomEmblemSpec(random, catalog: _catalog));
      case null:
        break;
    }
  }

  /// Son değişikliği geri alır (tek adım).
  void undo() {
    final snapshot = state.undo;
    if (snapshot == null) return;
    state = ComposerState(
      kind: state.kind,
      character: snapshot.character,
      emblem: snapshot.emblem,
      pickedFigure: snapshot.character?.figureId,
      panelOpen: state.panelOpen,
      preferences: state.preferences,
      suggestions: state.suggestions,
      keptRetired: state.keptRetired,
      round: state.round,
      suggestedFor: state.suggestedFor,
    );
  }

  /// "Bana öner" panelini açar ya da kapatır.
  void togglePanel() => state = state.copyWith(panelOpen: !state.panelOpen);

  /// Uğraş tercihi.
  void toggleHobby(AvatarHobby hobby) => _preferences(
    AvatarPreferences(
      hobbies: _toggled(state.preferences.hobbies, hobby),
      colors: state.preferences.colors,
      style: state.preferences.style,
    ),
  );

  /// Renk tercihi.
  void toggleColor(AvatarColor color) => _preferences(
    AvatarPreferences(
      hobbies: state.preferences.hobbies,
      colors: _toggled(state.preferences.colors, color),
      style: state.preferences.style,
    ),
  );

  /// Tarz tercihi (tek seçim).
  void toggleStyle(AvatarStyle style) => _preferences(
    AvatarPreferences(
      hobbies: state.preferences.hobbies,
      colors: state.preferences.colors,
      style: state.preferences.style == style ? null : style,
    ),
  );

  static List<T> _toggled<T>(List<T> list, T value) => list.contains(value)
      ? [
          for (final v in list)
            if (v != value) v,
        ]
      : [...list, value];

  void _preferences(AvatarPreferences value) =>
      state = state.copyWith(preferences: value);

  /// Cihazda, kural tabanlı en çok 3 öneri. Tercihler değişmeden yeniden
  /// istenirse sıradaki farklı üçlü gelir. Öneri sayısını döndürür.
  int suggest() {
    final character = state.character;
    final local = character == null
        ? null
        : ResolvedLocalAvatar.resolve(catalog: _catalog, existing: character);
    final again =
        state.suggestions != null &&
        identical(state.suggestedFor, state.preferences);
    final round = again ? state.round + 1 : 0;
    state = state.copyWith(
      suggestions: LocalAvatarSuggester(_catalog)
          .fromPreferences(state.kind, state.preferences, local, round: round),
      round: round,
      suggestedFor: state.preferences,
      applied: false,
    );
    return state.suggestions!.length;
  }

  /// [suggestion]'ın **şimdiki** avatara uygulanmış hâli: yalnız kıyafet,
  /// aksesuar, renk ve zemin (amblemde motif, desen, çerçeve, renk). Ten,
  /// saç, başlık, sakal ve yüz hiçbir zaman değişmez.
  AvatarSpec merged(AvatarSpec suggestion) {
    switch (suggestion) {
      case CharacterSpec():
        final current = state.character;
        if (current == null) return suggestion;
        final bare = current.copyWith(accessoryIds: const []);
        return bare.copyWith(
          outfitId: suggestion.outfitId,
          paletteId: suggestion.paletteId,
          backgroundId: suggestion.backgroundId,
          accessoryIds: suggestion.accessoryIds.where(
            (id) => avatarBlockingPart(_catalog, bare, id) == null,
          ),
        );
      case EmblemSpec():
        return suggestion;
    }
  }

  /// Öneriyi uygular.
  void applySuggestion(AvatarSuggestion suggestion) =>
      _apply(merged(suggestion.spec), applied: true);
}

/// [spec]'in [slot] yuvasını [id] yapar; yuva o türde yoksa `null`.
/// Aksesuar yuvasında liste yalnız [id] olur (karo önizlemesi).
AvatarSpec? withPart(AvatarSpec spec, AvatarSlot slot, String id) {
  switch (spec) {
    case CharacterSpec():
      return switch (slot) {
        AvatarSlot.skinTone => spec.copyWith(skinToneId: id),
        AvatarSlot.face => spec.copyWith(faceId: id),
        AvatarSlot.hair => spec.copyWith(hairId: id),
        AvatarSlot.hairColor => spec.copyWith(hairColorId: id),
        AvatarSlot.headwear => spec.copyWith(headwearId: id),
        AvatarSlot.facialHair => spec.copyWith(facialHairId: id),
        AvatarSlot.outfit => spec.copyWith(outfitId: id),
        AvatarSlot.accessory => spec.copyWith(accessoryIds: [id]),
        AvatarSlot.palette => spec.copyWith(paletteId: id),
        AvatarSlot.background => spec.copyWith(backgroundId: id),
        _ => null,
      };
    case EmblemSpec():
      return switch (slot) {
        AvatarSlot.motif => spec.copyWith(motifId: id),
        AvatarSlot.pattern => spec.copyWith(patternId: id),
        AvatarSlot.frame => spec.copyWith(frameId: id),
        AvatarSlot.palette => spec.copyWith(paletteId: id),
        _ => null,
      };
  }
}
