/// Metin düzeyi kurallar: sözcük sayımı, bozuk karakter, Arapça ve NFC
/// (ADR 0028).
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

final RegExp _whitespace = RegExp(r'\s+');
final RegExp _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);
final RegExp _arabicLetter = RegExp(
  r'^(?=\p{L})\p{Script_Extensions=Arabic}$',
  unicode: true,
);

/// Sözcük sayısı: boşlukla ayrılan ve en az bir harf ya da rakam içeren
/// parçalar. Tek başına `?`, `+`, `…` sözcük sayılmaz; `Kur'an-ı` tek
/// sözcüktür.
int wordCount(String text) =>
    text.split(_whitespace).where(_letterOrDigit.hasMatch).length;

// Görünmeyen biçim karakterleri: yumuşak tire, birleştirici, sıfır genişlikli
// boşluk/birleştiriciler, yön işaretleri, sözcük birleştirici ve BOM.
final RegExp _invisible = RegExp(
  r'[\u00AD\u034F\u061C\u200B-\u200F\u202A-\u202E\u2060\u2066-\u2069\uFEFF]',
);

/// [text] içinden görünmeyen karakterleri atar. Yalnız karşılaştırma içindir;
/// metin değiştirilmez.
String stripInvisible(String text) => text.replaceAll(_invisible, '');

// Metinde hiç bulunmaması gerekenler. ZWNJ/ZWJ (U+200C/D) Arapça bitişmede,
// LRM/RLM karışık yönlü metinde meşrudur.
bool _forbiddenInvisible(int c) =>
    c == 0x200B || (c >= 0x202A && c <= 0x202E) || (c >= 0x2066 && c <= 0x2069);

// UTF-8 devam baytının Latin-1 ya da Windows-1252 olarak okunmuş hâli.
const String _continuation =
    r'[\u0080-\u00BF\u20AC\u201A\u0192\u201E\u2026\u2020\u2021\u02C6\u2030'
    r'\u0160\u2039\u0152\u017D\u2018\u2019\u201C\u201D\u2022\u2013\u2014\u02DC'
    r'\u2122\u0161\u203A\u0153\u017E\u0178]';

// Ã Ä Å Ø Ù + devam baytı (Türkçe ve Arapça harfler), Â + Latin-1 devam baytı
// (Â Türkçede meşrudur: Âdem, Â’mâ, «Â») ve «â€» (tırnak, tire).
final RegExp _mojibake = RegExp(
  '[\\u00C3\\u00C4\\u00C5\\u00D8\\u00D9]$_continuation'
  r'|(?<!\u00AB)\u00C2[\u0080-\u00BF]|\u00E2\u20AC',
);

// Bütün değer olarak yer tutucu (arama biçiminde).
const Set<String> _placeholders = {
  'bilinmiyor',
  'bilinmemekte',
  'henuz bilinmiyor',
  'yok',
  'belirsiz',
  'belli degil',
  'henuz belli degil',
  'todo',
  'tbd',
  'n a',
};

// Değerin sonunda duran editör notu: «sonra yazılacak», «editör ekleyecek».
final RegExp _noteEnding = RegExp(
  r'(^| )(eklenecek|ekleyecek|yazilacak|yazacak|doldurulacak|girilecek|'
  r'belirlenecek|netlestirilecek)$|^(todo|tbd)( |$)',
);

final RegExp _angled = RegExp(r'^<.*>$');

/// [value] bilgi taşımayan bir yer tutucu mu: harf/rakam yok, `<…>`, bilinen
/// yer tutucu sözcük ya da açık editör notu.
bool isPlaceholder(String value) {
  final raw = stripInvisible(value).trim();
  if (!_letterOrDigit.hasMatch(raw) || _angled.hasMatch(raw)) return true;
  final text = normalizeForSearch(raw);
  return _placeholders.contains(text) || _noteEnding.hasMatch(text);
}

/// Bir metindeki bozulma: kararlı kod ve Türkçe açıklama.
typedef TextProblem = ({String code, String message});

