/// Hassas avatar tercihleri, din ve etnik köken sözlükleri (B6-A4; plan §4.3).
///
/// - **Hassas avatar tercihi sözcükleri** (başörtü, takke, bere/şapka, ten,
///   sakal, saç; olumsuz biçimleriyle): cihazda **uygulanır**, metinden çıkarılır
///   ve modele hiç gönderilmez (karar K4).
/// - **Din pratiği ve din görevi** ifadeleri (namaz, oruç, Kur'an, cami,
///   imam, hafız ...) ve ekli biçimleri: metinden çıkarılır.
/// - **Birinci şahıs etnik köken beyanı** ("Kürdüm", "Arap kökenliyim",
///   "X asıllıyım"): metinden çıkarılır. Dil ve yemek adları ("Türk kahvesi",
///   "Arapça", "Kürtçe") köken beyanı **değildir** ve geçer.
/// - **Yazanın kendisini anlatan cinsiyet beyanı** ("kadınım", "ben bir
///   erkeğim", "kadın bir aşçıyım", "bayan öğretmenim"; "kadın kuaförüyüm"
///   meslek adıdır, sayılmaz) ve katalogda karşılığı olmayan kılık sözcükleri (çarşaf,
///   ferace, peçe, sarık, "kapalıyım"): yalnız çıkarılır. Cinsiyet beyanı
///   **kişi türüne çevrilmez**.
///
/// Sözlük tabanlıdır ve mutlak güvence vermez; sunucu, normalleştirilmiş
/// metinde hassas terim kalmışsa isteği reddeder (`rejectedSensitive`).
/// Bu dosyadaki sözcük listeleri yalnız **tespit** amaçlıdır.
library;

import '../../text/turkish_text.dart';
import '../avatar_local_fields.dart';
import 'avatar_lexicons.dart' show kOccupationWords;
import 'avatar_text.dart';

/// Metinde bulunan hassas içerik sınıfı.
enum AvatarSensitiveCategory {
  /// Hassas avatar tercihi: başlık, ten, sakal, saç.
  avatarCue,

  /// Din pratiği ya da din görevi.
  religion,

  /// Birinci şahıs etnik köken beyanı.
  ethnicity,

  /// Birinci şahıs cinsiyet beyanı (yalnız çıkarılır).
  gender,
}

/// [stripSensitive] sonucu.
final class AvatarStripResult {
  /// Sonuç oluşturur.
  const AvatarStripResult({
    required this.text,
    required this.cues,
    required this.categories,
  });

  /// Hassas sözcükleri çıkarılmış metin.
  final String text;

  /// Metinden çıkarılan ve **cihazda uygulanacak** avatar tercihleri.
  final AvatarLocalFields cues;

  /// Bulunan sınıflar (boşsa hiçbir şey çıkarılmadı).
  final Set<AvatarSensitiveCategory> categories;

  /// Bir şey çıkarıldı mı.
  bool get removedAnything => categories.isNotEmpty;
}

/// Cihazda uygulanacak avatar tercihi eşlemeleri ve sözcük kümeleri.
abstract final class AvatarCueLexicon {
  /// Ten sıfatı → ten tonu (katlanmış sözcükler).
  static const Map<String, String> skinAdjectives = {
    'beyaz': 'skin.t1',
    'porselen': 'skin.t1',
    'solgun': 'skin.t1',
    'acik': 'skin.t2',
    'pembe': 'skin.t2',
    'sedef': 'skin.t2',
    'bugday': 'skin.t3',
    'bugdayi': 'skin.t3',
    'kumral': 'skin.t3',
    'esmer': 'skin.t4',
    'bronz': 'skin.t4',
    'zeytin': 'skin.t4',
    'karamel': 'skin.t4',
    'kahverengi': 'skin.t5',
    'koyu': 'skin.t5',
    'cikolata': 'skin.t5',
    'siyah': 'skin.t6',
    'kara': 'skin.t6',
    'abanoz': 'skin.t6',
  };

  /// Saç sıfatı → saç kimliği (`null`: katalogda karşılığı yok, yalnız
  /// çıkarılır).
  static const Map<String, String?> hairAdjectives = {
    'kisa': 'hair.kisa',
    'uzun': 'hair.uzun',
    'kivircik': 'hair.kivircik',
    'dalgali': 'hair.dalgali',
    'topuzlu': 'hair.topuz',
    'duz': null,
    'sari': null,
    'siyah': null,
    'kumral': null,
    'kizil': null,
    'kahverengi': null,
    'beyaz': null,
    'gri': null,
    'boyali': null,
    'orgu': 'hair.orgu',
    'orgulu': 'hair.orgu',
    'orgusu': 'hair.orgu',
    'gur': null,
  };

