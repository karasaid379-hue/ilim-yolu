import 'package:xml/xml.dart';

import 'generator.dart' show SvgKodException;

// SVG güvenlik denetimi (B6-V1, ADR 0014 eki).
//
// Güvenilmeyen bir SVG'den kod üretilmez: kaynak önce bu denetimden geçer.
// Denetim izin listesi üzerine kuruludur; listede olmayan her öğe ve
// öznitelik üretimi durdurur. Ayrıştırıcı dış kaynak yüklemez ve varlık
// (entity) çözümlemez: DOCTYPE, varlık tanımı, CDATA ve işlem
// yönergeleri daha ayrıştırmadan önce reddedilir.

/// Boyut ve karmaşıklık sınırları (değerler örnek sayfadan sonra ayarlanır).
class SvgLimits {
  /// Sınırları oluşturur.
  const SvgLimits({
    this.maxBytes = 64 * 1024,
    this.maxPathCommands = 2000,
    this.maxElements = 500,
    this.maxDepth = 8,
  });

  /// Dosya başına en çok bayt (UTF-8).
  final int maxBytes;

  /// Path başına en çok komut sayısı.
  final int maxPathCommands;

  /// Dosya başına en çok öğe sayısı.
  final int maxElements;

  /// En çok iç içelik düzeyi (kök `svg` = 1).
  final int maxDepth;
}

/// Denetim profili.
enum SvgProfile {
  /// Tam figürler (`design/assets/avatars`): atıf bilgisi taşıyan bir kaynak
  /// için kısıtlı bir `metadata` bloğuna izin verilir.
  figure(allowMetadata: true),

  /// Avatar parçaları (`design/assets/avatar-parts`): `metadata` yok.
  part(allowMetadata: false);

  const SvgProfile({required this.allowMetadata});

  /// `metadata` öğesine izin var mı.
  final bool allowMetadata;
}

/// Güvenlik denetimi ihlali.
class SvgSecurityException extends SvgKodException {
  /// İhlal iletisiyle oluşturur.
  SvgSecurityException(super.message);

  @override
  String toString() => 'SvgSecurityException: $message';
}

/// Başarılı bir denetimin ölçümleri (sınırları ayarlamak ve raporlamak için).
class SvgAuditResult {
  /// Ölçümleri oluşturur.
  SvgAuditResult({
    required this.bytes,
    required this.elementCount,
    required this.maxDepth,
    required this.maxPathCommands,
    required this.elementNames,
    required this.attributeNames,
  });

  /// UTF-8 bayt sayısı.
  final int bytes;

  /// Toplam öğe sayısı (metadata altındakiler dahil).
  final int elementCount;

  /// Ulaşılan en büyük iç içelik.
  final int maxDepth;

  /// Bir path'teki en büyük komut sayısı.
  final int maxPathCommands;

  /// Kullanılan öğe adları.
  final Set<String> elementNames;

  /// Kullanılan öznitelik adları.
  final Set<String> attributeNames;
}

/// İzin verilen çizim öğeleri.
const Set<String> kAllowedSvgElements = {
  'svg',
  'g',
  'path',
  'circle',
  'ellipse',
  'rect',
  'polygon',
  'polyline',
  'line',
  'defs',
  'linearGradient',
  'radialGradient',
  'stop',
  'clipPath',
  'mask',
  'use',
};

/// Yalnızca figür profilinde, `metadata` altında izin verilen öğeler.
const Set<String> _metadataElements = {
  'rdf:RDF',
  'rdf:Description',
  'dc:title',
  'dc:creator',
  'dc:source',
  'dc:rights',
  'dcterms:license',
};

