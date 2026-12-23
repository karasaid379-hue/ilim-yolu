/// İstemci kişisel bilgi temizleyicisi (B5; ADR 0023 §3, ADR 0024 §2).
///
/// Çevrimiçi anlamadan önce komut metni cihazda temizlenir:
/// - Yazan kendisinin 18 yaşından küçük olduğunu söylüyorsa ("8
///   yaşındayım", "ilkokuldayım", "3. sınıf öğrencisiyim") **çağrı yapılmaz**
///   ([ScrubBlockReason.childSignal], [hasChildSignal]; çocuk işareti
///   politikası sürüm 2). Bu denetim temizlikten ÖNCE yapılır; silinip kalan
///   metin gönderilmez.
/// - Cihazdaki profil adları Türkçe ekleriyle ("Ali'nin", "ayşeye") ve
///   büyük/küçük harf biçimleriyle silinir.
/// - "adım …", "ismim …" ve yaş/sınıf/okul ifadeleri silinir. "öğretmenim"
///   meslek bildirir; silinmez ve engel değildir. Ardından gelen öğretmen adı
///   ("öğretmenim Ahmet'e") silinir (`ilim_core` `TeacherName`).
/// - Telefon, e-posta, adres, kimlik numarası, IBAN, kullanıcı adı ya da
///   bağlantı varsa **çağrı yapılmaz** ([ScrubBlocked]).
/// - Bir profil adı katalog terimiyle çakışıyor ve metinde geçiyorsa (ör.
///   "Nur" adı ve "Risale-i Nur") neyin kastedildiği belirsizdir; **çağrı
///   yapılmaz**.
/// - Temizlenmiş metinde sunucu korumasının reddedeceği bir kalıp kalırsa
///   çağrı yapılmaz (sunucu ikinci savunmadır, ADR 0024 §2 adım 5).
///
/// Kalıp tabanlıdır ve **mutlak güvence vermez**. Metin saklanmaz ve
/// loglanmaz; sonuç türleri eşleşen parçayı taşımaz.
library;

import 'package:characters/characters.dart';
import 'package:ilim_core/ilim_core.dart'
    show TeacherName, TopicCatalog, normalizeForSearch, trLower;
import 'package:ilim_online_contracts/ilim_online_contracts.dart'
    show normalizeAssistantText;

import 'child_signal.dart';

/// Temizleme sonucu.
sealed class ScrubOutcome {
  const ScrubOutcome();
}

/// Gönderilebilir, temizlenmiş metin.
final class ScrubClean extends ScrubOutcome {
  /// Bir sonuç oluşturur.
  const ScrubClean(this.text, {required this.removedWords});

  /// Temizlenmiş metin.
  final String text;

  /// Silinen sözcük sayısı.
  final int removedWords;
}

/// Çağrı yapılmaz; kural sonucu kullanılır.
final class ScrubBlocked extends ScrubOutcome {
  /// Bir sonuç oluşturur.
  const ScrubBlocked(this.reason);

  /// Neden (metin taşımaz).
  final ScrubBlockReason reason;
}

/// Çağrı yapılmama nedeni.
enum ScrubBlockReason {
  /// Boş ya da temizlikten sonra boş kaldı.
  empty,

  /// 200 karakteri aşıyor (sunucu kırpmaz, reddeder).
  tooLong,

  /// Telefon, e-posta, adres, kimlik numarası gibi kişisel bilgi.
  personalData,

  /// Profil adı katalog terimiyle çakışıyor.
  nameConflict,

  /// Yazan kendisinin 18 yaşından küçük olduğunu söylüyor (birinci şahıs
  /// yaş ya da okul/sınıf ifadesi; ADR 0023 "Çocuk işareti"). İstek
  /// sunucuya hiç gitmez; hiçbir şey kaydedilmez.
  childSignal,
}

