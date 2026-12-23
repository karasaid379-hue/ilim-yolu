/// "Neden?" sade açıklamasının otomatik denetimi (B5 görev 46).
///
/// Model (ya da editör) onaylı açıklamayı Fidan/Filiz için sadeleştirir.
/// Sade metin **yeni bilgi eklememelidir**. Bu denetim kalıp tabanlıdır ve
/// yalnız editöre yardım eder: **otomatik denetim güvence değildir**; onay
/// her zaman editörün metni kaynağıyla karşılaştırmasıyla verilir.
///
/// Denetimler (izinli metin: onaylı açıklama, soru metni ve doğru şık):
/// - `uzunluk`: boş ya da 240 karakteri aşan sade metin (hata).
/// - `yeni-sayi`: izinli metinde rakamla ya da yazıyla geçmeyen sayı
///   (hata). Yazıyla sayılar ekli biçimleriyle ("kırkta", "beşinde",
///   "yedisi", "üçünü") ve birleşik olarak ("on iki" = 12) okunur. "bir"
///   tek başına belirsiz tanımlık olabildiği için sayılmaz; birleşikte
///   ("on bir") sayılır.
/// - `yeni-ozel-ad`: cümle içinde büyük harfle başlayan ve izinli metinde
///   geçmeyen sözcük (hata); cümle başında ve kesme işaretsizse uyarı.
/// - `hukum-terimi`: izinli metinde olmayan hüküm terimi (farz, vacip,
///   sünnet, haram, mekruh, helal, caiz, bozar …; ünsüz yumuşamalı
///   biçimler aynı terim sayılır) (hata).
/// - `hukum-terimi-dustu`: onaylı açıklamada olup sade metinde düşen hüküm
///   terimi (hata: yumuşatma yasağı; terim gündelik karşılıkla
///   değiştirilemez).
/// - `hukum-karsiligi`: "şart" ve gündelik karşılıklar (yasak, zorunlu,
///   mecbur, geçersiz) eklenir ya da düşerse (uyarı).
/// - İstisnalar: "Mescid-i Haram" (ad), "Batılı" (Batı'ya ait), "farz
///   edelim" (varsayalım) hüküm terimi sayılmaz.
/// - `korunan-bolum-eksik` / `korunan-bolum-degisti`: onaylı açıklamadaki
///   tırnak içi bölümler ve Arapça harfli bölümler sade metinde **birebir**
///   bulunmalıdır; tırnak içi yeni ya da değişmiş bölüm hatadır.
library;

import 'package:characters/characters.dart';
import 'package:ilim_core/ilim_core.dart' show normalizeForSearch, trLower;

/// Sade açıklamanın en çok karakter sayısı (`soru.schema.json`).
const int kSadeMaxChars = 240;

/// Rapor ve araçta gösterilen sabit uyarı.
const String kAutomaticCheckDisclaimer =
    'Otomatik denetim güvence değildir: kalıp tabanlıdır, her yeni bilgiyi '
    'yakalamaz. Editör sade metni onaylı açıklama ve kaynağıyla tek tek '
    'karşılaştırarak onaylar.';

/// Bulgu önemi.
enum FindingSeverity {
  /// Onayı engeller.
  error,

  /// Editörün dikkatine; onayı engellemez.
  warning,
}

/// Tek bir bulgu.
final class SadeFinding {
  /// Bir bulgu oluşturur.
  const SadeFinding(this.code, this.severity, this.detail);

  /// Kısa kod (`yeni-sayi` …).
  final String code;

  /// Önem.
  final FindingSeverity severity;

  /// Editöre gösterilen ayrıntı (ilgili sözcük ya da bölüm).
  final String detail;

  @override
  bool operator ==(Object other) =>
      other is SadeFinding &&
      other.code == code &&
      other.severity == severity &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(code, severity, detail);

  @override
  String toString() => '${severity.name}:$code($detail)';
}

/// Denetim sonucu.
final class SadeCheckReport {
  /// Bir sonuç oluşturur.
  SadeCheckReport(List<SadeFinding> findings)
    : findings = List.unmodifiable(findings);

  /// Bulgular.
  final List<SadeFinding> findings;

  /// Onayı engelleyen bulgu var mı.
  bool get hasErrors =>
      findings.any((f) => f.severity == FindingSeverity.error);

