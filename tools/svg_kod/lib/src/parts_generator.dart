import 'dart:convert';

import 'package:vector_graphics_compiler/vector_graphics_compiler.dart' as vg;

import 'generator.dart';
import 'svg_security.dart';

/// Avatar parçası ve katalog üreticisi (`--mode parts`, B6-V1).
///
/// Tek kaynak `design/assets/avatar-parts/parcalar.json` dosyasıdır; çizimler
/// `<yuva>/<çizim kimliği>.svg` dosyalarındadır (viewBox 280). Üretilenler:
/// - `ilim_ui` için çizim kodu (`PartArt`) ve `index.g.dart`;
/// - `ilim_core` için `catalog_v1.g.dart` (kimlikler, yuvalar, uyum kuralları).

/// Parça SVG'lerinin zorunlu `viewBox` boyutu.
const int kPartViewBox = 280;

/// Ayrılmış yer tutucu renkler (`#FF00F1` …) ve bağlandıkları renk yuvaları.
///
/// Üretilen kod bunları `colors.of(AvatarColorSlot.x)` çağrısına çevirir.
/// `#FF00F0`–`#FF00FF` aralığındaki tanımsız her renk üretimi durdurur.
const Map<int, String> kAvatarColorPlaceholders = {
  0xFF00F1: 'skin',
  0xFF00F2: 'primary',
  0xFF00F3: 'secondary',
  0xFF00F4: 'accent',
  0xFF00F5: 'hair',
  0xFF00F6: 'detail',
  0xFF00F7: 'backdrop',
  0xFF00F8: 'backdropAlt',
  0xFF00F9: 'eyeWhite',
};

/// Katman adı → zIndex (plan §6). Başlık arka ve ön iki katmandır.
/// `emblem.*` katmanları yalnız amblem içindir.
const Map<String, int> kPartLayerZ = {
  'background': 0,
  'headwear.back': 10,
  'hair.back': 20,
  'outfit.back': 25,
  'body': 30,
  'outfit': 40,
  'accessory.neck': 45,
  'head': 50,
  'face': 60,
  'facialHair': 70,
  'accessory.face': 75,
  'hair.front': 80,
  'headwear.front': 90,
  'accessory.head': 95,
  'accessory.hand': 100,
  'emblem.frame': 0,
  'emblem.pattern': 10,
  'emblem.motif': 20,
};

/// Bağlantı noktaları: JSON adı → Dart `PartAnchor` değeri.
const Map<String, String> kPartAnchors = {
  'head_top': 'headTop',
  'face_center': 'faceCenter',
  'neck': 'neck',
  'hand_front': 'handFront',
  'body': 'body',
  'canvas': 'canvas',
};

/// Yuva adı → o yuvada çizilebilen katmanlar. Listede olmayan yuvalarda
/// (ten, palet) çizim yoktur; renk tokenlarıdır.
const Map<String, Set<String>> kSlotLayers = {
  'background': {'background'},
  'outfit': {'outfit.back', 'outfit'},
  'accessory': {
    'accessory.face',
    'accessory.neck',
    'accessory.head',
    'accessory.hand',
  },
  'hair': {'hair.back', 'hair.front'},
  'headwear': {'headwear.back', 'headwear.front'},
  'facialHair': {'facialHair'},
  'face': {'face'},
  'motif': {'emblem.motif'},
  'pattern': {'emblem.pattern'},
  'frame': {'emblem.frame'},
};

/// Katman olmayan `covers` değeri: başlık, saçın başlık altında görünen
/// çizimini (`"when": "covered"`) de gizler (başörtüleri).
const String _underHatCover = 'hair.underhat';

/// `"when"` alanının tek geçerli değeri.
const String _whenCovered = 'covered';

/// Başlık altı çiziminin izinli katmanı.
const String _underHatLayer = 'hair.front';

/// Taban çizimlerin (`body`, `head`) izinli katmanları.
const Set<String> _baseLayers = {'body', 'head'};

/// Kişi türü yuvasının adı (`figures` değerleri bu yuvanın parçalarıdır).
const String _figureSlot = 'figure';

/// `placements` grupları: `head` baş, `body` gövde yerleşimi.
const List<String> _placementGroups = ['head', 'body'];

/// Bir çizim kimliğinin en çok uzunluğu (kişi eki dahil).
const int _artIdMaxLength = 64;

final RegExp _partIdPattern = RegExp(r'^[a-z]+(\.[a-z0-9_]+)+$');
final RegExp _baseIdPattern = RegExp(r'^[a-z]+(\.[a-z0-9_]+)*$');
final RegExp _slotNamePattern = RegExp(r'^[a-z][A-Za-z]*$');
final RegExp _layerGroupPattern = RegExp(r'^[A-Za-z]+(\.[A-Za-z]+)*$');

/// Bir yuva.
class PartsSlot {
  /// Yuva tanımı.
  const PartsSlot(this.name, this.prefix, {required this.deviceOnly});

