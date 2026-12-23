/// Cihazda çalışan kural tabanlı Akıllı Rehber ayrıştırıcısı.
///
/// Kurallar (`docs/08-yapay-zeka.md`):
/// - Belirtilmeyen alan `null` kalır; varsayılan uydurulmaz.
/// - Konu sözlüğü koda gömülmez: konu ve grup adları ile takma adlar
///   [TopicCatalog]'dan (content.db `topic_aliases`) gelir.
/// - Takma adlarda en uzun eşleşme önce gelir; 5 harften kısa takma adlarda
///   bulanık eşleşme yoktur; iki konu eşit uyuyorsa sonuç [Unclear] olur.
/// - Bulanık eşleşmede harf değişimi yalnızca klavyede komşu tuşlar için
///   yazım hatası sayılır ([typoDistance]); "taraf"/"tavaf" gibi ayrı
///   sözcükler konuya çevrilmez.
/// - Süre değerine bitişik "süre"/"zaman" süre ifadesinin parçasıdır.
/// - Yanlış tekrarının dayanağı "yanlış"/"hata" ya da başarısızlık anlatan
///   sıfat-fiildir ("bilemediğim"); ayrıca tekrar isteği aranır.
/// - Soru biçimli ama yarışma sözcüğü olmayan metin yarışmaya çevrilmez:
///   bilgi sorusu veya konu dışı olarak reddedilir.
/// - Fetva reddi yalnızca tanınan kalıplar için garanti edilir; her dinî
///   soru tanınmaz (bu yüzden arayüzde sabit kapsam notu vardır).
/// - "… miyim" kişisel hüküm sorusudur. Yalnız cümlenin her sözcüğü bilinen
///   bir uygulama isteği sözcüğü, konu adı ("-den" ekli olabilir) ya da sayı
///   ise yarışma isteği sayılır ("namazdan 10 tane çözebilir miyim").
/// - "telefon", "adres", "mail" kişisel veri reddidir; tek istisna görgü
///   konusudur ("telefon adabı").
/// - Sınıf düzeyi ("4. sınıf") ve geçmiş dönem sayısı ("son 3 turda") soru
///   sayısı değildir; süre anlamındaki "süre" Sureler konusu değildir.
library;

import '../content/levels.dart';
import '../content/topic.dart';
import '../content/topic_selection.dart';
import '../text/turkish_text.dart';
import '../user/models.dart';
import 'intent_parser.dart';
import 'quiz_intent.dart';
import 'round_cue.dart';
import 'text/turkish_tokens.dart';

/// Kural tabanlı ayrıştırıcı. Metni saklamaz ve loglamaz.
final class RuleBasedIntentParser implements IntentParser {
  /// Bir ayrıştırıcı oluşturur.
  RuleBasedIntentParser();

  /// Ayrıştırıcının kimliği.
  static const String parserId = 'rules';

  final Expando<_TopicIndex> _indexes = Expando();

  @override
  String get id => parserId;

  @override
  Future<IntentParseResult> parse(String text, IntentContext context) async =>
      parseText(text, context.catalog);

  /// [parse]'ın eşzamanlı hâli.
  IntentParseResult parseText(String text, TopicCatalog catalog) {
    final index = _indexes[catalog] ??= _TopicIndex(catalog);
    return _Run(text, index).result();
  }
}

// ---------------------------------------------------------------------------
// Sözcük listeleri (katlanmış biçimde). Konu adı içermez.

const Set<String> _rulingWords = {
  'gunah',
  'caiz',
  'haram',
  'helal',
  'mekruh',
  'sevap',
  'farz',
  'vacip',
  'mubah',
  'kefaret',
  'hukmu',
  'hukum',
  'fetva',
  'bozar',
  'bozulur',
  'bozuyor',
  'dinen',
  'sakinca',
  'sakincasi',
};

const Set<String> _particles = {
  'mi',
  'mu',
  'midir',
  'mudur',
  'miyim',
  'miyiz',
  'muyum',
  'muyuz',
  'misin',
  'musun',
  'misiniz',
  'musunuz',
};