/// İstemci temizleyicisi.
final class PiiScrubber {
  /// Bir temizleyici oluşturur. [profileNames] cihazdaki profil adlarıdır
  /// (yalnız bellekte kullanılır). [catalogTerms] konu ve grup adları ile
  /// takma adlardır.
  PiiScrubber({
    Iterable<String> profileNames = const [],
    Iterable<String> catalogTerms = const [],
  }) : _names = {
         for (final name in profileNames)
           for (final word in _foldedWords(name))
             if (word.length >= 2) word,
       },
       _catalogWords = {for (final term in catalogTerms) ..._foldedWords(term)};

  /// Katalogdaki grup ve konu adlarını ve takma adları terim olarak alır.
  factory PiiScrubber.forCatalog(
    TopicCatalog catalog, {
    Iterable<String> profileNames = const [],
  }) => PiiScrubber(
    profileNames: profileNames,
    catalogTerms: [
      for (final group in catalog.groups) ...[
        group.name,
        ...catalog.aliasesOf(group.id),
      ],
      for (final topic in catalog.topics) ...[
        topic.name,
        ...catalog.aliasesOf(topic.id),
      ],
    ],
  );

  /// En çok karakter (Unicode karakter kümesi; sunucuyla aynı).
  static const int maxChars = 200;

  final Set<String> _names;
  final Set<String> _catalogWords;

  static final RegExp _span = RegExp(
    r"[\p{L}\p{N}\p{M}]+(?:['’][\p{L}\p{N}\p{M}]+)*",
    unicode: true,
  );

  /// [text] metnini temizler. Metin her denetimden ÖNCE sunucuyla aynı
  /// kuralla normalleştirilir ([normalizeAssistantText]: biçim karakterleri
  /// silinir, tam genişlikli rakamlar katlanır, ayrık Türkçe harfler
  /// birleştirilir); [ScrubClean.text] normalleştirilmiş metindir.
  ScrubOutcome scrub(String input) {
    final text = normalizeAssistantText(input);
    if (text.trim().isEmpty) return const ScrubBlocked(ScrubBlockReason.empty);
    // Çocuk işareti temizlikten ve öteki engellerden önce: not her çocuk
    // işaretli istekte gösterilir.
    if (hasChildSignal(text)) {
      return const ScrubBlocked(ScrubBlockReason.childSignal);
    }
    if (text.characters.length > maxChars) {
      return const ScrubBlocked(ScrubBlockReason.tooLong);
    }
    if (_hardPersonalData(text)) {
      return const ScrubBlocked(ScrubBlockReason.personalData);
    }

    final spans = [
      for (final m in _span.allMatches(text))
        _Span(
          m.start,
          m.end,
          normalizeForSearch(m.group(0)!).replaceAll(' ', ''),
        ),
    ];
    final remove = List<bool>.filled(spans.length, false);

    // Profil adları (ve katalogla çakışma).
    for (var i = 0; i < spans.length; i++) {
      final name = _matchingName(spans[i].folded);
      if (name == null) continue;
      if (_catalogWords.contains(name)) {
        return const ScrubBlocked(ScrubBlockReason.nameConflict);
      }
      remove[i] = true;
    }

    // "öğretmenim Ahmet": yalnız ad silinir.
    for (var i = 0; i + 1 < spans.length; i++) {
      if (!TeacherName.isTeacherAddress(spans[i].folded)) continue;
      final following = <String>[];
      for (var j = i + 1; j < spans.length && j <= i + 4; j++) {
        final gap = text.substring(spans[j - 1].end, spans[j].start);
        if (_sentenceBreak.hasMatch(gap)) break;
        following.add(text.substring(spans[j].start, spans[j].end));
      }
      final length = TeacherName.nameLength(following);
      for (var k = 1; k <= length && i + k < spans.length; k++) {
        remove[i + k] = true;
      }
    }

    for (var i = 0; i < spans.length; i++) {
      final word = spans[i].folded;
      // "benim adım X", "ismim X"; "adım adım" (yavaş yavaş) değil.
      if (_nameIntro.contains(word)) {
        if (_isStepByStep(text, spans, i)) continue;
        remove[i] = true;
        if (i > 0 && spans[i - 1].folded == 'benim') remove[i - 1] = true;
        if (i + 1 < spans.length && !_nameStop.contains(spans[i + 1].folded)) {
          remove[i + 1] = true;
        }
        continue;
      }
      // Yaş: "10 yaşındayım", "on iki yaşında", "yaşım 10".
      if (_isAgeWord(word)) {
        remove[i] = true;
        var ageBefore = false;
        for (var j = i - 1; j >= 0 && j >= i - 2; j--) {
          if (!_isNumber(spans[j].folded)) break;
          remove[j] = true;
          ageBefore = true;
        }
        // Yaş önde söylendiyse sonraki sayı yaş değildir ("25 yaşındayım 20
        // soru sor").
        if (ageBefore) continue;
        for (var j = i + 1; j < spans.length && j <= i + 2; j++) {
          if (!_isNumber(spans[j].folded)) break;
          remove[j] = true;
        }
        continue;
      }
      // Sınıf: "3. sınıf", "üçüncü sınıfta", "sınıfım".
      if (word.startsWith('sinif')) {
        if (_isSchoolWord(word)) remove[i] = true;
        if (i > 0 &&
            (_isNumber(spans[i - 1].folded) ||
                _ordinals.contains(spans[i - 1].folded))) {
          remove[i] = true;
          remove[i - 1] = true;
        }
        continue;
      }
      // Okul: "okulum", "Atatürk İlkokulu".
      if (_isSchoolWord(word)) {
        remove[i] = true;
        continue;
      }
      if (_schoolSuffixes.any(word.endsWith)) {
        remove[i] = true;
        if (i > 0 && _startsUpper(text, spans[i - 1])) remove[i - 1] = true;
      }
    }

    final removedWords = remove.where((r) => r).length;
    final cleaned = _rebuild(text, spans, remove);
    if (normalizeForSearch(cleaned).isEmpty) {
      return const ScrubBlocked(ScrubBlockReason.empty);
    }
    if (_hardPersonalData(cleaned) || _softPersonalData(cleaned)) {
      return const ScrubBlocked(ScrubBlockReason.personalData);
    }
    return ScrubClean(cleaned, removedWords: removedWords);
  }