  /// Saç sıfatı → saç rengi kimliği ("saç" ile bitişikse).
  static const Map<String, String> hairColorAdjectives = {
    'siyah': 'haircolor.siyah',
    'kahverengi': 'haircolor.kahve',
    'kahve': 'haircolor.kahve',
    'kumral': 'haircolor.kumral',
    'kizil': 'haircolor.kizil',
    'sari': 'haircolor.sari',
    'kir': 'haircolor.kir',
    'gri': 'haircolor.kir',
    'beyaz': 'haircolor.kir',
    'kara': 'haircolor.siyah',
    'ak': 'haircolor.kir',
    'kircil': 'haircolor.kir',
  };

  /// Sakal sıfatı → sakal kimliği.
  static const Map<String, String> beardAdjectives = {
    'uzun': 'beard.dolgun',
    'dolgun': 'beard.dolgun',
    'gur': 'beard.dolgun',
    'kalin': 'beard.dolgun',
    'sik': 'beard.dolgun',
    'kisa': 'beard.kisa',
    'bakimli': 'beard.kisa',
    'seyrek': 'beard.kisa',
  };

  /// Cihazda uygulanabilen bütün kimlikler (testlerde katalogla denetlenir).
  static Set<String> get allMappedIds => {
    ...skinAdjectives.values,
    ...hairAdjectives.values.whereType<String>(),
    ...hairColorAdjectives.values,
    ...beardAdjectives.values,
    'haircolor.koyu_kahve',
    'haircolor.sari',
    'hair.dazlak',
    'headwear.kasket',
    'headwear.hasir',
    'beard.biyik',
    'skin.t4',
    'hair.kivircik',
    'hair.topuz',
    'headwear.basortusu',
    'headwear.takke',
    'headwear.bere',
    'headwear.yok',
    'beard.yok',
    'beard.kisa',
  };
}

// Başlık kökleri.
const List<String> _hijabRoots = [
  'basortu',
  'tesettur',
  'esarp',
  'turban',
  'hijab',
  'hicab',
  'hicap',
];
const List<String> _takkeRoots = ['takke', 'kufi'];
const List<String> _hatRoots = ['sapka'];
const List<String> _capRoots = ['kasket'];

// Katalogda karşılığı olmayan kılık sözcükleri: yalnız bu biçimleri.
const Set<String> _peceRests = {
  '',
  'li',
  'liyim',
  'siz',
  'm',
  'mi',
  'yi',
  'si',
  'ler',
  'lerim',
  'yle',
  'nin',
};
const Set<String> _sarikForms = {
  'sarik',
  'sarikli',
  'sarikliyim',
  'sariksiz',
  'sarikla',
  'sariklar',
  'sarigi',
  'sarigim',
  'sarigimi',
};

/// "çarşaf" tek başına yatak çarşafıdır; giyilirse ya da "kara" ile
/// birlikteyse kılıktır.
const List<String> _wearVerbs = ['giy', 'ortu', 'ortun', 'tak', 'gir'];

/// "bere" "bereket" gibi sözcüklerle çakıştığından yalnız bu ekleri alır.
const Set<String> _bereRests = {
  '',
  'li',
  'siz',
  'yi',
  'nin',
  'm',
  'mi',
  'si',
  'ler',
  'leri',
  'lerim',
};

/// "ten" yalnız bu ekleri alır ("tenis", "tenor" eşleşmez).
const Set<String> _tenRests = {
  '',
  'i',
  'im',
  'in',
  'imin',
  'ime',
  'imi',
  'li',
  'liyim',
  'siz',
  'de',
  'ler',
  'lerim',
};

const Set<String> _topuzForms = {'topuz', 'topuzlu', 'topuzum', 'topuzla'};
const Set<String> _bareHairForms = {'kel', 'dazlak', 'kelim', 'dazlagim'};
const Map<String, String> _bareHairColorForms = {
  'sarisin': 'haircolor.sari',
  'sarisinim': 'haircolor.sari',
  'kumralim': 'haircolor.kumral',
};

/// Ten rengini tek başına söyleyen biçimler.
const Set<String> _bareSkinForms = {'siyahi', 'siyahiyim'};

/// Görünüm adlarının yanında duran renk sözcükleri. Katalogda karşılığı
/// olmasa da (sakal, bıyık, başlık rengi) metinde bırakılmaz. Yalnız bir
/// görünüm adının yanında aranır: "kızıl elma", "beyaz eşya" geçer.
const Set<String> _colorWords = {
  'siyah',
  'kara',
  'beyaz',
  'ak',
  'kir',
  'kircil',
  'gri',
  'boz',
  'kizil',
  'sari',
  'kumral',
  'kahve',
  'kahverengi',
  'koyu',
  'acik',
  'kirmizi',
  'turuncu',
  'mavi',
  'lacivert',
  'yesil',
  'mor',
  'pembe',
  'bordo',
  'turkuaz',
  'bej',
  'krem',
  'kinali',
  'beyazlamis',
  'beyazladi',
  'kirlasmis',
  'kirlasti',
  'agarmis',
  'agardi',
};

