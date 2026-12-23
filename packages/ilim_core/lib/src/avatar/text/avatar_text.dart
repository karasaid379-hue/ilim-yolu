/// Avatar metin korumalarının ortak metin araçları (B6-A4).
///
/// İstemci (`AvatarInputGuard`) ve sunucu (`AvatarPiiRules` çağıranı) aynı
/// normalleştirme ve sözcük ayırma kurallarını kullansın diye `ilim_core`
/// içindedir. Hiçbir işlev metni saklamaz ya da loglamaz.
library;

import 'package:characters/characters.dart';

import '../../text/turkish_text.dart';

/// Kendini tanıtma metninin en çok uzunluğu (Unicode karakter kümesi).
const int kAvatarMaxTextChars = 200;

/// Metin 200 karakteri aşıyor mu (sunucu kırpmaz, reddeder).
bool isAvatarTextTooLong(String text) =>
    text.characters.length > kAvatarMaxTextChars;

final RegExp _format = RegExp(r'\p{Cf}', unicode: true);

/// Taban harf + birleşen işaret → birleşik harf (NFC'nin Türkçe alfabe ve
/// şapkalı ünlüler için alt kümesi).
const Map<String, String> _compose = {
  'c\u0327': 'ç',
  'C\u0327': 'Ç',
  's\u0327': 'ş',
  'S\u0327': 'Ş',
  'g\u0306': 'ğ',
  'G\u0306': 'Ğ',
  'o\u0308': 'ö',
  'O\u0308': 'Ö',
  'u\u0308': 'ü',
  'U\u0308': 'Ü',
  'I\u0307': 'İ',
  'a\u0302': 'â',
  'A\u0302': 'Â',
  'i\u0302': 'î',
  'I\u0302': 'Î',
  'u\u0302': 'û',
  'U\u0302': 'Û',
};

final RegExp _composable = RegExp(
  '[cCsSgGoOuUIaAi][\u0327\u0302\u0306\u0307\u0308]',
);

/// Korumalardan ÖNCE uygulanan normalleştirme:
///
/// 1. Biçim karakterleri (`\p{Cf}`: sıfır genişlikli boşluk ve birleştirici,
///    yumuşak tire, yön işaretleri, BOM) silinir.
/// 2. Tam genişlikli ASCII ve Arapça-Hint rakamları ASCII'ye katlanır.
/// 3. Ayrık yazılmış Türkçe harfler (taban + birleşen işaret) birleştirilir.
String normalizeAvatarText(String text) {
  final withoutFormat = text.replaceAll(_format, '');
  final buffer = StringBuffer();
  for (final rune in withoutFormat.runes) {
    buffer.writeCharCode(_foldRune(rune));
  }
  return buffer.toString().replaceAllMapped(
    _composable,
    (m) => _compose[m.group(0)!] ?? m.group(0)!,
  );
}

int _foldRune(int rune) {
  if (rune >= 0xFF01 && rune <= 0xFF5E) return rune - 0xFF01 + 0x21;
  if (rune == 0x3000) return 0x20;
  if (rune >= 0x0660 && rune <= 0x0669) return rune - 0x0660 + 0x30;
  if (rune >= 0x06F0 && rune <= 0x06F9) return rune - 0x06F0 + 0x30;
  return rune;
}

final RegExp _lineBreak = RegExp('[\n\r\v\f\u0085\u2028\u2029]');

final RegExp _sentenceEnd = RegExp(r'[.!?…]$');

final RegExp _trailingPause = RegExp(r'[\s,;:]+$');

/// Ardından gelen satırın aynı tümceyi sürdürdüğü sözcükler ("adım⏎X").
const Set<String> _nameIntroWords = {
  'adim',
  'ismim',
  'soyadim',
  'soyismim',
  'lakabim',
};