const Set<String> _firstPersonParticles = {'miyim', 'miyiz', 'muyum', 'muyuz'};

const List<String> _passiveEndings = ['ilir', 'inir', 'ulur', 'unur'];

const Set<String> _questionWords = {
  'kac',
  'kim',
  'kimdir',
  'nedir',
  'ne',
  'neler',
  'nelerdir',
  'neden',
  'nicin',
  'nasil',
  'nerede',
  'nereye',
  'nereden',
  'hangi',
  'hangisi',
};

const Set<String> _personalDataWords = {
  'telefon',
  'adres',
  'eposta',
  'posta',
  'mail',
  'sifre',
  'kimlik',
  'iban',
};

/// İletişim sözcüğünün görgü konusu olarak geçebildiği yalın biçimler.
const Set<String> _mannerContacts = {
  'adres',
  'eposta',
  'mail',
  'posta',
  'telefon',
  'telefonda',
  'telefonla',
};

/// "mail yazma adabı" gibi araya girebilen eylem adları.
const Set<String> _mannerActions = {
  'acma',
  'gonderme',
  'konusma',
  'kullanma',
  'sorma',
  'yazma',
};

const List<String> _mannerPrefixes = [
  'adab',
  'ahlak',
  'edep',
  'gorgu',
  'nezaket',
];

/// "… çözebilir miyim": soru çözmeye ve oynamaya yönelik fiiller.
const Set<String> _solveVerbs = {
  'cevaplayabilir',
  'cozebilir',
  'cozer',
  'oynayabilir',
  'yarisabilir',
  'yarisir',
};

/// "kendimi" ile birlikte: "kendimi deneyebilir miyim".
const Set<String> _selfTestVerbs = {'deneyebilir', 'olcebilir', 'sinayabilir'};

/// Kendi yanlışlarıyla birlikte: "yanlışlarımı tekrar edebilir miyim".
const Set<String> _redoVerbs = {'edebilir', 'gorebilir', 'yapabilir'};

/// Pratik isteğinde fiil, konu adı ve sayı dışında bulunabilecek sözcükler.
/// Liste kapalıdır: dışında tek bir sözcük ("oruçluyum", "namazda", "faizle")
/// cümleyi kişisel hüküm sorusu yapar.
const Set<String> _practiceWords = {
  'acaba',
  'adet',
  'artik',
  'bana',
  'ben',
  'bir',
  'biraz',
  'biz',
  'bize',
  'bu',
  'bugun',
  'da',
  'daha',
  'dair',
  'de',
  'duzey',
  'duzeyde',
  'duzeyden',
  'ettigim',
  'hadi',
  'hakkinda',
  'hatalarim',
  'hatalarimi',
  'hatalarimizi',
  'ile',
  'ilgili',
  'karisik',
  'karma',
  'kendimi',
  'kendimizi',
  'kez',
  'kolay',
  'konu',
  'konuda',
  'konulardan',
  'konusu',
  'konusunda',
  'konusundan',
  'lutfen',
  'orta',
  'peki',
  'seviye',
  'seviyede',
  'seviyeden',
  'simdi',
  'suresiz',
  'tamam',
  'tane',
  'tekrar',
  'yanlis',
  'yanlislarim',
  'yanlislarimi',
  'yanlislarimizi',
  'yaptigim',
  'yaptiklarimi',
  'yeniden',
  'yine',
  'zamansiz',
  'zor',
  'zorluk',
};

/// Pratik isteğinde konu adının alabildiği ekler ("namazdan", "dualardan").
const Set<String> _topicCaseEndings = {
  '',
  'dan',
  'den',
  'lardan',
  'lerden',
  'ndan',
  'nden',
  'tan',
  'ten',
};

/// Bitişik yazılan birinci kişi soru eki: "kısaltabilirmiyim".
final RegExp _joinedFirstPerson = RegExp(
  r'^([a-z]+(?:abil|ebil)ir)(m[iu]y[iu][mz])$',
);