/// "beyazdır", "siyahtı", "sarımsı": renk sözcüğünün alabildiği ekler.
const Set<String> _colorEndings = {
  'dir',
  'tir',
  'dur',
  'tur',
  'di',
  'ti',
  'du',
  'tu',
  'ydi',
  'msi',
  'imsi',
};

/// Sakal ve bıyığın katalogda rengi ya da ayrı parçası olmayan biçim
/// sıfatları: yalnız çıkarılır.
const Set<String> _facialShapeWords = {
  'kirli',
  'top',
  'keci',
  'pala',
  'pos',
  'burma',
  'ince',
};

const Set<String> _colorNouns = {
  'renk',
  'rengi',
  'rengim',
  'rengin',
  'renginde',
  'rengindedir',
  'renkte',
  'renkli',
  'renklidir',
};

/// Görünüm adı ile sıfatı arasına girebilen sözcükler; yalnız ardından bir
/// sıfat gelirse sıfatla birlikte çıkarılır.
const Set<String> _qualifierFillers = {
  ..._colorNouns,
  'olan',
  'cok',
  'biraz',
  'bir',
  'da',
  'de',
  'ise',
  've',
  'tam',
  'hafif',
  'epey',
  'oldukca',
  'daha',
  'hep',
  'artik',
};

/// Bitişik yazılan renk + görünüm adı ("aksakallı", "karasaçlı").
const List<String> _compoundColors = [
  'kumral',
  'kizil',
  'kara',
  'sari',
  'kir',
  'ak',
];
const List<String> _compoundHeads = ['sakal', 'sac', 'biyik', 'biyig'];

({String? color, String head}) _splitCompound(String word) {
  for (final color in _compoundColors) {
    if (!word.startsWith(color)) continue;
    final head = word.substring(color.length);
    if (_compoundHeads.any(head.startsWith)) return (color: color, head: head);
  }
  return (color: null, head: word);
}

/// [word] sıfat ise kökü: [shapes] içindeki biçim sıfatı ya da renk sözcüğü.
String? _qualifierStem(String word, Iterable<String> shapes) {
  if (shapes.contains(word) || _colorWords.contains(word)) return word;
  for (final color in _colorWords) {
    if (word.startsWith(color) &&
        _colorEndings.contains(word.substring(color.length))) {
      return color;
    }
  }
  return null;
}

/// "saçlı", "tenli", "sakalsız": sıfatı önünde duran niteleme biçimi.
bool _isAttributive(String rest) =>
    rest.startsWith('li') || rest.startsWith('lu') || _negated(rest);

/// Tek başına yazanın cinsiyetini söyleyen biçimler.
const Set<String> _selfGenderWords = {
  'kadinim',
  'kadiniz',
  'kadiniyim',
  'erkegim',
  'erkegiz',
  'bayanim',
  'oglanim',
  'kiziyim',
  'ogluyum',
};

/// [i] konumundaki "kızım" yazanın kendisini mi anlatıyor. "kızım" çoğu
/// kez "benim kızım"dır; yalnız "ben (bir) kızım", "kızım ben" ya da cümlecik
/// sonundaki "bir kızım" sayılır.
bool _selfDaughterForm(List<AvatarToken> tokens, List<String> words, int i) {
  final previous = i > 0 ? words[i - 1] : '';
  final beforePrevious = i > 1 ? words[i - 2] : '';
  final next = i + 1 < words.length ? words[i + 1] : '';
  if (previous == 'ben' || next == 'ben') return true;
  if (previous == 'bir' && beforePrevious == 'ben') return true;
  if (previous != 'bir' || next.isNotEmpty) return false;
  // "bir oğlum bir kızım" çocuklarını sayar.
  return !words.contains('oglum');
}

// Din pratiği ve din görevi: kök + ek zinciri.
const List<String> _religionRoots = [
  'namaz',
  'oruc',
  'kuran',
  'cami',
  'imam',
  'hafiz',
  'muezzin',
  'mescit',
  'abdest',
  'seccade',
  'tesbih',
  'ezan',
  'zekat',
  'kurban',
  'ibadet',
  'dindar',
  'musluman',
  'hristiyan',
  'ateist',
  'deist',
  'agnostik',
  'budist',
  'hindu',
  'kilise',
  'sinagog',
  'papaz',
  'haham',
  'rahip',
  'rahibe',
  'vaiz',
  'muftu',
  'diyanet',
  'ilahiyat',
  'hutbe',
  'teravih',
  'mevlit',
  'tarikat',
  'cemaat',
  'mezhep',
  'sunni',
  'alevi',
  'tilavet',
  'ramazan',
  'allah',
  'tanri',
  'rabbim',
  'peygamber',
  'islam',
  'inanc',
  'iman',
  'risale',
  'tefsir',
  'fikih',
  'sunnet',
  'yahudi',
];