/// Satır sonlarını cümle sonuna (". ") çevirir; korumalardan ÖNCE, istemcide
/// ve sunucuda aynı biçimde uygulanır (B6). Böylece istem temizliğinin satır
/// sonunu boşluğa çevirmesi iki satırı tek cümle yapmaz.
///
/// Satır zaten cümle sonuyla bitiyorsa yalnız boşluk konur. Ad tanıtan
/// sözcükten ("adım", "soyadım:") sonraki satır sonu boşluk olur: ad,
/// korumalardan satıra bölünerek kaçamaz.
String joinAvatarLines(String text) {
  if (!_lineBreak.hasMatch(text)) return text;
  final lines = [
    for (final line in text.split(_lineBreak))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  var joined = '';
  for (final line in lines) {
    if (joined.isEmpty) {
      joined = line;
    } else if (_nameIntroWords.contains(avatarWords(joined).lastOrNull ?? '')) {
      joined = '$joined $line';
    } else if (_sentenceEnd.hasMatch(joined)) {
      joined = '$joined $line';
    } else {
      joined = '${joined.replaceFirst(_trailingPause, '')}. $line';
    }
  }
  return joined;
}

/// Metindeki bir sözcük (ya da sayı) parçası.
final class AvatarToken {
  /// Parça oluşturur.
  const AvatarToken({
    required this.start,
    required this.end,
    required this.text,
    required this.folded,
    required this.base,
    required this.hasApostrophe,
    required this.capitalized,
    required this.sentenceInitial,
  });

  /// Normalleştirilmiş metindeki başlangıç konumu.
  final int start;

  /// Bitiş konumu (dışlayıcı).
  final int end;

  /// Özgün yazım.
  final String text;

  /// `normalizeForSearch` ile katlanmış, boşluksuz biçim (kesme işareti
  /// silinmiştir: "Malatya'da" → `malatyada`).
  final String folded;

  /// Kesme işaretinden önceki kısmın katlanmış biçimi (yoksa [folded]).
  final String base;

  /// Kesme işaretiyle ek almış mı ("Malatya'da").
  final bool hasApostrophe;

  /// Büyük harfle mi başlıyor (Türkçe i/İ, ı/I kurallarıyla).
  final bool capitalized;

  /// Cümlenin ilk sözcüğü mü.
  final bool sentenceInitial;

  /// Yalnız rakamlardan mı oluşuyor.
  bool get isNumber => RegExp(r'^\d+$').hasMatch(folded);
}

final RegExp _tokenPattern = RegExp(
  r"[\p{L}\p{M}\p{N}]+(?:['’‘ʼʻ`´][\p{L}\p{M}]+)*",
  unicode: true,
);

final RegExp _apostrophe = RegExp('[\'’‘ʼʻ`´]');

final RegExp _sentenceBreak = RegExp('[.!?…\n\r]');

/// Tek harfli parçaları birbirine bağlayan ayraçlar ("i.m.a.m", "i m a m").
final RegExp _splitGap = RegExp(r'^[\s.\-_*·•/]*$');

bool _isCapital(String text) {
  if (text.isEmpty) return false;
  final first = String.fromCharCode(text.runes.first);
  return first != trLower(first) && first == trUpper(first);
}

String _foldedWord(String text) => normalizeForSearch(text).replaceAll(' ', '');

/// [input] metnini (önce normalleştirir) parçalara ayırır.
///
/// Aralarında yalnız boşluk, nokta ya da tire bulunan en az dört tek harfli
/// parça ("İ m a m ı m", "i.m.a.m.ı.m") tek sözcük olarak birleştirilir:
/// harf bölerek korumaları atlatma girişimini engeller.
List<AvatarToken> tokenizeAvatarText(String input) {
  final text = normalizeAvatarText(input);
  final raw = <({int start, int end, String text})>[
    for (final m in _tokenPattern.allMatches(text))
      (start: m.start, end: m.end, text: m.group(0)!),
  ];

  // Tek harf dizilerini birleştir.
  final merged = <({int start, int end, String text})>[];
  var i = 0;
  while (i < raw.length) {
    var j = i;
    while (j + 1 < raw.length &&
        _isSingleLetter(raw[j].text) &&
        _isSingleLetter(raw[j + 1].text) &&
        _splitGap.hasMatch(text.substring(raw[j].end, raw[j + 1].start))) {
      j++;
    }
    if (j - i + 1 >= 4) {
      merged.add((
        start: raw[i].start,
        end: raw[j].end,
        text: [for (var k = i; k <= j; k++) raw[k].text].join(),
      ));
      i = j + 1;
    } else {
      merged.add(raw[i]);
      i++;
    }
  }

  final tokens = <AvatarToken>[];
  var previousEnd = 0;
  AvatarToken? previous;
  for (final item in merged) {
    final folded = _foldedWord(item.text);
    if (folded.isEmpty) continue;
    final gap = text.substring(previousEnd, item.start);
    final ordinalDot =
        previous != null && previous.isNumber && gap.trim() == '.';
    final initial =
        previous == null || (_sentenceBreak.hasMatch(gap) && !ordinalDot);
    final apostrophe = _apostrophe.firstMatch(item.text);
    final token = AvatarToken(
      start: item.start,
      end: item.end,
      text: item.text,
      folded: folded,
      base: apostrophe == null
          ? folded
          : _foldedWord(item.text.substring(0, apostrophe.start)),
      hasApostrophe: apostrophe != null,
      capitalized: _isCapital(item.text),
      sentenceInitial: initial,
    );
    tokens.add(token);
    previous = token;
    previousEnd = item.end;
  }
  return tokens;
}

bool _isSingleLetter(String text) =>
    text.runes.length == 1 && RegExp(r'^\p{L}$', unicode: true).hasMatch(text);

/// Metnin tamamı büyük harfle mi yazılmış. Öyleyse büyük harf tek başına özel
/// ad belirtisi **değildir**.
bool isAllCapsText(List<AvatarToken> tokens) {
  var letters = false;
  for (final token in tokens) {
    if (token.isNumber) continue;
    if (token.text != trUpper(token.text)) return false;
    if (token.text.length >= 2) letters = true;
  }
  return letters;
}

/// [input] metninin katlanmış sözcükleri (bkz. [tokenizeAvatarText]).
List<String> avatarWords(String input) => [
  for (final token in tokenizeAvatarText(input)) token.folded,
];

// ---------------------------------------------------------------------------
// Ek zinciri

/// Katlanmış (ı→i, ü→u ...) Türkçe çekim ve yapım ekleri. Sözcük kökü
/// bilinen bir kökse geri kalanın ek dizisi olup olmadığına bakılır; böylece
/// "imamım", "imamıyım" kökle eşleşir ama "imambayıldı" eşleşmez.
const Set<String> _suffixAtoms = {
  'lar',
  'ler',
  'im',
  'um',
  'in',
  'un',
  'i',
  'u',
  'si',
  'su',
  'm',
  'n',
  'ni',
  'nu',
  'e',
  'a',
  'ye',
  'ya',
  'na',
  'ne',
  'da',
  'de',
  'ta',
  'te',
  'dan',
  'den',
  'tan',
  'ten',
  'la',
  'le',
  'yla',
  'yle',
  'nda',
  'nde',
  'ndan',
  'nden',
  'nin',
  'nun',
  'ki',
  'dir',
  'tir',
  'dur',
  'tur',
  'lik',
  'lig',
  'luk',
  'lug',
  'li',
  'lu',
  'siz',
  'suz',
  'ci',
  'cu',
  'yim',
  'yum',
  'yiz',
  'yuz',
  'iz',
  'uz',
  'sin',
  'siniz',
  'imiz',
  'umuz',
  'iniz',
  'unuz',
  'miz',
  'muz',
  'niz',
  'nuz',
  'ydi',
  'di',
  'ti',
  'du',
  'tu',
  'mis',
  'mus',
  'ymis',
  'ca',
  'ce',
};

/// [rest] boşsa ya da bilinen ek dizisinden (en çok beş ek) oluşuyorsa
/// doğrudur.
bool isSuffixChain(String rest, {int maxAtoms = 5}) {
  if (rest.isEmpty) return true;
  if (maxAtoms == 0) return false;
  for (var length = 1; length <= rest.length && length <= 5; length++) {
    if (_suffixAtoms.contains(rest.substring(0, length)) &&
        isSuffixChain(rest.substring(length), maxAtoms: maxAtoms - 1)) {
      return true;
    }
  }
  return false;
}

/// [word] "kök + ek dizisi" biçiminde mi; öyleyse eki döndürür.
String? suffixAfterRoot(String word, String root) {
  if (!word.startsWith(root)) return null;
  final rest = word.substring(root.length);
  return isSuffixChain(rest) ? rest : null;
}
