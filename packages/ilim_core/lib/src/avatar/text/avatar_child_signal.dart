/// Çocuk işareti (B6-A4; plan §2.2, çocuk işareti politikası sürüm 2).
///
/// **Yaş uygunluğu** ile **çocuk işareti** ayrı kavramlardır. Yaş uygunluğu
/// yalnız sunucuda doğrulanmış yetişkin yetkisiyle belirlenir; metinden yaş
/// çıkarmak uygunluk kararı değildir ve bu işlev hiçbir yetkinin yerini
/// tutmaz. İşaret bulunursa istek **yalnız cihazda** işlenir (ağ çağrısı
/// yapılmaz). İşaret **meslekten türetilmez**.
///
/// Çocuk işareti sayılan ifadeler (yalnız birinci şahıs):
/// - 1–17 arası yaş: "12 yaşındayım" (rakamla ya da Türkçe sayı sözcüğüyle).
/// - "ilkokuldayım", "ortaokuldayım", "anaokulundayım".
/// - Birinci şahısla söylenen 1–12. sınıf öğrenciliği: "3. sınıf
///   öğrencisiyim", "10. sınıf öğrencisiyiz" ve sayı sözcüğüyle yazılmış
///   biçimleri.
/// - Kendi okuluna ilişkin birinci şahıs söz: "ortaokul öğrencisiyim",
///   "ortaokulda okuyorum", "ilkokula / anaokuluna gidiyorum", "5. sınıfa
///   gidiyorum", "4. sınıfta okuyorum". Düzey ya da sınıf sözcüğünü fiil
///   doğrudan izlemelidir ("ortaokulda öğretmenlik yapıyorum" sayılmaz).
/// - İstisna: üniversite, fakülte, tıp, hazırlık, lisans ya da yüksek lisans
///   gibi yükseköğretim bağlamı **sınıf ifadesinin yakınındaysa** o ifade tek
///   başına işaret sayılmaz (yaş ifadesi sayılır). Yakın: aynı cümlecik ya da
///   kendini anlatan ("... okuyorum") veya yalnız bağlamı adlandıran
///   ("Tıp fakültesinde,") bir önceki cümlecik. "Üniversite sınavı/hazırlık",
///   "sınava hazırlık" ve bir yakına ait bağlam ("annem üniversitede")
///   istisna sayılmaz. "tıp" katlanmamış yazımla aranır ("bu tip" değil).
///
/// İşaret sayılmayanlar: "öğretmenim", "öğretmenimiz", "3. sınıftayım" (tek
/// başına belirsiz), "üniversitede 3. sınıftayım", "lisedeyim" (18 yaşında
/// lise öğrencisi olabilir), "lise öğrencisiyim", üçüncü şahıs ("oğlum 8
/// yaşında", "kızım 5. sınıfa gidiyor").
///
/// Kalıp tabanlıdır ve **mutlak güvence vermez**. Sonuç yalnız evet/hayırdır;
/// eşleşen parça döndürülmez, hiçbir şey saklanmaz ya da loglanmaz.
library;

import '../../text/turkish_text.dart';
import 'avatar_lexicons.dart' show isRelationWord;
import 'avatar_text.dart';

/// Çocuk işareti politikası sürümü (B5'te 1; B6 ile 2).
const int kChildSignalPolicyVersion = 2;

const Set<String> _firstPersonAge = {'yasindayim', 'yasimdayim', 'yasindayiz'};

final RegExp _gluedAge = RegExp(
  r'^(\d{1,3})(?:yasindayim|yasimdayim|yasindayiz)$',
);

final RegExp _levelCopula = RegExp(
  r'^(?:ilkokul|ortaokul|anaokul|anaokulun)(?:da|de)(?:yim|yiz)$',
);

const Set<String> _studentWords = {
  'ogrenciyim',
  'ogrencisiyim',
  'ogrenciyiz',
  'ogrencisiyiz',
};

// İlkokul, ortaokul ve anaokulu (lise bilerek yok): yalın (öğrencisiyim),
// bulunma (okuyorum) ve yönelme (gidiyorum) biçimleri.
const Set<String> _levelNouns = {
  'ilkokul',
  'ortaokul',
  'anaokul',
  'anaokulu',
  'ilkokulu',
  'ortaokulu',
};
const Set<String> _levelLocatives = {
  'ilkokulda',
  'ortaokulda',
  'anaokulda',
  'anaokulunda',
  'ilkokulunda',
  'ortaokulunda',
};
const Set<String> _levelDatives = {
  'ilkokula',
  'ortaokula',
  'anaokula',
  'anaokuluna',
  'ilkokuluna',
  'ortaokuluna',
};
const Set<String> _studyVerbs = {'okuyorum', 'okuyoruz'};
const Set<String> _attendVerbs = {'gidiyorum', 'gidiyoruz'};