/// Kısa ve başka sözcüklerle çakışan din sözcükleri: yalnız bu biçimleri.
const Set<String> _religionExact = {
  'din',
  'dini',
  'dinim',
  'dinin',
  'dinimiz',
  'dua',
  'duam',
  'duasi',
  'dualar',
  'dualarim',
  'duasini',
  'duada',
  'hac',
  'haci',
  'hacca',
  'umre',
  'umreye',
  'ayet',
  'ayeti',
  'ayetler',
  'ayetleri',
  'hadis',
  'hadisi',
  'hadisler',
  'hadisleri',
  'hadisin',
  'siyer',
  'siyeri',
  'imamhatip',
  'sii',
};

/// "hafıza" (bellek) "hafız"ın yönelme hâliyle aynı yazılır; bu ek dizisiyle
/// başlayan biçimler din görevi sayılmaz.
const String _hafizMemoryRestPrefix = 'a';

// Etnik köken beyanı: kök + birinci şahıs ek ("Kürdüm", "Türk'üm", "Arabım").
const List<String> _ethnicRoots = [
  'turk',
  'kurt',
  'kurd',
  'arap',
  'arab',
  // Ünsüz yumuşaması: "Boşnağım", "Özbeğim", "Pomağım", "Arnavudum".
  'bosnag',
  'ozbeg',
  'pomag',
  'arnavud',
  'cerkes',
  'cecen',
  'abaza',
  'gurcu',
  'bosnak',
  'arnavut',
  'ermeni',
  'yahudi',
  'pomak',
  'tatar',
  'kazak',
  'ozbek',
  'uygur',
  'azeri',
  'zaza',
  'suryani',
  'yoruk',
  'yorug',
  'turkmen',
  'kirgiz',
  'bulgar',
  'makedon',
  'hirvat',
  'macar',
  'cingene',
  'hemsinli',
  'asuri',
  'keldani',
  'yezidi',
  'ezidi',
  'muhacir',
  'yunan',
  'afgan',
];

/// Sıradan sözcükle çakışan köken adları: "lazım" ve "romanım" yalnız "ben
/// Lazım", "Laz'ım" biçiminde beyandır.
const Set<String> _ambiguousEthnicRoots = {'laz', 'roman'};

/// "Rum" kök olarak aranmaz ("rumuz"); yalnız bu biçim.
const String _rumDeclaration = 'rumum';

/// "Kürt biriyim": yazanın kendisi.
const Set<String> _someoneForms = {'biriyim', 'biriyiz'};
const Set<String> _copulas = {
  'im',
  'um',
  'yim',
  'yum',
  'iz',
  'uz',
  'yiz',
  'yuz',
};

/// "X kökenliyim", "X asıllıyım": önündeki sözcük köken adıdır.
const Set<String> _originMarkers = {
  'kokenliyim',
  'kokenliyiz',
  'asilliyim',
  'asilliyiz',
};

const Set<String> _originSkip = {'ben', 'biz', 've', 'de', 'da', 'ama'};

const Set<String> _leadingConnectors = {
  've',
  'ile',
  'de',
  'da',
  'ama',
  'fakat',
};

final class _Scan {
  _Scan(int length) : remove = List<bool>.filled(length, false);

  final List<bool> remove;
  final Set<AvatarSensitiveCategory> categories = {};
  String? skin;
  String? hair;
  String? hairColor;
  String? headwear;
  String? facialHair;
  String? mustache;
}

bool _isReligion(String word) {
  if (_religionExact.contains(word)) return true;
  for (final root in _religionRoots) {
    final rest = suffixAfterRoot(word, root);
    if (rest == null) continue;
    if (root == 'hafiz') continue;
    return true;
  }
  final hafiz = suffixAfterRoot(word, 'hafiz');
  return hafiz != null && !hafiz.startsWith(_hafizMemoryRestPrefix);
}

bool _isUncatalogedGarment(List<String> words, int i) {
  final w = words[i];
  if (_restOf(w, 'ferace') != null || w.startsWith('carsafli')) return true;
  if (_restOf(w, 'pece', allowed: _peceRests) != null) return true;
  if (_sarikForms.contains(w)) return true;
  final previous = i > 0 ? words[i - 1] : '';
  final next = i + 1 < words.length ? words[i + 1] : '';
  if (_restOf(w, 'carsaf') != null) {
    return previous == 'kara' || _wearVerbs.any(next.startsWith);
  }
  if (w == 'kapaliyim' || w == 'kapaliyiz' || w == 'kapaliyimdir') return true;
  // "kapalı bir kadınım", "kapalı biriyim".
  if (w == 'kapali') {
    final after = i + 2 < words.length ? words[i + 2] : '';
    return next == 'biriyim' ||
        _selfGenderWords.contains(next) ||
        (next == 'bir' && _selfGenderWords.contains(after));
  }
  return false;
}