  /// Dart enum adı (`AvatarSlot.<name>`).
  final String name;

  /// Kimlik öneki (`bg`, `outfit`, ...); çizim klasörü de budur.
  final String prefix;

  /// Cihazda kalan yuva.
  final bool deviceOnly;
}

/// Bir çizim katmanı.
class PartsArt {
  /// Çizim tanımı.
  const PartsArt({
    required this.id,
    required this.dir,
    required this.layer,
    required this.zIndex,
    required this.anchor,
    required this.covers,
    this.figures = const [],
    this.onlyWhenCovered = false,
  });

  /// Çizim kimliği (dosya adı gövdesi).
  final String id;

  /// Çizim klasörü (yuva öneki ya da `base`).
  final String dir;

  /// Katman adı ([kPartLayerZ] anahtarı).
  final String layer;

  /// Katman sırası.
  final int zIndex;

  /// Bağlantı noktası (JSON adı).
  final String anchor;

  /// Bu çizim varken çizilmeyen katmanlar.
  final List<String> covers;

  /// Çizimin çizildiği kişi türleri; boşsa hepsi.
  final List<String> figures;

  /// `"when": "covered"`: yalnız katmanı bir başlıkça kapatıldığında (ve başlık
  /// `hair.underhat` içermiyorsa) çizilir.
  final bool onlyWhenCovered;

  /// Kaynak dosyanın `avatar-parts` altındaki yolu.
  String get path => '$dir/$id.svg';
}

/// Katalogdaki bir parça.
class PartsPart {
  /// Parça tanımı.
  const PartsPart({
    required this.id,
    required this.slot,
    required this.layerGroup,
    required this.arts,
    required this.compatibleWith,
    required this.incompatibleWith,
    required this.retired,
    required this.replacementId,
    this.figures = const [],
  });

  /// Parçanın kullanılabildiği kişi türleri; boşsa hepsi (yalnız cihazda kalan
  /// yuvalarda dolu olur).
  final List<String> figures;

  /// Kalıcı kimlik.
  final String id;

  /// Yuva adı.
  final String slot;

  /// Katalog katman grubu (`AvatarPart.layerGroup`).
  final String layerGroup;

  /// Çizim katmanları (z artan sırada); boş olabilir.
  final List<PartsArt> arts;

  /// İzinli birleşim kalıpları.
  final List<String> compatibleWith;

  /// Yasaklı birleşim kalıpları.
  final List<String> incompatibleWith;

  /// Kaldırıldı.
  final bool retired;

  /// Yerine önerilen kimlik.
  final String? replacementId;
}

/// `parcalar.json` içeriği (doğrulanmış).
class PartsManifest {
  const PartsManifest._({
    required this.catalogVersion,
    required this.slots,
    required this.defaults,
    required this.baseArts,
    required this.parts,
    required this.defaultsByFigure,
    required this.placements,
  });

  /// Katalog sürümü.
  final int catalogVersion;

  /// Yuvalar (sıra önemli).
  final List<PartsSlot> slots;

  /// Yuva adı → varsayılan kimlik.
  final Map<String, String> defaults;

  /// Taban çizimler (`body`, `head`).
  final List<PartsArt> baseArts;

  /// Katalog parçaları (sıra: dondurulmuş kimlik anlık görüntüsü).
  final List<PartsPart> parts;

  /// Kişi türü → yuva adı → o türe özgü varsayılan.
  final Map<String, Map<String, String>> defaultsByFigure;

  /// Kişi türü → yerleşim grubu (`head`, `body`) → `[ölçek, dx, dy]`.
  final Map<String, Map<String, List<double>>> placements;

  /// Bütün çizimler: önce taban, sonra parçalar (katalog sırasıyla).
  List<PartsArt> get allArts => [...baseArts, for (final p in parts) ...p.arts];