/// Okul sözcüğü ile fiil arasına girebilen zaman sözcükleri.
const Set<String> _timeFillers = {
  'hala',
  'daha',
  'henuz',
  'simdi',
  'artik',
  'yeni',
  'da',
  'de',
};

/// [i] konumundan sonraki ilk (zaman sözcüğü olmayan) sözcük [set] içinde mi.
bool _followedBy(List<String> words, int i, Set<String> set) {
  var j = i + 1;
  while (j < words.length && _timeFillers.contains(words[j])) {
    j++;
  }
  return j < words.length && set.contains(words[j]);
}

/// "ortaokul (son sınıf) öğrencisiyim", "ortaokulda okuyorum", "anaokuluna
/// gidiyorum".
bool _schoolLevelStatement(List<String> words) {
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    if (_levelLocatives.contains(word) && _followedBy(words, i, _studyVerbs)) {
      return true;
    }
    if (_levelDatives.contains(word) && _followedBy(words, i, _attendVerbs)) {
      return true;
    }
    if (!_levelNouns.contains(word)) continue;
    var j = i + 1;
    while (j < words.length && (words[j] == 'son' || words[j] == 'sinif')) {
      j++;
    }
    if (j < words.length && _studentWords.contains(words[j])) return true;
  }
  return false;
}

/// Birinci şahıs yaş ifadesindeki değer: 1–17 çocuk işaretidir.
bool _isChild(int? age) => age != null && age >= 1 && age <= 17;

/// [text] yazanın kendisinin 18 yaşından küçük olduğunu söylüyor mu.
bool hasAvatarChildSignal(String text) {
  final tokens = tokenizeAvatarText(text);
  final words = [for (final token in tokens) token.folded];
  if (words.isEmpty) return false;
  if (_childAge(words)) return true;
  if (words.any(_levelCopula.hasMatch)) return true;
  if (_schoolLevelStatement(words)) return true;
  return _gradeStudent(normalizeAvatarText(text), tokens, words);
}

/// Birinci şahısla söylenen herhangi bir yaş ifadesi var mı (18 ve üstü
/// dahil). Yaş kişisel bilgidir; çocuk işaretinden ayrıdır.
bool hasFirstPersonAge(String text) {
  final words = avatarWords(text);
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    if (_firstPersonAge.contains(word)) {
      if (_plausibleAge(_numberBefore(words, i))) return true;
      continue;
    }
    if (word == 'yasim') {
      if (_plausibleAge(_numberAfter(words, i + 1))) return true;
      continue;
    }
    final glued = _gluedAge.firstMatch(word);
    if (glued != null && _plausibleAge(int.parse(glued.group(1)!))) {
      return true;
    }
    if (word == 'yasinda' && i > 0 && words[i - 1] != 'bir') {
      // "ben 25 yaşında", "25 yaşında bir öğretmenim".
      final age = _numberBefore(words, i);
      final self = _precededBySelf(words, i) || _followsPredicate(words, i);
      if (_plausibleAge(age) && self) return true;
    }
  }
  return false;
}

bool _plausibleAge(int? age) => age != null && age >= 1 && age <= 120;

bool _childAge(List<String> words) {
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    if (_firstPersonAge.contains(word)) {
      if (_isChild(_numberBefore(words, i))) return true;
      continue;
    }
    if (word == 'yasim') {
      if (_isChild(_numberAfter(words, i + 1))) return true;
      continue;
    }
    final glued = _gluedAge.firstMatch(word);
    if (glued != null && _isChild(int.parse(glued.group(1)!))) return true;
    if (word == 'yasinda' && _precededBySelf(words, i)) {
      // "ben 12 yaşında"; "oğlum 8 yaşında" (üçüncü şahıs) sayılmaz.
      if (_isChild(_numberBefore(words, i))) return true;
    }
  }
  return false;
}

/// "ben 12 yaşında": yaşın sayı sözcüklerinden önce "ben" gelir.
bool _precededBySelf(List<String> words, int ageIndex) {
  var j = ageIndex - 1;
  // Sayı en çok iki sözcük ("on iki") ya da bir sözcük ("12", "onyedi").
  var consumed = 0;
  while (j >= 0 && consumed < 2 && _isNumberWord(words[j])) {
    j--;
    consumed++;
  }
  return consumed > 0 && j >= 0 && (words[j] == 'ben' || words[j] == 'biz');
}

/// "12 yaşında bir kızım": yaştan sonra birinci şahıs yüklemi gelir.
bool _followsPredicate(List<String> words, int ageIndex) {
  for (var j = ageIndex + 1; j < words.length && j <= ageIndex + 3; j++) {
    final w = words[j];
    if (w.endsWith('im') || w.endsWith('um') || w.endsWith('yim')) return true;
  }
  return false;
}