  /// Hatalar.
  List<SadeFinding> get errors =>
      findings.where((f) => f.severity == FindingSeverity.error).toList();

  /// Uyarılar.
  List<SadeFinding> get warnings =>
      findings.where((f) => f.severity == FindingSeverity.warning).toList();
}

/// Hüküm terimlerinin katlanmış kökleri → terim (sözcük bu kökle
/// başlarsa terimdir). Ünsüz yumuşamalı ve yazım çeşitlemeli biçimler aynı
/// terime bağlanır ("sevab" → "sevap", "bozulur" → "bozar").
const Map<String, String> kRulingStems = {
  'farz': 'farz',
  'vacip': 'vacip',
  'vacib': 'vacip',
  'sunnet': 'sunnet',
  'mustehap': 'mustehap',
  'mustehab': 'mustehap',
  'mustahap': 'mustehap',
  'mustahab': 'mustehap',
  'mendup': 'mendup',
  'mendub': 'mendup',
  'mubah': 'mubah',
  'nafile': 'nafile',
  'haram': 'haram',
  'mekruh': 'mekruh',
  'kerahet': 'kerahet',
  'kerahat': 'kerahet',
  'tahrimen': 'tahrimen',
  'tenzihen': 'tenzihen',
  'helal': 'helal',
  'caiz': 'caiz',
  'bozar': 'bozar',
  'bozul': 'bozar',
  'bozmaz': 'bozar',
  'bozma': 'bozar',
  'bozan': 'bozar',
  'bozuyor': 'bozar',
  'bozacak': 'bozar',
  'mufsit': 'mufsit',
  'mufsid': 'mufsit',
  'fasit': 'fasit',
  'fasid': 'fasit',
  'batil': 'batil',
  'gunah': 'gunah',
  'sevap': 'sevap',
  'sevab': 'sevap',
  'rukun': 'rukun',
  'rukn': 'rukun',
  'kefaret': 'kefaret',
  'fidye': 'fidye',
};

/// "Şart" ve hüküm teriminin gündelik karşılıkları: eklenir ya da düşerse
/// yalnız uyarı (gündelik dilde de geçer).
const Map<String, String> kRulingEverydayStems = {
  'sart': 'sart',
  'yasak': 'yasak',
  'zorunlu': 'zorunlu',
  'mecbur': 'mecbur',
  'gecersiz': 'gecersiz',
};

/// Yazıyla sayılar (Türkçe küçük harf, katlanmamış: "ön" ≠ "on"). "bir"
/// belirsiz tanımlık olabildiği için listede yoktur.
const Map<String, int> _numberWords = {
  'iki': 2,
  'üç': 3,
  'dört': 4,
  'beş': 5,
  'altı': 6,
  'yedi': 7,
  'sekiz': 8,
  'dokuz': 9,
  'on': 10,
  'yirmi': 20,
  'otuz': 30,
  'kırk': 40,
  'elli': 50,
  'altmış': 60,
  'yetmiş': 70,
  'seksen': 80,
  'doksan': 90,
  'yüz': 100,
  'bin': 1000,
  'birinci': 1,
  'ikinci': 2,
  'üçüncü': 3,
  'dördüncü': 4,
  'beşinci': 5,
  'altıncı': 6,
  'yedinci': 7,
  'sekizinci': 8,
  'dokuzuncu': 9,
  'onuncu': 10,
};

/// Başka anlamı da olan sayı sözcükleri ("yüz" yüz/100, "altı" altı/alt,
/// "bin" bin/binmek): yeni geçerse yalnız uyarı.
const Set<String> _ambiguousNumberWords = {'yüz', 'altı', 'bin'};

/// Ekli biçimde okunmayan sayı sözcükleri: "on" + ek zamirle karışır (ona,
/// onu, onda), "bin" + ek başka sözcüklerle (bina, binmek).
const Set<String> _noSuffixNumberWords = {'on', 'bin'};