bool _isEthnicDeclaration(List<AvatarToken> tokens, List<String> words, int i) {
  final token = tokens[i];
  final word = words[i];
  if (word == _rumDeclaration) return true;
  // "atölyemi kurdum" fiildir; "Kürdüm" katlanmamış yazımdaki "ü" ile
  // ayrılır ("Kurd'um" gibi kesmeli yazım fiil olamaz).
  if (word == 'kurdum' &&
      !token.hasApostrophe &&
      !trLower(token.text).contains('ü')) {
    return false;
  }
  for (final root in _ethnicRoots) {
    if (word.startsWith(root) &&
        _copulas.contains(word.substring(root.length))) {
      return true;
    }
  }
  final selfMarked = token.hasApostrophe || i > 0 && words[i - 1] == 'ben';
  return selfMarked &&
      _ambiguousEthnicRoots.any(
        (root) =>
            word.startsWith(root) &&
            _copulas.contains(word.substring(root.length)),
      );
}

/// "Kürt bir aşçıyım" kalıbında üçüncü sözcük olabilecek, mesleğin dışındaki
/// kişi adları (katlanmış; yumuşamış biçimler dahil).
const Set<String> _personNouns = {
  'aile',
  'anne',
  'baba',
  'birey',
  'erkeg',
  'genc',
  'insan',
  'kadin',
  'kiz',
  'vatandas',
};

/// Birinci şahıs ekli meslek ya da kişi adı ("aşçıyım", "bireyim"). İyelik
/// ekli tamlama ("kuaförüyüm") eşleşmez.
bool _isSelfNoun(String word) => _copulas.any((copula) {
  if (!word.endsWith(copula)) return false;
  final root = word.substring(0, word.length - copula.length);
  return _personNouns.contains(root) || kOccupationWords.contains(root);
});

/// [i] konumundaki sözcükten sonra "bir" + birinci şahıs ekli meslek/kişi
/// geliyor mu. "bir öğretmenim var" (benim öğretmenim) sayılmaz.
bool _followedBySelfNoun(
  List<String> words,
  int i, {
  required bool needsArticle,
}) {
  var j = i + 1;
  if (j >= words.length) return false;
  if (_someoneForms.contains(words[j])) return true;
  if (words[j] == 'bir') {
    j++;
    if (j + 1 < words.length && words[j + 1] == 'var') return false;
  } else if (needsArticle) {
    return false;
  }
  return j < words.length &&
      (_someoneForms.contains(words[j]) || _isSelfNoun(words[j]));
}

/// [i] konumunda köken adı + yazanın kendisi ("ben Kürt bir aşçıyım", "Kürt
/// biriyim").
bool _isEthnicSelfDescription(List<String> words, int i) {
  final word = words[i];
  if (!_ethnicRoots.contains(word) &&
      !_ambiguousEthnicRoots.contains(word) &&
      word != 'rum') {
    return false;
  }
  return _followedBySelfNoun(words, i, needsArticle: true);
}

/// Cinsiyet sıfatları.
const Set<String> _genderAdjectives = {'kadin', 'erkek', 'bayan', 'bay', 'kiz'};

/// "kadın bir aşçıyım", "bayan öğretmenim": yazanın cinsiyet beyanı.
bool _isGenderedSelfDescription(List<String> words, int i) =>
    _genderAdjectives.contains(words[i]) &&
    _followedBySelfNoun(words, i, needsArticle: false);

/// "Kazağım" hem giysi hem köken beyanıdır; yalnız "ben Kazağım" sayılır.
bool _isKazakDeclaration(List<String> words, int i) =>
    i > 0 &&
    words[i - 1] == 'ben' &&
    (words[i] == 'kazagim' || words[i] == 'kazagiz');

/// [folded] din pratiği ya da din görevi sözcüğü mü ("kurani", "namaz"). Ad
/// kuralları bu sözcükleri kişi adı saymaz; hassas denetim yakalar.
bool isReligionWord(String folded) => _isReligion(folded);

String? _restOf(String word, String root, {Set<String>? allowed}) {
  if (!word.startsWith(root)) return null;
  final rest = word.substring(root.length);
  if (allowed != null) return allowed.contains(rest) ? rest : null;
  return isSuffixChain(rest) ? rest : null;
}

const Set<String> _negativePredicates = {
  'takmam',
  'takmiyorum',
  'takmayayim',
  'takmayacagim',
  'takmasin',
  'olmasin',
  'istemem',
  'istemiyorum',
};

