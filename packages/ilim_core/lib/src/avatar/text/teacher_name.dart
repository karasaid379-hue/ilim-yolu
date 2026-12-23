/// "Öğretmenim Ahmet": adıyla anılan öğretmen (B6 eki; ADR 0023 §9).
///
/// "öğretmenim" meslek bildirir ve çocuk işareti değildir; ardından gelen ad
/// ise üçüncü bir kişinin kişisel bilgisidir. Akıllı Rehber'in sunucu
/// koruması ve istemci temizleyicisi bu kuralı birlikte kullanır (tek
/// kaynak).
///
/// Ad yalnız yaygın ad sözlüğünden tanınır (ya da ardından "Hanım"/"Bey"
/// gelir). Dinî bilgi yarışmasında aynı yazılan peygamber, sahabe, sure ve
/// kavram adları ("Yusuf suresi", "kader konusu") ad sayılmaz. Adın ardındaki
/// iki sözcükte konu ipucu varsa ("Fatiha suresinden", "Bilal Habeşi
/// soruları") dinî ad kişi sayılmaz; öteki adlar ("Ahmet hakkında") sayılır. Araya başka bir konu girerse
/// ("Ahmet siyer soruları") ipucu ada bağlanmaz. **Sözlük
/// tabanlıdır; kaçırma olabilir.** Addan **önce** gelen biçim ("Ahmet
/// öğretmenim") bu kuralın konusu değildir.
library;

import '../../assistant/text/turkish_tokens.dart' show stemsOf;
import 'avatar_sensitive.dart' show isReligionWord;
import 'avatar_text.dart';
import 'given_names.dart';

/// Peygamber, sahabe ve sure adları: ardından konu sözcüğü geliyorsa ad
/// sayılmaz.
const Set<String> _sacredNames = {
  'adem', 'idris', 'nuh', 'salih', 'ibrahim', 'ismail', 'yakup', 'yusuf', //
  'eyup', 'eyyup', 'musa', 'harun', 'davut', 'suleyman', 'ilyas', 'yunus',
  'zekeriya', 'yahya', 'isa', 'muhammed', 'muhammet', 'mustafa', 'meryem',
  'lokman', 'ebubekir', 'omer', 'osman', 'ali', 'hamza', 'bilal', 'hatice',
  'ayse', 'fatma', 'hasan', 'huseyin', 'zeynep', 'kevser', 'yasin', 'taha',
  'furkan', 'imran', 'nisa', 'fatiha', 'nur', 'rahman',
};

/// Kavram ve sıradan sözcük de olan adlar: küçük harfle ad sayılmaz.
const Set<String> _conceptNames = {
  'kader', 'cennet', 'melek', 'ramazan', 'recep', 'saban', 'muharrem', //
  'temel', 'emin', 'veli', 'hediye', 'nimet', 'hidayet', 'hikmet', 'ihsan',
  'ismet', 'tevhid', 'tevfik', 'mirac', 'medine', 'mina', 'safa', 'resul',
  'kerim', 'hakki', 'erdem', 'adil', 'bayram', 'sabri', 'hayri', 'halim',
  'halime', 'kamil', 'selim', 'sadik', 'rahmi', 'firdevs', 'ziya', 'merve',
  'sultan', 'azim', 'sefa', 'asli', 'emre', 'eren',
};

/// Adın ardından gelince sözcüğün konu olduğunu gösteren kökler (yalnız ek
/// zinciriyle: "sürekli" ve "konuştu" ipucu değildir).
const List<String> _topicCues = [
  'sure',
  'peygamber',
  'aleyhisselam',
  'hazretleri',
  'kissa',
  'donemi',
  'mucize',
  'risale',
  'konu',
  'sorular',
  'hayati',
  'hakkinda',
];

/// Bir kişiye yönelik de kullanılan genel ipuçları: ad yönelme ekliyse
/// ("Ahmet'e sorular", "Ayşe'ye sorular") kişi sayılır.
const Set<String> _genericCues = {'sorular', 'konu', 'hakkinda'};

/// Ad ile ipucu arasında bulunursa ipucu ada bağlanmaz ("Ahmet için
/// sorular").
const Set<String> _cueBlockers = {
  'hanim',
  'bey',
  'icin',
  'ile',
  've',
  'de',
  'da',
  'bana',
  'bize',
};

