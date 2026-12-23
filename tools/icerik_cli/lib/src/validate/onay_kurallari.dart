/// Onaylayan ve onay tarihi kuralları (ADR 0028).
library;

import 'package:ilim_core/ilim_core.dart';

import 'metin_kurallari.dart';

// Yalnız bütün sözcük olarak: kısa ya da gerçek adların içinde geçebilenler
// (Botan, Bardakçı).
const Set<String> _aiWords = {
  'ai',
  'yz',
  'llm',
  'opus',
  'sonnet',
  'haiku',
  'bard',
  'bot',
};

// Ayırt edici adlar: sözcük başında yeter (Claude3, ClaudeAI, Claude'un).
const List<String> _aiPrefixes = [
  'claude',
  'anthropic',
  'chatgpt',
  'gpt',
  'openai',
  'gemini',
  'copilot',
  'llama',
  'mistral',
  'qwen',
  'deepseek',
  'grok',
  'perplexity',
];

// Bitişik yazılan «A.I.». Boşluklu «A. İ.» ya da «A. I.» ad kısaltmasıdır.
final RegExp _dottedAi = RegExp(
  r'(?<!\p{L})[Aa]\.[Ii](?!\p{L})',
  unicode: true,
);

const List<String> _aiPhrases = [
  'yapay zeka',
  'yapayzeka',
  'dil modeli',
  'artificial intelligence',
];

/// [name] bir yapay zekâ aracının adı mı.
bool isAiName(String name) {
  final visible = stripInvisible(name);
  final normalized = normalizeForSearch(visible);
  return _dottedAi.hasMatch(visible) ||
      _aiPhrases.any(normalized.contains) ||
      normalized
          .split(' ')
          .any((t) => _aiWords.contains(t) || _aiPrefixes.any(t.startsWith));
}

/// İki ad aynı kişiyi mi yazıyor (harf büyüklüğü, boşluk ve noktalama farkı
/// sayılmaz).
bool samePerson(String first, String second) =>
    normalizeForSearch(first).replaceAll(' ', '') ==
    normalizeForSearch(second).replaceAll(' ', '');

/// `yyyy-aa-gg` [date], [today] gününden sonra mı. Okunamayan tarih şemanın
/// işidir.
bool isFutureDate(String date, DateTime today) {
  final parsed = DateTime.tryParse(date);
  if (parsed == null) return false;
  return DateTime.utc(
    parsed.year,
    parsed.month,
    parsed.day,
  ).isAfter(DateTime.utc(today.year, today.month, today.day));
}