  /// JSON metnini ayrıştırır ve doğrular; bozuksa [SvgKodException] atar.
  factory PartsManifest.parse(String text, {String source = 'parcalar.json'}) {
    Never fail(String m) => throw SvgKodException('$source: $m');

    final Object? raw;
    try {
      raw = jsonDecode(text);
    } on FormatException catch (e) {
      fail('JSON ayrıştırılamadı: ${e.message}');
    }
    if (raw is! Map<String, Object?>) fail('kök bir nesne olmalı');

    T field<T>(Map<String, Object?> m, String key, String where) {
      final v = m[key];
      if (v is! T) fail('$where: "$key" ($T) zorunlu');
      return v;
    }

    List<String> strings(Map<String, Object?> m, String key, String where) {
      final v = m[key];
      if (v == null) return const [];
      if (v is! List<Object?> || v.any((e) => e is! String)) {
        fail('$where: "$key" bir dizge listesi olmalı');
      }
      return List<String>.unmodifiable(v.cast<String>());
    }

    final schema = field<int>(raw, 'schemaVersion', 'kök');
    if (schema != 1) fail('desteklenmeyen schemaVersion: $schema');
    final catalogVersion = field<int>(raw, 'catalogVersion', 'kök');
    if (catalogVersion < 1) fail('catalogVersion >= 1 olmalı');
    final viewBox = field<int>(raw, 'viewBox', 'kök');
    if (viewBox != kPartViewBox) fail('viewBox $kPartViewBox olmalı');

    // Yuvalar.
    final slots = <PartsSlot>[];
    final slotNames = <String>{};
    final slotPrefixes = <String>{};
    for (final s in field<List<Object?>>(raw, 'slots', 'kök')) {
      if (s is! Map<String, Object?>) fail('slots: nesne bekleniyordu');
      final name = field<String>(s, 'name', 'slots');
      final prefix = field<String>(s, 'prefix', 'slots');
      final deviceOnly = field<bool>(s, 'deviceOnly', 'slots');
      if (!_slotNamePattern.hasMatch(name) ||
          !RegExp(r'^[a-z]+$').hasMatch(prefix)) {
        fail('slots: geçersiz ad ya da önek: $name/$prefix');
      }
      if (!slotNames.add(name) || !slotPrefixes.add(prefix)) {
        fail('slots: yinelenen yuva: $name/$prefix');
      }
      slots.add(PartsSlot(name, prefix, deviceOnly: deviceOnly));
    }
    if (slots.isEmpty) fail('slots boş');
    final slotByName = {for (final s in slots) s.name: s};
    for (final name in kSlotLayers.keys) {
      if (!slotByName.containsKey(name)) fail('slots: "$name" yuvası eksik');
    }

    List<String> figureList(Map<String, Object?> m, String where) {
      if (!m.containsKey('figures')) return const [];
      final list = strings(m, 'figures', where);
      if (list.isEmpty || list.toSet().length != list.length) {
        fail('$where: "figures" boş ya da yinelenen değerli olamaz');
      }
      return list;
    }

    // Çizim kurucusu.
    final artIds = <String>{};
    PartsArt buildArt(
      Map<String, Object?> a,
      String where, {
      required String dir,
      required Set<String> allowedLayers,
      required List<String> covers,
      required String idPrefix,
      required bool base,
    }) {
      final id = field<String>(a, 'id', where);
      final layer = field<String>(a, 'layer', where);
      final zIndex = field<int>(a, 'zIndex', where);
      final anchor = field<String>(a, 'anchor', where);
      if (base ? !_baseIdPattern.hasMatch(id) : !_partIdPattern.hasMatch(id)) {
        fail('$where: geçersiz çizim kimliği: $id');
      }
      if (id.length > _artIdMaxLength) {
        fail('$where: çizim kimliği çok uzun: $id');
      }
      if (base && id != layer && !id.startsWith('$layer.')) {
        fail('$where: taban çizim kimliği "$layer" ile başlamalı: $id');
      }
      if (!base && id != idPrefix && !id.startsWith('$idPrefix.')) {
        fail('$where: çizim kimliği "$idPrefix" ile başlamalı: $id');
      }
      if (!artIds.add(id)) fail('$where: yinelenen çizim kimliği: $id');
      if (!kPartLayerZ.containsKey(layer)) {
        fail('$where: bilinmeyen katman: $layer');
      }
      if (!allowedLayers.contains(layer)) {
        fail('$where: "$layer" katmanı bu yuvada kullanılamaz ($id)');
      }
      if (zIndex != kPartLayerZ[layer]) {
        fail(
          '$where: $id zIndex $zIndex, katman tablosu ${kPartLayerZ[layer]} '
          'diyor ($layer)',
        );
      }
      if (!kPartAnchors.containsKey(anchor)) {
        fail('$where: bilinmeyen anchor: $anchor');
      }
      for (final c in covers) {
        if (!kPartLayerZ.containsKey(c) && c != _underHatCover) {
          fail('$where: covers bilinmeyen katman: $c');
        }
      }
      final when = a['when'];
      if (when != null && when != _whenCovered) {
        fail('$where: "when" yalnız "$_whenCovered" olabilir ($id)');
      }
      final underHat = !base && id.startsWith('$idPrefix.underhat');
      final onlyWhenCovered = when == _whenCovered;
      if (onlyWhenCovered && layer != _underHatLayer) {
        fail('$where: "when" yalnız "$_underHatLayer" katmanında: $id');
      }
      if (onlyWhenCovered != underHat) {
        fail(
          '$where: "when": "$_whenCovered" çizimi ve yalnız o '
          '"<parça>.underhat" adını alır: $id',
        );
      }
      return PartsArt(
        id: id,
        dir: dir,
        layer: layer,
        zIndex: zIndex,
        anchor: anchor,
        covers: covers,
        figures: figureList(a, '$where ($id)'),
        onlyWhenCovered: onlyWhenCovered,
      );
    }

    final baseArts = <PartsArt>[];
    for (final a in field<List<Object?>>(raw, 'baseArts', 'kök')) {
      if (a is! Map<String, Object?>) fail('baseArts: nesne bekleniyordu');
      baseArts.add(
        buildArt(
          a,
          'baseArts',
          dir: 'base',
          allowedLayers: _baseLayers,
          covers: const [],
          idPrefix: '',
          base: true,
        ),
      );
    }

    // Parçalar.
    final parts = <PartsPart>[];
    final partIds = <String>{};
    for (final p in field<List<Object?>>(raw, 'parts', 'kök')) {
      if (p is! Map<String, Object?>) fail('parts: nesne bekleniyordu');
      final id = field<String>(p, 'id', 'parts');
      final where = 'parts[$id]';
      if (!_partIdPattern.hasMatch(id) || id.length > 40) {
        fail('$where: geçersiz kimlik');
      }
      if (!partIds.add(id)) fail('$where: yinelenen kimlik');
      final slotName = field<String>(p, 'slot', where);
      final slot = slotByName[slotName];
      if (slot == null) fail('$where: bilinmeyen yuva: $slotName');
      if (id.substring(0, id.indexOf('.')) != slot.prefix) {
        fail('$where: kimlik öneki yuvayla ("${slot.prefix}") uyuşmuyor');
      }
      final layerGroup = field<String>(p, 'layerGroup', where);
      if (!_layerGroupPattern.hasMatch(layerGroup)) {
        fail('$where: geçersiz layerGroup');
      }
      final covers = strings(p, 'covers', where);
      final allowed = kSlotLayers[slotName] ?? const <String>{};
      final rawArts = p['arts'] ?? const <Object?>[];
      if (rawArts is! List<Object?>) fail('$where: arts bir liste olmalı');
      if (rawArts.isNotEmpty && allowed.isEmpty) {
        fail('$where: "$slotName" yuvasında çizim olamaz (renk tokenı)');
      }
      final arts = <PartsArt>[];
      for (final a in rawArts) {
        if (a is! Map<String, Object?>) {
          fail('$where: arts nesne listesi olmalı');
        }
        arts.add(
          buildArt(
            a,
            where,
            dir: slot.prefix,
            allowedLayers: allowed,
            covers: covers,
            idPrefix: id,
            base: false,
          ),
        );
      }
      for (var i = 1; i < arts.length; i++) {
        if (arts[i].zIndex < arts[i - 1].zIndex) {
          fail('$where: arts z artan sırada olmalı');
        }
      }
      if (id.startsWith('acc.') && arts.any((a) => a.layer != layerGroup)) {
        fail('$where: aksesuar katmanı layerGroup ile aynı olmalı');
      }
      final retired = p['retired'] ?? false;
      if (retired is! bool) fail('$where: retired bool olmalı');
      final replacement = p['replacementId'];
      if (replacement != null && replacement is! String) {
        fail('$where: replacementId dizge olmalı');
      }
      parts.add(
        PartsPart(
          id: id,
          slot: slotName,
          layerGroup: layerGroup,
          arts: arts,
          compatibleWith: strings(p, 'compatibleWith', where),
          incompatibleWith: strings(p, 'incompatibleWith', where),
          retired: retired,
          replacementId: replacement as String?,
          figures: figureList(p, where),
        ),
      );
    }

    // Çapraz denetimler.
    final byId = {for (final p in parts) p.id: p};
    bool validPattern(String pattern) {
      if (pattern.endsWith('.*')) {
        return slotPrefixes.contains(pattern.substring(0, pattern.length - 2));
      }
      return byId.containsKey(pattern);
    }

    for (final p in parts) {
      final r = p.replacementId;
      if (r != null && byId[r]?.slot != p.slot) {
        fail('parts[${p.id}]: replacementId aynı yuvada bir parça olmalı');
      }
      for (final pattern in [...p.compatibleWith, ...p.incompatibleWith]) {
        if (!validPattern(pattern)) {
          fail('parts[${p.id}]: geçersiz uyum kalıbı: $pattern');
        }
      }
    }
    final defaults = <String, String>{};
    final rawDefaults = field<Map<String, Object?>>(raw, 'defaults', 'kök');
    for (final s in slots) {
      final d = rawDefaults[s.name];
      if (d is! String) fail('defaults: "${s.name}" varsayılanı eksik');
      final part = byId[d];
      if (part == null || part.slot != s.name || part.retired) {
        fail('defaults: geçersiz varsayılan: $d');
      }
      defaults[s.name] = d;
    }
    for (final k in rawDefaults.keys) {
      if (!slotNames.contains(k)) fail('defaults: bilinmeyen yuva: $k');
    }

    // Kişi türleri.
    final figureIds = <String>[
      for (final p in parts)
        if (p.slot == _figureSlot) p.id,
    ];
    void knownFigures(Iterable<String> figures, String where) {
      for (final f in figures) {
        if (!figureIds.contains(f)) fail('$where: bilinmeyen kişi türü: $f');
      }
    }

    for (final p in parts) {
      final where = 'parts[${p.id}]';
      final slot = slotByName[p.slot]!;
      knownFigures(p.figures, where);
      if (p.figures.isNotEmpty && (!slot.deviceOnly || p.slot == _figureSlot)) {
        fail(
          '$where: "figures" yalnız cihazda kalan yuvalarda olabilir '
          '(sunucu kişi türünü bilmez)',
        );
      }
      for (final a in p.arts) {
        knownFigures(a.figures, '$where (${a.id})');
      }
      if (p.arts.isEmpty) continue;
      final emblem = p.arts.every((a) => a.layer.startsWith('emblem.'));
      if (emblem && p.arts.any((a) => a.figures.isNotEmpty)) {
        fail('$where: amblem çizimi kişi türüne göre değişemez');
      }
      final usable = p.figures.isNotEmpty ? p.figures : figureIds;
      for (final a in p.arts) {
        if (a.figures.isNotEmpty && !a.figures.any(usable.contains)) {
          fail('$where: ${a.id} hiçbir kişi türünde çizilmez');
        }
      }
      for (final f in <String?>[
        if (emblem || usable.isEmpty) null else ...usable,
      ]) {
        // Katman başına en çok bir çizim; `when` değerleri ayrı sayılır.
        final layers = <(String, bool)>{};
        for (final a in p.arts) {
          if (a.figures.isNotEmpty && !a.figures.contains(f)) continue;
          if (!layers.add((a.layer, a.onlyWhenCovered))) {
            fail('$where: ${f ?? ''} için "${a.layer}" katmanında iki çizim');
          }
        }
        if (layers.every((l) => l.$2)) fail('$where: $f için çizim yok');
      }
    }
    for (final a in baseArts) {
      knownFigures(a.figures, 'baseArts (${a.id})');
    }
    for (final f in figureIds) {
      for (final layer in _baseLayers) {
        final count = baseArts
            .where((a) => a.layer == layer)
            .where((a) => a.figures.isEmpty || a.figures.contains(f))
            .length;
        if (count != 1) {
          fail('baseArts: $f için tam bir "$layer" çizimi olmalı ($count)');
        }
      }
    }

    // Türe özgü varsayılanlar.
    final defaultsByFigure = <String, Map<String, String>>{};
    final rawByFigure = raw['defaultsByFigure'] ?? const <String, Object?>{};
    if (rawByFigure is! Map<String, Object?>) {
      fail('defaultsByFigure bir nesne olmalı');
    }
    knownFigures(rawByFigure.keys, 'defaultsByFigure');
    for (final e in rawByFigure.entries) {
      final map = e.value;
      if (map is! Map<String, Object?>) {
        fail('defaultsByFigure[${e.key}]: nesne bekleniyordu');
      }
      defaultsByFigure[e.key] = {
        for (final d in map.entries)
          d.key: _figureDefault(d, e.key, byId, fail),
      };
      for (final slotName in map.keys) {
        final slot = slotByName[slotName];
        if (slot == null || !slot.deviceOnly || slotName == _figureSlot) {
          fail('defaultsByFigure: yalnız cihazda kalan yuvalar: $slotName');
        }
      }
    }
    for (final f in figureIds) {
      for (final s in slots) {
        if (!s.deviceOnly || s.name == _figureSlot) continue;
        final id = defaultsByFigure[f]?[s.name] ?? defaults[s.name]!;
        final figures = byId[id]!.figures;
        if (figures.isNotEmpty && !figures.contains(f)) {
          fail(
            'defaultsByFigure: $f için "${s.name}" varsayılanı uyumsuz: $id',
          );
        }
      }
    }

    // Yerleşimler.
    final placements = <String, Map<String, List<double>>>{};
    final rawPlacements = raw['placements'] ?? const <String, Object?>{};
    if (rawPlacements is! Map<String, Object?>) {
      fail('placements bir nesne olmalı');
    }
    knownFigures(rawPlacements.keys, 'placements');
    for (final e in rawPlacements.entries) {
      final groups = e.value;
      if (groups is! Map<String, Object?>) {
        fail('placements[${e.key}]: nesne bekleniyordu');
      }
      final out = <String, List<double>>{};
      for (final g in groups.entries) {
        final where = 'placements[${e.key}].${g.key}';
        if (!_placementGroups.contains(g.key)) {
          fail('$where: bilinmeyen grup (head ya da body)');
        }
        final v = g.value;
        if (v is! List<Object?> ||
            v.length != 3 ||
            v.any((n) => n is! num || !n.isFinite)) {
          fail('$where: [ölçek, dx, dy] bekleniyordu');
        }
        final numbers = [for (final n in v) (n! as num).toDouble()];
        if (numbers.first <= 0) fail('$where: ölçek pozitif olmalı');
        out[g.key] = numbers;
      }
      placements[e.key] = out;
    }

    // Dart adı ve dosya adı çakışmaları.
    final dartNames = <String, String>{};
    final fileNames = <String, String>{};
    for (final a in [...baseArts, for (final p in parts) ...p.arts]) {
      final n = dartNameFor(a.id.replaceAll('.', '-'));
      final prior = dartNames[n] ?? fileNames[partFileBase(a.id)];
      if (prior != null) fail('Dart adı çakışıyor: ${a.id} ve $prior');
      dartNames[n] = a.id;
      fileNames[partFileBase(a.id)] = a.id;
    }

    return PartsManifest._(
      catalogVersion: catalogVersion,
      slots: List.unmodifiable(slots),
      defaults: Map.unmodifiable(defaults),
      baseArts: List.unmodifiable(baseArts),
      parts: List.unmodifiable(parts),
      defaultsByFigure: Map.unmodifiable(defaultsByFigure),
      placements: Map.unmodifiable(placements),
    );
  }
}

