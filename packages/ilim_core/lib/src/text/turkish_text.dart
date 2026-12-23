/// Türkçe büyük/küçük harf ve arama normalleştirmesi.
///
/// `String.toLowerCase()` / `toUpperCase()` Türkçe i/İ ve ı/I çiftlerini
/// yanlış çevirir; projede yalnızca bu dosyadaki işlevler kullanılır.
library;

final RegExp _combiningMarks = RegExp(r'\p{M}', unicode: true);

// Kesme işaretleri ve ayn/hemze yazım işaretleri sözcüğü bölmez, silinir.
final RegExp _apostrophes = RegExp('[\'’‘‛ʼʻʽʾʿ`´]');

final RegExp _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

const Map<String, String> _folding = {
  'ı': 'i',
  'â': 'a',
  'î': 'i',
  'û': 'u',
  'ç': 'c',
  'ğ': 'g',
  'ö': 'o',
  'ş': 's',
  'ü': 'u',
};

final RegExp _foldable = RegExp('[${_folding.keys.join()}]');

/// Türkçe kurallarıyla küçük harfe çevirir: İ → i, I → ı.
String trLower(String input) => input
    // Ayrışık yazılmış İ (I + birleştirici nokta) önce ele alınır.
    .replaceAll('İ', 'i')
    .replaceAll('İ', 'i')
    .replaceAll('I', 'ı')
    .toLowerCase();

/// Türkçe kurallarıyla büyük harfe çevirir: i → İ, ı → I.
String trUpper(String input) =>
    input.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Arama ve takma ad eşleştirmesi için metni sadeleştirir.
///
/// Küçük harfe çevirir, ı/â/î/û/ç/ğ/ö/ş/ü harflerini katlar, birleştirici
/// işaretleri ve kesme işaretlerini siler, diğer noktalamayı boşluğa çevirir.
/// İndekslenen metin ve sorgu aynı işlevden geçmelidir.
String normalizeForSearch(String input) =>
    trLower(input)
        .replaceAll(_combiningMarks, '')
        .replaceAllMapped(_foldable, (match) => _folding[match[0]]!)
        .replaceAll(_apostrophes, '')
        .replaceAll(_nonWord, ' ')
        .trim();

/// Kullanıcı girdisinden güvenli bir FTS5 sorgusu üretir.
///
/// Her sözcük `"..."*` olarak tırnaklanır (önek araması); böylece girdideki
/// FTS5 işleçleri (`OR`, `NOT`, `*`, `"`, `:` …) işleç sayılmaz.
/// Aranacak sözcük yoksa null döner.
String? buildFtsQuery(String input) {
  final normalized = normalizeForSearch(input);
  if (normalized.isEmpty) return null;
  // Normalleştirme harf ve rakam dışındaki her şeyi (tırnak dahil) attığı
  // için sözcüklerin ayrıca kaçışlanması gerekmez.
  return normalized.split(' ').map((token) => '"$token"*').join(' ');
}
