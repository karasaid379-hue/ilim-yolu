/// Cam zemininin (Nur Örgüsü) ölçü, konum ve zaman tokenları
/// (`themes.cam.zemin`). Kaynak: `design/canvas-kaynak/Cam-Zemin.dc.html` ve
/// `Cam-Zemin-Gunduz.dc.html`; koordinatlar 390 × 844 tuval karesindedir,
/// süreler saniyedir.
///
/// Bu dosya Flutter'a bağlı değildir; `NurOrguTimeline` saf Dart olarak
/// bunları okur.
library;

/// Tuval karesinde bir nokta `(x, y)`.
typedef NurPoint = (double, double);

/// Halka dalgası: [star] numaralı Nur yıldızından [start] anında çıkar.
class NurOrguRingSpec {
  /// Halka.
  const NurOrguRingSpec({required this.star, required this.start});

  /// Kaynak Nur yıldızının sırası ([IyNurOrguTokens.nurStars]).
  final int star;

  /// Döngü içindeki başlangıç (sn).
  final double start;
}

/// Yol ışığı: [from] noktasından [to] noktasına doğrusal giden ışık lekesi.
class NurOrguPathSpec {
  /// Yol ışığı.
  const NurOrguPathSpec({
    required this.from,
    required this.to,
    required this.start,
    required this.end,
    required this.radius,
  });

  /// Başlangıç ve bitiş noktası.
  final NurPoint from, to;

  /// Döngü içindeki başlangıç ve bitiş (sn).
  final double start, end;

  /// Leke yarıçapı.
  final double radius;
}

/// Şerit süpürmesi: [pivot] etrafında [angle] derece döndürülmüş, [fromX]'ten
/// [toX]'e kayan [width] genişliğinde şerit.
class NurOrguSweepSpec {
  /// Süpürme.
  const NurOrguSweepSpec({
    required this.start,
    required this.end,
    required this.fade,
    required this.angle,
    required this.pivot,
    required this.fromX,
    required this.toX,
    required this.y,
    required this.width,
    required this.height,
  });

  /// Döngü içindeki başlangıç ve bitiş (sn); [fade] belirme/sönme süresi.
  final double start, end, fade;

  /// Dönüş açısı (derece, saat yönü) ve dönme merkezi.
  final double angle;

  /// Dönme merkezi.
  final NurPoint pivot;

  /// Şeridin döndürülmüş karedeki sol kenarı: başta ve sonda.
  final double fromX, toX;

  /// Şeridin üst kenarı, genişliği ve yüksekliği.
  final double y, width, height;
}

/// Büyük Nur yıldızı (16 köşeli): halka dalgalarının kaynağı.
class NurOrguStarSpec {
  /// Nur yıldızı.
  const NurOrguStarSpec({
    required this.x,
    required this.y,
    required this.scale,
    required this.glowRadius,
    required this.spin,
    required this.ringRadius,
  });

  /// Merkez.
  final double x, y;

  /// Motifin (yarıçap 100) ölçeği.
  final double scale;

  /// Altın ışıma dairesinin yarıçapı.
  final double glowRadius;

  /// Dönüş yönü: 1 saat yönü, -1 ters.
  final double spin;

  /// Bu yıldızdan çıkan halkanın en büyük yarıçapı.
  final double ringRadius;
}

/// Küçük faset beş köşeli yıldız (kafes düğümünde, kendi döngüsüyle parlar)
/// ya da hatem: [period] süreli döngü, [offset] kadar önden başlar.
class NurOrguBlinkSpec {
  /// Parlayan sembol.
  const NurOrguBlinkSpec({
    required this.x,
    required this.y,
    required this.period,
    required this.offset,
    this.scale = 1,
  });

  /// Merkez.
  final double x, y;

  /// Motif ölçeği (faset yıldızda yarıçap 100'e göre).
  final double scale;

  /// Döngü süresi ve başlangıç ötelemesi (SVG `begin="-offset"`).
  final double period, offset;
}

/// Aurora lekesi: [period] sürede [dx], [dy] kadar gidip döner.
class NurOrguAuroraSpec {
  /// Aurora lekesi.
  const NurOrguAuroraSpec({
    required this.cx,
    required this.cy,
    required this.r,
    required this.dx,
    required this.dy,
    required this.period,
  });

  /// Merkez ve yarıçap.
  final double cx, cy, r;

  /// Döngünün ortasındaki öteleme.
  final double dx, dy;

  /// Döngü süresi.
  final double period;
}

/// Cam zemininin palete bağlı olmayan tokenları.
abstract final class IyNurOrguTokens {
  /// Işık döngüsü (sn).
  static const double cycle = 36;

  /// Çizim sıklığı üst sınırı (kare/sn).
  static const double frameRate = 30;

  /// "Hareketi azalt" açıkken çizilen durağan kare (sn; ışıksız boşluk).
  static const double stillAt = 15;

  /// Tuval karesinin genişliği.
  static const double frameWidth = 390;

  /// Tuval karesinin yüksekliği.
  static const double frameHeight = 844;

