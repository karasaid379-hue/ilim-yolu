/// Cümle başındaki özel adlar için ayrı denetim (B6-A4; plan §4.2).
///
/// Cümle başında büyük harf zorunlu olduğundan "büyük harfle başlayan ve
/// sözlükte olmayan sözcük" kuralı orada çalışmaz. Bu yüzden cümle başındaki
/// sözcük iki listeyle karşılaştırılır:
///
/// - **Cümle başı izin sözlüğü** (`kAvatarAllowWords`): işlev sözcükleri,
///   meslek, uğraş, renk, motif, dil ve yemek sıfatları.
/// - **Yaygın Türkçe kişi adları** (`kCommonGivenNames`, ~1.000 ad).
///
/// Karar:
/// 1. Sözcük yalnız ad sözlüğündeyse metin engellenir.
/// 2. Hem ad hem sıradan sözcükse (`kAmbiguousGivenNames`: "Deniz", "Gül"),
///    yalnız aşağıdaki belirtilerden biri varsa engellenir.
/// 3. İki sözlükte de yoksa (bilinmeyen), büyük harfle yazılmışsa ve aşağıdaki
///    belirtilerden biri varsa engellenir:
///    - kesme işaretiyle ek almış olması ("Ayşe'yi", "Malatya'da");
///    - ardından "ile" ya da birlikte anlamı veren bir sözcük gelmesi;
///    - aynı cümlede üçüncü tekil şahısla çekimli bir fiil gelmesi
///      ("Mehmet … sever").
///
/// **Sözlük tabanlı denetim tek başına yeterli değildir.** Ad tanıma kalıp ve
/// sözlükle yapılır; bir model kullanılmaz; kaçırma olabilir.
library;

import '../../assistant/text/turkish_tokens.dart' show stemsOf;
import 'avatar_lexicons.dart';
import 'avatar_sensitive.dart' show isReligionWord;
import 'avatar_text.dart';
import 'given_names.dart';

/// Cümle başındaki sözcüğün sözlüklerdeki durumu.
enum AvatarWordClass {
  /// İzin sözlüğünde (özel ad sayılmaz).
  allowed,

  /// Yalnız ad sözlüğünde.
  name,

  /// Hem ad hem sıradan sözcük.
  ambiguous,

  /// İki sözlükte de yok.
  unknown,
}

const Set<String> _withWords = {'ile', 'birlikte', 'beraber'};

/// Cümle başı ad denetimi.
abstract final class SentenceInitialNameCheck {
  /// [folded] sözcüğünü sınıflar. Önce tam sözcük, sonra (en az dört harfli)
  /// kökleri aranır; belirsiz adlar izin sözlüğünden önce gelir.
  static AvatarWordClass classify(String folded) {
    if (kAmbiguousGivenNames.contains(folded)) return AvatarWordClass.ambiguous;
    if (isAvatarAllowedWord(folded) || isRelationWord(folded)) {
      return AvatarWordClass.allowed;
    }
    if (kCommonGivenNames.contains(folded)) return AvatarWordClass.name;
    for (final stem in stemsOf(folded)) {
      if (stem.length < 4 || stem == folded) continue;
      if (kAmbiguousGivenNames.contains(stem)) {
        return AvatarWordClass.ambiguous;
      }
      if (kCommonGivenNames.contains(stem)) return AvatarWordClass.name;
    }
    return AvatarWordClass.unknown;
  }

  /// [text] içinde, cümle başındaki bir özel ad var mı.
  static bool hasInitialName(String text) =>
      hasInitialNameIn(tokenizeAvatarText(text));

  /// [tokens] için [hasInitialName].
  static bool hasInitialNameIn(List<AvatarToken> tokens) {
    for (var i = 0; i < tokens.length; i++) {
      if (tokens[i].sentenceInitial && blocksAt(tokens, i)) return true;
    }
    return false;
  }

  /// [index] konumundaki cümle başı sözcüğü ad olarak engellenir mi.
  static bool blocksAt(List<AvatarToken> tokens, int index) {
    final token = tokens[index];
    // "Kur'an" kişi adı değil, din sözcüğüdür.
    if (isReligionWord(token.folded)) return false;
    final cls = classify(token.hasApostrophe ? token.base : token.folded);
    if (token.hasApostrophe) {
      // Kesme işaretiyle ek almış büyük harfli özel ad ("Ayşe'yi").
      return cls != AvatarWordClass.allowed;
    }
    switch (cls) {
      case AvatarWordClass.allowed:
        return false;
      case AvatarWordClass.name:
        return true;
      case AvatarWordClass.ambiguous:
        return _hasNameHint(tokens, index);
      case AvatarWordClass.unknown:
        return token.capitalized &&
            !isAllCapsText(tokens) &&
            _hasNameHint(tokens, index);
    }
  }

  static bool _hasNameHint(List<AvatarToken> tokens, int index) {
    if (index + 1 < tokens.length &&
        !tokens[index + 1].sentenceInitial &&
        _withWords.contains(tokens[index + 1].folded)) {
      return true;
    }
    for (var j = index + 1; j < tokens.length; j++) {
      if (tokens[j].sentenceInitial) break;
      if (isThirdPersonVerb(tokens[j].folded)) return true;
    }
    return false;
  }
}