const Set<String> _dativeEndings = {'e', 'a', 'ye', 'ya'};

const Set<String> _honorifics = {'hanim', 'bey'};

/// Öğretmen adı kuralı.
abstract final class TeacherName {
  /// [folded] bir "öğretmenim" biçimi mi (ek zinciriyle).
  static bool isTeacherAddress(String folded) =>
      suffixAfterRoot(folded, 'ogretmenim') != null;

  /// [following]: aynı cümlede "öğretmenim"den sonra gelen sözcüklerin özgün
  /// yazımları. Baştan kaç sözcüğün öğretmenin adı olduğunu döndürür.
  static int nameLength(List<String> following) {
    final tokens = tokenizeAvatarText(following.join(' '));
    final allCaps = isAllCapsText(tokens);
    var count = 0;
    while (count < tokens.length && _isName(tokens, count, allCaps)) {
      count++;
    }
    // "Öğretmenim Kurgu Hanım": sözlükte olmayan ad.
    if (count == 0 &&
        tokens.length > 1 &&
        tokens[0].capitalized &&
        _honorifics.contains(tokens[1].folded)) {
      return 1;
    }
    return count;
  }

  /// [text] içinde adıyla anılan bir öğretmen var mı.
  static bool appearsIn(String text) {
    final tokens = tokenizeAvatarText(text);
    for (var i = 0; i + 1 < tokens.length; i++) {
      if (!isTeacherAddress(tokens[i].folded)) continue;
      final following = [
        for (
          var j = i + 1;
          j < tokens.length && j <= i + 4 && !tokens[j].sentenceInitial;
          j++
        )
          tokens[j].text,
      ];
      if (nameLength(following) > 0) return true;
    }
    return false;
  }

  static String? _dictionaryName(AvatarToken token) {
    final word = token.base;
    bool known(String w) =>
        kCommonGivenNames.contains(w) || kAmbiguousGivenNames.contains(w);
    if (known(word)) return word;
    // Ekli biçim ("Ahmete"). Üç harfli kök yalnız büyük harfle ("Aliyi").
    final shortest = token.capitalized ? 3 : 4;
    for (final stem in stemsOf(word)) {
      if (stem.length >= shortest && known(stem)) return stem;
    }
    return null;
  }

  /// [i] konumundaki [name] adının ardından, en çok iki sözcük içinde, konu
  /// ipucu geliyor mu.
  static bool _isTopic(List<AvatarToken> tokens, int i, String name) {
    final token = tokens[i];
    // "Fatiha" sözlükte "Fatih" + "a" gibi görünür: konu adıdır.
    final addressed =
        !_sacredNames.contains(token.folded) &&
        token.folded.startsWith(name) &&
        _dativeEndings.contains(token.folded.substring(name.length));
    for (var j = i + 1; j < tokens.length && j <= i + 2; j++) {
      final word = tokens[j].folded;
      for (final cue in _topicCues) {
        if (suffixAfterRoot(word, cue) == null) continue;
        return !(addressed && _genericCues.contains(cue));
      }
      // "Ahmet siyer soruları": ipucu araya giren konunundur.
      if (_cueBlockers.contains(word) ||
          isReligionWord(word) ||
          tokens[j].isNumber) {
        return false;
      }
    }
    return false;
  }

  static bool _isName(List<AvatarToken> tokens, int i, bool allCaps) {
    final token = tokens[i];
    final name = _dictionaryName(token);
    if (name == null) return false;
    // Konu istisnası yalnız dinî adlar ve kavram adları içindir: "Ahmet
    // hakkında" bir kişidir.
    final topical =
        _sacredNames.contains(token.folded) ||
        _sacredNames.contains(name) ||
        _conceptNames.contains(name);
    if (topical && _isTopic(tokens, i, name)) return false;
    if (_sacredNames.contains(name)) return true;
    final marked = token.hasApostrophe || token.capitalized && !allCaps;
    if (_conceptNames.contains(name) || kAmbiguousGivenNames.contains(name)) {
      return marked;
    }
    return true;
  }
}