/// Sayı kökü + ek gibi görünen ama sayı olmayan yaygın biçimler (yönetici
/// kararı 2026-12-19): "alt" (altında, altına), "yüz" organ/yön anlamı
/// (yüzü, yüzünden). Yalın "altı" ve "yüz" sayı olarak kalır ("altı rekât",
/// "yüz yıl"). "bire bir", "birlikte", "biri" zaten sayı okunmaz ("bir"
/// yalnız birleşikte sayılır); testler bunu da sabitler.
const Set<String> _notNumberForms = {
  'altında',
  'altındaki',
  'altındakiler',
  'altından',
  'altına',
  'yüzü',
  'yüzünden',
  'yüzünü',
  'yüzüne',
  'yüzünde',
};

/// Ünsüz yumuşaması: "dört" → "dördü".
const Map<String, String> _softenedNumberStems = {'dörd': 'dört'};

/// Sayı sözcüğünden sonra gelebilen ekler (hâl, iyelik ve birleşimleri).
/// Uyum denetlenmez; amaç "kırkta", "beşinde", "yedisi", "üçünü" gibi
/// biçimleri okumaktır.
final RegExp _numberSuffix = RegExp(
  r'^(?:[yns]?[ıiuü]n?(?:[dt][ae]n?|n[ae]|n[ıiuü]|[ae])?'
  r'|[yn]?[ae]|[dt][ae]n?|n[dt][ae]n?)$',
);

final RegExp _word = RegExp(
  r"[\p{L}\p{M}\p{N}]+(?:['’][\p{L}\p{M}]+)*",
  unicode: true,
);
final RegExp _digits = RegExp(r'\d+(?:[.,]\d+)?');
final RegExp _arabic = RegExp(
  r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]'
  r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿\s]*',
);

/// Tırnak içi bölümler: "…", “…”, «…», ‘…’ (tek kesme işareti ek ayırdığı
/// için tek tırnak yalnız kıvrık biçimde sayılır).
final List<RegExp> _quotes = [
  RegExp(r'"([^"]+)"'),
  RegExp('“([^”]+)”'),
  RegExp('«([^»]+)»'),
  RegExp('‘([^’]+)’'),
];

/// Onaylı açıklamadaki korunan bölümler (tırnak içi ve Arapça harfli).
List<String> protectedSections(String text) => [
  for (final quote in _quotes)
    for (final m in quote.allMatches(text)) m.group(1)!.trim(),
  for (final m in _arabic.allMatches(text)) m.group(0)!.trim(),
]..removeWhere((s) => s.isEmpty);

/// [sade] metnini [original] onaylı açıklamaya göre denetler.
/// [context] izinli ek metindir (soru ve doğru şık).
SadeCheckReport checkSade({
  required String original,
  required String sade,
  List<String> context = const [],
}) {
  final findings = <SadeFinding>{};
  void add(String code, FindingSeverity severity, String detail) =>
      findings.add(SadeFinding(code, severity, detail));

  // Uzunluk.
  final length = sade.characters.length;
  if (sade.trim().isEmpty) {
    add('uzunluk', FindingSeverity.error, 'boş');
  } else if (length > kSadeMaxChars) {
    add('uzunluk', FindingSeverity.error, '$length > $kSadeMaxChars');
  }

  final allowedText = [original, ...context].join('\n');
  final allowedWords = _foldedWords(allowedText);
  final allowedNumbers = _numbers(allowedText);

  // Sayılar.
  for (final m in _digits.allMatches(sade)) {
    final value = _parseNumber(m.group(0)!);
    if (!allowedNumbers.contains(value)) {
      add('yeni-sayi', FindingSeverity.error, m.group(0)!);
    }
  }
  for (final n in _wordNumbers(sade)) {
    if (!allowedNumbers.contains(n.value.toDouble())) {
      add(
        'yeni-sayi',
        n.ambiguous ? FindingSeverity.warning : FindingSeverity.error,
        n.text,
      );
    }
  }

  // Özel adlar.
  for (final w in _words(sade)) {
    if (!_isCapitalized(w.text)) continue;
    final base = _fold(w.base);
    if (base.isEmpty || _numberWordValue(trLower(w.base)) != null) continue;
    final known = allowedWords.any(
      (a) =>
          a == base ||
          a.startsWith(base) ||
          base.startsWith(a) && a.length >= 4,
    );
    if (known) continue;
    final severity = w.sentenceStart && !w.hasApostrophe
        ? FindingSeverity.warning
        : FindingSeverity.error;
    add('yeni-ozel-ad', severity, w.text);
  }

  // Hüküm terimleri.
  final allowedTerms = _rulingTerms(allowedText, kRulingStems);
  final sadeTerms = _rulingTerms(sade, kRulingStems);
  for (final term in sadeTerms.difference(allowedTerms)) {
    add('hukum-terimi', FindingSeverity.error, term);
  }
  // Yumuşatma yasağı: onaylı açıklamadaki terim sade metinde kalmalı.
  for (final term in _rulingTerms(
    original,
    kRulingStems,
  ).difference(sadeTerms)) {
    add('hukum-terimi-dustu', FindingSeverity.error, term);
  }
  final allowedEveryday = _rulingTerms(allowedText, kRulingEverydayStems);
  final sadeEveryday = _rulingTerms(sade, kRulingEverydayStems);
  for (final term in sadeEveryday.difference(allowedEveryday)) {
    add('hukum-karsiligi', FindingSeverity.warning, term);
  }
  for (final term in _rulingTerms(
    original,
    kRulingEverydayStems,
  ).difference(sadeEveryday)) {
    add('hukum-karsiligi-dustu', FindingSeverity.warning, term);
  }

  // Korunan bölümler.
  final protected = protectedSections(original);
  for (final section in protected) {
    if (!sade.contains(section)) {
      add('korunan-bolum-eksik', FindingSeverity.error, section);
    }
  }
  for (final section in protectedSections(sade)) {
    if (!protected.contains(section)) {
      add('korunan-bolum-degisti', FindingSeverity.error, section);
    }
  }

  return SadeCheckReport(findings.toList());
}