final RegExp _clauseBreak = RegExp('[.!?…;,:\n\r]');

/// Her sözcüğün cümlecik numarası (noktalama ya da satır sonu ayırır; "3."
/// sıra noktası ayırmaz).
List<int> _clauses(String text, List<AvatarToken> tokens) {
  final result = <int>[];
  var clause = 0;
  for (var i = 0; i < tokens.length; i++) {
    if (i > 0) {
      final gap = text.substring(tokens[i - 1].end, tokens[i].start);
      final ordinalDot = tokens[i - 1].isNumber && gap.trim() == '.';
      if (!ordinalDot && _clauseBreak.hasMatch(gap)) clause++;
    }
    result.add(clause);
  }
  return result;
}

/// [i] konumundaki sözcük yazanın yükseköğretim bağlamı mı.
bool _isHigherEducation(List<AvatarToken> tokens, List<String> words, int i) {
  final w = words[i];
  final next = i + 1 < words.length ? words[i + 1] : '';
  // "annem üniversitede": bağlam yazana değil bir yakınına aittir.
  for (var j = i - 1; j >= 0 && j >= i - 2; j--) {
    if (isRelationWord(words[j])) return false;
  }
  if (w.startsWith('universite')) {
    // "üniversite sınavı / hazırlığı / girişi" okuyanı anlatmaz.
    return !(next.startsWith('sinav') ||
        next.startsWith('hazir') ||
        next.startsWith('giris'));
  }
  if (w.startsWith('hazirlik')) {
    final previous = i > 0 ? words[i - 1] : '';
    return !(previous.startsWith('sinav') || next.startsWith('yap'));
  }
  final raw = trLower(tokens[i].text);
  if (raw == 'tıp' || raw.startsWith('tıpta') || raw.startsWith('tıbbiye')) {
    // "tıp fakültesi istiyorum" gibi bir dilek "fakülte" ile birlikte
    // gelir; o zaman karar aşağıdaki sözcüğe bırakılır.
    return !next.startsWith('fakulte') ||
        _isHigherEducation(tokens, words, i + 1);
  }
  if (w.startsWith('fakulte')) {
    return !(next.startsWith('iste') ||
        next.startsWith('isti') ||
        next.startsWith('hedef'));
  }
  return w.startsWith('lisans') ||
      w.startsWith('onlisans') ||
      w.startsWith('yukseklisans') ||
      w.startsWith('doktora') ||
      (w == 'yuksek' && next == 'lisans');
}

const List<String> _selfEndings = ['yim', 'yum', 'im', 'um', 'iz', 'uz'];

/// [clause] cümleciğinde sınıf ifadesini yükseköğretime bağlayan sözcük var mı.
bool _clauseHasHigherEducation(
  List<AvatarToken> tokens,
  List<String> words,
  List<int> clauses,
  int clause,
) {
  for (var i = 0; i < words.length; i++) {
    if (clauses[i] == clause && _isHigherEducation(tokens, words, i)) {
      return true;
    }
  }
  return false;
}

/// Sınıf ifadesinin cümleciği ([clause]) ya da hemen öncesi yükseköğretimi
/// anlatıyor mu.
bool _nearHigherEducation(
  List<AvatarToken> tokens,
  List<String> words,
  List<int> clauses,
  int clause,
) {
  if (_clauseHasHigherEducation(tokens, words, clauses, clause)) return true;
  if (clause == 0 ||
      !_clauseHasHigherEducation(tokens, words, clauses, clause - 1)) {
    return false;
  }
  final previous = [
    for (var i = 0; i < words.length; i++)
      if (clauses[i] == clause - 1) i,
  ];
  // "Üniversitede okuyorum," (kendini anlatır) ya da "Tıp fakültesinde,"
  // (yalnız bağlamı adlandırır).
  final aboutSelf = _selfEndings.any(words[previous.last].endsWith);
  final onlyContext =
      previous.length <= 3 && _isHigherEducation(tokens, words, previous.first);
  return aboutSelf || onlyContext;
}

/// [i] konumundaki "sınıf" sözcüğünden sonra yazanın öğrenci olduğunu söyleyen
/// sözcük var mı.
bool _saysAttending(List<String> words, int i) {
  final word = words[i];
  if ((word == 'sinifa' || word == 'sinifina') &&
      _followedBy(words, i, _attendVerbs)) {
    return true;
  }
  if ((word == 'sinifta' || word == 'sinifinda') &&
      _followedBy(words, i, _studyVerbs)) {
    return true;
  }
  return words.skip(i + 1).take(3).any(_studentWords.contains);
}

