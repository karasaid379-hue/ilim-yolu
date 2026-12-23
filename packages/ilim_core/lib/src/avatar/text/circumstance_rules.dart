/// Özel hayat ve ceza bilgisi kalıpları (B6 eki; plan §4.2, KVKK m.6).
///
/// Dört sınıf, hepsi kişisel bilgidir (`privateLife`):
/// - **Medeni durum ve ilişki:** nişan, evlilik, boşanma, ayrılık.
/// - **İş kaybı:** işten çıkarılma, işsizlik.
/// - **Borç ve maddi durum.**
/// - **Ceza ve mahkûmiyet:** sabıka, hapis, tutukluluk, dava.
///
/// Kalıp tabanlıdır ve ihtiyatlıdır: olumsuz beyan da ("sabıkam yok") kişi
/// hakkında bilgi sayılır. Tek başına konu sözcüğü ("dava dosyaları", "borç
/// vermek", "işten çıkınca") sayılmaz. Kaçırma olabilir.
library;

import '../../text/turkish_text.dart';
import 'avatar_text.dart';

/// Bu önekle başlayan her sözcük kişiseldir.
const List<String> _prefixes = [
  // Medeni durum ve ilişki.
  'nisanlan',
  'nisanli',
  'bosan',
  'sevgilim',
  'aldatildi',
  // İş kaybı.
  'kovuld',
  // Borç ve maddi durum.
  'borcum',
  'borclarim',
  'borclandigim',
  'icralik',
  // Ceza.
  'sabika',
  'hapsed',
  'mahkumiyet',
  'mahkemelik',
  'mahkemem',
  'tutuklan',
  'yargilan',
  'cezalandirildi',
  'cezaliyim',
  'hukumlu',
];

const Set<String> _words = {
  'nisanimiz',
  'borclandim',
  'borclandik',
  'borcluyum',
  'borcluyuz',
  'borcluydum',
  'parasizim',
  'fakirim',
  'yoksulum',
  'haciz',
  'hacze',
  'iflastayim',
  'sanigim',
  'cezam',
  'davaliyim',
  'davaliyiz',
  'davaciyim',
  'davalik',
};

/// Hâl eki alabilen kökler.
const List<String> _roots = ['hapis', 'hapse'];

/// "sözcük + sonraki sözcüğün öneki" kalıpları.
const Map<String, List<String>> _pairs = {
  'nisani': ['boz', 'att'],
  'isten': ['cikaril', 'cikartil', 'atil', 'kovul', 'ayril'],
  'isimi': ['kaybet'],
  'isimden': ['cikaril', 'cikartil', 'atil', 'ayril', 'oldum'],
  'isyerimden': ['cikaril', 'cikartil', 'atil', 'ayril'],
  'issiz': ['kal'],
  'parasiz': ['kal'],
  'ihrac': ['edil'],
  'aciga': ['alin'],
  'borc': ['icinde', 'var'],
  'borcu': ['var'],
  'borca': ['bat', 'gir'],
  'borclu': ['kal', 'oldu'],
  'iflas': ['ettim', 'ettik'],
  'maddi': ['sikinti', 'durum', 'zorluk', 'sorun', 'kriz', 'imkansiz'],
  'gecim': ['sikinti', 'derdi', 'zorlug'],
  'ceza': ['aldim', 'yedim', 'aldik'],
  'hapishanede': ['yat', 'kal'],
  'davam': ['var', 'suruyor', 'devam', 'goruluyor', 'acildi', 'bitti'],
  'davamiz': ['var', 'suruyor', 'devam', 'goruluyor', 'acildi', 'bitti'],
  'hakkimda': ['dava', 'sorusturma', 'ceza', 'suc'],
  'mahkemeye': ['verildi', 'dustum', 'cikacag', 'cikiyorum'],
  'gozaltina': ['alindi'],
  'gozaltinda': ['kaldim', 'tutuld'],
  'denetimli': ['serbest'],
  'tahliye': ['oldum', 'edildim'],
  'suc': ['isledim'],
};

/// Ayrılık: yalnız bir eş ya da ilişki sözcüğüyle (ya da "yeni ayrıldım").
const Set<String> _partners = {
  'esim',
  'esimden',
  'esimle',
  'sevgilimden',
  'nisanlim',
  'nisanlimdan',
  'kocam',
  'karim',
};

/// "ayrı" tek başına ayrılık değildir ("ayrı bir odada"); ardından yaşama
/// ya da ev sözcüğü gelmelidir.
const List<String> _apartCues = ['yasi', 'otur', 'kal', 'ev'];

bool _isSeparation(String word, String next, String after) {
  // "Ayrılmaz ikili" ayrılık değildir.
  final left = next.startsWith('ayril') && !next.startsWith('ayrilmaz');
  if (word == 'yeni') return left;
  if (!_partners.contains(word)) return false;
  return left ||
      next == 'terk' ||
      next == 'ayriyiz' ||
      next == 'ayriyim' ||
      next == 'ayri' && _apartCues.any(after.startsWith);
}

bool _isJobless(AvatarToken token) {
  const forms = {'issizim', 'issizdim', 'issizken', 'issizimdir', 'issiziz'};
  // "ıssız" (tenha) aynı biçimde katlanır; yazım "ı" ile başlıyorsa değildir.
  return forms.contains(token.folded) && !trLower(token.text).startsWith('ı');
}

bool _isMarriage(String word) =>
    word.startsWith('evlen') && !word.startsWith('evlendir');

/// [tokens] içinde özel hayat ya da ceza bilgisi var mı.
bool hasPersonalCircumstance(List<AvatarToken> tokens) {
  for (var i = 0; i < tokens.length; i++) {
    final word = tokens[i].folded;
    if (_words.contains(word) ||
        _prefixes.any(word.startsWith) ||
        _roots.any((r) => suffixAfterRoot(word, r) != null) ||
        _isMarriage(word) ||
        _isJobless(tokens[i])) {
      return true;
    }
    if (i + 1 >= tokens.length) continue;
    final next = tokens[i + 1].folded;
    final followers = _pairs[word];
    if (followers != null &&
        followers.any(next.startsWith) &&
        !trLower(tokens[i].text).startsWith('ı')) {
      return true;
    }
    final after = i + 2 < tokens.length ? tokens[i + 2].folded : '';
    if (_isSeparation(word, next, after)) {
      return true;
    }
  }
  return false;
}