/// Çizim öğelerinde izin verilen öznitelikler.
const Set<String> kAllowedSvgAttributes = {
  'xmlns',
  'viewBox',
  'width',
  'height',
  'id',
  'd',
  'cx',
  'cy',
  'r',
  'rx',
  'ry',
  'x',
  'y',
  'x1',
  'y1',
  'x2',
  'y2',
  'fx',
  'fy',
  'points',
  'offset',
  'transform',
  'gradientTransform',
  'gradientUnits',
  'spreadMethod',
  'maskUnits',
  'maskContentUnits',
  'clipPathUnits',
  'fill',
  'fill-opacity',
  'fill-rule',
  'clip-rule',
  'stroke',
  'stroke-width',
  'stroke-linecap',
  'stroke-linejoin',
  'stroke-miterlimit',
  'stroke-opacity',
  'stop-color',
  'stop-opacity',
  'opacity',
  'mask',
  'clip-path',
  'style',
  'shape-rendering',
  'href',
  'xlink:href',
};

const Map<String, String> _knownNamespaces = {
  'xmlns': 'http://www.w3.org/2000/svg',
  'xmlns:xlink': 'http://www.w3.org/1999/xlink',
  'xmlns:rdf': 'http://www.w3.org/1999/02/22-rdf-syntax-ns#',
  'xmlns:xsi': 'http://www.w3.org/2001/XMLSchema-instance',
  'xmlns:dc': 'http://purl.org/dc/elements/1.1/',
  'xmlns:dcterms': 'http://purl.org/dc/terms/',
};

final RegExp _idPattern = RegExp(r'^[A-Za-z_][A-Za-z0-9_.-]*$');
final RegExp _urlCall = RegExp(r'url\(', caseSensitive: false);
final RegExp _internalUrl = RegExp(
  r'url\(\s*#([A-Za-z_][A-Za-z0-9_.-]*)\s*\)',
  caseSensitive: false,
);
final RegExp _dataChars = RegExp(r'^[0-9A-Za-z\s,.+\-]*$');
final RegExp _transformPattern = RegExp(
  r'^\s*((translate|scale|rotate|matrix|skewX|skewY)\s*\([0-9\s,.eE+\-]*\)\s*,?\s*)+$',
);
final RegExp _pathCommand = RegExp('[MmLlHhVvCcSsQqTtAaZz]');
final RegExp _badValue = RegExp(
  r'(javascript:|data:|vbscript:|@import|file:|https?:|//|expression\s*\()',
  caseSensitive: false,
);
// Yalnızca beş adlı varlık ve sayısal karakter başvurusu serbesttir.
final RegExp _ampersand = RegExp(
  r'&(?!(amp|lt|gt|quot|apos|#[0-9]{1,7}|#x[0-9A-Fa-f]{1,6});)',
);
final RegExp _viewBoxNumber = RegExp(r'^[0-9.\s,\-]+$');

