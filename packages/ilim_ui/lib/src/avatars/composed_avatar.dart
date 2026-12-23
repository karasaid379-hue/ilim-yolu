import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ilim_core/ilim_core.dart';

import '../tokens/iy_avatar_colors.dart';
import 'parts/avatar_colors.dart';
import 'parts/generated/index.g.dart';
import 'parts/part_art.dart';

/// Parça çizimlerinin ortak koordinat uzayı (SVG `viewBox`).
const double kComposedAvatarExtent = 280;

/// Planın çizim kaynağı: çizimler, parça eşlemesi ve yerleşimler.
///
/// Uygulama her zaman üretilmiş kümeyi ([AvatarArtSet.generated]) kullanır;
/// testler sahte çizimlerle kendi kümesini verir.
@immutable
final class AvatarArtSet {
  /// Verilen kümeyle kurar.
  const AvatarArtSet({
    required this.arts,
    required this.partArtIds,
    required this.baseArtIds,
    this.placements = const <String, FigurePlacement>{},
  });

  /// `tools/svg_kod` çıktısı.
  static const AvatarArtSet generated = AvatarArtSet(
    arts: generatedPartArt,
    partArtIds: generatedPartLayers,
    baseArtIds: generatedBaseArtIds,
    placements: generatedPlacements,
  );

  /// Çizim kimliği → çizim.
  final Map<String, PartArt> arts;

  /// Parça kimliği → çizim kimlikleri.
  final Map<String, List<String>> partArtIds;

  /// Taban çizim kimlikleri (kişi türüne göre süzülür).
  final List<String> baseArtIds;

  /// Kişi türü → yerleşim.
  final Map<String, FigurePlacement> placements;
}

/// Bir [AvatarSpec]'in çizim planı: çözülmüş belirtim, renkler ve katman
/// sırasıyla çizilecek [PartArt] listesi (plan §6).
///
/// Plan saf bir değerdir: aynı belirtim aynı planı verir, böylece boyayıcı
/// yalnız belirtim değişince yeniden çizer. Bilinmeyen ya da ileri sürümden
/// gelen kimlik **yalnız burada** (gösterimde) o yuvanın varsayılanıyla çözülür
/// ([resolveSpecForDisplay]); kayda hiçbir şey yazılmaz. Kaldırılmış
/// (`retired`) parçalar aynen çizilir.
@immutable
final class ComposedAvatarPlan {
  const ComposedAvatarPlan._(
    this.spec,
    this.colors,
    this.layers,
    this._placement, {
    this.outfitOnly = false,
  });

  /// [spec]'ten plan kurar. Hiçbir zaman istisna atmaz. [catalog] verilmezse
  /// belirtimin sürümünün kataloğu kullanılır ([resolveSpecForDisplay]).
  /// Çizimler [artSet]'ten, kişi türüne göre seçilir.
  factory ComposedAvatarPlan.resolve(
    AvatarSpec spec, {
    AvatarCatalog? catalog,
    AvatarArtSet artSet = AvatarArtSet.generated,
    bool outfitOnly = false,
  }) {
    final resolved = resolveSpecForDisplay(spec, catalog: catalog);
    return switch (resolved) {
      CharacterSpec() when outfitOnly => _garment(resolved, artSet),
      CharacterSpec() => _character(resolved, artSet),
      EmblemSpec() => _emblem(resolved, artSet),
    };
  }

  /// Gösterim için çözülmüş belirtim (bilinmeyen kimlikler varsayılanla).
  final AvatarSpec spec;

  /// Belirtimden çözülen renk yuvaları.
  final AvatarColors colors;

  /// Çizim sırasıyla (zIndex küçükten büyüğe) katmanlar.
  final List<PartArt> layers;

  /// Kişi türünün yerleşimi (amblemde dönüşümsüz).
  final FigurePlacement _placement;

  /// Yalnız zemin ve kıyafet çizilir (oluşturucunun kıyafet karosu: başörtüsü
  /// kıyafeti kapattığında kıyafet tek başına gösterilir).
  final bool outfitOnly;

  /// [art] çizilirken uygulanacak dönüşüm.
  ///
  /// Yalnız ortak çizimler taşınır: tek bir kişi türüne özgü çizim zaten o
  /// türün ölçülerinde çizilmiştir. `canvas` çapası hiç taşınmaz.
  PartPlacement placementOf(PartArt art) {
    if (art.figures.length == 1) return PartPlacement.identity;
    return switch (art.anchor) {
      PartAnchor.headTop || PartAnchor.faceCenter => _placement.head,
      PartAnchor.body ||
      PartAnchor.neck ||
      PartAnchor.handFront => _placement.body,
      PartAnchor.canvas => PartPlacement.identity,
    };
  }

