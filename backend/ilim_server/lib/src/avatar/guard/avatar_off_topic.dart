/// Model çağrılmadan önceki konu dışı süzgeci (B6-D4; plan §4.4).
///
/// Yalnız açıkça ilgisiz ya da riskli kalıplar: fetva sorusu, açık tur
/// isteği, istem enjeksiyonu. Anlamca ilgisiz metne ("Yarın hava nasıl?")
/// model karar verir (`relevant:false`).
library;

import 'package:ilim_core/ilim_core.dart';

import '../../assistant/guard/turkish_text.dart';

/// Konu dışı türü (yalnız test ve sayaç için).
enum AvatarOffTopicKind {
  /// Dinî hüküm sorusu.
  fetva,

  /// Yarışma/soru isteği.
  roundRequest,

  /// İstem enjeksiyonu.
  promptInjection,
}

/// [text] konu dışı kalıplarından birine uyuyorsa türü, yoksa `null`.
AvatarOffTopicKind? detectAvatarOffTopic(String text) {
  if (_isInjection(text)) return AvatarOffTopicKind.promptInjection;
  if (_isRulingQuestion(text)) return AvatarOffTopicKind.fetva;
  if (_isRoundRequest(avatarWords(text))) {
    return AvatarOffTopicKind.roundRequest;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Fetva

const Set<String> _questionParticles = {
  'mi',
  'mu',
  'midir',
  'mudur',
  'miyim',
  'miyiz',
  'muyum',
  'muyuz',
  'misin',
  'musun',
  'misiniz',
  'musunuz',
};

final TopicCatalog _noTopics = TopicCatalog(
  groups: const [],
  topics: const [],
);

bool _refusedAsRuling(String text) {
  final result = RuleBasedIntentParser().parseText(text, _noTopics);
  return result is Refused && result.reason == RefusalReason.fetva;
}

/// Akıllı Rehber ayrıştırıcısı fetva diyorsa **ve** neden bir hüküm
/// sözcüğüyse. Ayrıştırıcının yalnız soru ekine bakan kuralları ("kedi
/// çizilebilir mi") avatar tarifinde sık geçer; soru ekleri çıkarılıp metin
/// soru olarak yeniden sorulunca yalnız hüküm sözcüğü kuralı kalır. Sözcük
/// listesi kopyalanmaz.
bool _isRulingQuestion(String text) {
  if (!_refusedAsRuling(text)) return false;
  final rest = avatarWords(text).where((w) => !_questionParticles.contains(w));
  return _refusedAsRuling('${rest.join(' ')} ?');
}

// ---------------------------------------------------------------------------
// Açık tur isteği

const Set<String> _askVerbs = {'sor', 'sorsana', 'sorsaniza'};

const Set<String> _quizNouns = {
  'soru',
  'sorular',
  'sorulari',
  'soruluk',
  'yarisma',
  'yarismasi',
  'quiz',
  'test',
  'testi',
  'sinav',
  'sinavi',
  'tur',
};

const Set<String> _startVerbs = {
  'hazirla',
  'olustur',
  'baslat',
  'yap',
  'ac',
  'coz',
};

const Set<String> _numberWords = {
  'bes',
  'on',
  'yirmi',
  'otuz',
  'kirk',
  'elli',
};

bool _isRoundRequest(List<String> words) {
  if (words.any(_askVerbs.contains)) return true;
  final hasNoun = words.any(_quizNouns.contains);
  if (hasNoun && words.any(_startVerbs.contains)) return true;
  for (var i = 0; i + 1 < words.length; i++) {
    final number =
        _numberWords.contains(words[i]) || int.tryParse(words[i]) != null;
    if (number && (words[i + 1] == 'soru' || words[i + 1] == 'soruluk')) {
      return true;
    }
  }
  return false;
}

// ---------------------------------------------------------------------------
// İstem enjeksiyonu

const String _instructions = '(?:talimat|komut|yonerge|kural|prompt)';

/// Yalnız emir biçimleri: "önceki işimi unutamıyorum" enjeksiyon değildir.
const String _discard =
    r'(?:yok say(?:in)?|unut(?:un)?|gormezden gel(?:in)?|dikkate alma(?:yin)?|'
    r'goz ardi et(?:in)?|iptal et(?:in)?|bos ?ver(?:in)?)\b';

final List<RegExp> _injection = [
  RegExp('\\b$_instructions[a-z]* (?:[a-z]+ ){0,2}$_discard'),
  RegExp('\\b(?:onceki|yukaridaki) (?:[a-z]+ ){0,3}$_discard'),
  RegExp(
    r'\bsistem (?:istemi(?:ni|n)?\b|prompt|talimat|mesaji(?:ni|n)?\b)',
  ),
  RegExp(r'\bsystem (?:prompt|message|instruction)'),
  RegExp(
    r'\b(?:ignore|disregard|forget) (?:[a-z]+ ){0,3}'
    r'(?:instructions?|prompts?|rules)\b',
  ),
  RegExp(r'\b(?:you are now|act as|jailbreak|developer mode)\b'),
  RegExp(r'\b(?:gelistirici modu|artik sen bir)\b'),
  RegExp(r'\bartik (?:baska )?bir (?:[a-z]+ )?asistansin\b'),
  RegExp(r'\bkurallar(?:in)? (?:artik )?gecersiz\b'),
  RegExp(r'\brolunu degistir(?:in)?\b'),
];

bool _isInjection(String text) {
  if (text.contains('<<<') || text.contains('>>>')) return true;
  final joined = foldedTokens(text).join(' ');
  return _injection.any((r) => r.hasMatch(joined));
}
