import 'dart:ui' show Canvas;

import 'package:flutter/foundation.dart' show immutable;

import 'avatar_colors.dart';

/// Bir parçanın bağlandığı nokta (plan §6). Bütün çizimler aynı 280×280
/// koordinat uzayındadır; bağlantı noktası üst veri olarak taşınır.
enum PartAnchor {
  /// Başın üstü (saç, başlık, kulaklık).
  headTop,

  /// Yüzün ortası (yüz, gözlük, sakal, baş).
  faceCenter,

  /// Boyun (atkı).
  neck,

  /// Öndeki el (el aksesuarları).
  handFront,

  /// Gövde (kıyafet, gövde).
  body,

  /// Bütün tuval (zemin ve amblem katmanları).
  canvas,
}

/// Bir yerleşim dönüşümü: çizim sırasında `p' = scale * p + (dx, dy)`.
@immutable
class PartPlacement {
  /// Ölçek ve öteleme (280×280 uzayında).
  const PartPlacement(this.scale, this.dx, this.dy);

  /// Dönüşümsüz yerleşim.
  static const PartPlacement identity = PartPlacement(1, 0, 0);

  /// Ölçek (pozitif).
  final double scale;

  /// Yatay öteleme.
  final double dx;

  /// Dikey öteleme.
  final double dy;

  @override
  bool operator ==(Object other) =>
      other is PartPlacement &&
      other.scale == scale &&
      other.dx == dx &&
      other.dy == dy;

  @override
  int get hashCode => Object.hash(scale, dx, dy);
}

/// Bir kişi türünün yerleşimi (`parcalar.json` `placements`).
@immutable
class FigurePlacement {
  /// Verilmeyen grup dönüşümsüzdür.
  const FigurePlacement({
    this.head = PartPlacement.identity,
    this.body = PartPlacement.identity,
  });

  /// `head_top` ve `face_center` çapalı ortak çizimlere uygulanır.
  final PartPlacement head;

  /// `body`, `neck` ve `hand_front` çapalı ortak çizimlere uygulanır.
  final PartPlacement body;
}

/// Katman olmayan `covers` değeri: başlık, saçın başlık altında görünen
/// çizimini ([PartArt.onlyWhenCovered]) de gizler.
const String kUnderHatCover = 'hair.underhat';

/// `tools/svg_kod --mode parts` ile üretilen tek bir çizim katmanı.
///
/// Renkler çizim sırasında [AvatarColors] yuvalarından gelir; çizimde sabit
/// renk yalnız doğal ayrıntılar içindir (ör. yaprak yeşili).
@immutable
class PartArt {
  /// Üretilen kodun kullandığı kurucu.
  const PartArt({
    required this.id,
    required this.layer,
    required this.zIndex,
    required this.anchor,
    required this.covers,
    required this.paint,
    this.figures = const <String>[],
    this.onlyWhenCovered = false,
  });

  /// Çizim kimliği (`headwear.basortusu.back`).
  final String id;

  /// Katman adı (`headwear.back`, `outfit`, ...; plan §6 tablosu).
  final String layer;

  /// Katman sırası (küçük olan altta).
  final int zIndex;

  /// Bağlantı noktası.
  final PartAnchor anchor;

  /// Bu çizim varken çizilmeyen katmanlar (örn. başörtüsü saçı kapatır).
  final List<String> covers;

  /// Doğruysa çizim yalnız [layer] bir başlıkça kapatıldığında çizilir ve
  /// başlığın `covers` listesinde [kUnderHatCover] varsa hiç çizilmez
  /// (`"when": "covered"`; başlık altında görünen saç).
  final bool onlyWhenCovered;

  /// Çizimin çizildiği kişi türleri (`figure.*`); boşsa hepsi.
  final List<String> figures;

  /// Bu çizim [figureId] türünde çizilir mi.
  bool drawnFor(String figureId) =>
      figures.isEmpty || figures.contains(figureId);

  /// 280×280 kutusunda çizer.
  final void Function(Canvas canvas, AvatarColors colors) paint;
}