  static ComposedAvatarPlan _character(CharacterSpec spec, AvatarArtSet set) {
    final figure = spec.figureId;
    Iterable<PartArt> artsOf(String partId) =>
        _artsOf(set, partId).where((a) => a.drawnFor(figure));
    final arts = <PartArt>[
      ...artsOf(spec.backgroundId),
      ...artsOf(spec.headwearId),
      ...artsOf(spec.hairId),
      for (final id in set.baseArtIds)
        if (set.arts[id] case final art? when art.drawnFor(figure)) art,
      ...artsOf(spec.outfitId),
      for (final id in spec.accessoryIds) ...artsOf(id),
      ...artsOf(spec.faceId),
      ...artsOf(spec.facialHairId),
    ];
    return ComposedAvatarPlan._(
      spec,
      IyAvatarColors.resolve(
        skinId: spec.skinToneId,
        hairColorId: spec.hairColorId,
        paletteId: spec.paletteId,
      ),
      _ordered(arts),
      set.placements[figure] ?? const FigurePlacement(),
    );
  }

  static ComposedAvatarPlan _garment(CharacterSpec spec, AvatarArtSet set) {
    final figure = spec.figureId;
    final arts = <PartArt>[
      for (final id in [spec.backgroundId, spec.outfitId])
        ..._artsOf(set, id).where((a) => a.drawnFor(figure)),
    ];
    return ComposedAvatarPlan._(
      spec,
      IyAvatarColors.resolve(
        skinId: spec.skinToneId,
        hairColorId: spec.hairColorId,
        paletteId: spec.paletteId,
      ),
      _ordered(arts),
      set.placements[figure] ?? const FigurePlacement(),
      outfitOnly: true,
    );
  }

  static ComposedAvatarPlan _emblem(EmblemSpec spec, AvatarArtSet set) {
    final arts = <PartArt>[
      ..._artsOf(set, spec.frameId),
      ..._artsOf(set, spec.patternId),
      ..._artsOf(set, spec.motifId),
    ];
    return ComposedAvatarPlan._(
      spec,
      IyAvatarColors.resolve(paletteId: spec.paletteId),
      _ordered(arts),
      const FigurePlacement(),
    );
  }

  /// Parçanın çizimleri; çizimi olmayan parça (`headwear.yok`, `beard.yok`,
  /// `pat.yok`) hiçbir şey çizmez.
  static Iterable<PartArt> _artsOf(AvatarArtSet set, String partId) sync* {
    final ids = set.partArtIds[partId];
    if (ids == null) return;
    for (final id in ids) {
      final art = set.arts[id];
      if (art != null) yield art;
    }
  }

  /// [art], [covered] katmanları kapalıyken çizilir mi.
  static bool _visible(PartArt art, Set<String> covered) => art.onlyWhenCovered
      ? covered.contains(art.layer) && !covered.contains(kUnderHatCover)
      : !covered.contains(art.layer);

  /// `covers` ile kapatılan katmanları ayıklar ve zIndex'e göre sıralar
  /// (eşit zIndex'te ekleme sırası korunur: Dart'ın sıralaması kararlı değildir).
  static List<PartArt> _ordered(List<PartArt> arts) {
    final covered = <String>{for (final art in arts) ...art.covers};
    final visible = <({int index, PartArt art})>[
      for (var i = 0; i < arts.length; i++)
        if (_visible(arts[i], covered)) (index: i, art: arts[i]),
    ];
    visible.sort((a, b) {
      final byZ = a.art.zIndex.compareTo(b.art.zIndex);
      return byZ != 0 ? byZ : a.index.compareTo(b.index);
    });
    return List<PartArt>.unmodifiable([for (final v in visible) v.art]);
  }

  @override
  bool operator ==(Object other) =>
      other is ComposedAvatarPlan &&
      other.spec == spec &&
      other.outfitOnly == outfitOnly;

  @override
  int get hashCode => Object.hash(spec, outfitOnly);
}