String _figureDefault(
  MapEntry<String, Object?> entry,
  String figure,
  Map<String, PartsPart> byId,
  Never Function(String) fail,
) {
  final id = entry.value;
  final part = id is String ? byId[id] : null;
  if (part == null ||
      part.slot != entry.key ||
      part.retired ||
      (part.figures.isNotEmpty && !part.figures.contains(figure))) {
    fail('defaultsByFigure[$figure]: geçersiz varsayılan: $id');
  }
  return part.id;
}

/// Üretim sonucu.
class PartsOutput {
  /// Sonuç.
  PartsOutput({
    required this.uiFiles,
    required this.catalogFile,
    required this.missing,
  });

  /// `ilim_ui` çıktı klasöründeki dosyalar (ad → içerik).
  final Map<String, String> uiFiles;

  /// `ilim_core` katalog dosyasının içeriği.
  final String catalogFile;

  /// Kaynak SVG'si bulunmayan çizimler ("çizim bekliyor").
  final List<String> missing;
}

/// Çizim dosyasının adı: `headwear.basortusu.back` → `headwear_basortusu_back`.
String partFileBase(String artId) => artId.replaceAll('.', '_');

/// Katalog dosyasının adı (`catalog_v1.g.dart`).
String catalogFileName(int version) => 'catalog_v$version.g.dart';

