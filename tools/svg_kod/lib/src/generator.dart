import 'package:vector_graphics_compiler/vector_graphics_compiler.dart' as vg;

import 'svg_security.dart';

/// Üretilen kodun başlığı; güncellik denetimi bu satıra da bakar.
const generatedHeader = '// GENERATED CODE - DO NOT MODIFY BY HAND.';

/// Desteklenmeyen bir SVG özelliği kullanıldığında fırlatılır.
class SvgKodException implements Exception {
  /// Hata iletisiyle oluşturur.
  SvgKodException(this.message);

  /// İleti.
  final String message;

  @override
  String toString() => 'SvgKodException: $message';
}

/// `kiz-basortulu` → `kizBasortulu`.
String dartNameFor(String fileBase) {
  final parts = fileBase
      .split(RegExp('[^A-Za-z0-9]+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) throw SvgKodException('Geçersiz ad: $fileBase');
  final buffer = StringBuffer(parts.first.toLowerCase());
  for (final part in parts.skip(1)) {
    buffer
      ..write(part[0].toUpperCase())
      ..write(part.substring(1).toLowerCase());
  }
  final name = buffer.toString();
  return RegExp('^[0-9]').hasMatch(name) ? 'v$name' : name;
}

/// Sayıyı en çok 3 ondalıkla ve sondaki sıfırlar atılmış olarak yazar.
String formatNumber(double v) {
  if (v.isNaN || v.isInfinite) {
    throw SvgKodException('Sonlu olmayan sayı: $v');
  }
  var s = v.toStringAsFixed(3);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  if (s == '-0') s = '0';
  return s;
}

String _color(vg.Color c) =>
    'Color(0x${(c.value & 0xFFFFFFFF).toRadixString(16).toUpperCase().padLeft(8, '0')})';

String _list(Iterable<double> values) =>
    '<double>[${values.map(formatNumber).join(', ')}]';

String _blend(vg.BlendMode mode) => 'BlendMode.${mode.name}';

String _tile(vg.TileMode? mode) =>
    'TileMode.${(mode ?? vg.TileMode.clamp).name}';

String _shader(vg.Gradient shader, {String Function(vg.Color) color = _color}) {
  final colors = '<Color>[${shader.colors!.map(color).join(', ')}]';
  final stops = _list(shader.offsets!);
  if (shader is vg.LinearGradient) {
    return 'Gradient.linear(Offset(${formatNumber(shader.from.x)}, ${formatNumber(shader.from.y)}), '
        'Offset(${formatNumber(shader.to.x)}, ${formatNumber(shader.to.y)}), '
        '$colors, $stops, ${_tile(shader.tileMode)})';
  }
  if (shader is vg.RadialGradient) {
    final focal = shader.focalPoint;
    final matrix = shader.transform;
    final m = matrix == null || matrix == vg.AffineMatrix.identity
        ? 'null'
        : 'Float64List.fromList(${_list(matrix.toMatrix4())})';
    final focalArgs = focal == null
        ? ''
        : ', Offset(${formatNumber(focal.x)}, ${formatNumber(focal.y)}), 0';
    return 'Gradient.radial(Offset(${formatNumber(shader.center.x)}, ${formatNumber(shader.center.y)}), '
        '${formatNumber(shader.radius)}, $colors, $stops, ${_tile(shader.tileMode)}, $m$focalArgs)';
  }
  throw SvgKodException('Desteklenmeyen gradyan: ${shader.runtimeType}');
}

String fillPaintCode(
  vg.Paint paint, {
  String Function(vg.Color) color = _color,
}) {
  final fill = paint.fill!;
  final b = StringBuffer('Paint()..style = PaintingStyle.fill');
  b.write('..color = ${color(fill.color)}');
  if (paint.blendMode != vg.BlendMode.srcOver) {
    b.write('..blendMode = ${_blend(paint.blendMode)}');
  }
  if (fill.shader != null) {
    b.write('..shader = ${_shader(fill.shader!, color: color)}');
  }
  return b.toString();
}

String strokePaintCode(
  vg.Paint paint, {
  String Function(vg.Color) color = _color,
}) {
  final stroke = paint.stroke!;
  final b = StringBuffer('Paint()..style = PaintingStyle.stroke');
  b.write('..color = ${color(stroke.color)}');
  b.write('..strokeWidth = ${formatNumber(stroke.width ?? 1)}');
  b.write('..strokeCap = StrokeCap.${(stroke.cap ?? vg.StrokeCap.butt).name}');
  b.write(
    '..strokeJoin = StrokeJoin.${(stroke.join ?? vg.StrokeJoin.miter).name}',
  );
  b.write('..strokeMiterLimit = ${formatNumber(stroke.miterLimit ?? 4)}');
  if (paint.blendMode != vg.BlendMode.srcOver) {
    b.write('..blendMode = ${_blend(paint.blendMode)}');
  }
  if (stroke.shader != null) {
    b.write('..shader = ${_shader(stroke.shader!, color: color)}');
  }
  return b.toString();
}

/// `vector_graphics_compiler` ile ayrıştırır ve desteklenmeyenleri eler.
vg.VectorInstructions parseVectorInstructions(
  String svg, {
  required String name,
  required String source,
}) {
  final vg.VectorInstructions ins;
  try {
    // Üst veri çizimi etkilemez; ayrıştırıcıyı uyarmaması için atılır.
    final drawable = svg.replaceAll(
      RegExp(r'<metadata[\s>][\s\S]*?</metadata>'),
      '',
    );
    ins = vg.parseWithoutOptimizers(
      drawable,
      key: name,
      warningsAsErrors: true,
    );
  } on Object catch (e) {
    throw SvgKodException('$source ayrıştırılamadı: $e');
  }
  if (ins.text.isNotEmpty ||
      ins.images.isNotEmpty ||
      ins.vertices.isNotEmpty ||
      ins.patternData.isNotEmpty) {
    throw SvgKodException(
      '$source metin, görüntü, desen veya köşe nesnesi içeriyor; desteklenmiyor',
    );
  }
  for (final p in ins.paints) {
    if (p.filterBlurX != null || p.filterBlurY != null) {
      throw SvgKodException('$source bulanıklık içeriyor; desteklenmiyor');
    }
  }
  return ins;
}

/// Yol listesini `final List<Path> [pathsVar] = ...` olarak yazar.
void writePathList(StringBuffer b, vg.VectorInstructions ins, String pathsVar) {
  b.writeln('final List<Path> $pathsVar = <Path>[');
  for (final path in ins.paths) {
    final verbs = StringBuffer();
    final coords = <double>[];
    for (final c in path.commands) {
      switch (c) {
        case vg.MoveToCommand():
          verbs.write('M');
          coords.addAll([c.x, c.y]);
        case vg.LineToCommand():
          verbs.write('L');
          coords.addAll([c.x, c.y]);
        case vg.CubicToCommand():
          verbs.write('C');
          coords.addAll([c.x1, c.y1, c.x2, c.y2, c.x3, c.y3]);
        case vg.CloseCommand():
          verbs.write('Z');
        default:
          throw SvgKodException('Bilinmeyen yol komutu: ${c.runtimeType}');
      }
    }
    final evenOdd = path.fillType == vg.PathFillType.evenOdd;
    b.writeln(
      "  buildVectorPath('$verbs', ${_list(coords)}${evenOdd ? ', evenOdd: true' : ''}),",
    );
  }
  b
    ..writeln('];')
    ..writeln();
}

/// Çizim komutlarını `canvas` çağrılarına çevirir.
void writeDrawCommands(
  StringBuffer b,
  vg.VectorInstructions ins, {
  required String source,
  required String pathsVar,
  required String fillsVar,
  required String strokesVar,
}) {
  for (final c in ins.commands) {
    switch (c.type) {
      case vg.DrawCommandType.path:
        final paint = ins.paints[c.paintId!];
        if (paint.fill != null) {
          b.writeln(
            '  canvas.drawPath($pathsVar[${c.objectId}], $fillsVar[${c.paintId}]!);',
          );
        }
        if (paint.stroke != null) {
          b.writeln(
            '  canvas.drawPath($pathsVar[${c.objectId}], $strokesVar[${c.paintId}]!);',
          );
        }
      case vg.DrawCommandType.saveLayer:
        b.writeln('  canvas.saveLayer(null, $fillsVar[${c.paintId}]!);');
      case vg.DrawCommandType.restore:
        b.writeln('  canvas.restore();');
      case vg.DrawCommandType.clip:
        b
          ..writeln('  canvas.save();')
          ..writeln('  canvas.clipPath($pathsVar[${c.objectId}]);');
      case vg.DrawCommandType.mask:
        b.writeln('  canvas.saveLayer(null, vectorMaskPaint);');
      case vg.DrawCommandType.vertices ||
          vg.DrawCommandType.text ||
          vg.DrawCommandType.image ||
          vg.DrawCommandType.pattern ||
          vg.DrawCommandType.textPosition:
        throw SvgKodException('$source: ${c.type.name} komutu desteklenmiyor');
    }
  }
}

/// [svg] kaynağından bir Dart dosyası üretir.
///
/// [name] dosya adının gövdesidir (ör. `kiz-basortulu`); [source] başlıkta
/// gösterilen kaynak yoludur; [vectorArtImport] `VectorArt` sınıfının
/// içe aktarma yoludur. Çıktı yalnızca girdiye bağlıdır (deterministik).
///
/// Kaynak önce [auditSvg] güvenlik denetiminden geçer ([SvgProfile.figure]).
String generateDart({
  required String svg,
  required String name,
  required String source,
  String vectorArtImport = '../vector_art.dart',
}) {
  auditSvg(svg, source: source, profile: SvgProfile.figure);
  final ins = parseVectorInstructions(svg, name: name, source: source);
  final id = dartNameFor(name);

  final b = StringBuffer()
    ..writeln(generatedHeader)
    ..writeln('// Kaynak: $source (tool/svg_kod ile üretildi).');
  final rights = RegExp(r'<dc:rights>([^<]*)</dc:rights>').firstMatch(svg);
  if (rights != null) {
    b.writeln(
      '// Atıf: ${rights.group(1)!.replaceAll(RegExp(r'[\r\n\u2028\u2029]'), ' ')}',
    );
  }
  b
    ..writeln('// ignore_for_file: type=lint')
    ..writeln('// dart format off')
    ..writeln()
    ..writeln("import 'dart:typed_data';")
    ..writeln("import 'dart:ui';")
    ..writeln()
    ..writeln("import '$vectorArtImport';")
    ..writeln()
    ..writeln('/// `$source` çizimi.')
    ..writeln(
      'const VectorArt ${id}Art = VectorArt(${formatNumber(ins.width)}, '
      '${formatNumber(ins.height)}, _paint$id);',
    )
    ..writeln();

  writePathList(b, ins, '_paths$id');

  // Boyalar: dolgu ve çizgi ayrı listelerde (aynı dizin).
  b.writeln('final List<Paint?> _fills$id = <Paint?>[');
  for (final p in ins.paints) {
    b.writeln('  ${p.fill == null ? 'null' : '(${fillPaintCode(p)})'},');
  }
  b
    ..writeln('];')
    ..writeln()
    ..writeln('final List<Paint?> _strokes$id = <Paint?>[');
  for (final p in ins.paints) {
    b.writeln('  ${p.stroke == null ? 'null' : '(${strokePaintCode(p)})'},');
  }
  b
    ..writeln('];')
    ..writeln();

  // Komutlar.
  b.writeln('void _paint$id(Canvas canvas) {');
  writeDrawCommands(
    b,
    ins,
    source: source,
    pathsVar: '_paths$id',
    fillsVar: '_fills$id',
    strokesVar: '_strokes$id',
  );
  b.writeln('}');
  return b.toString();
}

/// Üretilen sanat sözlüğü dosyası. [names] dosya gövdeleridir (sıralı).
String generateIndex({
  required List<String> names,
  required String mapName,
  String vectorArtImport = '../vector_art.dart',
}) {
  final sorted = [...names]..sort();
  final b = StringBuffer()
    ..writeln(generatedHeader)
    ..writeln('// ignore_for_file: type=lint')
    ..writeln('// dart format off')
    ..writeln()
    ..writeln("import '$vectorArtImport';");
  for (final n in sorted) {
    b.writeln("import '$n.g.dart';");
  }
  b
    ..writeln()
    ..writeln('/// Dosya adı gövdesi → çizim.')
    ..writeln('const Map<String, VectorArt> $mapName = <String, VectorArt>{');
  for (final n in sorted) {
    b.writeln("  '$n': ${dartNameFor(n)}Art,");
  }
  b.writeln('};');
  return b.toString();
}