  /// [i] konumundaki "adım", "adım adım" ikilemesinin parçası mı. "benim adım
  /// adım …" ve ardından konu olmayan büyük harfli bir sözcük gelen biçim
  /// ("adım adım Mehmet") ad tanıtımı sayılır.
  bool _isStepByStep(String text, List<_Span> spans, int i) {
    bool isStep(int k) =>
        k >= 0 && k < spans.length && spans[k].folded == 'adim';
    bool pairAt(int k) =>
        isStep(k) &&
        isStep(k + 1) &&
        text.substring(spans[k].end, spans[k + 1].start).trim().isEmpty;
    final first = pairAt(i)
        ? i
        : pairAt(i - 1)
        ? i - 1
        : null;
    if (first == null) return false;
    if (first > 0 && spans[first - 1].folded == 'benim') return false;
    final next = first + 2;
    return next >= spans.length ||
        !_startsUpper(text, spans[next]) ||
        _catalogWords.contains(spans[next].folded);
  }

  String? _matchingName(String word) {
    for (final name in _names) {
      if (!word.startsWith(name)) continue;
      final rest = word.substring(name.length);
      if (rest.isEmpty || _suffixes.contains(rest)) return name;
      // İki ek ("Ali'lerin"); ilk ek en az iki harf olmalı, yoksa "alimler"
      // gibi başka sözcükler ad sanılır.
      for (final first in _suffixes) {
        if (first.length >= 2 &&
            rest.startsWith(first) &&
            _suffixes.contains(rest.substring(first.length))) {
          return name;
        }
      }
    }
    return null;
  }

  static bool _startsUpper(String text, _Span span) {
    final first = text.substring(span.start, span.start + 1);
    return first != trLower(first);
  }

  static bool _isNumber(String word) =>
      RegExp(r'^\d{1,3}$').hasMatch(word) || _numberWords.contains(word);