String _placeholderOrPlain(vg.Color c, {required String source}) {
  final value = c.value & 0xFFFFFFFF;
  final alpha = (value >> 24) & 0xFF;
  final rgb = value & 0xFFFFFF;
  final mapped = kAvatarColorPlaceholders[rgb];
  if (mapped != null) {
    final base = 'colors.of(AvatarColorSlot.$mapped)';
    return alpha == 0xFF ? base : '$base.withAlpha($alpha)';
  }
  if ((rgb & 0xFFFFF0) == 0xFF00F0) {
    throw SvgKodException(
      '$source: tanımsız yer tutucu renk #${rgb.toRadixString(16).toUpperCase().padLeft(6, '0')}',
    );
  }
  return 'Color(0x${value.toRadixString(16).toUpperCase().padLeft(8, '0')})';
}

/// Tek bir parça çizimini `PartArt` olarak üretir.
///
/// [svg] güvenlik denetimi ([SvgProfile.part]) ve `viewBox 280` kontrolünden
/// geçer. Çıktı yalnızca girdiye bağlıdır (deterministik).
String generatePartDart({
  required String svg,
  required PartsArt art,
  required String source,
  String partArtImport = '../part_art.dart',
  String colorsImport = '../avatar_colors.dart',
  String vectorArtImport = '../../vector_art.dart',
}) {
  auditSvg(svg, source: source, profile: SvgProfile.part);
  requireViewBox(svg, kPartViewBox, source: source);
  final ins = parseVectorInstructions(svg, name: art.id, source: source);
  if (ins.width != kPartViewBox || ins.height != kPartViewBox) {
    throw SvgKodException(
      '$source: çizim boyutu ${kPartViewBox}x$kPartViewBox olmalı '
      '(${formatNumber(ins.width)}x${formatNumber(ins.height)})',
    );
  }
  final id = dartNameFor(art.id.replaceAll('.', '-'));
  String color(vg.Color c) => _placeholderOrPlain(c, source: source);

  final b = StringBuffer()
    ..writeln(generatedHeader)
    ..writeln('// Kaynak: $source (tools/svg_kod --mode parts ile üretildi).')
    ..writeln('// ignore_for_file: type=lint')
    ..writeln('// dart format off')
    ..writeln()
    ..writeln("import 'dart:typed_data';")
    ..writeln("import 'dart:ui';")
    ..writeln()
    ..writeln("import '$colorsImport';")
    ..writeln("import '$partArtImport';")
    ..writeln("import '$vectorArtImport';")
    ..writeln()
    ..writeln('/// `$source` çizimi (katman `${art.layer}`).')
    ..writeln('const PartArt ${id}Art = PartArt(')
    ..writeln("  id: '${art.id}',")
    ..writeln("  layer: '${art.layer}',")
    ..writeln('  zIndex: ${art.zIndex},')
    ..writeln('  anchor: PartAnchor.${kPartAnchors[art.anchor]},')
    ..writeln(
      '  covers: <String>[${art.covers.map((c) => "'$c'").join(', ')}],',
    )
    ..writeln('  paint: _paint$id,');
  if (art.onlyWhenCovered) b.writeln('  onlyWhenCovered: true,');
  if (art.figures.isNotEmpty) {
    b.writeln(
      '  figures: <String>[${art.figures.map((f) => "'$f'").join(', ')}],',
    );
  }
  b
    ..writeln(');')
    ..writeln();
  writePathList(b, ins, '_paths$id');

  b.writeln('void _paint$id(Canvas canvas, AvatarColors colors) {');
  b.writeln('  final List<Paint?> fills = <Paint?>[');
  for (final p in ins.paints) {
    b.writeln(
      '    ${p.fill == null ? 'null' : '(${fillPaintCode(p, color: color)})'},',
    );
  }
  b
    ..writeln('  ];')
    ..writeln('  final List<Paint?> strokes = <Paint?>[');
  for (final p in ins.paints) {
    b.writeln(
      '    ${p.stroke == null ? 'null' : '(${strokePaintCode(p, color: color)})'},',
    );
  }
  b.writeln('  ];');
  writeDrawCommands(
    b,
    ins,
    source: source,
    pathsVar: '_paths$id',
    fillsVar: 'fills',
    strokesVar: 'strokes',
  );
  b.writeln('}');
  return b.toString();
}