final class _Word {
  const _Word(this.text, this.base, this.sentenceStart, this.hasApostrophe);
  final String text;
  final String base;
  final bool sentenceStart;
  final bool hasApostrophe;
}

Iterable<_Word> _words(String text) sync* {
  for (final m in _word.allMatches(text)) {
    final token = m.group(0)!;
    final before = text.substring(0, m.start).trimRight();
    final sentenceStart =
        before.isEmpty ||
        before.endsWith('.') ||
        before.endsWith('!') ||
        before.endsWith('?') ||
        before.endsWith(':') ||
        before.endsWith('"') ||
        before.endsWith('“') ||
        before.endsWith('«');
    final apostrophe = token.indexOf(RegExp("['’]"));
    yield _Word(
      token,
      apostrophe < 0 ? token : token.substring(0, apostrophe),
      sentenceStart,
      apostrophe >= 0,
    );
  }
}

String _fold(String text) => normalizeForSearch(text).replaceAll(' ', '');

Set<String> _foldedWords(String text) => {
  for (final w in _words(text)) ...[_fold(w.base), _fold(w.text)],
}..remove('');

bool _isCapitalized(String word) {
  final first = word.characters.first;
  return RegExp(r'\p{Lu}', unicode: true).hasMatch(first) &&
      trLower(first) != first;
}

double _parseNumber(String raw) =>
    double.tryParse(raw.replaceAll(',', '.')) ?? double.nan;

Set<double> _numbers(String text) => {
  for (final m in _digits.allMatches(text)) _parseNumber(m.group(0)!),
  for (final n in _wordNumbers(text)) n.value.toDouble(),
};

/// Tek bir sözcüğün sayı değeri: yalın ya da ekli biçim. "bir" yalnız
/// birleşikte sayılır, burada `null` döner.
({int value, bool suffixed, String stem})? _numberWordValue(String lower) {
  if (_notNumberForms.contains(lower)) return null;
  final bare = _numberWords[lower];
  if (bare != null) return (value: bare, suffixed: false, stem: lower);
  // En uzun sayı kökünden başlayarak ek ara.
  for (var cut = lower.length - 1; cut >= 2; cut--) {
    final head = lower.substring(0, cut);
    final stem = _softenedNumberStems[head] ?? head;
    final value = _numberWords[stem];
    if (value == null || _noSuffixNumberWords.contains(stem)) continue;
    // Sıra sayıları yalnız yalın biçimde (ekleri ayrıca ele alınmaz).
    if (stem.endsWith('nci') ||
        stem.endsWith('ncı') ||
        stem.endsWith('ncu') ||
        stem.endsWith('ncü')) {
      continue;
    }
    if (_numberSuffix.hasMatch(lower.substring(cut))) {
      return (value: value, suffixed: true, stem: stem);
    }
  }
  return null;
}