bool _negated(String rest) => rest.startsWith('siz') || rest.startsWith('suz');

_Scan _scan(List<AvatarToken> tokens) {
  final n = tokens.length;
  final scan = _Scan(n);
  final words = [for (final t in tokens) t.folded];

  void mark(int index, AvatarSensitiveCategory category) {
    if (index < 0 || index >= n) return;
    scan.remove[index] = true;
    scan.categories.add(category);
  }

  // Görünüm adını ([i]) niteleyen renk ve biçim sıfatlarını da çıkarır;
  // köklerini döndürür. İyelikli adda önce arkaya ("sakalım kızıl"), sonra öne
  // bakılır; niteleme biçiminde yalnız öne ("kızıl sakallı"; arkadaki sözcük
  // başka bir adın sıfatıdır). Cümle sınırı aşılmaz.
  List<String> takeQualifiers(
    int i, {
    required bool attributive,
    Iterable<String> shapes = const [],
  }) {
    final found = <String>[];
    final colorNounFollows = i + 1 < n && _colorNouns.contains(words[i + 1]);
    final steps = attributive ? [-1, if (colorNounFollows) 1] : const [1, -1];
    for (final step in steps) {
      final pending = <int>[];
      for (var j = i + step; j >= 0 && j < n; j += step) {
        if (tokens[step > 0 ? j : j + 1].sentenceInitial) break;
        final stem = _qualifierStem(words[j], shapes);
        if (stem != null) {
          for (final index in [...pending, j]) {
            mark(index, AvatarSensitiveCategory.avatarCue);
          }
          pending.clear();
          found.add(stem);
        } else if (_qualifierFillers.contains(words[j])) {
          pending.add(j);
        } else {
          break;
        }
      }
    }
    return found;
  }

  for (var i = 0; i < n; i++) {
    final w = words[i];

    // --- Din pratiği ve görevi.
    if (w == 'risale' &&
        i + 2 < n &&
        words[i + 1] == 'i' &&
        words[i + 2] == 'nur') {
      mark(i, AvatarSensitiveCategory.religion);
      mark(i + 1, AvatarSensitiveCategory.religion);
      mark(i + 2, AvatarSensitiveCategory.religion);
      continue;
    }
    if (w == 'din' &&
        i + 1 < n &&
        (words[i + 1] == 'gorevlisi' ||
            words[i + 1] == 'gorevlisiyim' ||
            words[i + 1] == 'adami')) {
      mark(i, AvatarSensitiveCategory.religion);
      mark(i + 1, AvatarSensitiveCategory.religion);
      continue;
    }
    if (_isReligion(w)) {
      mark(i, AvatarSensitiveCategory.religion);
      continue;
    }

    // --- Etnik köken beyanı.
    if (_originMarkers.contains(w)) {
      mark(i, AvatarSensitiveCategory.ethnicity);
      if (i > 0 && !_originSkip.contains(words[i - 1])) {
        mark(i - 1, AvatarSensitiveCategory.ethnicity);
      }
      continue;
    }
    if (_isEthnicDeclaration(tokens, words, i) ||
        _isEthnicSelfDescription(words, i) ||
        _isKazakDeclaration(words, i)) {
      mark(i, AvatarSensitiveCategory.ethnicity);
      continue;
    }

    // --- Cinsiyet beyanı (yalnız çıkarılır).
    final next = i + 1 < n ? words[i + 1] : '';
    if (_selfGenderWords.contains(w) ||
        (w == 'kizim' && _selfDaughterForm(tokens, words, i)) ||
        _isGenderedSelfDescription(words, i)) {
      mark(i, AvatarSensitiveCategory.gender);
      continue;
    }
    if ((w == 'kiz' || w == 'erkek' || w == 'oglan') &&
        next.startsWith('cocuguyum')) {
      mark(i, AvatarSensitiveCategory.gender);
      mark(i + 1, AvatarSensitiveCategory.gender);
      continue;
    }
    if (w == 'cinsiyetim') {
      mark(i, AvatarSensitiveCategory.gender);
      mark(i + 1, AvatarSensitiveCategory.gender);
      continue;
    }

    // --- Karşılığı olmayan kılık (yalnız çıkarılır).
    if (_isUncatalogedGarment(words, i)) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      takeQualifiers(i, attributive: true);
      continue;
    }

    // --- Başlık.
    String? headwearId;
    var matchedHeadwear = false;
    var headwearAttributive = false;
    for (final root in _hijabRoots) {
      final rest = _restOf(w, root);
      if (rest != null) {
        matchedHeadwear = true;
        headwearAttributive = _isAttributive(rest);
        headwearId = _negated(rest) ? 'headwear.yok' : 'headwear.basortusu';
        break;
      }
    }
    if (!matchedHeadwear) {
      for (final root in _takkeRoots) {
        final rest = _restOf(w, root);
        if (rest != null) {
          matchedHeadwear = true;
          headwearAttributive = _isAttributive(rest);
          headwearId = _negated(rest) ? 'headwear.yok' : 'headwear.takke';
          break;
        }
      }
    }
    if (!matchedHeadwear) {
      for (final root in _capRoots) {
        final rest = _restOf(w, root);
        if (rest != null) {
          matchedHeadwear = true;
          headwearAttributive = _isAttributive(rest);
          headwearId = _negated(rest) ? 'headwear.yok' : 'headwear.kasket';
          break;
        }
      }
    }
    if (!matchedHeadwear) {
      for (final root in _hatRoots) {
        final rest = _restOf(w, root);
        if (rest != null) {
          matchedHeadwear = true;
          headwearAttributive = _isAttributive(rest);
          var id = 'headwear.bere';
          if (i > 0 && words[i - 1] == 'hasir') {
            mark(i - 1, AvatarSensitiveCategory.avatarCue);
            id = 'headwear.hasir';
          }
          headwearId = _negated(rest) ? 'headwear.yok' : id;
          break;
        }
      }
    }
    if (!matchedHeadwear) {
      final rest = _restOf(w, 'bere', allowed: _bereRests);
      if (rest != null) {
        matchedHeadwear = true;
        headwearAttributive = _isAttributive(rest);
        headwearId = _negated(rest) ? 'headwear.yok' : 'headwear.bere';
      }
    }
    if (!matchedHeadwear && (w == 'basi' || w == 'basim')) {
      // "başı açık": başlık yok.
      if (i + 1 < n && words[i + 1] == 'acik') {
        mark(i, AvatarSensitiveCategory.avatarCue);
        mark(i + 1, AvatarSensitiveCategory.avatarCue);
        scan.headwear ??= 'headwear.yok';
        continue;
      }
    }
    if (matchedHeadwear) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      // "bere takmam", "takke olmasın": olumsuz yüklem başlığı kaldırır.
      if (i + 1 < n && _negativePredicates.contains(words[i + 1])) {
        mark(i + 1, AvatarSensitiveCategory.avatarCue);
        headwearId = 'headwear.yok';
      }
      scan.headwear ??= headwearId;
      takeQualifiers(
        i,
        attributive: headwearAttributive,
        shapes: const ['hasir'],
      );
      continue;
    }

    // --- Ten.
    final tenRest = _restOf(w, 'ten', allowed: _tenRests);
    if (tenRest != null) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      final found = takeQualifiers(
        i,
        attributive: _isAttributive(tenRest),
        shapes: AvatarCueLexicon.skinAdjectives.keys,
      );
      for (final adj in found) {
        scan.skin ??= AvatarCueLexicon.skinAdjectives[adj];
      }
      // "çok açık ten": niteleyici de çıkarılır, ton en açığa gider.
      if (i >= 2 && words[i - 2] == 'cok' && words[i - 1] == 'acik') {
        mark(i - 2, AvatarSensitiveCategory.avatarCue);
        scan.skin = 'skin.t1';
      } else if (i + 2 < n && words[i + 1] == 'cok' && words[i + 2] == 'acik') {
        scan.skin = 'skin.t1';
      }
      continue;
    }
    if (_bareSkinForms.contains(w)) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      scan.skin ??= 'skin.t6';
      continue;
    }
    if (_restOf(w, 'esmer') != null) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      scan.skin ??= 'skin.t4';
      continue;
    }

    // --- Saç.
    final compound = _splitCompound(w);
    final hairRest = _restOf(compound.head, 'sac');
    if (hairRest != null) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      scan.hairColor ??= AvatarCueLexicon.hairColorAdjectives[compound.color];
      // "uzun kızıl saçlı", "saçlarım siyah", "saç rengim kızıl".
      final found = takeQualifiers(
        i,
        attributive: _isAttributive(hairRest),
        shapes: {
          ...AvatarCueLexicon.hairAdjectives.keys,
          ...AvatarCueLexicon.hairColorAdjectives.keys,
        },
      );
      for (final adj in found) {
        scan.hair ??= AvatarCueLexicon.hairAdjectives[adj];
        scan.hairColor ??= AvatarCueLexicon.hairColorAdjectives[adj];
      }
      if (found.contains('koyu') && scan.hairColor == 'haircolor.kahve') {
        scan.hairColor = 'haircolor.koyu_kahve';
      }
      continue;
    }
    if (_restOf(w, 'kivircik') != null) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      scan.hair ??= 'hair.kivircik';
      continue;
    }
    if (_topuzForms.contains(w)) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      scan.hair ??= 'hair.topuz';
      continue;
    }
    if (_bareHairForms.contains(w)) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      scan.hair ??= 'hair.dazlak';
      continue;
    }
    final bareColor = _bareHairColorForms[w];
    if (bareColor != null) {
      mark(i, AvatarSensitiveCategory.avatarCue);
      scan.hairColor ??= bareColor;
      continue;
    }

    // --- Sakal ve bıyık. Katalogda rengi yoktur: renk yalnız çıkarılır, saç
    // rengine uygulanmaz.
    final beardRest = _restOf(compound.head, 'sakal');
    final mustacheRest =
        _restOf(compound.head, 'biyik') ?? _restOf(compound.head, 'biyig');
    final facialRest = beardRest ?? mustacheRest;
    if (facialRest == null) continue;
    mark(i, AvatarSensitiveCategory.avatarCue);
    final found = takeQualifiers(
      i,
      attributive: _isAttributive(facialRest),
      shapes: {...AvatarCueLexicon.beardAdjectives.keys, ..._facialShapeWords},
    );
    if (beardRest == null) {
      if (!_negated(facialRest)) scan.mustache = 'beard.biyik';
    } else if (_negated(beardRest)) {
      scan.facialHair ??= 'beard.yok';
    } else {
      scan.facialHair ??=
          found
              .map((adj) => AvatarCueLexicon.beardAdjectives[adj])
              .nonNulls
              .firstOrNull ??
          'beard.kisa';
    }
  }
  return scan;
}