/// Parça dizini (`index.g.dart`).
String generatePartIndex({
  required PartsManifest manifest,
  required Set<String> missing,
  String partArtImport = '../part_art.dart',
}) {
  final arts = manifest.allArts;
  final drawn = [
    for (final a in arts)
      if (!missing.contains(a.id)) a,
  ]..sort((a, b) => a.id.compareTo(b.id));
  final b = StringBuffer()
    ..writeln(generatedHeader)
    ..writeln('// ignore_for_file: type=lint')
    ..writeln('// dart format off')
    ..writeln()
    ..writeln("import '$partArtImport';");
  for (final a in drawn) {
    b.writeln("import '${partFileBase(a.id)}.g.dart';");
  }
  b
    ..writeln()
    ..writeln('/// Çizim kimliği → çizim. Çizimi henüz olmayanlar yoktur')
    ..writeln('/// ([generatedPartPending]).')
    ..writeln(
      'const Map<String, PartArt> generatedPartArt = <String, PartArt>{',
    );
  for (final a in drawn) {
    b.writeln("  '${a.id}': ${dartNameFor(a.id.replaceAll('.', '-'))}Art,");
  }
  b
    ..writeln('};')
    ..writeln()
    ..writeln('/// Katalog parça kimliği → çizim kimlikleri (z artan sırada).')
    ..writeln('/// Yalnız çizimi tanımlı parçalar vardır.')
    ..writeln(
      'const Map<String, List<String>> generatedPartLayers = <String, List<String>>{',
    );
  for (final p in manifest.parts) {
    if (p.arts.isEmpty) continue;
    b.writeln(
      "  '${p.id}': <String>[${p.arts.map((a) => "'${a.id}'").join(', ')}],",
    );
  }
  b
    ..writeln('};')
    ..writeln()
    ..writeln('/// Taban çizimler (her karakterde çizilir).')
    ..writeln(
      'const List<String> generatedBaseArtIds = <String>[${manifest.baseArts.map((a) => "'${a.id}'").join(', ')}];',
    )
    ..writeln()
    ..writeln(
      '/// Kaynak SVG\'si henüz çizilmemiş çizimler ("çizim bekliyor").',
    )
    ..writeln('const Set<String> generatedPartPending = <String>{');
  for (final a in arts) {
    if (missing.contains(a.id)) b.writeln("  '${a.id}',");
  }
  b
    ..writeln('};')
    ..writeln()
    ..writeln('/// Kişi türü → yerleşim dönüşümleri (yoksa birim).')
    ..writeln(
      'const Map<String, FigurePlacement> generatedPlacements = <String, FigurePlacement>{',
    );
  for (final e in manifest.placements.entries) {
    final groups = [
      for (final g in _placementGroups)
        if (e.value[g] case final v?)
          '$g: PartPlacement(${v.map(formatNumber).join(', ')})',
    ];
    b.writeln("  '${e.key}': FigurePlacement(${groups.join(', ')}),");
  }
  b.writeln('};');
  return b.toString();
}

