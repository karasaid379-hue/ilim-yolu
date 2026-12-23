/// Yer adından köken/konum ve adlandırılmış yerde oturma beyanı (B6 eki;
/// plan §4.2).
///
/// İki sınıf:
/// - **İl/ilçe adı + ek:** köken ("Ankaralıyım", "Konyalı bir aşçıyım"),
///   bulunma/ayrılma ("İzmirde bahçeyle uğraşırım"), taşınma fiiliyle
///   yönelme ("Ankaraya taşındım"), "aslen Sivas".
/// - **Adlandırılmış yerde oturma:** "X mahallesinde / sokağında / sitesinde
///   / köyünde oturuyorum" ve "... mahallesindeyim". X izin sözlüğünde olsa da
///   geçerlidir ("Lale mahallesinde oturuyorum").
///
/// Sıradan sözcükle aynı yazılan yer adları (ordu, ağrı, aydın, Bodrum ...)
/// yalnız köken eki ya da oturma fiiliyle sayılır. Yöre adıyla anılan ürün ve
/// yapılar ("Ankara kedisi", "İzmir köfte") konum değildir.
///
/// Sözlük ve kalıp tabanlıdır; kaçırma olabilir.
library;

import 'avatar_lexicons.dart';
import 'avatar_text.dart';

/// "-lıyım": birinci şahıs köken beyanı.
final RegExp _originSelf = RegExp(r'^l[iu]y(?:im|um|iz|uz)(?:dir|dur)?$');

/// "-lı": köken sıfatı ("Konyalı bir aşçıyım").
final RegExp _originAdjective = RegExp(
  r'^l[iu](?:lar|dir|dur|yken|ydim|yduk)?$',
);

/// Bulunma ve ayrılma hâli: "-de", "-den", "-deyim", "-deki".
final RegExp _locative = RegExp(
  r'^[dt][ea](?:n|ki|yim|yiz|yken|ydim|ydik|nim|niz)?$',
);

/// Yönelme hâli: "-e", "-ya".
final RegExp _dative = RegExp(r'^y?[ea]$');

const List<String> _livingCues = [
  'otur',
  'yasiyor',
  'yasarim',
  'ikamet',
  'kaliyor',
];

const List<String> _movingCues = ['tasin', 'yerlesti', 'goc'];

const List<String> _areaCues = ['taraf', 'semt', 'ilce'];

const Set<String> _areaWords = {
  'ilinde',
  'ilindeyim',
  'ilindenim',
  'ilindeki',
  'sehrinde',
  'sehrindeyim',
  'sehrindenim',
  'sehrindeki',
};

/// [tokens] içinde yer adından köken ya da konum beyanı var mı.
bool hasPlaceStatement(List<AvatarToken> tokens) {
  final words = [for (final t in tokens) t.folded];
  bool cue(int from, List<String> cues) =>
      words.skip(from).take(3).any((w) => cues.any(w.startsWith));
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    for (final place in _places) {
      if (!word.startsWith(place)) continue;
      final rest = word.substring(place.length);
      final ambiguous =
          kAmbiguousDistricts.contains(place) ||
          kAmbiguousProvinces.contains(place);
      if (rest.isEmpty) {
        if (cue(i + 1, _areaCues) ||
            words.skip(i + 1).take(2).any(_areaWords.contains) ||
            i > 0 && words[i - 1] == 'aslen') {
          return true;
        }
        continue;
      }
      if (_originSelf.hasMatch(rest)) return true;
      if (_originAdjective.hasMatch(rest) && !ambiguous) return true;
      if (_locative.hasMatch(rest) && (!ambiguous || cue(i + 1, _livingCues))) {
        return true;
      }
      if (_dative.hasMatch(rest) && cue(i + 1, _movingCues)) return true;
    }
  }
  return false;
}

final Set<String> _places = {...kTurkishProvinces, ...kTurkishDistricts};