/// Sayıyı soru sayısı olmaktan çıkaran dönem sözcükleri: "son 3 turda".
final RegExp _periodUnit = RegExp(
  r'^(?:(?:tur|gun|hafta|ay|yil)(?:da|de|daki|deki|dir|dur|lik|luk)?'
  r'|oyunda|oyundaki|yarisma(?:da|daki)|sefer(?:de)?|kez|kere|defa)$',
);

/// Özgün yazımda süre anlamındaki "süre" ("sure"den "ü" ile ayrılır).
final RegExp _durationSpelling = RegExp(
  r'(?<![\p{L}\p{N}])süre(?:si|yi|sini)?(?![\p{L}\p{N}])',
  unicode: true,
);

/// "süre" sözcüğünü süre ifadesi yapan komşular. Komşu yoksa sözcük, "sure"nin
/// yazım yanlışı olabileceği için konu eşleştirmesine girer.
const Set<String> _beforeDuration = {
  'az',
  'biraz',
  'bol',
  'cevap',
  'cok',
  'daha',
  'fazla',
  'genis',
  'klasik',
  'rahat',
};
const Set<String> _afterDuration = {
  'az',
  'biraz',
  'bol',
  'cok',
  'daha',
  'fazla',
  'genis',
  'kisa',
  'olmasin',
  'olsun',
  'siniri',
  'sinirsiz',
  'uzasin',
  'uzat',
  'uzatin',
  'uzun',
  'ver',
  'verin',
};

const Set<String> _countNouns = {'tane', 'adet'};

const Set<String> _timeUnits = {'saniye', 'sn', 'dakika'};

/// Süre değerine bitişik "süre"/"zaman" (katlanmış; "süre" → "sure").
const Set<String> _timeWords = {'sure', 'suresi', 'sureyi', 'zaman', 'zamani'};

const Set<String> _ageUnits = {'yas', 'yasinda', 'yasindayim'};

const Map<String, Difficulty> _difficultyWords = {
  'kolay': Difficulty.easy,
  'orta': Difficulty.medium,
  'zor': Difficulty.hard,
};

const Set<String> _levelNouns = {'seviye', 'zorluk', 'duzey'};

const Set<String> _mixedWords = {'karisik', 'karma'};

const Set<String> _allWords = {'tum', 'butun', 'her'};

const Set<String> _noTimeWords = {
  'olmasin',
  'olmadan',
  'yok',
  'istemiyorum',
  'olmayan',
  'koyma',
};

const Set<String> _reviewWords = {'yanlis', 'hata'};

// Bilme, çözme, cevaplama, hatırlama fiillerinin yeterlik olumsuzu ve
// "bilmedik" (katlanmış sıfat-fiil gövdeleri).
const List<String> _failureParticiples = [
  'bilemedig',
  'bilmedig',
  'yapamadig',
  'cozemedig',
  'cevaplayamadig',
  'cevaplamadig',
  'bulamadig',
  'hatirlayamadig',
];

// Bulanık eşleşmeye sokulmayan genel sözcükler.
const Set<String> _fillers = {
  'bana',
  'bize',
  'benim',
  'bizim',
  'icin',
  'ile',
  'ilgili',
  'hakkinda',
  'konusunda',
  'konusu',
  'konu',
  'konular',
  'konulardan',
  'konudan',
  've',
  'veya',
  'ya',
  'da',
  'de',
  'biraz',
  'olsun',
  'olan',
  'olanlari',
  'lutfen',
  'simdi',
  'gore',
  'ona',
  'hem',
  'ama',
  'gecmiste',
  'yaptigim',
  'ettigim',
  'tekrar',
  'guzel',
  'mod',
  'modda',
  'seviyede',
  'seyler',
};

// ---------------------------------------------------------------------------

/// Bir konu ya da grup adının sözcükleri.
final class _Alias {
  _Alias(this.id, this.tokens) : length = tokens.join(' ').length;

  final String id;
  final List<String> tokens;
  final int length;
}