// Metinde meşru olan sunum biçimleri: süslü ayraçlar ve saygı/kalıp
// bitişikleri (ﷲ, ﷺ, ﷻ, ﷽ ve Unicode 14 ekleri).
bool _allowedForm(int c) =>
    (c >= 0xFD3E && c <= 0xFD4F) ||
    c == 0xFDF2 ||
    c == 0xFDFA ||
    c == 0xFDFB ||
    (c >= 0xFDFD && c <= 0xFDFF);

bool _presentationForm(int c) =>
    (c >= 0xFB50 && c <= 0xFDFF) || (c >= 0xFE70 && c <= 0xFEFF);

// Vakıf işaretleri: mushaf imlasında boşluktan sonra da yazılır.
bool _pauseMark(int c) => c >= 0x06D6 && c <= 0x06DC;

bool _arabicMark(int c) =>
    (c >= 0x0610 && c <= 0x061A) ||
    (c >= 0x064B && c <= 0x065F) ||
    c == 0x0670 ||
    _pauseMark(c) ||
    (c >= 0x06DF && c <= 0x06E4) ||
    c == 0x06E7 ||
    c == 0x06E8 ||
    (c >= 0x06EA && c <= 0x06ED) ||
    (c >= 0x08D3 && c <= 0x08FF && c != 0x08E2);

// Görünmeyen birleştiriciler hareke ile harfin arasına girebilir.
bool _joiner(int c) => c == 0x200C || c == 0x200D || c == 0x034F;

String _code(int c) => 'U+${c.toRadixString(16).toUpperCase().padLeft(4, '0')}';

bool _sameCharacters(String first, String second) =>
    (first.runes.toList()..sort()).join(' ') ==
    (second.runes.toList()..sort()).join(' ');

/// [text] içindeki bozulmalar; her kod en çok bir kez.
List<TextProblem> textProblems(String text) {
  final problems = <String, String>{};
  // Kendinden önceki en yakın harf/boşluk (işaretler atlanarak).
  int? base;
  if (_mojibake.firstMatch(text) case final match?) {
    problems['bozuk-kodlama'] =
        'yanlış kodlamayla okunmuş metin var («${match[0]}»); UTF-8 kaynağından '
        'yeniden yazın';
  }
  for (final c in text.runes) {
    if (_forbiddenInvisible(c)) {
      problems['gorunmez-karakter'] =
          'görünmeyen boşluk ya da yön denetim karakteri var (${_code(c)}); '
          'silin';
    }
    if (c == 0xFFFD) {
      problems['bozuk-karakter'] =
          'U+FFFD (çözülemeyen karakter) var; metni kaynağından yeniden yazın';
    } else if (_presentationForm(c) && !_allowedForm(c)) {
      problems['arapca-sunum-bicimi'] =
          'Arapça sunum biçimi ya da görünmez işaret var (${_code(c)}); '
          'temel harflerle yazın';
    }
    if (_joiner(c)) continue;
    if (_arabicMark(c)) {
      final carried =
          base != null &&
          (_arabicLetter.hasMatch(String.fromCharCode(base)) ||
              (_pauseMark(c) && base == 0x20));
      if (!carried) {
        problems['sahipsiz-hareke'] =
            'taşıyıcı Arapça harfi olmayan hareke var (${_code(c)})';
      }
      continue;
    }
    base = c;
  }
  final composed = unorm.nfc(text);
  if (composed != text) {
    // Araç metni kendiliğinden değiştirmez; editöre kopyalanacak hâli verir.
    final difference = _sameCharacters(text, composed)
        ? 'fark yalnız işaretlerin sırasında (ör. şedde ve üstün)'
        : 'fark yalnız harf ve işaretin ayrı yazılmasında';
    problems['nfc'] =
        'metin yanlış değil, ama NFC biçiminde değil: $difference; iki yazım '
        'kanonik eşdeğerdir. Şu NFC hâlini kopyalayıp yapıştırın: «$composed»';
  }
  return [
    for (final MapEntry(:key, :value) in problems.entries)
      (code: key, message: value),
  ];
}