  /// Zemin degradesinin bitiş noktası (nesne kutusuna göre; başlangıç 0,0)
  /// ve durakları.
  static const double gradientX2 = 0.35;

  /// Zemin degradesinin bitiş noktası, dikey.
  static const double gradientY2 = 1;

  /// Zemin degradesi durakları.
  static const List<double> gradientStops = [0, 0.5, 1];

  /// Üç aurora lekesi.
  static const List<NurOrguAuroraSpec> aurora = [
    NurOrguAuroraSpec(cx: 80, cy: 180, r: 260, dx: 40, dy: 30, period: 34),
    NurOrguAuroraSpec(cx: 330, cy: 520, r: 280, dx: -36, dy: 26, period: 41),
    NurOrguAuroraSpec(cx: 140, cy: 760, r: 240, dx: 30, dy: -34, period: 38),
  ];

  /// Aurora hareketinin eğrisi (`keySplines`, her yarım döngüde).
  static const List<double> auroraEase = [0.45, 0, 0.55, 1];

  /// Kafes karosu kenarı.
  static const double latticeTile = 72;

  /// Karo ortasındaki 8 köşeli yıldızın (iki kare) yarıçapı.
  static const double latticeStarRadius = 20;

  /// Düğümlerdeki küçük karonun yarıçapı.
  static const double latticeNodeRadius = 7;

  /// Soluk kafes çizgisi kalınlığı.
  static const double latticeStrokeWidth = 0.9;

  /// Halka dalgasının süresi ve belirme süresi.
  static const double ringDuration = 6;

  /// Halkanın tam parlaklığa çıkma süresi.
  static const double ringRise = 0.15;

  /// Halka degradesi durakları (saydam, beyaz, saydam).
  static const List<double> ringStops = [0.78, 0.9, 1];

  /// Halka dalgaları.
  static const List<NurOrguRingSpec> rings = [
    NurOrguRingSpec(star: 0, start: 0),
    NurOrguRingSpec(star: 0, start: 1.8),
    NurOrguRingSpec(star: 0, start: 3.6),
    NurOrguRingSpec(star: 1, start: 22),
    NurOrguRingSpec(star: 1, start: 23.8),
  ];

  /// Yol ışığı lekesinin belirme/sönme süresi.
  static const double blobFade = 0.5;

  /// Yol ışığı lekesinin degrade durakları ve saydamlıkları.
  static const List<double> blobStops = [0, 0.55, 1];

  /// Yol ışığı lekesinin degrade saydamlıkları.
  static const List<double> blobAlphas = [1, 0.55, 0];

  /// Yol ışıkları.
  static const List<NurOrguPathSpec> paths = [
    NurOrguPathSpec(
      from: (-50, 468),
      to: (180, 468),
      start: 7,
      end: 10.5,
      radius: 46,
    ),
    NurOrguPathSpec(
      from: (180, 468),
      to: (440, 468),
      start: 10.5,
      end: 14,
      radius: 46,
    ),
    NurOrguPathSpec(
      from: (180, 468),
      to: (480, 168),
      start: 10.5,
      end: 14.5,
      radius: 46,
    ),
    NurOrguPathSpec(
      from: (180, 468),
      to: (180, -60),
      start: 10.5,
      end: 14.5,
      radius: 46,
    ),
    NurOrguPathSpec(
      from: (324, 900),
      to: (324, -60),
      start: 28,
      end: 33,
      radius: 40,
    ),
    NurOrguPathSpec(
      from: (36, 756),
      to: (436, 356),
      start: 29,
      end: 34.5,
      radius: 40,
    ),
  ];

  /// Şerit süpürmesi.
  static const NurOrguSweepSpec sweep = NurOrguSweepSpec(
    start: 16,
    end: 23,
    fade: 0.8,
    angle: 24,
    pivot: (195, 422),
    fromX: -520,
    toX: 640,
    y: -400,
    width: 170,
    height: 1700,
  );

  /// Yıldız parıltısının, iki biçimin üst üste geldiği aralıklara yaklaşırken
  /// sönme ve oradan çıkınca belirme süresi.
  static const double sparkleFade = 0.5;

  /// İki büyük Nur yıldızı.
  static const List<NurOrguStarSpec> nurStars = [
    NurOrguStarSpec(
      x: 324,
      y: 180,
      scale: 0.4,
      glowRadius: 96,
      spin: 1,
      ringRadius: 780,
    ),
    NurOrguStarSpec(
      x: 108,
      y: 612,
      scale: 0.22,
      glowRadius: 53,
      spin: -1,
      ringRadius: 720,
    ),
  ];

  // Yıldızların hareketi ve zemine kaynaşması: kullanıcı kararı 2026-12-14,
  // tuvalden bilinçli sapma (yavaş ve zemine kaynaşık yıldızlar). Tuval
  // değerleri: tur 120 sn; darbe 0,35/1,2 sn doğrusal, 1,09 ölçek; parıltı
  // .3 → 1 (keyTimes .42/.5/.58); yıldızlar tam saydam ve zemin rengiyle
  // karışmamış. Işık biçimlerinin (halka, yol, süpürme) zamanlaması değişmez.