/// [svg] kaynağını denetler; ihlalde [SvgSecurityException] atar.
///
/// [source] yalnızca ileti içindir.
SvgAuditResult auditSvg(
  String svg, {
  required String source,
  SvgProfile profile = SvgProfile.figure,
  SvgLimits limits = const SvgLimits(),
}) {
  Never fail(String message) => throw SvgSecurityException('$source: $message');

  // 1) Ham metin: ayrıştırmadan önce.
  final bytes = _utf8Length(svg);
  if (bytes > limits.maxBytes) {
    fail('dosya ${limits.maxBytes} bayttan büyük ($bytes bayt)');
  }
  final lower = svg.toLowerCase();
  if (lower.contains('<!doctype')) {
    fail('DOCTYPE bildirimi yasak');
  }
  if (lower.contains('<!entity')) {
    fail('entity (varlık) tanımı yasak');
  }
  if (lower.contains('<![cdata[')) {
    fail('CDATA bölümü yasak');
  }
  for (final m in RegExp('<!').allMatches(svg)) {
    if (!svg.startsWith('<!--', m.start)) {
      fail('<! ile başlayan bildirim yasak');
    }
  }
  for (final m in RegExp(r'<\?').allMatches(svg)) {
    if (m.start != 0 || !svg.startsWith('<?xml ', 0)) {
      fail('işlem yönergesi (<?...?>) yasak');
    }
  }
  if (_ampersand.hasMatch(svg)) {
    fail('tanımsız varlık başvurusu (&...;) yasak');
  }

  // 2) Ayrıştırma. Ayrıştırıcı dış kaynak yüklemez ve varlık çözümlemez.
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(svg);
  } on XmlException catch (e) {
    fail('XML ayrıştırılamadı: ${e.message}');
  }

  XmlElement? root;
  for (final node in doc.children) {
    switch (node.nodeType) {
      case XmlNodeType.DECLARATION || XmlNodeType.COMMENT:
        break;
      case XmlNodeType.TEXT:
        if ((node as XmlText).value.trim().isNotEmpty) {
          fail('kök dışında metin yasak');
        }
      case XmlNodeType.ELEMENT:
        if (root != null) fail('birden çok kök öğe');
        root = node as XmlElement;
      default:
        fail('beklenmeyen düğüm türü: ${node.nodeType.name}');
    }
  }
  if (root == null || root.name.qualified != 'svg') {
    fail('kök öğe svg olmalı');
  }

  final ids = <String>{};
  final references = <String>[];
  final elementNames = <String>{};
  final attributeNames = <String>{};
  var elementCount = 0;
  var maxDepth = 0;
  var maxCommands = 0;

  void checkValue(String attr, String value, {required bool inMetadata}) {
    if (_urlCall.hasMatch(value)) {
      final calls = _urlCall.allMatches(value).length;
      final internal = _internalUrl.allMatches(value).toList();
      if (internal.length != calls) {
        fail('$attr: yalnızca iç url(#kimlik) serbest');
      }
      references.addAll(internal.map((m) => m.group(1)!));
    }
    if (_badValue.hasMatch(value)) {
      fail('$attr: yasaklı içerik (dış bağlantı, betik ya da @import)');
    }
  }

  void checkStyle(String value) {
    for (final decl in value.split(';')) {
      final trimmed = decl.trim();
      if (trimmed.isEmpty) continue;
      final parts = trimmed.split(':');
      final prop = parts.first.trim().toLowerCase();
      final val = parts.skip(1).join(':').trim().toLowerCase();
      if (parts.length != 2 ||
          prop != 'mask-type' ||
          (val != 'luminance' && val != 'alpha')) {
        fail('style: yalnızca mask-type:luminance|alpha serbest');
      }
    }
  }

  void walk(XmlElement el, int depth, {required bool inMetadata}) {
    elementCount++;
    if (elementCount > limits.maxElements) {
      fail('öğe sayısı ${limits.maxElements} sınırını aştı');
    }
    if (depth > limits.maxDepth) {
      fail('iç içelik ${limits.maxDepth} sınırını aştı');
    }
    if (depth > maxDepth) maxDepth = depth;

    final name = el.name.qualified;
    elementNames.add(name);
    if (inMetadata) {
      if (!_metadataElements.contains(name)) {
        fail('metadata içinde izin verilmeyen öğe: <$name>');
      }
    } else if (name == 'metadata') {
      if (!profile.allowMetadata) fail('<metadata> bu profilde yasak');
    } else if (!kAllowedSvgElements.contains(name)) {
      fail('izin verilmeyen öğe: <$name>');
    }

    for (final attr in el.attributes) {
      final an = attr.name.qualified;
      final value = attr.value;
      attributeNames.add(an);
      if (an.toLowerCase().startsWith('on')) {
        fail('olay özniteliği yasak: $an');
      }
      if (an == 'xmlns' || an.startsWith('xmlns:')) {
        final known = _knownNamespaces[an];
        if (known == null || known != value) {
          fail('bilinmeyen ad alanı bildirimi: $an');
        }
        if (an != 'xmlns' && an != 'xmlns:xlink' && !profile.allowMetadata) {
          fail('$an bu profilde yasak');
        }
        continue;
      }
      if (inMetadata) {
        if (an == 'xsi:type' && value == 'dcterms:URI') continue;
        fail('metadata içinde izin verilmeyen öznitelik: $an');
      }
      if (!kAllowedSvgAttributes.contains(an)) {
        fail('izin verilmeyen öznitelik: $an (<$name>)');
      }
      if (an == 'href' || an == 'xlink:href') {
        if (name != 'use') fail('$an yalnızca <use> üzerinde serbest');
        final m = RegExp(r'^#([A-Za-z_][A-Za-z0-9_.-]*)$').firstMatch(value);
        if (m == null) fail('$an: yalnızca iç #kimlik serbest');
        references.add(m.group(1)!);
        continue;
      }
      checkValue(an, value, inMetadata: inMetadata);
      switch (an) {
        case 'id':
          if (!_idPattern.hasMatch(value)) fail('geçersiz id: $value');
          if (!ids.add(value)) fail('yinelenen id: $value');
        case 'style':
          checkStyle(value);
        case 'transform' || 'gradientTransform':
          if (!_transformPattern.hasMatch(value)) {
            fail('$an: desteklenmeyen dönüşüm');
          }
        case 'points':
          if (!_dataChars.hasMatch(value)) fail('points: geçersiz karakter');
        case 'd':
          if (!RegExp(r'^[0-9A-Za-z\s,.+\-]*$').hasMatch(value)) {
            fail('d: geçersiz karakter');
          }
          final count = _pathCommand.allMatches(value).length;
          if (count > limits.maxPathCommands) {
            fail('path ${limits.maxPathCommands} komut sınırını aştı');
          }
          if (count > maxCommands) maxCommands = count;
      }
    }

    final isMetadata = name == 'metadata';
    for (final child in el.children) {
      switch (child.nodeType) {
        case XmlNodeType.ELEMENT:
          walk(
            child as XmlElement,
            depth + 1,
            inMetadata: inMetadata || isMetadata,
          );
        case XmlNodeType.COMMENT:
          break;
        case XmlNodeType.TEXT:
          final text = (child as XmlText).value;
          if (!inMetadata && text.trim().isNotEmpty) {
            fail('<$name> içinde metin yasak');
          }
          if (inMetadata && text.length > 1000) {
            fail('metadata metni 1000 karakterden uzun');
          }
        default:
          fail('beklenmeyen düğüm türü: ${child.nodeType.name}');
      }
    }
  }

  walk(root, 1, inMetadata: false);

  for (final ref in references) {
    if (!ids.contains(ref)) fail('var olmayan iç başvuru: #$ref');
  }

  return SvgAuditResult(
    bytes: bytes,
    elementCount: elementCount,
    maxDepth: maxDepth,
    maxPathCommands: maxCommands,
    elementNames: elementNames,
    attributeNames: attributeNames,
  );
}