/// Metindeki yazıyla sayılar; ardışık sayı sözcükleri birleşik okunur ("on
/// iki" = 12, "iki yüz" = 200, "bin dokuz yüz" = 1900). Ekli sözcük
/// birleşiği bitirir.
List<({String text, int value, bool ambiguous})> _wordNumbers(String text) {
  final result = <({String text, int value, bool ambiguous})>[];
  final words = _words(text).toList();
  var i = 0;
  while (i < words.length) {
    final parts = <({String text, int value, bool ambiguous})>[];
    var j = i;
    while (j < words.length) {
      final lower = trLower(words[j].base);
      // "bir" birleşiğin içinde ya da sonunda sayılır ("on bir").
      if (lower == 'bir' && parts.isNotEmpty) {
        parts.add((text: words[j].text, value: 1, ambiguous: false));
        j++;
        continue;
      }
      final parsed = _numberWordValue(lower);
      if (parsed == null) break;
      if (parts.isNotEmpty &&
          !_continuesNumber(parts.last.value, parsed.value)) {
        break;
      }
      final ambiguous = _ambiguousNumberWords.contains(parsed.stem);
      parts.add((
        text: words[j].text,
        value: parsed.value,
        ambiguous: ambiguous,
      ));
      j++;
      if (parsed.suffixed || words[j - 1].hasApostrophe) break;
    }
    if (parts.isEmpty) {
      i++;
      continue;
    }
    var total = 0;
    var current = 0;
    for (final part in parts) {
      if (part.value == 1000) {
        total += (current == 0 ? 1 : current) * 1000;
        current = 0;
      } else if (part.value == 100) {
        current = (current == 0 ? 1 : current) * 100;
      } else {
        current += part.value;
      }
    }
    result.add((
      text: parts.map((p) => p.text).join(' '),
      value: total + current,
      // Bütün parçalar çok anlamlıysa ("yüz yüze") yalnız uyarı.
      ambiguous: parts.every((p) => p.ambiguous),
    ));
    i = j;
  }
  return result;
}

/// [next] sözcüğü [previous] ile birleşik bir sayı sürdürür mü: çarpan
/// (yüz, bin), onlukten sonra birlik ("on iki") ya da yüz/binden sonra
/// küçük değer ("yüz on"). "iki üç" (iki-üç gün) birleşik sayılmaz.
bool _continuesNumber(int previous, int next) {
  if (next == 100 || next == 1000) return next > previous || previous < 10;
  if (previous >= 10 && previous < 100 && previous % 10 == 0) return next < 10;
  if (previous % 100 == 0 && previous >= 100) return next < previous;
  return false;
}

/// Hüküm terimi sayılmayan kalıplar (katlanmış sözcük dizileri).
bool _isRulingException(List<String> folded, int index, String term) {
  final word = folded[index];
  final previous = index > 0 ? folded[index - 1] : '';
  final beforePrevious = index > 1 ? folded[index - 2] : '';
  final next = index + 1 < folded.length ? folded[index + 1] : '';
  return switch (term) {
    // "Mescid-i Haram", "Mescidi Haram": yer adı.
    'haram' =>
      previous == 'mescidi' ||
          previous == 'mescid' ||
          previous == 'mescit' ||
          (previous == 'i' &&
              (beforePrevious == 'mescid' || beforePrevious == 'mescit')),
    // "Batılı", "Batılılar": Batı'ya ait.
    'batil' => word.startsWith('batili'),
    // "farz edelim", "farz edersek", "farz edin": varsayalım.
    'farz' =>
      word == 'farz' &&
          (next.startsWith('edelim') ||
              next.startsWith('edersek') ||
              next == 'edin' ||
              next == 'ediniz'),
    _ => false,
  };
}

Set<String> _rulingTerms(String text, Map<String, String> stems) {
  final folded = [for (final w in _words(text)) _fold(w.text)];
  final terms = <String>{};
  for (var i = 0; i < folded.length; i++) {
    for (final MapEntry(key: stem, value: term) in stems.entries) {
      if (!folded[i].startsWith(stem)) continue;
      if (_isRulingException(folded, i, term)) continue;
      terms.add(term);
    }
  }
  return terms;
}