/// Katalogdaki adlar ve takma adlar, normalleştirilmiş.
final class _TopicIndex {
  _TopicIndex(TopicCatalog catalog) {
    void add(String id, String text) {
      final tokens = tokenize(text);
      if (tokens.isNotEmpty) aliases.add(_Alias(id, tokens));
    }

    for (final group in catalog.groups) {
      add(group.id, group.name);
    }
    for (final topic in catalog.topics) {
      add(topic.id, topic.name);
    }
    for (final MapEntry(key: id, value: values) in catalog.aliases.entries) {
      for (final alias in values) {
        add(id, alias);
      }
    }
    aliases.sort((a, b) => b.length.compareTo(a.length));
  }

  final List<_Alias> aliases = [];
}

/// Bir konu eşleşmesi adayı.
typedef _Candidate = ({int start, int end, String id, int length, bool fuzzy});

/// [input] sözcükleri; bitişik "…ebilirmiyim" iki sözcüğe ayrılır.
List<String> _words(String input) => [
  for (final token in tokenize(input))
    if (_joinedFirstPerson.firstMatch(token) case final match?) ...[
      match[1]!,
      match[2]!,
    ] else
      token,
];

/// Tek bir ayrıştırma çalışması.
final class _Run {
  _Run(this.text, this.index)
    : tokens = _words(text),
      questionMark = text.contains('?') {
    used = List.filled(tokens.length, false);
    stems = [for (final token in tokens) stemsOf(token)];
  }

  final String text;
  final _TopicIndex index;
  final List<String> tokens;
  final bool questionMark;
  late final List<bool> used;
  late final List<List<String>> stems;

  bool _hasStem(int i, Set<String> words) => stems[i].any(words.contains);

  bool _isQuizWord(int i) => isRoundCueToken(tokens[i]);

  IntentParseResult result() {
    if (tokens.isEmpty) return Unclear();
    final hasQuizWord = [for (var i = 0; i < tokens.length; i++) _isQuizWord(i)]
        .any((x) => x);

    final practice = _isPracticeRequest();
    if (_isRuling(hasQuizWord, practice: practice)) {
      return Refused(reason: RefusalReason.fetva);
    }
    if (_isPersonalData()) {
      return Refused(reason: RefusalReason.personalData);
    }

    final review = _review();
    final timeMode = _timeMode();
    final count = _count();
    final difficulty = _difficulty();
    final mixedTopics = _mixedTopics();
    for (var i = 0; i < tokens.length; i++) {
      if (_isQuizWord(i)) used[i] = true;
    }
    for (final i in _durationWords()) {
      used[i] = true;
    }
    final (:selected, :ambiguous) = _topics();

    final question =
        questionMark ||
        tokens.any(_particles.contains) ||
        [for (var i = 0; i < tokens.length; i++) _hasStem(i, _questionWords)]
            .any((x) => x);
    final hasSettings =
        count.value != null ||
        difficulty != null ||
        timeMode != null ||
        mixedTopics;
    if (question && !hasQuizWord && !hasSettings && !review && !practice) {
      final suggestions = [...selected, ...ambiguous];
      return suggestions.isEmpty
          ? Refused(reason: RefusalReason.offTopic)
          : Refused(
              reason: RefusalReason.knowledgeQuestion,
              suggestedTopicIds: suggestions,
            );
    }

    if (ambiguous.isNotEmpty) return Unclear(suggestedTopicIds: ambiguous);
    if (!review && !hasQuizWord && !hasSettings && selected.isEmpty) {
      return Unclear();
    }

    final requested = count.value;
    final adjusted = requested == null ? null : nearestValidCount(requested);
    return Parsed(
      intent: QuizIntent(
        kind: review
            ? QuizIntentKind.reviewMistakes
            : QuizIntentKind.createRound,
        topics: selected.isNotEmpty
            ? SelectedTopics(selected)
            : (mixedTopics ? TopicSelection.mixed : null),
        questionCount: adjusted,
        difficulty: difficulty,
        timeMode: timeMode,
      ),
      source: IntentSource.rules,
      requestedCount: adjusted != requested ? requested : null,
    );
  }