/// Yöre adıyla anılan ürün, hayvan ve yapılar (kök + ek dizisi).
const List<String> _regionalThings = [
  'kedi',
  'keci',
  'tavsan',
  'kangal',
  'kofte',
  'kebab',
  'kebap',
  'simidi',
  'simit',
  'fistig',
  'fistik',
  'findig',
  'findik',
  'elma',
  'incir',
  'kestane',
  'uzum',
  'zeytin',
  'kayisi',
  'cilek',
  'cileg',
  'baklava',
  'peynir',
  'tulum',
  'leblebi',
  'lokum',
  'doner',
  'iskender',
  'tatli',
  'manti',
  'pide',
  'borek',
  'boreg',
  'corba',
  'salata',
  'dolma',
  'ekmek',
  'ekmeg',
  'cay',
  'yemek',
  'yemeg',
  'mutfak',
  'mutfag',
  'usul',
  'turku',
  'hali',
  'kilim',
  'cini',
  'ipek',
  'bicak',
  'bicag',
  'havlu',
  'kagit',
  'lalesi',
  'kalesi',
  'koprusu',
  'bogazi',
  'tarihi',
];

/// [index] konumundaki il adı, ardından gelen sözcükle birlikte bir ürün ya da
/// yapı adı mı ("Ankara kedisi"). Kesme işareti ya da ek almışsa değildir.
bool isRegionalName(List<AvatarToken> tokens, int index) {
  final token = tokens[index];
  if (token.hasApostrophe || !kTurkishProvinces.contains(token.folded)) {
    return false;
  }
  if (index + 1 >= tokens.length) return false;
  final next = tokens[index + 1];
  // Araya virgül girerse ("Ankara, elma severim") ürün adı değildir.
  return !next.sentenceInitial &&
      next.start - token.end == 1 &&
      _regionalThings.any(
        (thing) => suffixAfterRoot(next.folded, thing) != null,
      );
}

/// Adlandırılmış yer: iyelik ekli sokak/mahalle sözcüğü + bulunma ya da
/// ayrılma hâli. "Köyünde" ("koyunde") "koyunda"dan ayrı tutulur.
final RegExp _namedPlace = RegExp(
  r'^(?:(?:mahallesi|sokagi|caddesi|bulvari|sitesi|apartmani)n[dt]?[ea]|'
  r'koyun[dt]e)(?<self>n?im|yim|n?iz|yiz)?(?:n|ki)?$',
);

/// Adın yerine geçen, yer adı olmayan niteleyiciler ("bir sokağında").
const Set<String> _notAPlaceName = {
  'bir',
  'bu',
  'su',
  'o',
  'her',
  'hangi',
  'ayni',
};

/// Birinci şahıs oturma fiilleri.
const Set<String> _residenceVerbs = {
  'oturuyorum',
  'oturuyoruz',
  'otururum',
  'otururuz',
  'oturmaktayim',
  'oturdugum',
  'yasiyorum',
  'yasiyoruz',
  'yasarim',
  'yasadigim',
  'kaliyorum',
  'kaliyoruz',
  'kalirim',
  'ikamet',
  'tasindim',
  'tasindik',
  'yerlestim',
  'yerlestik',
};

/// [tokens] içinde adlandırılmış bir yerde oturma beyanı var mı.
bool hasNamedResidence(List<AvatarToken> tokens) {
  for (var i = 1; i < tokens.length; i++) {
    final match = _namedPlace.firstMatch(tokens[i].folded);
    if (match == null ||
        tokens[i].sentenceInitial ||
        _notAPlaceName.contains(tokens[i - 1].folded)) {
      continue;
    }
    // "... mahallesindeyim", "... sokağındanım".
    if (match.namedGroup('self') != null) return true;
    for (var j = i + 1; j < tokens.length && j <= i + 4; j++) {
      if (tokens[j].sentenceInitial) break;
      if (_residenceVerbs.contains(tokens[j].folded)) return true;
    }
    for (var j = i - 1; j >= 0 && j >= i - 3; j--) {
      if (_residenceVerbs.contains(tokens[j].folded)) return true;
      if (tokens[j].sentenceInitial) break;
    }
  }
  return false;
}
