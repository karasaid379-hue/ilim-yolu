import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/output/strict_json.dart';
import 'package:ilim_server/src/avatar/output/avatar_output_gate.dart';
import 'package:test/test.dart';

/// B6-D5: çıktı zarfı ve öğe öğe doğrulama (plan §8.3, §5.4).
void main() {
  final catalog = AvatarCatalog.current;
  const gate = AvatarOutputGate();

  Map<String, Object?> character(
    String outfit,
    String background, {
    List<String> accessories = const [],
    String palette = 'pal.turkuaz',
    Map<String, Object?> extra = const {},
  }) => {
    'outfitId': outfit,
    'accessoryIds': accessories,
    'backgroundId': background,
    'paletteId': palette,
    ...extra,
  };

  final three = [
    character('outfit.kazak', 'bg.kutuphane', accessories: ['acc.kitap']),
    character('outfit.onluk', 'bg.bahce', accessories: ['acc.fidan']),
    character('outfit.spor', 'bg.gokyuzu', accessories: ['acc.top']),
  ];

  String body(Object? items, {Object? relevant = true}) =>
      jsonEncode({'relevant': relevant, 'suggestions': items});

  AvatarGateResult run(
    String text, {
    String? finish = 'STOP',
    AvatarKind kind = AvatarKind.character,
  }) => gate.check(
    text: text,
    finishReason: finish,
    kind: kind,
    catalog: catalog,
  );

  AvatarOutputRejection reasonOf(String text, {String? finish = 'STOP'}) =>
      (run(text, finish: finish) as AvatarOutputRejected).reason;

  AvatarDraftsAccepted accepted(List<Object?> items) =>
      run(body(items)) as AvatarDraftsAccepted;

  test('üç geçerli ve farklı öneri kabul edilir', () {
    final result = accepted(three);
    expect(result.drafts, hasLength(3));
    expect(result.dropped, 0);
  });

  test('amblem taslağı', () {
    Map<String, Object?> emblem(String motif, String pattern) => {
      'motifId': motif,
      'patternId': pattern,
      'frameId': 'frame.daire',
      'paletteId': 'pal.mor',
    };
    final result = run(
      body([
        emblem('motif.kedi', 'pat.yok'),
        emblem('motif.kus', 'pat.nokta'),
        emblem('motif.lale', 'pat.serit'),
      ]),
      kind: AvatarKind.emblem,
    ) as AvatarDraftsAccepted;
    expect(result.drafts, everyElement(isA<EmblemDraft>()));
    expect(result.drafts, hasLength(3));
  });

  test('ilgisiz metin: rejectedOffTopic', () {
    final result =
        run(body(<Object?>[], relevant: false)) as AvatarOutputRejected;
    expect(result.reason, AvatarOutputRejection.offTopic);
    expect(result.status, AvatarApiStatus.rejectedOffTopic);
  });

  test('zarf geçersizse hiçbir öğe kullanılmaz: invalidOutput', () {
    final cases = <String, String>{
      'bozuk json': '{"relevant": true, "suggestions": [',
      'sonda artık': '${body(three)} ek',
      'kök dizi': jsonEncode(three),
      'eksik anahtar': jsonEncode({'suggestions': three}),
      'fazla anahtar': jsonEncode({
        'relevant': true,
        'suggestions': three,
        'note': 'serbest metin',
      }),
      'relevant metin': body(three, relevant: 'true'),
      'relevant null': body(three, relevant: null),
      'öneri dizi değil': body({'0': three.first}),
      'relevant:false iken öğe': body(three, relevant: false),
      '2 öğe': body(three.sublist(0, 2)),
      '4 öğe': body([...three, three.first]),
      'boş dizi': body(<Object?>[]),
      'boş metin': '  ',
      'çok uzun': body(three) + ' ' * AvatarOutputGate.maxOutputChars,
      'zarfta yinelenen anahtar':
          '{"relevant":false,"relevant":true,"suggestions":'
          '${jsonEncode(three)}}',
      'öğede yinelenen anahtar': body(three).replaceFirst(
        '"outfitId"',
        r'"outfit\u0049d":"outfit.spor","outfitId"',
      ),
    };
    for (final MapEntry(key: name, value: text) in cases.entries) {
      final result = run(text);
      expect(result, isA<AvatarOutputRejected>(), reason: name);
      expect(
        (result as AvatarOutputRejected).status,
        AvatarApiStatus.invalidOutput,
        reason: name,
      );
    }
  });

  test('bitiş nedeni STOP değilse invalidOutput', () {
    for (final finish in ['MAX_TOKENS', 'ANTHROPIC_TOOL_USE', null]) {
      expect(
        reasonOf(body(three), finish: finish),
        AvatarOutputRejection.finishReason,
      );
    }
  });

  test('geçersiz öğe tek başına atılır', () {
    final bad = <String, Object?>{
      'bilinmeyen kimlik': character('outfit.yok_boyle', 'bg.dag'),
      'yanlış yuva': character('bg.dag', 'bg.dag'),
      'fazla alan': character('outfit.tisort', 'bg.dag', extra: {'x': 'y'}),
      'hassas anahtar': character(
        'outfit.tisort',
        'bg.dag',
        extra: {'headwearId': 'headwear.takke'},
      ),
      'kişi türü': character(
        'outfit.tisort',
        'bg.dag',
        extra: {'figureId': 'figure.kadin'},
      ),
      'üç aksesuar': character(
        'outfit.tisort',
        'bg.dag',
        accessories: ['acc.gozluk', 'acc.atki', 'acc.kitap'],
      ),
      'aynı gruptan iki': character(
        'outfit.tisort',
        'bg.dag',
        accessories: ['acc.kitap', 'acc.top'],
      ),
      'yol enjeksiyonu': character('../outfit.tisort', 'bg.dag'),
      'svg': character('<svg onload=1>', 'bg.dag'),
      'nesne değil': 'outfit.tisort',
      'null': null,
    };
    for (final MapEntry(key: name, value: item) in bad.entries) {
      final result = accepted([three[0], three[1], item]);
      expect(result.drafts, hasLength(2), reason: name);
      expect(result.dropped, 1, reason: name);
    }
  });

  test('yalnız rengi değişen kopya fark sayılmaz', () {
    final copy = {...three[0], 'paletteId': 'pal.sari'};
    final result = accepted([three[0], copy, three[1]]);
    expect(result.drafts, hasLength(2));
    expect(
      AvatarDistinctness.allPairsDistinct([
        for (final d in result.drafts) d.scored,
      ]),
      isTrue,
    );
  });

  test('hiç geçerli öğe yoksa invalidOutput', () {
    expect(
      reasonOf(body([null, 1, 'x'])),
      AvatarOutputRejection.noValidDraft,
    );
  });

  test('biri geçersiz: 2 YZ taslağı + istemcide 1 yerel öneri = complete', () {
    final result = accepted([
      three[0],
      three[1],
      character('outfit.yok_boyle', 'bg.dag'),
    ]);
    expect(result.drafts, hasLength(2));
    // İstemcinin yapacağı birleştirme (ilim_core; B6-E).
    final local = ResolvedLocalAvatar.defaults(
      catalog,
      figureId: 'figure.kadin',
    );
    final merger = AvatarDraftMerger(catalog);
    final filled = LocalAvatarSuggester(catalog).fillDistinct(
      [
        for (final draft in result.drafts)
          AvatarSuggestion(
            spec: merger.merge(draft, local)!,
            source: AvatarSuggestionSource.ai,
          ),
      ],
      AvatarKind.character,
      const AvatarPreferences(),
      local,
    );
    expect(filled.status, AvatarSuggestStatus.complete);
    expect(
      filled.suggestions.where((s) => s.source == AvatarSuggestionSource.ai),
      hasLength(2),
    );
    expect(filled.suggestions, hasLength(3));
  });

  test('iç içe yinelenen anahtar denetimi nesne başınadır', () {
    expect(hasNestedDuplicateKey('{"a":[{"x":1},{"x":2}],"b":{"a":1}}'), false);
    expect(hasNestedDuplicateKey('{"a":[{"x":1,"x":2}]}'), true);
    expect(hasNestedDuplicateKey(r'{"a":{"x":"\"x\":","y":"{"}}'), false);
    expect(hasNestedDuplicateKey('{"a":["b","b"],"c":"a"}'), false);
  });
}