/// [text] içindeki hassas içerik sınıfları (çıkarma yapmadan). Sunucu bunu
/// "normalleştirilmiş metinde hassas terim kaldı mı" denetimi için kullanır.
Set<AvatarSensitiveCategory> findSensitiveCategories(String text) =>
    _scan(tokenizeAvatarText(text)).categories;

/// Hassas sözcükleri metinden çıkarır; çıkarılan avatar tercihlerini ayrıca
/// döndürür. Tercihler **cihazda** uygulanır ve metinle birlikte gönderilmez.
///
/// Birden çok çelişen tercih varsa metinde ilk geçen kazanır.
AvatarStripResult stripSensitive(String text) {
  final tokens = tokenizeAvatarText(text);
  final scan = _scan(tokens);
  final normalized = normalizeAvatarText(text);
  if (scan.categories.isEmpty) {
    return AvatarStripResult(
      text: normalized,
      cues: const AvatarLocalFields(),
      categories: const {},
    );
  }
  return AvatarStripResult(
    text: _rebuild(normalized, tokens, scan.remove),
    cues: AvatarLocalFields(
      skinToneId: scan.skin,
      hairId: scan.hair,
      hairColorId: scan.hairColor,
      headwearId: scan.headwear,
      // Sakal söylendiyse bıyığı da kapsar; yalnız "sakalsız" bıyığı bırakır.
      facialHairId: scan.facialHair == null || scan.facialHair == 'beard.yok'
          ? scan.mustache ?? scan.facialHair
          : scan.facialHair,
    ),
    categories: Set.unmodifiable(scan.categories),
  );
}