  static String _rebuild(String text, List<_Span> spans, List<bool> remove) {
    final out = StringBuffer();
    var cursor = 0;
    for (var i = 0; i < spans.length; i++) {
      if (!remove[i]) continue;
      out
        ..write(text.substring(cursor, spans[i].start))
        ..write(' ');
      cursor = spans[i].end;
    }
    out.write(text.substring(cursor));
    return out
        .toString()
        .replaceAllMapped(RegExp(r'\s+([,.;:!?])'), (m) => m[1]!)
        .replaceAllMapped(RegExp(r'([,.;:])(?:\s*[,.;:])+'), (m) => m[1]!)
        .replaceAll(RegExp(r'^[\s,.;:!?]+'), '')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  // ---------------------------------------------------------------------
  // Sunucu korumasıyla (server_pii_guard.dart) aynı kalıplar.

  static final RegExp _email = RegExp(
    r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)+',
  );
  static final RegExp _handle = RegExp(r'(^|\s)@[A-Za-z0-9_.]{2,}');
  static final RegExp _link = RegExp(
    r'(https?://|www\.)|\b[a-z0-9\-]+\.(com|net|org|tr|io)\b',
    caseSensitive: false,
  );
  static final RegExp _iban = RegExp(
    r'\bTR\s?\d{2}(?:\s?[0-9]){16,}',
    caseSensitive: false,
  );
  static final RegExp _digitRun = RegExp(r'\+?\(?\d[\d\s.\-/()]*\d');
  static final RegExp _digits = RegExp(r'\d+');
  static final RegExp _yearRange = RegExp(r'^(\d{4})\s?[-/]\s?(\d{4})$');
  static final RegExp _addressNumber = RegExp(
    r'\b(no|numara|daire|kat)\s*[:.]?\s*\d',
  );
  static final RegExp _ageOfRelative = RegExp(
    r'\b(cocugum|oglum|kizim|kardesim|yegenim|torunum)\b[^.?!]{0,20}\byasinda\b',
  );
  static final RegExp _myName = RegExp(
    r'\b(?:benim\s+)?(adim|ismim)\s+([a-z]+)',
  );
  static final RegExp _sentenceBreak = RegExp('[.!?…\n\r]');
  static final RegExp _grade = RegExp(r'\b\d{1,2}\s*\.?\s*sinif');

  /// Silinemeyen kişisel bilgi: varsa çağrı yapılmaz. İstemci, sunucudan
  /// daha sıkıdır: telefon için 7 hane yeter.
  static bool _hardPersonalData(String text) {
    if (_email.hasMatch(text) ||
        _iban.hasMatch(text) ||
        _handle.hasMatch(text) ||
        _link.hasMatch(text)) {
      return true;
    }
    for (final match in _digitRun.allMatches(text)) {
      final run = match.group(0)!;
      if (_isYearRange(run)) continue;
      final groups = _digits.allMatches(run).map((m) => m.group(0)!).toList();
      final digits = groups.join().length;
      if (digits == 11 && groups.length == 1) return true;
      if (digits >= 7 && groups.any((g) => g.length >= 3)) return true;
    }
    final words = _foldedWords(text);
    return words.any(_addressTokens.contains) ||
        _addressNumber.hasMatch(normalizeForSearch(text));
  }

  /// [run] yalnız bir yıl aralığı mı ("1877-1960", "2025/2026"): tire ya da
  /// eğik çizgiyle ayrılmış, artan, 1000–2100 arası iki sayı. Başka rakam
  /// grubu eklenen dizi ("0212 1990-1995") ve boşlukla ayrılmış iki sayı
  /// aralık sayılmaz.
  static bool _isYearRange(String run) {
    final match = _yearRange.firstMatch(run);
    if (match == null) return false;
    final from = int.parse(match[1]!);
    final to = int.parse(match[2]!);
    return from >= 1000 && from < to && to <= 2100;
  }

  /// Silinmesi gereken ama kalmış kişisel bilgi (sunucu bunu reddeder).
  static bool _softPersonalData(String text) {
    final folded = normalizeForSearch(text);
    final words = _foldedWords(text);
    if (words.any(_isAgeWord) || _ageOfRelative.hasMatch(folded)) {
      return true;
    }
    for (final match in _myName.allMatches(folded)) {
      if (!_nameStop.contains(match.group(2))) return true;
    }
    if (TeacherName.appearsIn(text)) return true;
    return _grade.hasMatch(folded) ||
        words.any(_isSchoolWord) ||
        words.any((w) => _schoolSuffixes.any(w.endsWith));
  }

