// Claude tanısı: sunucunun kurduğu isteğin aynısını sabit sentetik bir cümleyle
// gönderir ve Anthropic'in hata iletisini gösterir. Sunucu hata gövdesini
// bilerek loglamaz; bu araç yalnız geliştirme içindir ve kullanıcı metni
// göndermez. Anahtar `CLAUDE_TANI_KEY` ortam değişkeninden gelir ve yazılmaz.
//
// Kullanım: tool/claude_tani.ps1
import 'dart:convert';
import 'dart:io';

import 'package:ilim_server/src/assistant/catalog/catalog_registry.dart';
import 'package:ilim_server/src/assistant/llm/anthropic_provider.dart';
import 'package:ilim_server/src/assistant/prompt/prompt_builder.dart';
import 'package:ilim_server/src/assistant/prompt/prompt_template.dart';
import 'package:ilim_server/src/assistant/provider/provider_schema.dart';

Future<void> main() async {
  final key = (Platform.environment['CLAUDE_TANI_KEY'] ?? '').trim();
  if (key.isEmpty) {
    stderr.writeln('CLAUDE_TANI_KEY boş; tool/claude_tani.ps1 ile çalıştırın.');
    exit(1);
  }

  final sep = Platform.pathSeparator;
  final dir = Directory.current.path;
  final catalog = CatalogRegistry.load(
    Directory('$dir${sep}assets${sep}katalog'),
  ).current;
  final prompt = PromptBuilder(
    PromptTemplate.load(
      Directory('$dir${sep}prompts'),
      kQuizIntentPromptVersion,
    ),
  ).build(cleanText: 'bana ilmihalden 10 kolay soru sor', catalog: catalog);

  final full = AnthropicProvider.buildBody(
    modelId: 'claude-haiku-5-5',
    systemPrompt: prompt.systemPrompt,
    userText: prompt.userBlock,
    jsonSchema: buildIntentResponseSchema(catalog),
  );

  final client = HttpClient();
  Future<void> attempt(String name, Map<String, Object?> body) async {
    try {
      final request = await client.postUrl(AnthropicProvider.endpoint);
      request.headers
        ..set('content-type', 'application/json; charset=utf-8')
        ..set(AnthropicProvider.apiKeyHeader, key)
        ..set(AnthropicProvider.versionHeader, AnthropicProvider.apiVersion);
      request.add(utf8.encode(jsonEncode(body)));
      final response = await request.close();
      var text = await utf8.decodeStream(response);
      if (text.length > 700) text = text.substring(0, 700);
      stdout.writeln('$name -> HTTP ${response.statusCode}\n  $text\n');
    } on Object catch (e) {
      stdout.writeln('$name -> ag hatasi ${e.runtimeType}');
    }
  }

  await attempt('1 en kucuk istek', {
    'model': 'claude-haiku-5-5',
    'max_tokens': 64,
    'messages': [
      {'role': 'user', 'content': 'merhaba'},
    ],
  });
  await attempt('2 semasiz', {...full}..remove('output_config'));
  await attempt('3 sunucudaki gibi', full);
  client.close();
  stdout.writeln('Bitti.');
}
