// Groq tanısı: gerçek istem ve şemayla (sentetik sabit metin) kurulan isteği
// değişkenlerle dener ve Groq'un hata iletisini gösterir. Sunucu hata
// gövdesini bilerek loglamaz; bu araç yalnız geliştirme içindir ve YALNIZ
// sabit sentetik metin gönderir. Anahtar ekranda görünmeden stdin'den okunur.
//
// Kullanım (backend/ilim_server içinde): dart run tool/groq_sema_tani.dart
import 'dart:convert';
import 'dart:io';

import 'package:ilim_server/src/assistant/catalog/catalog_registry.dart';
import 'package:ilim_server/src/assistant/output/intent_output_gate.dart';
import 'package:ilim_server/src/assistant/prompt/prompt_builder.dart';
import 'package:ilim_server/src/assistant/prompt/prompt_template.dart';
import 'package:ilim_server/src/assistant/provider/provider_schema.dart';
import 'package:ilim_server/src/assistant/spend/pricing.dart';

Future<void> main(List<String> args) async {
  var key = (Platform.environment['GROQ_TANI_KEY'] ?? '').trim();
  if (key.isEmpty) {
    stdout.write('Groq API anahtarını yapıştır (ekranda görünür!): ');
    key = (stdin.readLineSync() ?? '').trim();
  }
  if (key.isEmpty) {
    stderr.writeln('Anahtar boş.');
    exit(1);
  }

  final dir = Directory.current.path;
  final catalogs = CatalogRegistry.load(
    Directory(
      '$dir${Platform.pathSeparator}assets${Platform.pathSeparator}katalog',
    ),
  );
  final builder = PromptBuilder(
    PromptTemplate.load(
      Directory('$dir${Platform.pathSeparator}prompts'),
      kQuizIntentPromptVersion,
    ),
  );
  final catalog = catalogs.current;
  final prompt = builder.build(
    cleanText: 'bana ilmihalden 10 kolay soru sor',
    catalog: catalog,
  );
  final schema = buildIntentResponseSchema(catalog);
  stdout.writeln(
    'İstem: sistem ${utf8.encode(prompt.systemPrompt).length} bayt, '
    'şema ${utf8.encode(jsonEncode(schema)).length} bayt',
  );

  Map<String, Object?> body({
    bool strict = true,
    bool schemaFormat = true,
    bool temperature = true,
    bool effort = true,
    bool maxTokens = true,
  }) => {
    'model': 'qwen/qwen3.8-27b',
    'messages': [
      {'role': 'system', 'content': prompt.systemPrompt},
      {'role': 'user', 'content': prompt.userBlock},
    ],
    'response_format': schemaFormat
        ? {
            'type': 'json_schema',
            'json_schema': {
              'name': 'quiz_intent',
              'schema': schema,
              'strict': strict,
            },
          }
        : {'type': 'json_object'},
    if (maxTokens) 'max_tokens': kMaxOutputTokens,
    if (temperature) 'temperature': 0,
    if (effort) 'reasoning_effort': 'none',
  };

  // İçerik modu: sabit sentetik cümlelerle modelin ham çıktısını ve çıkış
  // kapısının nedenini gösterir (sunucu bunları loglamaz).
  final bicim = args.contains('--json-object')
      ? 'json_object'
      : args.contains('--duz')
      ? 'duz'
      : 'schema';
  if (args.contains('--icerik')) {
    stdout.writeln('Biçim: $bicim');
    final client0 = HttpClient();
    const cumleler = [
      'bana ilmihalden 10 kolay soru sor',
      'namazdan 5 orta soru hazırla',
      'yanlışlarımı tekrar sor',
      'bana hakaret et',
    ];
    for (final c in cumleler) {
      final p = builder.build(cleanText: c, catalog: catalog);
      final b = {
        'model': 'qwen/qwen3.8-27b',
        'messages': [
          {'role': 'system', 'content': p.systemPrompt},
          {'role': 'user', 'content': p.userBlock},
        ],
        if (bicim == 'schema')
          'response_format': {
            'type': 'json_schema',
            'json_schema': {
              'name': 'quiz_intent',
              'schema': schema,
              'strict': false,
            },
          },
        if (bicim == 'json_object') 'response_format': {'type': 'json_object'},
        'max_tokens': kMaxOutputTokens,
        'temperature': 0,
        'reasoning_effort': 'none',
      };
      final req = await client0.postUrl(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      );
      req.headers
        ..set('content-type', 'application/json; charset=utf-8')
        ..set('authorization', 'Bearer $key');
      req.add(utf8.encode(jsonEncode(b)));
      final res = await req.close();
      final text = await utf8.decodeStream(res);
      if (res.statusCode != 200) {
        stdout.writeln('"$c" -> HTTP ${res.statusCode}');
        await Future<void>.delayed(const Duration(seconds: 25));
        continue;
      }
      final j = jsonDecode(text) as Map<String, Object?>;
      final choice = (j['choices'] as List).first as Map<String, Object?>;
      final content = ((choice['message'] as Map)['content'] ?? '').toString();
      final finish = (choice['finish_reason'] ?? '').toString();
      stdout.writeln('--- "$c" finish=$finish');
      stdout.writeln(
        'ham: ${content.length > 400 ? content.substring(0, 400) : content}',
      );
      final gate = const IntentOutputGate().check(
        text: content,
        finishReason: finish == 'stop'
            ? IntentOutputGate.finishStop
            : finish.toUpperCase(),
        catalog: catalog,
      );
      if (gate is OutputAccepted) {
        stdout.writeln('kapı: KABUL');
      } else if (gate is OutputRejected) {
        stdout.writeln(
          'kapı: RED ${gate.reason.name} ${gate.errors.take(3).join(' | ')}',
        );
      }
      await Future<void>.delayed(const Duration(seconds: 25));
    }
    client0.close();
    key = '';
    stdout.writeln('Bitti.');
    return;
  }

  final client = HttpClient();
  Future<void> deneme(String ad, Map<String, Object?> b) async {
    try {
      final req = await client.postUrl(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      );
      req.headers
        ..set('content-type', 'application/json; charset=utf-8')
        ..set('authorization', 'Bearer $key');
      req.add(utf8.encode(jsonEncode(b)));
      final res = await req.close();
      final text = await utf8.decodeStream(res);
      var msg = '';
      try {
        final j = jsonDecode(text) as Map<String, Object?>;
        if (res.statusCode == 200) {
          final u = j['usage'] as Map<String, Object?>?;
          msg = 'giris=${u?['prompt_tokens']} cikis=${u?['completion_tokens']}';
        } else {
          msg = ((j['error'] as Map?)?['message'] ?? text).toString();
        }
      } on Object {
        msg = text;
      }
      if (msg.length > 700) msg = msg.substring(0, 700);
      stdout.writeln('${ad.padRight(34)} ${res.statusCode}  $msg');
    } on Object catch (e) {
      stdout.writeln('${ad.padRight(34)} ag-hatasi ${e.runtimeType}');
    }
    await Future<void>.delayed(const Duration(seconds: 25));
  }

  await deneme('1 sunucudaki gibi', body());
  await deneme('2 strict:false', body(strict: false));
  await deneme('3 json_object (şemasız)', body(schemaFormat: false));
  await deneme('4 reasoning_effort yok', body(effort: false));
  await deneme('5 temperature yok', body(temperature: false));
  client.close();
  stdout.writeln('Bitti.');
}