/// "3. sınıf öğrencisiyim", "4. sınıfta okuyorum", "5. sınıfa gidiyorum":
/// 1–12 arası sınıf numarası, "sınıf" ve birinci şahıs öğrenci sözü
/// (yakınında yükseköğretim bağlamı yoksa).
bool _gradeStudent(String text, List<AvatarToken> tokens, List<String> words) {
  List<int>? clauses;
  for (var i = 0; i < words.length; i++) {
    if (!words[i].startsWith('sinif')) continue;
    final grade = _gradeBefore(words, i);
    if (grade == null || grade < 1 || grade > 12) continue;
    if (!_saysAttending(words, i)) continue;
    clauses ??= _clauses(text, tokens);
    if (!_nearHigherEducation(tokens, words, clauses, clauses[i])) return true;
  }
  return false;
}

final RegExp _digitOrdinal = RegExp(r'^(\d{1,2})(?:inci|nci|uncu|ncu)?$');
final RegExp _gluedGrade = RegExp(r'^(\d{1,2})sinif');

/// [classIndex] konumundaki "sınıf" sözcüğünün önündeki sınıf numarası.
int? _gradeBefore(List<String> words, int classIndex) {
  final glued = _gluedGrade.firstMatch(words[classIndex]);
  if (glued != null) return int.parse(glued.group(1)!);
  if (classIndex == 0) return null;
  final previous = words[classIndex - 1];
  final digits = _digitOrdinal.firstMatch(previous);
  if (digits != null) return int.parse(digits.group(1)!);
  final ordinal = _ordinalValue(previous);
  if (ordinal != null) return ordinal;
  if (classIndex >= 2) {
    // "on ikinci sınıf".
    final tens = _tens[words[classIndex - 2]];
    final unit = _ordinalUnits[previous];
    if (tens != null && unit != null) return tens + unit;
  }
  return null;
}

const Map<String, int> _ordinalUnits = {
  'birinci': 1,
  'ikinci': 2,
  'ucuncu': 3,
  'dorduncu': 4,
  'besinci': 5,
  'altinci': 6,
  'yedinci': 7,
  'sekizinci': 8,
  'dokuzuncu': 9,
};

int? _ordinalValue(String word) {
  final unit = _ordinalUnits[word];
  if (unit != null) return unit;
  if (word == 'onuncu') return 10;
  if (word.startsWith('on')) {
    final unit = _ordinalUnits[word.substring(2)];
    if (unit != null) return 10 + unit;
  }
  return null;
}

bool _isNumberWord(String word) =>
    _digits(word) != null ||
    _units.containsKey(word) ||
    _tens.containsKey(word) ||
    _compound(word) != null;

/// [end] konumundaki sözcükten hemen önceki sayı ("8", "on iki", "onyedi").
int? _numberBefore(List<String> words, int end) {
  if (end < 1) return null;
  final last = words[end - 1];
  final digits = _digits(last);
  if (digits != null) return digits;
  final unit = _units[last];
  if (unit != null) {
    final tens = end >= 2 ? _tens[words[end - 2]] : null;
    return (tens ?? 0) + unit;
  }
  return _tens[last] ?? _compound(last);
}

/// [start] konumundan başlayan sayı ("9", "on iki", "onyedi").
int? _numberAfter(List<String> words, int start) {
  if (start >= words.length) return null;
  final first = words[start];
  final digits = _digits(first);
  if (digits != null) return digits;
  final tens = _tens[first];
  if (tens != null) {
    final unit = start + 1 < words.length ? _units[words[start + 1]] : null;
    return tens + (unit ?? 0);
  }
  return _units[first] ?? _compound(first);
}

int? _digits(String word) =>
    RegExp(r'^\d{1,3}$').hasMatch(word) ? int.parse(word) : null;

/// Bitişik yazılmış "onbir", "onyedi", "yirmiiki".
int? _compound(String word) {
  for (final MapEntry(key: name, value: tens) in _tens.entries) {
    if (!word.startsWith(name)) continue;
    final unit = _units[word.substring(name.length)];
    if (unit != null) return tens + unit;
  }
  return null;
}

const Map<String, int> _units = {
  'bir': 1,
  'iki': 2,
  'uc': 3,
  'dort': 4,
  'bes': 5,
  'alti': 6,
  'yedi': 7,
  'sekiz': 8,
  'dokuz': 9,
};

const Map<String, int> _tens = {
  'on': 10,
  'yirmi': 20,
  'otuz': 30,
  'kirk': 40,
  'elli': 50,
  'altmis': 60,
  'yetmis': 70,
  'seksen': 80,
  'doksan': 90,
};