  /// Nur yıldızının bir tam turu (sn).
  static const double nurStarTurn = 300;

  /// Halka çıkarken yıldızın ölçek darbesi: yükselme ve bitiş anı. Bitiş,
  /// aynı yıldızın art arda iki halkası arasındaki süreyi (1,8 sn) aşmaz;
  /// darbeler birbirine karışmaz.
  static const double pulseRise = 0.8;

  /// Darbenin bittiği an (halka başlangıcından itibaren).
  static const double pulseFall = 1.8;

  /// Darbenin tepe ölçeği.
  static const double pulseScale = 1.045;

  /// Darbenin yükselme ve sönme eğrisi (`cubic-bezier`; iki uçta yumuşak).
  static const List<double> pulseEase = [0.45, 0, 0.55, 1];

  /// Işıma dairesinin darbesiz saydamlığı (tepede 1).
  static const double pulseGlowBase = 0.7;

  /// Yıldız yüzey renklerinin zemin rengine (`IyCamZeminLook.starTint`)
  /// karışma oranı (0 karışmaz, 1 tamamen zemin rengi).
  static const double starBlend = 0.35;

  /// Nur yıldızlarının (gövde ve dış çizgi) genel saydamlığı.
  static const double nurStarOpacity = 0.82;

  /// Faset yıldızların genel saydamlığı (parıltıyla çarpılır).
  static const double facetStarOpacity = 0.72;

  /// Faset yüzeylerin dikiş çizgisi kalınlığı (motif biriminde).
  static const double facetStrokeWidth = 0.5;

  /// Gündüz yıldız dış çizgisinin ekrandaki kalınlığı.
  static const double outlineWidth = 1;

  /// Kafes düğümlerindeki küçük faset yıldızlar.
  static const List<NurOrguBlinkSpec> facetStars = [
    NurOrguBlinkSpec(x: 144, y: 216, scale: 0.07, period: 5.0, offset: 0),
    NurOrguBlinkSpec(x: 288, y: 72, scale: 0.06, period: 6.3, offset: 1.7),
    NurOrguBlinkSpec(x: 72, y: 360, scale: 0.06, period: 7.6, offset: 3.4),
    NurOrguBlinkSpec(x: 360, y: 432, scale: 0.07, period: 8.9, offset: 0.1),
    NurOrguBlinkSpec(x: 216, y: 576, scale: 0.08, period: 6.2, offset: 1.8),
    NurOrguBlinkSpec(x: 288, y: 720, scale: 0.06, period: 7.5, offset: 3.5),
    NurOrguBlinkSpec(x: 72, y: 792, scale: 0.06, period: 8.8, offset: 0.2),
    NurOrguBlinkSpec(x: 360, y: 648, scale: 0.06, period: 6.1, offset: 1.9),
    NurOrguBlinkSpec(x: 144, y: 504, scale: 0.05, period: 7.4, offset: 3.6),
  ];

  /// Faset yıldız parıltısı: taban ve tepe saydamlığı.
  static const double twinkleBase = 0.45;

  /// Parıltının tepe saydamlığı.
  static const double twinklePeak = 0.8;

  /// Parıltının döngü içindeki anları: yükselmeye başlar, tepe, söner.
  static const List<double> twinkleKeyTimes = [0.38, 0.5, 0.62];

  /// Parıltı döngülerinin yavaşlatma çarpanı: her faset yıldızın döngüsü
  /// ([NurOrguBlinkSpec.period]) ve ötelemesi bu kadar uzar.
  static const double twinkleSlowdown = 1.8;

  /// Hatemler (8 köşeli yıldız konturu).
  static const List<NurOrguBlinkSpec> hatems = [
    NurOrguBlinkSpec(x: 108, y: 180, period: 7, offset: 0),
    NurOrguBlinkSpec(x: 252, y: 324, period: 8.5, offset: 2),
    NurOrguBlinkSpec(x: 180, y: 756, period: 10, offset: 4),
    NurOrguBlinkSpec(x: 324, y: 540, period: 11.5, offset: 6),
  ];

  /// Hatem yarıçapı ve çizgi kalınlığı.
  static const double hatemRadius = 13;

  /// Hatem çizgi kalınlığı.
  static const double hatemStrokeWidth = 1.2;

  /// Hatem saydamlığı: döngü başı/sonu ve ortası.
  static const List<double> hatemOpacity = [0.35, 0.9];

  /// Vinyet: merkez (nesne kutusuna göre), yarıçap ve saydam durak.
  static const double vignetteCx = 0.5;

  /// Vinyet merkezi, dikey.
  static const double vignetteCy = 0.45;

  /// Vinyet yarıçapı (nesne kutusuna göre; elips).
  static const double vignetteR = 0.75;

  /// Vinyetin saydam kaldığı son durak.
  static const double vignetteStop = 0.55;
}