String _dartList(List<String> items) => items.isEmpty
    ? ''
    : "const <String>[${items.map((e) => "'$e'").join(', ')}]";

/// `ilim_core` için `catalog_vN.g.dart` içeriği.
String generateCatalogDart({
  required PartsManifest manifest,
  required String source,
}) {
  final v = manifest.catalogVersion;
  final b = StringBuffer()
    ..writeln(generatedHeader)
    ..writeln('// Kaynak: $source (tools/svg_kod --mode parts ile üretildi).')
    ..writeln('//')
    ..writeln(
      '// KATALOG v$v İLK YAYINDAN ÖNCE DONDURULUR. Dondurma, test/avatar/',
    )
    ..writeln(
      '// catalog_v${v}_ids.txt anlık görüntüsüyle kilitlenir; sonraki her',
    )
    ..writeln(
      '// değişiklik v${v + 1} olur. Bir kimlik asla yeniden kullanılmaz.',
    )
    ..writeln('// ignore_for_file: type=lint')
    ..writeln('// dart format off')
    ..writeln()
    ..writeln("import 'avatar_catalog.dart';")
    ..writeln()
    ..writeln('/// Katalog v$v.')
    ..writeln('final AvatarCatalog catalogV$v = AvatarCatalog(')
    ..writeln('  version: $v,')
    ..writeln('  parts: _partsV$v,')
    ..writeln('  defaults: _defaultsV$v,')
    ..writeln('  defaultsByFigure: _defaultsByFigureV$v,')
    ..writeln(');')
    ..writeln()
    ..writeln('/// v$v nötr varsayılanları.')
    ..writeln('const Map<AvatarSlot, String> _defaultsV$v = {');
  for (final s in manifest.slots) {
    b.writeln("  AvatarSlot.${s.name}: '${manifest.defaults[s.name]}',");
  }
  b
    ..writeln('};')
    ..writeln()
    ..writeln('/// v$v kişi türüne özgü varsayılanları.')
    ..writeln(
      'const Map<String, Map<AvatarSlot, String>> _defaultsByFigureV$v = {',
    );
  for (final e in manifest.defaultsByFigure.entries) {
    b.writeln("  '${e.key}': {");
    for (final s in manifest.slots) {
      final id = e.value[s.name];
      if (id != null) b.writeln("    AvatarSlot.${s.name}: '$id',");
    }
    b.writeln('  },');
  }
  b
    ..writeln('};')
    ..writeln()
    ..writeln('const List<AvatarPart> _partsV$v = [');
  for (final p in manifest.parts) {
    final slot = manifest.slots.firstWhere((s) => s.name == p.slot);
    final args = StringBuffer(
      "'${p.id}', AvatarSlot.${p.slot}, '${p.layerGroup}'",
    );
    if (slot.deviceOnly) args.write(', deviceOnly: true');
    if (p.retired) args.write(', retired: true');
    if (p.replacementId != null) {
      args.write(", replacementId: '${p.replacementId}'");
    }
    if (p.compatibleWith.isNotEmpty) {
      args.write(', compatibleWith: ${_dartList(p.compatibleWith)}');
    }
    if (p.incompatibleWith.isNotEmpty) {
      args.write(', incompatibleWith: ${_dartList(p.incompatibleWith)}');
    }
    if (p.figures.isNotEmpty) {
      args.write(', figures: ${_dartList(p.figures)}');
    }
    b.writeln('  AvatarPart($args),');
  }
  b.writeln('];');
  return b.toString();
}