int _utf8Length(String s) {
  var n = 0;
  for (final r in s.runes) {
    n += r < 0x80
        ? 1
        : r < 0x800
        ? 2
        : r < 0x10000
        ? 3
        : 4;
  }
  return n;
}

/// `viewBox="0 0 N N"` değerini [expected] ile karşılaştırır (parça modu).
///
/// Kök öğede `viewBox` yoksa ya da `0 0 expected expected` değilse
/// [SvgSecurityException] atar.
void requireViewBox(String svg, int expected, {required String source}) {
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(svg);
  } on XmlException catch (e) {
    throw SvgSecurityException('$source: XML ayrıştırılamadı: ${e.message}');
  }
  for (final attr in ['width', 'height']) {
    final v = doc.rootElement.getAttribute(attr);
    if (v == null) continue;
    final n = double.tryParse(v.trim().replaceFirst(RegExp(r'px$'), ''));
    if (n != expected) {
      throw SvgSecurityException(
        '$source: $attr yoksa serbest, varsa $expected olmalı (bulunan: "$v")',
      );
    }
  }
  final vb = doc.rootElement.getAttribute('viewBox');
  if (vb == null || !_viewBoxNumber.hasMatch(vb)) {
    throw SvgSecurityException(
      '$source: viewBox zorunlu ve "0 0 $expected $expected" olmalı',
    );
  }
  final nums = vb.trim().split(RegExp(r'[\s,]+')).map(double.tryParse).toList();
  if (nums.length != 4 ||
      nums[0] != 0 ||
      nums[1] != 0 ||
      nums[2] != expected ||
      nums[3] != expected) {
    throw SvgSecurityException(
      '$source: viewBox "0 0 $expected $expected" olmalı (bulunan: "$vb")',
    );
  }
}