String _rebuild(String text, List<AvatarToken> tokens, List<bool> remove) {
  final out = StringBuffer();
  var cursor = 0;
  for (var i = 0; i < tokens.length; i++) {
    if (!remove[i]) continue;
    final gap = text.substring(cursor, tokens[i].start);
    // Ardışık iki çıkarılan sözcüğün arasındaki bağ ("Risale-i Nur") atılır.
    final joinsRemoved =
        i > 0 && remove[i - 1] && RegExp(r"^[\s\-–—'’]*$").hasMatch(gap);
    out
      ..write(joinsRemoved ? '' : gap)
      ..write(joinsRemoved ? '' : ' ');
    cursor = tokens[i].end;
  }
  out.write(text.substring(cursor));
  var cleaned = out
      .toString()
      .replaceAllMapped(RegExp(r'\s+([,.;:!?])'), (m) => m[1]!)
      .replaceAllMapped(RegExp(r'([,.;:])(?:\s*[,.;:])+'), (m) => m[1]!)
      .replaceAll(RegExp(r'^[\s,.;:!?]+'), '')
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .trim();
  // Baştaki ve sondaki bağlaç artıkları ("ve kitap okurum").
  var changed = true;
  while (changed && cleaned.isNotEmpty) {
    changed = false;
    final words = cleaned.split(' ');
    if (_leadingConnectors.contains(_connectorKey(words.first))) {
      cleaned = words.skip(1).join(' ').replaceAll(RegExp(r'^[\s,.;:!?]+'), '');
      changed = true;
      continue;
    }
    if (words.length > 1 &&
        _leadingConnectors.contains(_connectorKey(words.last))) {
      cleaned = words
          .take(words.length - 1)
          .join(' ')
          .replaceAll(RegExp(r'[\s,;:]+$'), '');
      changed = true;
    }
  }
  return cleaned;
}

String _connectorKey(String word) => avatarWords(word).join();