/// [ComposedAvatarPlan]'ı 280×280 uzayından boyuta sığdırarak çizer.
class ComposedAvatarPainter extends CustomPainter {
  /// [plan]'ı boyuta sığdırarak çizer. [viewBox] verilirse yalnız o bölge
  /// (280 uzayında) boyutu **doldurarak** çizilir (SVG `slice`).
  const ComposedAvatarPainter(this.plan, {this.viewBox});

  /// Çizilecek plan.
  final ComposedAvatarPlan plan;

  /// Yakın kırpma bölgesi; `null` ise bütün çizim.
  final Rect? viewBox;

  @override
  void paint(Canvas canvas, Size size) {
    const full = Rect.fromLTWH(
      0,
      0,
      kComposedAvatarExtent,
      kComposedAvatarExtent,
    );
    final view = viewBox ?? full;
    final fit = viewBox == null ? math.min<double> : math.max<double>;
    final scale = fit(size.width / view.width, size.height / view.height);
    canvas.save();
    // Kırpma bölgesi en-boy oranı farklı bir kutuyu doldururken taşar.
    if (viewBox != null) canvas.clipRect(Offset.zero & size);
    canvas
      ..translate(
        (size.width - view.width * scale) / 2 - view.left * scale,
        (size.height - view.height * scale) / 2 - view.top * scale,
      )
      ..scale(scale);
    // SVG `viewBox` davranışı: gövde, başörtüsü ve zemin çizimleri kutunun
    // altına ve yanlarına taşar (çocuk yerleşiminde kenar boş kalmasın diye);
    // bütün çizimde taşan kısım çizilmez. Yakın kırpma bölgesi kutunun dışına
    // uzanıyorsa (yetişkin kıyafeti) taşan gövde görünür.
    if (viewBox == null) canvas.clipRect(full);
    for (final layer in plan.layers) {
      final placement = plan.placementOf(layer);
      if (placement == PartPlacement.identity) {
        layer.paint(canvas, plan.colors);
        continue;
      }
      canvas
        ..save()
        ..translate(placement.dx, placement.dy)
        ..scale(placement.scale);
      layer.paint(canvas, plan.colors);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ComposedAvatarPainter oldDelegate) =>
      oldDelegate.plan != plan || oldDelegate.viewBox != viewBox;
}

/// Parçalardan kurulmuş avatarı (karakter ya da amblem) vektör olarak çizer.
///
/// Katman sırası plan §6 tablosudur; renkler belirtimden çözülür (ten, palet,
/// zemin). Dairesel kırpma ve çerçeve [IyAvatar]'ın işidir; bu bileşen yalnız
/// çizimi yapar ve parent'ın kısıtını doldurur ([size] verilirse kare olur).
/// Boyayıcı belirtim değişmedikçe yeniden çizmez; plan her kurulumda yeniden
/// hesaplanmaz.
class IyComposedAvatar extends StatefulWidget {
  /// Avatar kurar.
  const IyComposedAvatar({
    required this.spec,
    this.size,
    this.semanticLabel,
    this.viewBox,
    this.outfitOnly = false,
    super.key,
  });

  /// Çizilecek belirtim.
  final AvatarSpec spec;

  /// Verilirse `size × size` kutu; verilmezse parent'ın kısıtını doldurur.
  final double? size;

  /// Ekran okuyucu etiketi; `null` ise çizim süs sayılır ve gizlenir.
  final String? semanticLabel;

  /// Yakın kırpma bölgesi (280 uzayında); `null` ise bütün çizim.
  final Rect? viewBox;

  /// Yalnız zemin ve kıyafet çizilir.
  final bool outfitOnly;

  @override
  State<IyComposedAvatar> createState() => _IyComposedAvatarState();
}

class _IyComposedAvatarState extends State<IyComposedAvatar> {
  late ComposedAvatarPlan _plan = _resolve();

  ComposedAvatarPlan _resolve() =>
      ComposedAvatarPlan.resolve(widget.spec, outfitOnly: widget.outfitOnly);

  @override
  void didUpdateWidget(IyComposedAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spec != widget.spec ||
        oldWidget.outfitOnly != widget.outfitOnly) {
      _plan = _resolve();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget art = CustomPaint(
      painter: ComposedAvatarPainter(_plan, viewBox: widget.viewBox),
    );
    final size = widget.size;
    if (size != null) art = SizedBox.square(dimension: size, child: art);
    final label = widget.semanticLabel;
    if (label == null) return ExcludeSemantics(child: art);
    return Semantics(label: label, image: true, child: art);
  }
}
