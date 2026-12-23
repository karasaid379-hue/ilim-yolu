import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:svg_kod/svg_kod.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

String svgOf(String body, {String attrs = 'viewBox="0 0 280 280"'}) =>
    '<svg xmlns="http://www.w3.org/2000/svg" $attrs>$body</svg>';

void expectViolation(
  String svg,
  String fragment, {
  SvgProfile profile = SvgProfile.part,
  SvgLimits limits = const SvgLimits(),
}) {
  expect(
    () => auditSvg(svg, source: 't.svg', profile: profile, limits: limits),
    throwsA(
      isA<SvgSecurityException>().having(
        (e) => e.message,
        'message',
        contains(fragment),
      ),
    ),
  );
}

void main() {
  group('izin verilenler', () {
    test('izin listesindeki bütün öğeler geçer', () {
      final svg = svgOf('''
<defs>
  <linearGradient id="lg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff"/></linearGradient>
  <radialGradient id="rg" cx=".5" cy=".5" r=".5"><stop offset="1" stop-color="#000"/></radialGradient>
  <clipPath id="cp"><rect width="10" height="10"/></clipPath>
  <mask id="mk" style="mask-type:luminance"><circle cx="5" cy="5" r="5" fill="#fff"/></mask>
  <path id="shape" d="M0 0L10 0L10 10Z"/>
</defs>
<g transform="translate(4 4) rotate(10 5 5)" clip-path="url(#cp)" mask="url(#mk)">
  <path d="M0 0L10 10" stroke="url(#lg)" fill="none"/>
  <circle cx="1" cy="1" r="1" fill="url(#rg)"/>
  <ellipse cx="1" cy="1" rx="2" ry="1"/>
  <rect x="1" y="1" width="2" height="2" rx="1"/>
  <polygon points="0,0 4,0 4,4"/>
  <polyline points="0,0 4,0 4,4" fill="none" stroke="#000"/>
  <line x1="0" y1="0" x2="5" y2="5" stroke="#000"/>
  <use href="#shape"/>
</g>''');
      final r = auditSvg(svg, source: 't.svg', profile: SvgProfile.part);
      expect(
        r.elementNames,
        containsAll(kAllowedSvgElements.difference({'use'}).union({'use'})),
      );
    });

    test('use yalnız iç #kimlik ile (xlink:href dahil)', () {
      auditSvg(
        svgOf(
          '<defs><path id="a" d="M0 0L1 1"/></defs><use xlink:href="#a"/>',
          attrs: 'viewBox="0 0 280 280" xmlns:xlink="http://www.w3.org/1999/xlink"',
        ),
        source: 't.svg',
      );
    });

    test('ölçümler raporlanır', () {
      final r = auditSvg(
        svgOf('<g><path d="M0 0L1 1L2 2Z"/></g>'),
        source: 't.svg',
      );
      expect(r.elementCount, 3);
      expect(r.maxDepth, 3);
      expect(r.maxPathCommands, 4);
      expect(r.bytes, greaterThan(50));
    });
  });

  group('yasak öğeler', () {
    for (final e in {
      'script': '<script>alert(1)</script>',
      'foreignObject': '<foreignObject width="1" height="1"/>',
      'image': '<image width="1" height="1" href="#x"/>',
      'text': '<text x="0" y="0">a</text>',
      'font': '<font/>',
      'style': '<style>rect{fill:red}</style>',
      'a': '<a href="#x"><rect width="1" height="1"/></a>',
      'animate':
          '<rect width="1" height="1"><animate attributeName="x"/></rect>',
      'filter': '<filter id="f"/>',
      'pattern': '<pattern id="pt"/>',
      'symbol': '<symbol id="s"/>',
      'iframe': '<iframe/>',
    }.entries) {
      test('<${e.key}> reddedilir', () {
        expectViolation(svgOf(e.value), 'izin verilmeyen öğe');
      });
    }

    test('kök svg dışında bir şey reddedilir', () {
      expectViolation('<g/>', 'kök öğe svg olmalı');
    });

    test('metadata parça profilinde yasak, figür profilinde serbest', () {
      const meta =
          '<metadata><rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"><rdf:Description/></rdf:RDF></metadata>';
      expectViolation(svgOf(meta), '<metadata> bu profilde yasak');
      expectViolation(svgOf(meta), 'metadata');
      auditSvg(
        '<svg xmlns="http://www.w3.org/2000/svg" xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#" viewBox="0 0 1 1">$meta</svg>',
        source: 't.svg',
        profile: SvgProfile.figure,
      );
    });

    test('metadata içinde beklenmeyen öğe reddedilir', () {
      expectViolation(
        svgOf('<metadata><script/></metadata>'),
        'metadata',
        profile: SvgProfile.figure,
      );
    });
  });

  group('yasak öznitelikler', () {
    test('on* olay öznitelikleri', () {
      for (final attr in ['onload', 'onclick', 'onmouseover', 'onerror']) {
        expectViolation(
          svgOf('<rect width="1" height="1" $attr="alert(1)"/>'),
          'olay özniteliği yasak',
        );
      }
    });

    test('dış href', () {
      expectViolation(
        svgOf('<use href="https://evil.example/x.svg#a"/>'),
        'yalnızca iç #kimlik',
      );
    });

    test('dış xlink:href', () {
      expectViolation(
        svgOf(
          '<use xlink:href="http://evil.example/x.svg#a"/>',
          attrs: 'viewBox="0 0 280 280" xmlns:xlink="http://www.w3.org/1999/xlink"',
        ),
        'yalnızca iç #kimlik',
      );
    });

    test('use dışında href', () {
      expectViolation(
        svgOf('<rect width="1" height="1" href="#a"/>'),
        'yalnızca <use>',
      );
    });

    test('iç #id dışındaki url(', () {
      for (final v in [
        'url(https://evil.example/a.svg#x)',
        'url(data:image/png;base64,AAAA)',
        'url(file:///etc/passwd)',
        'url("#a")',
        'url(a.png)',
      ]) {
        expectViolation(
          svgOf('<rect width="1" height="1" fill=\'$v\'/>'),
          'yalnızca iç url(#kimlik)',
        );
      }
    });

    test('var olmayan iç başvuru', () {
      expectViolation(
        svgOf('<rect width="1" height="1" fill="url(#yok)"/>'),
        'var olmayan iç başvuru',
      );
    });

    test('@import ve betik şemaları', () {
      expectViolation(
        svgOf('<rect width="1" height="1" fill="@import x"/>'),
        'yasaklı içerik',
      );
      expectViolation(
        svgOf('<rect width="1" height="1" fill="javascript:alert(1)"/>'),
        'yasaklı içerik',
      );
    });

    test('beklenmeyen CSS (style özniteliği)', () {
      expectViolation(
        svgOf('<rect width="1" height="1" style="fill:red"/>'),
        'yalnızca mask-type',
      );
      expectViolation(
        svgOf(
          '<rect width="1" height="1" style="mask-type:luminance;background:url(#x)"/>',
        ),
        'style',
      );
      auditSvg(
        svgOf(
          '<mask id="m" style="mask-type:alpha"><rect width="1" height="1"/></mask>',
        ),
        source: 't.svg',
      );
    });

    test('listede olmayan öznitelik', () {
      expectViolation(
        svgOf('<rect width="1" height="1" filter="url(#f)"/>'),
        'izin verilmeyen öznitelik',
      );
      expectViolation(
        svgOf('<rect width="1" height="1" class="x"/>'),
        'izin verilmeyen öznitelik',
      );
    });

    test('bilinmeyen ad alanı bildirimi', () {
      expectViolation(
        svgOf('', attrs: 'viewBox="0 0 1 1" xmlns:evil="http://evil.example/"'),
        'bilinmeyen ad alanı',
      );
    });

    test('geçersiz ya da yinelenen id', () {
      expectViolation(svgOf('<g id="a"/><g id="a"/>'), 'yinelenen id');
      expectViolation(svgOf('<g id="1a b"/>'), 'geçersiz id');
    });

    test('path ve dönüşüm içeriği', () {
      expectViolation(
        svgOf('<path d="M0 0 <script>"/>'),
        'd: geçersiz karakter',
      );
      expectViolation(
        svgOf('<path d="M0 0;alert(1)"/>'),
        'd: geçersiz karakter',
      );
      expectViolation(
        svgOf('<g transform="url(#a)"/>'),
        'desteklenmeyen dönüşüm',
      );
    });
  });

  group('XML güvenliği', () {
    test('DOCTYPE bildirimi yasak', () {
      expectViolation(
        '<!DOCTYPE svg><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1 1"/>',
        'DOCTYPE',
      );
      expectViolation(
        '<!doctype svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd"><svg xmlns="http://www.w3.org/2000/svg"/>',
        'DOCTYPE',
      );
    });

    test('entity tanımı yasak', () {
      expectViolation(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1 1"><!ENTITY a "b"/></svg>',
        'entity',
      );
    });

    test('sahte dış entity: ayrıştırıcı dosyayı yüklemez, denetim reddeder', () {
      final tmp = Directory.systemTemp.createTempSync('svg_kod_xxe');
      addTearDown(() => tmp.deleteSync(recursive: true));
      const marker = 'GIZLI-ICERIK-9f3a';
      final secret = File(p.join(tmp.path, 'gizli.txt'))
        ..writeAsStringSync(marker);
      final uri = secret.uri.toString();
      final evil =
          '<?xml version="1.0"?>\n<!DOCTYPE svg [<!ENTITY xxe SYSTEM "$uri">]>\n'
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 280"><g id="&xxe;"/></svg>';

      // 1) Ayrıştırıcının kendisi dış kaynağı yüklemez ve varlığı çözmez.
      String? parsed;
      try {
        parsed = XmlDocument.parse(evil).toXmlString();
      } on XmlException {
        parsed = null; // ayrıştırıcı reddederse de dosya yüklenmemiş olur
      }
      expect(parsed ?? '', isNot(contains(marker)));

      // 2) Denetim ayrıştırmadan önce reddeder; üretici de durur.
      expectViolation(evil, 'DOCTYPE');
      expect(
        () => generateDart(svg: evil, name: 'x', source: 'x.svg'),
        throwsA(isA<SvgSecurityException>()),
      );
    });

    test('tanımsız varlık başvurusu (&ad;) yasak', () {
      expectViolation(svgOf('<g id="&xxe;"/>'), 'varlık');
      auditSvg(svgOf('<g opacity="1&amp;"/>'), source: 't.svg');
      auditSvg(svgOf('<g opacity="&#49;"/>'), source: 't.svg');
      auditSvg(svgOf('<g opacity="&#x31;"/>'), source: 't.svg');
    });

    test('CDATA ve işlem yönergesi yasak', () {
      expectViolation(svgOf('<g><![CDATA[x]]></g>'), 'CDATA');
      expectViolation(
        '<?xml-stylesheet href="evil.css"?><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1 1"/>',
        'işlem yönergesi',
      );
      expectViolation(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1 1"><?php x ?></svg>',
        'işlem yönergesi',
      );
    });

    test('XML bildirimi (<?xml ...?>) baştaysa serbest', () {
      auditSvg(
        '<?xml version="1.0" encoding="UTF-8"?>\n${svgOf('<g/>')}',
        source: 't.svg',
      );
    });

    test('öğe içinde metin yasak, bozuk XML reddedilir', () {
      expectViolation(svgOf('<g>merhaba</g>'), 'metin yasak');
      expectViolation('<svg', 'XML ayrıştırılamadı');
      expectViolation(svgOf('<g>'), 'XML ayrıştırılamadı');
    });
  });

  group('boyut ve karmaşıklık sınırları', () {
    test('varsayılan sınırlar sabittir', () {
      const l = SvgLimits();
      expect(l.maxBytes, 64 * 1024);
      expect(l.maxPathCommands, 2000);
      expect(l.maxElements, 500);
      expect(l.maxDepth, 8);
    });

    test('dosya 64 KB üstü', () {
      final big = svgOf('<!-- ${'x' * (64 * 1024)} -->');
      expectViolation(big, 'bayttan büyük');
    });

    test('64 KB sınırında geçer', () {
      final head = svgOf('<!---->');
      final pad = 64 * 1024 - head.length;
      auditSvg(svgOf('<!--${'x' * pad}-->'), source: 't.svg');
    });

    test('path başına 2000 komut', () {
      final ok = 'M0 0${'L1 1' * 1999}';
      auditSvg(svgOf('<path d="$ok"/>'), source: 't.svg');
      final bad = 'M0 0${'L1 1' * 2000}';
      expectViolation(svgOf('<path d="$bad"/>'), 'komut sınırını aştı');
    });

    test('dosya başına 500 öğe', () {
      final ok = '<circle r="1"/>' * 499; // svg ile 500
      auditSvg(svgOf(ok), source: 't.svg');
      final bad = '<circle r="1"/>' * 500;
      expectViolation(svgOf(bad), 'öğe sayısı');
    });

    test('iç içelik 8', () {
      String nest(int n) =>
          '${'<g>' * n}<rect width="1" height="1"/>${'</g>' * n}';
      auditSvg(svgOf(nest(6)), source: 't.svg'); // svg + 6 g + rect = 8
      expectViolation(svgOf(nest(7)), 'iç içelik');
    });

    test('özel sınırlar uygulanır', () {
      expectViolation(
        svgOf('<g/><g/><g/>'),
        'öğe sayısı',
        limits: const SvgLimits(maxElements: 3),
      );
    });
  });

  group('viewBox', () {
    test('280 olmalı', () {
      requireViewBox(svgOf('<g/>'), 280, source: 't.svg');
      for (final vb in [
        '0 0 100 100',
        '0 0 280 140',
        '10 0 280 280',
        '0 0 281 281',
      ]) {
        expect(
          () => requireViewBox(
            svgOf('<g/>', attrs: 'viewBox="$vb"'),
            280,
            source: 't.svg',
          ),
          throwsA(isA<SvgSecurityException>()),
          reason: vb,
        );
      }
    });

    test('viewBox yoksa hata', () {
      expect(
        () => requireViewBox(svgOf('<g/>', attrs: ''), 280, source: 't.svg'),
        throwsA(isA<SvgSecurityException>()),
      );
    });
  });

  group('mevcut 16 figür', () {
    final dir = Directory('../../design/assets/avatars');
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.svg'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    test('16 figür var', () => expect(files, hasLength(16)));

    for (final f in files) {
      test('${p.basename(f.path)} denetimden geçer (figür profili)', () {
        final r = auditSvg(
          f.readAsStringSync().replaceAll('\r\n', '\n'),
          source: f.path,
        );
        expect(r.bytes, lessThanOrEqualTo(64 * 1024));
        expect(r.maxDepth, lessThanOrEqualTo(8));
      });
    }
  });
}
