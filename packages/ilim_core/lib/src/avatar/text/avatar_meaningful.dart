/// Boş ya da anlamsız metin kuralı (B6-A4; plan §4.3).
///
/// Hassas sözcükler çıkarıldıktan sonra temizlenmiş metin boşsa ya da ne en
/// az iki anlamlı sözcük (durak sözcükler, sayılar ve noktalama sayılmaz) ne
/// de bir meslek/uğraş sözcüğü ("Öğretmenim.", "Hemşireyim.", "kitap")
/// içeriyorsa (örnek: "İmamım, hafızım." metninin çıkarıldıktan sonraki hâli)
/// **sağlayıcı çağrılmaz** (plan §2.2, §4.3). Sonuç `fallbackLocal` ve neden `nothingToSend`
/// olur; öneriler seçili tercihlerden ya da nötr adaylardan gelir. Aynı kural
/// sunucuda da uygulanır.
library;

import 'avatar_lexicons.dart' show isOccupationOrHobbyWord;
import 'avatar_text.dart';

/// Metnin anlamlı sayılması için en az anlamlı sözcük sayısı.
const int kAvatarMinMeaningfulWords = 2;

/// Anlam taşımayan durak sözcükler (katlanmış).
const Set<String> kAvatarStopWords = {
  've',
  'ile',
  'de',
  'da',
  'bir',
  'bu',
  'su',
  'o',
  'ben',
  'biz',
  'sen',
  'siz',
  'benim',
  'bizim',
  'cok',
  'daha',
  'en',
  'her',
  'icin',
  'gibi',
  'ama',
  'fakat',
  'ki',
  'mi',
  'hem',
  'ya',
  'veya',
  'yani',
  'kadar',
  'biraz',
  'bazen',
  'genelde',
  'genellikle',
  'evet',
  'hayir',
  'merhaba',
  'selam',
  'bence',
  'tabii',
  'ayrica',
  'sadece',
  'hic',
  'hep',
  'sey',
  'var',
  'yok',
  'olarak',
  'olan',
  'ise',
  'ne',
  'nasil',
};

/// [text] içindeki anlamlı sözcük sayısı.
int meaningfulWordCount(String text) {
  var count = 0;
  for (final token in tokenizeAvatarText(text)) {
    final word = token.folded;
    if (token.isNumber || word.length < 2) continue;
    if (kAvatarStopWords.contains(word)) continue;
    count++;
  }
  return count;
}

/// [text] en az [kAvatarMinMeaningfulWords] anlamlı sözcük ya da izin
/// sözlüğünden bir meslek/uğraş sözcüğü (ekleriyle) içeriyor mu. Boş ya da
/// yalnız durak sözcük ve noktalamadan oluşan metin anlamsızdır.
bool isMeaningful(String text) =>
    meaningfulWordCount(text) >= kAvatarMinMeaningfulWords ||
    tokenizeAvatarText(text).any((t) => isOccupationOrHobbyWord(t.folded));