/// Bütün çıktıları üretir.
///
/// [readSvg] göreli yolu (`outfit/outfit.tisort.svg`) okur; dosya yoksa
/// `null` döndürür. Eksik çizimler [allowMissing] değilse hatadır.
PartsOutput generateParts({
  required PartsManifest manifest,
  required String? Function(String relativePath) readSvg,
  required String sourcePrefix,
  bool allowMissing = false,
}) {
  final files = <String, String>{};
  final missing = <String>[];
  for (final art in manifest.allArts) {
    final svg = readSvg(art.path);
    if (svg == null) {
      missing.add(art.id);
      continue;
    }
    files['${partFileBase(art.id)}.g.dart'] = generatePartDart(
      svg: svg,
      art: art,
      source: '$sourcePrefix${art.path}',
    );
  }
  if (missing.isNotEmpty && !allowMissing) {
    throw SvgKodException(
      '${missing.length} çizim eksik (--allow-missing yalnız geçici): '
      '${missing.take(8).join(', ')}${missing.length > 8 ? ', ...' : ''}',
    );
  }
  files['index.g.dart'] = generatePartIndex(
    manifest: manifest,
    missing: missing.toSet(),
  );
  return PartsOutput(
    uiFiles: files,
    catalogFile: generateCatalogDart(
      manifest: manifest,
      source: '${sourcePrefix}parcalar.json',
    ),
    missing: missing,
  );
}