  static const Set<String> _addressTokens = {
    'mahallesi',
    'mah',
    'sokak',
    'sokagi',
    'sk',
    'caddesi',
    'cadde',
    'cad',
    'cd',
    'bulvari',
    'apartmani',
    'apt',
    'adresim',
    'adresimiz',
  };

  static const Set<String> _nameIntro = {'adim', 'ismim'};
  static const Set<String> _nameStop = {'adim', 'olarak', 'ne', 'nedir'};

  static const Set<String> _ageTokens = {
    'yasindayim',
    'yasimdayim',
    'yasim',
    'yasimda',
    'yasindayiz',
    'yasinda',
    'yasindaki',
  };

  /// Bitişik yazılmış yaş ("25yaşındayım"; sunucu korumasıyla aynı).
  static final RegExp _gluedAge = RegExp(
    r'^\d{1,3}(?:yasindayim|yasimdayim|yasim|yasimda|yasindayiz)$',
  );

  static bool _isAgeWord(String word) =>
      _ageTokens.contains(word) || _gluedAge.hasMatch(word);

  static const Set<String> _schoolTokens = {
    'sinifim',
    'siniftayim',
    'sinifimda',
    'sinifimiz',
    'okulum',
    'okulumda',
    'okulumuz',
    'okulumuzda',
    'ogrencisiyim',
    'ogrenciyim',
    'ogrencisiyiz',
    'ogrenciyiz',
  };

  /// Okul/sınıf sözcüğü: sabit liste ve birinci şahıs ek çeşitlemeleri
  /// ("okulumdaki", "ilkokuldayım"; [isFirstPersonSchoolWord]).
  static bool _isSchoolWord(String word) =>
      _schoolTokens.contains(word) || isFirstPersonSchoolWord(word);

  static const List<String> _schoolSuffixes = [
    'ilkokulu',
    'ortaokulu',
    'lisesi',
    'koleji',
    'universitesi',
    'anaokulu',
  ];

  static const Set<String> _numberWords = {
    'bir',
    'iki',
    'uc',
    'dort',
    'bes',
    'alti',
    'yedi',
    'sekiz',
    'dokuz',
    'on',
    'yirmi',
    'otuz',
    'kirk',
    'elli',
    'altmis',
    'yetmis',
    'seksen',
    'doksan',
  };

  static const Set<String> _ordinals = {
    'birinci',
    'ikinci',
    'ucuncu',
    'dorduncu',
    'besinci',
    'altinci',
    'yedinci',
    'sekizinci',
    'dokuzuncu',
    'onuncu',
    'onbirinci',
    'onikinci',
  };

  /// Katlanmış ad ekleri ("Ali'nin" → "alinin", "Ayşe'ye" → "ayseye").
  static const Set<String> _suffixes = {
    'a',
    'e',
    'i',
    'u',
    'ya',
    'ye',
    'yi',
    'yu',
    'da',
    'de',
    'ta',
    'te',
    'dan',
    'den',
    'tan',
    'ten',
    'nin',
    'nun',
    'in',
    'un',
    'na',
    'ne',
    'ni',
    'nu',
    'nda',
    'nde',
    'ndan',
    'nden',
    'la',
    'le',
    'yla',
    'yle',
    'lar',
    'ler',
    'cik',
    'cuk',
    'cim',
    'cum',
    'cigim',
    'cugum',
    'ki',
    'ca',
    'ce',
  };
}

final class _Span {
  _Span(this.start, this.end, this.folded);

  final int start;
  final int end;
  final String folded;
}

/// Dal 1 normalleştirmesiyle (`normalizeForSearch`) katlanmış sözcükler.
List<String> _foldedWords(String input) {
  final folded = normalizeForSearch(input);
  return folded.isEmpty ? const [] : folded.split(' ');
}
