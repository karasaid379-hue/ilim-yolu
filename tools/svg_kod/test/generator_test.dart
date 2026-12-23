import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:svg_kod/svg_kod.dart';
import 'package:test/test.dart';

const _svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 50">
<metadata xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#" xmlns:dc="http://purl.org/dc/elements/1.1/"><rdf:RDF><rdf:Description><dc:rights>Atıf örneği</dc:rights></rdf:Description></rdf:RDF></metadata>
<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#ff0000"/><stop offset="1" stop-color="#0000ff"/></linearGradient>
<mask id="m"><circle cx="25" cy="25" r="20" fill="#fff"/></mask></defs>
<rect width="100" height="50" fill="url(#g)" mask="url(#m)"/>
<path d="M10 10L40 10L25 40Z" fill="#ffcc00" stroke="#112233" stroke-width="2" fill-rule="evenodd"/>
</svg>''';

void main() {
  test('dartNameFor kebab-case adı camelCase yapar', () {
    expect(dartNameFor('kiz-basortulu'), 'kizBasortulu');
    expect(dartNameFor('dede'), 'dede');
    expect(dartNameFor('3d-yildiz'), 'v3dYildiz');
  });

  test('formatNumber ondalıkları kırpar', () {
    expect(formatNumber(1.5), '1.5');
    expect(formatNumber(2), '2');
    expect(formatNumber(-0.0001), '0');
    expect(formatNumber(1.23456), '1.235');
  });

  test('çıktı deterministiktir', () {
    final a = generateDart(svg: _svg, name: 'ornek', source: 'x/ornek.svg');
    final b = generateDart(svg: _svg, name: 'ornek', source: 'x/ornek.svg');
    expect(a, b);
  });

  test('başlık, atıf, boya, maske ve yol kodu üretilir', () {
    final out = generateDart(svg: _svg, name: 'ornek', source: 'x/ornek.svg');
    expect(out, startsWith(generatedHeader));
    expect(out, contains('// Atıf: Atıf örneği'));
    expect(out, contains('// dart format off'));
    expect(out, contains('const VectorArt ornekArt = VectorArt(100, 50,'));
    expect(out, contains('Gradient.linear('));
    expect(out, contains('vectorMaskPaint'));
    expect(out, contains('evenOdd: true'));
    expect(out, contains('PaintingStyle.stroke'));
    expect(out, contains('canvas.restore();'));
  });

  test('indeks dosyası sıralı ve deterministiktir', () {
    final out = generateIndex(names: ['b-iki', 'a-bir'], mapName: 'sanat');
    expect(out.indexOf("'a-bir'"), lessThan(out.indexOf("'b-iki'")));
    expect(out, contains('const Map<String, VectorArt> sanat'));
    expect(out, contains('aBirArt'));
  });

  test('desteklenmeyen metin SvgKodException fırlatır', () {
    const withText =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><text x="1" y="5">a</text></svg>';
    expect(
      () => generateDart(svg: withText, name: 't', source: 't.svg'),
      throwsA(isA<SvgKodException>()),
    );
  });

  group('CLI', () {
    late Directory tmp;
    setUp(() {
      tmp = Directory.systemTemp.createTempSync('svg_kod_test');
      Directory(p.join(tmp.path, 'in')).createSync();
      File(p.join(tmp.path, 'in', 'ornek.svg')).writeAsStringSync(_svg);
    });
    tearDown(() => tmp.deleteSync(recursive: true));

    ProcessResult run(List<String> extra) =>
        Process.runSync(Platform.resolvedExecutable, [
          'run',
          'bin/svg_kod.dart',
          '--in',
          p.join(tmp.path, 'in'),
          '--out',
          p.join(tmp.path, 'out'),
          '--map',
          'sanat',
          ...extra,
        ]);

    test('yazar, sonra --check güncel der; değişince 1 ile çıkar', () {
      expect(run([]).exitCode, 0);
      expect(
        File(p.join(tmp.path, 'out', 'ornek.g.dart')).existsSync(),
        isTrue,
      );
      expect(
        File(p.join(tmp.path, 'out', 'index.g.dart')).existsSync(),
        isTrue,
      );
      expect(run(['--check']).exitCode, 0);
      File(p.join(tmp.path, 'out', 'ornek.g.dart'))
          .writeAsStringSync('// bozuk');
      expect(run(['--check']).exitCode, 1);
      File(p.join(tmp.path, 'out', 'artik.g.dart'))
          .writeAsStringSync('// artık');
      expect(run([]).exitCode, 0); // yazma modu artığı siler
      expect(
        File(p.join(tmp.path, 'out', 'artik.g.dart')).existsSync(),
        isFalse,
      );
    });
  });
}