  /// Uygulamaya yönelik "… miyim" isteği mi: her birinci kişi soru eki bir
  /// pratik fiiline bağlıdır ve cümlede listeye girmeyen sözcük yoktur.
  bool _isPracticeRequest() {
    if (!tokens.any(_firstPersonParticles.contains)) return false;
    final topicWords = _topicWords();
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (_firstPersonParticles.contains(token)) {
        if (!_isPracticeAt(i)) return false;
      } else if (!topicWords.contains(i) &&
          !_practiceWords.contains(token) &&
          !_solveVerbs.contains(token) &&
          !_selfTestVerbs.contains(token) &&
          !_redoVerbs.contains(token) &&
          readNumber(tokens, i) == null) {
        return false;
      }
    }
    return true;
  }

  /// [particle] konumundaki soru ekinden önceki fiil bir pratik isteği mi.
  bool _isPracticeAt(int particle) {
    if (particle == 0) return false;
    final verb = tokens[particle - 1];
    if (_solveVerbs.contains(verb)) return true;
    if (_selfTestVerbs.contains(verb)) {
      return tokens.contains('kendimi') || tokens.contains('kendimizi');
    }
    return _redoVerbs.contains(verb) &&
        tokens.any(
          (t) => t.startsWith('yanlislarim') || t.startsWith('hatalarim'),
        );
  }

  /// Yalın ya da "-den" ekli bir konu adının parçası olan sözcükler.
  Set<int> _topicWords() {
    final covered = <int>{};
    for (var start = 0; start < tokens.length; start++) {
      for (final alias in index.aliases) {
        final length = alias.tokens.length;
        if (start + length > tokens.length) continue;
        var match = true;
        for (var k = 0; k < length && match; k++) {
          final token = tokens[start + k];
          final name = alias.tokens[k];
          match =
              token == name ||
              k == length - 1 &&
                  token.startsWith(name) &&
                  _topicCaseEndings.contains(token.substring(name.length));
        }
        if (match) {
          covered.addAll([for (var k = 0; k < length; k++) start + k]);
        }
      }
    }
    return covered;
  }

  /// E-posta adresi ("@") ya da kişisel veri sözcüğü; görgü konusu olarak
  /// geçen iletişim sözcüğü hariç.
  bool _isPersonalData() {
    if (text.contains('@')) return true;
    var manners = false;
    for (var i = 0; i < tokens.length; i++) {
      if (!_hasStem(i, _personalDataWords)) continue;
      if (!_isMannerTopic(i)) return true;
      manners = true;
    }
    return manners && _hasLongNumber();
  }

  /// "telefon adabı", "mail yazma adabı".
  bool _isMannerTopic(int i) {
    if (!_mannerContacts.contains(tokens[i])) return false;
    var next = i + 1;
    if (next < tokens.length && _mannerActions.contains(tokens[next])) next++;
    return next < tokens.length && _mannerPrefixes.any(tokens[next].startsWith);
  }

  /// Art arda rakam sözcükleri bir telefon numarası kadar uzun mu.
  bool _hasLongNumber() {
    var digits = 0;
    for (final token in tokens) {
      digits = int.tryParse(token) == null ? 0 : digits + token.length;
      if (digits >= 7) return true;
    }
    return false;
  }

  /// Süre anlamında kullanılan "süre" sözcüklerinin konumları.
  List<int> _durationWords() {
    final lower = trLower(text);
    final masked = _words(lower.replaceAll(_durationSpelling, ' x '));
    if (masked.length != tokens.length) return const [];
    return [
      for (var i = 0; i < tokens.length; i++)
        if (masked[i] == 'x' &&
            (i > 0 && _beforeDuration.contains(tokens[i - 1]) ||
                i + 1 < tokens.length &&
                    _afterDuration.contains(tokens[i + 1])))
          i,
    ];
  }

  /// Dinî hüküm (fetva) kalıpları.
  bool _isRuling(bool hasQuizWord, {required bool practice}) {
    final particle = tokens.any(_particles.contains);
    final asks = questionMark || particle;
    for (var i = 0; i < tokens.length; i++) {
      if (asks && _hasStem(i, _rulingWords)) return true;
    }
    if (hasQuizWord) return false;
    // Kişisel hüküm: "kısaltabilir miyim", "kılmak zorunda mıyım".
    if (!practice && tokens.any(_firstPersonParticles.contains)) return true;
    // Edilgen yapı + soru eki: "kılınır mı", "tutulur mu".
    for (var i = 0; i + 1 < tokens.length; i++) {
      // "çözebilir miyim" de "…ilir" ile biter; pratik isteği edilgen değildir.
      if (practice && _firstPersonParticles.contains(tokens[i + 1])) continue;
      if (_particles.contains(tokens[i + 1]) &&
          tokens[i].length > 5 &&
          _passiveEndings.any(tokens[i].endsWith)) {
        return true;
      }
    }
    return false;
  }

  /// Yanlış tekrarı kalıbı: "yanlışlarımı tekrar et", "hata yaptığım".
  bool _review() {
    final marks = <int>[];
    var anchor = false;
    var verb = false;
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (_hasStem(i, _reviewWords) || token.startsWith('yanlis')) {
        anchor = true;
        marks.add(i);
        // "yanlışlarım", "hatalarım": iyelik eki tek başına yeter.
        if (token.contains('larim') || token.contains('lerim')) verb = true;
      } else if (_isFailureParticiple(token)) {
        // "bilemediğim", "yapamadığım", "bilmediğim" (sorular): kişinin
        // başaramadığı sorular yanlışlar gibi dayanaktır; tekrar isteği
        // ayrıca aranır.
        anchor = true;
        marks.add(i);
      } else if (token.startsWith('tekrar') ||
          token.startsWith('yeniden') ||
          token.startsWith('yaptig') ||
          token.startsWith('ettig')) {
        verb = true;
        marks.add(i);
      }
    }
    if (!anchor || !verb) return false;
    for (final i in marks) {
      used[i] = true;
    }
    return true;
  }

  /// Başarısızlık anlatan birinci kişi sıfat-fiili: "bilemediğim",
  /// "yapamadığımız", "çözemediğim", "cevaplayamadığım", "bilmediğim".
  /// Yalnızca bilme/çözme/cevaplama fiilleri sayılır; "istemediğim" gibi
  /// olumsuzlar yazımca benzese de başarısızlık anlatmaz.
  static bool _isFailureParticiple(String token) =>
      _failureParticiples.any(token.startsWith);

  /// Süre kipi: "süresiz", "süre olmasın", "20 saniye", "rahat", "klasik".
  QuizMode? _timeMode() {
    final found = <QuizMode>{};
    var unsupported = false;
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (token == 'suresiz' || token == 'zamansiz') {
        found.add(QuizMode.untimed);
        used[i] = true;
      } else if (token == 'sure' || token == 'zaman') {
        for (var j = i + 1; j < tokens.length && j <= i + 3; j++) {
          if (_noTimeWords.contains(tokens[j])) {
            found.add(QuizMode.untimed);
            for (var k = i; k <= j; k++) {
              used[k] = true;
            }
            break;
          }
        }
      } else if (_hasStem(i, const {'rahat'})) {
        found.add(QuizMode.relaxed);
        used[i] = true;
      } else if (_hasStem(i, const {'klasik'})) {
        found.add(QuizMode.classic);
        used[i] = true;
      }
    }
    for (var i = 0; i < tokens.length; i++) {
      final number = readNumber(tokens, i);
      if (number == null || number.end >= tokens.length) continue;
      if (!_hasStem(number.end, _timeUnits)) continue;
      for (var k = number.start; k <= number.end; k++) {
        used[k] = true;
      }
      // Süre değerinin yanındaki "süre"/"zaman" sözcüğü de süre ifadesidir
      // ("yirmi saniye süre ver", "süre 20 saniye olsun"); katlanınca "sure"
      // olur ve Sureler konusuna eşleşmemelidir.
      for (final k in [number.start - 1, number.end + 1]) {
        if (k >= 0 && k < tokens.length && _timeWords.contains(tokens[k])) {
          used[k] = true;
        }
      }
      switch (number.value) {
        case 10:
          found.add(QuizMode.classic);
        case 20:
          found.add(QuizMode.relaxed);
        default:
          // Desteklenmeyen süre (ör. 15 saniye): tahmin edilmez.
          unsupported = true;
      }
    }
    return !unsupported && found.length == 1 ? found.single : null;
  }

  bool _isCountNoun(int i) =>
      _countNouns.contains(tokens[i]) || tokens[i].startsWith('soru');

  /// Soru sayısı: rakam veya sayı sözcüğü; süre ve yaş birimi almamış.
  ({int? value}) _count() {
    final candidates = <({int value, bool noun, int start, int end})>[];
    var i = 0;
    while (i < tokens.length) {
      final number = readNumber(tokens, i);
      if (number == null || used[i]) {
        i++;
        continue;
      }
      final next = number.end < tokens.length ? number.end : null;
      if (next != null &&
          (_hasStem(next, _timeUnits) ||
              _hasStem(next, _ageUnits) ||
              _isGradeOrPeriod(next))) {
        i = number.end;
        continue;
      }
      // "bir" çoğunlukla belirteçtir ("bir soru sor"); sayı yalnızca
      // "bir tane", "bir adet".
      final article =
          tokens[i] == 'bir' &&
          (next == null || !_countNouns.contains(tokens[next]));
      if (!article) {
        var noun = false;
        for (
          var j = number.end;
          j < tokens.length && j <= number.end + 2;
          j++
        ) {
          if (_isCountNoun(j)) noun = true;
        }
        candidates.add((
          value: number.value,
          noun: noun,
          start: number.start,
          end: number.end,
        ));
      }
      i = number.end;
    }
    if (candidates.isEmpty) return (value: null);
    var chosen = candidates;
    if ({for (final c in candidates) c.value}.length > 1) {
      chosen = [
        for (final c in candidates)
          if (c.noun) c,
      ];
      if ({for (final c in chosen) c.value}.length != 1) return (value: null);
    }
    for (final c in chosen) {
      for (var k = c.start; k < c.end; k++) {
        used[k] = true;
      }
      if (c.end < tokens.length && _countNouns.contains(tokens[c.end])) {
        used[c.end] = true;
      }
    }
    return (value: chosen.first.value);
  }

  /// Sayıyı izleyen sözcük onu sınıf düzeyi ("4. sınıftayım", "4-A sınıfı")
  /// ya da geçmiş dönem ("son 3 turda") yapıyor mu.
  bool _isGradeOrPeriod(int next) {
    if (_periodUnit.hasMatch(tokens[next])) return true;
    final noun = tokens[next].length == 1 ? next + 1 : next;
    return noun < tokens.length &&
        tokens[noun].startsWith('sinif') &&
        !tokens[noun].startsWith('siniflandir');
  }

  /// Zorluk: "kolay", "orta", "zor"; "karışık seviye", "her seviyeden".
  Difficulty? _difficulty() {
    final found = <Difficulty>{};
    bool nearLevelNoun(int i) {
      for (var j = i - 2; j <= i + 2; j++) {
        if (j < 0 || j >= tokens.length || j == i || used[j]) continue;
        if (_hasStem(j, _levelNouns)) return true;
      }
      return false;
    }

    void markLevelNouns(int i) {
      for (var j = i - 2; j <= i + 2; j++) {
        if (j < 0 || j >= tokens.length) continue;
        if (_hasStem(j, _levelNouns)) used[j] = true;
      }
    }

    for (var i = 0; i < tokens.length; i++) {
      if (used[i]) continue;
      // "karışık konulardan": konunun karışığıdır, zorluğun değil.
      final topicNext =
          i + 1 < tokens.length && _hasStem(i + 1, const {'konu'});
      if (_mixedWords.contains(tokens[i]) && !topicNext && nearLevelNoun(i)) {
        found.add(Difficulty.mixed);
        used[i] = true;
        markLevelNouns(i);
        continue;
      }
      if (tokens[i] == 'her' &&
          i + 1 < tokens.length &&
          _hasStem(i + 1, _levelNouns)) {
        found.add(Difficulty.mixed);
        used[i] = true;
        used[i + 1] = true;
        continue;
      }
      for (final MapEntry(key: word, value: difficulty)
          in _difficultyWords.entries) {
        if (stems[i].contains(word)) {
          found.add(difficulty);
          used[i] = true;
          markLevelNouns(i);
        }
      }
    }
    return found.length == 1 ? found.single : null;
  }

  /// Konuda "karışık": "karışık 10 soru", "tüm konulardan".
  bool _mixedTopics() {
    var mixed = false;
    for (var i = 0; i < tokens.length; i++) {
      if (used[i]) continue;
      if (_mixedWords.contains(tokens[i])) {
        mixed = true;
        used[i] = true;
      } else if (_allWords.contains(tokens[i]) &&
          i + 1 < tokens.length &&
          _hasStem(i + 1, const {'konu'})) {
        mixed = true;
        used[i] = true;
        used[i + 1] = true;
      }
    }
    return mixed;
  }

  /// Konu eşleştirme: en uzun ad önce; kısa adlarda bulanık eşleşme yok;
  /// eşit uyan farklı konular belirsizdir.
  ({List<String> selected, List<String> ambiguous}) _topics() {
    final candidates = <_Candidate>[];
    for (var start = 0; start < tokens.length; start++) {
      for (final alias in index.aliases) {
        final end = start + alias.tokens.length;
        if (end > tokens.length) continue;
        var match = true;
        for (var k = 0; k < alias.tokens.length && match; k++) {
          match =
              !used[start + k] && stems[start + k].contains(alias.tokens[k]);
        }
        if (match) {
          candidates.add((
            start: start,
            end: end,
            id: alias.id,
            length: alias.length,
            fuzzy: false,
          ));
        }
      }
    }
    final exactStarts = {for (final c in candidates) c.start};
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (used[i] ||
          exactStarts.contains(i) ||
          token.length < 4 ||
          _fillers.contains(token) ||
          int.tryParse(token) != null) {
        continue;
      }
      for (final alias in index.aliases) {
        if (alias.tokens.length != 1) continue;
        final word = alias.tokens.single;
        if (word.length < 5) continue;
        final limit = word.length >= 9 ? 2 : 1;
        final close = stems[i].any(
          (stem) => stem.length >= 4 && typoDistance(stem, word) <= limit,
        );
        if (close) {
          candidates.add((
            start: i,
            end: i + 1,
            id: alias.id,
            length: word.length,
            fuzzy: true,
          ));
        }
      }
    }

    candidates.sort((a, b) {
      if (a.fuzzy != b.fuzzy) return a.fuzzy ? 1 : -1;
      final byLength = b.length.compareTo(a.length);
      if (byLength != 0) return byLength;
      return a.start.compareTo(b.start);
    });

    final selected = <String>[];
    final ties = <Set<String>>[];
    for (final candidate in candidates) {
      var free = true;
      for (var k = candidate.start; k < candidate.end; k++) {
        if (used[k]) free = false;
      }
      if (!free) continue;
      final ids = {
        for (final other in candidates)
          if (other.start == candidate.start &&
              other.end == candidate.end &&
              other.length == candidate.length &&
              other.fuzzy == candidate.fuzzy)
            other.id,
      };
      for (var k = candidate.start; k < candidate.end; k++) {
        used[k] = true;
      }
      if (ids.length == 1) {
        if (!selected.contains(candidate.id)) selected.add(candidate.id);
      } else {
        ties.add(ids);
      }
    }
    // Bağlam eşitliği bozar: "kurban bayramı" → kurban zaten seçili.
    final ambiguous = <String>[];
    for (final tie in ties) {
      if (tie.any(selected.contains)) continue;
      for (final id in tie.toList()..sort()) {
        if (!ambiguous.contains(id)) ambiguous.add(id);
      }
    }
    return (selected: selected, ambiguous: ambiguous);
  }
}
