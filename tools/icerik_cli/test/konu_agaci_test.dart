import 'package:icerik_cli/icerik_cli.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support.dart';

({TopicTree? tree, List<Diagnostic> diagnostics}) _parse(String source) =>
    parseTopicTree(source, 'agac.yaml');

String _tree({
  String group = 'id: g, ad: G, anahtar: [bir]',
  String topic = 'id: g.a, ad: A, onek: a, min_seviye: fidan, anahtar: [iki]',
  String second = 'id: g.b, ad: B, onek: b, min_seviye: genc, anahtar: [üç]',
}) =>
    '''
surum: 1
gruplar:
  - {$group, konular: [{$topic}, {$second}]}
''';

void main() {
  group('gerçek konu ağacı', () {
    final result = parseTopicTree(
      repoFile('content/schema/konu-agaci.yaml'),
      'content/schema/konu-agaci.yaml',
    );
    final catalog = result.tree!.catalog;

    test('5 grup, 28 alt konu', () {
      expect(catalog.groups, hasLength(5));
      expect(catalog.topics, hasLength(28));
      expect(result.tree!.prefixes, hasLength(28));
      expect(result.tree!.prefixes['ilmihal.namaz'], 'namaz');
      expect(catalog.topicById('risale.sozler')!.minLevel, AgeLevel.genc);
      expect(catalog.groups.first.icon, 'kandil');
    });

    test('her grup ve konunun takma adları alınır', () {
      for (final id in [
        ...catalog.groups.map((g) => g.id),
        ...catalog.topics.map((t) => t.id),
      ]) {
        expect(catalog.aliasesOf(id), isNotEmpty, reason: id);
      }
      expect(catalog.aliasesOf('ilmihal.kurban'), ['kurban', 'bayram', 'adak']);
    });

    test('çakışan anahtar kelimeler uyarıdır', () {
      expect(result.diagnostics.where((d) => d.isError), isEmpty);
      final messages = result.diagnostics.map((d) => d.message).toList();
      expect(
        messages,
        contains(
          allOf(
            contains("'bayram'"),
            contains('ilmihal.kurban, siyer_ahlak.dini_gunler'),
          ),
        ),
      );
      expect(
        messages,
        contains(allOf(contains("'iman'"), contains('iman, iman.esaslar'))),
      );
      expect(result.diagnostics.map((d) => d.code).toSet(), {
        'anahtar-cakismasi',
      });
      // Aynı konudaki yazım çeşitleri (oruç/oruc) çakışma değildir.
      expect(messages.join(), isNot(contains("'oruc'")));
    });
  });

  test('geçerli küçük ağaç', () {
    final result = _parse(_tree());
    expect(result.diagnostics, isEmpty);
    expect(result.tree!.catalog.topics.map((t) => t.id), ['g.a', 'g.b']);
  });

  test('yapısal hatalar kodlanır ve ağaç dönmez', () {
    final cases = <String, String>{
      'kukla': 'agac-yapi',
      'surum: x\ngruplar: []\n': 'agac-yapi',
      'surum: 1\ngruplar: [kukla]\n': 'agac-yapi',
      'surum: 1\n  gruplar: []\n': 'yaml-sozdizimi',
      _tree(group: 'id: g, anahtar: [bir]'): 'agac-zorunlu-alan',
      _tree(group: 'id: G1, ad: G, anahtar: [bir]'): 'agac-kimlik',
      _tree(group: 'id: g, ad: G'): 'agac-zorunlu-alan',
      _tree(group: 'id: g, ad: G, ikon: 3, anahtar: [bir]'): 'agac-yapi',
      _tree(group: 'id: g, ad: G, anahtar: [bir, 3]'): 'agac-yapi',
      _tree(topic: 'id: x.a, ad: A, onek: a, min_seviye: fidan, anahtar: [i]'):
          'agac-kimlik',
      _tree(topic: 'id: g.a, ad: A, onek: A1, min_seviye: fidan, anahtar: [i]'):
          'agac-onek',
      _tree(second: 'id: g.b, ad: B, onek: a, min_seviye: genc, anahtar: [x]'):
          'agac-onek',
      _tree(second: 'id: g.a, ad: B, onek: b, min_seviye: genc, anahtar: [x]'):
          'agac-ayni-id',
      _tree(topic: 'id: g.a, ad: A, onek: a, min_seviye: bebek, anahtar: [i]'):
          'agac-seviye',
      _tree(topic: 'id: g.a, ad: A, onek: a, anahtar: [i]'):
          'agac-zorunlu-alan',
      _tree(
        topic:
            'id: g.a, ad: A, onek: a, min_seviye: fidan, x: 1, '
            'anahtar: [i]',
      ): 'agac-fazla-alan',
      'surum: 1\ngruplar:\n  - {id: g, ad: G, anahtar: [a], konular: []}\n':
          'agac-zorunlu-alan',
      'surum: 1\ngruplar:\n  - {id: g, ad: G, anahtar: [a], konular: [x]}\n':
          'agac-yapi',
    };
    for (final MapEntry(key: source, value: code) in cases.entries) {
      final result = _parse(source);
      expect(result.tree, isNull, reason: source);
      expect(
        result.diagnostics.map((d) => d.code),
        contains(code),
        reason: source,
      );
    }
  });
}
