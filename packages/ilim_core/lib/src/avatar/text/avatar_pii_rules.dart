/// Avatar kendini tanıtma metni için kişisel bilgi (PII) kuralları (B6-A4;
/// plan §4.2).
///
/// Sunucu ve istemci aynı kuralları çağırır; kural kümesi `ilim_core`'dadır.
/// Riskli bilgi bulunursa metin **kısmen ayıklanıp gönderilmez**; kullanıcıdan
/// düzeltmesi istenir. Sonuç yalnız kategori kümesidir: eşleşen parça
/// döndürülmez, hiçbir şey saklanmaz ya da loglanmaz.
///
/// İki sınıf vardır:
/// - **Kalıp kurallarıyla görece kolay yakalananlar:** telefon (boşluklu,
///   tireli, +90 ya da 0 ile başlayan, harfle ya da sıfır genişlikli
///   karakterle bölünmüş), e-posta, URL, @kullanıcı adı ve sosyal medya adı,
///   doğum tarihi, adres kalıpları, birinci şahısla söylenen her yaş ifadesi.
/// - **Tespiti zor olanlar** (ad/soyad, arkadaş ya da aile adı, okul ya da
///   işyerinin özel adı, dolaylı konum) için sezgisel kurallar: (a) cümle
///   başında olmayan, büyük harfle başlayan ve izin sözlüğünde olmayan sözcük;
///   (b) kesme işaretiyle ek almış özel ad; (c) ilişki sözcüğünden sonra
///   gelen ad; (d) kurum sözcüğünden önce gelen ad; (e) cümle başı ad denetimi
///   ([SentenceInitialNameCheck]).
///
/// **Kalıp ve sözlük tabanlıdır; bir model kullanılmaz; kaçırma olabilir.**
/// Belgelerde %100 başarı iddia edilmez.
library;

import '../../text/turkish_text.dart';
import 'avatar_child_signal.dart';
import 'avatar_lexicons.dart';
import 'avatar_sensitive.dart' show isReligionWord;
import 'avatar_text.dart';
import 'circumstance_rules.dart';
import 'place_rules.dart';
import 'sentence_initial_name_check.dart';

export 'teacher_name.dart';

/// Kişisel bilgi kategorisi.
enum AvatarPiiCategory {
  /// Telefon ya da uzun sayı dizisi.
  phone,

  /// E-posta adresi.
  email,

  /// Bağlantı (URL ya da alan adı).
  url,

  /// @kullanıcı adı ya da sosyal medya hesabı.
  handle,

  /// Doğum tarihi ya da doğum günü.
  birthDate,

  /// Birinci şahısla söylenen yaş.
  age,

  /// Adres kalıbı.
  address,

  /// Konum (il, memleket, ikamet).
  location,

  /// Kişi adı ya da soyadı.
  personName,

  /// İlişki sözcüğünü izleyen ad (arkadaşım Ahmet).
  relationName,

  /// Kurum adı (okul, hastane, şirket ...).
  institutionName,

  /// Sağlık bilgisi.
  health,

  /// Özel hayat: medeni durum, cinsel yönelim, siyasi görüş, sabıka ...
  privateLife,
}

/// Avatar metni kişisel bilgi kuralları.
abstract final class AvatarPiiRules {
  /// [text] içinde bulunan kişisel bilgi kategorileri.
  static Set<AvatarPiiCategory> findCategories(String text) {
    final normalized = normalizeAvatarText(text);
    final tokens = tokenizeAvatarText(normalized);
    final words = [for (final t in tokens) t.folded];
    final found = <AvatarPiiCategory>{};

    if (_hasPhone(normalized, words)) found.add(AvatarPiiCategory.phone);
    if (_email.hasMatch(normalized) ||
        _obfuscatedEmail.hasMatch(normalized) ||
        words.any(_mailProviders.contains)) {
      found.add(AvatarPiiCategory.email);
    }
    if (_url.hasMatch(normalized) || _spelledUrl.hasMatch(normalized)) {
      found.add(AvatarPiiCategory.url);
    }
    if (_handle.hasMatch(normalized) ||
        _socialAccount.hasMatch(normalized) ||
        _hasHandleWords(words)) {
      found.add(AvatarPiiCategory.handle);
    }
    if (_hasBirthDate(normalized, words)) {
      found.add(AvatarPiiCategory.birthDate);
    }
    if (hasFirstPersonAge(normalized)) found.add(AvatarPiiCategory.age);
    if (_hasAddress(normalized, tokens) || hasNamedResidence(tokens)) {
      found.add(AvatarPiiCategory.address);
    }
    if (words.any(_isLocationWord) || hasPlaceStatement(tokens)) {
      found.add(AvatarPiiCategory.location);
    }
    if (words.any(_isHealthWord) || _hasHealthPhrase(words)) {
      found.add(AvatarPiiCategory.health);
    }
    if (words.any(_isPrivateLifeWord) ||
        _hasPrivateLifePhrase(words) ||
        hasPersonalCircumstance(tokens)) {
      found.add(AvatarPiiCategory.privateLife);
    }
    _scanNames(normalized, tokens, found);
    return found;
  }

  /// Kişisel bilgi var mı.
  static bool containsPii(String text) => findCategories(text).isNotEmpty;

  // -------------------------------------------------------------------------
  // Telefon ve uzun sayılar

  static final RegExp _digitRun = RegExp(r'\+?\(?\d[\d\s.\-/()]*\d');
  static final RegExp _digit = RegExp(r'\d');

  static const Set<String> _numberWords = {
    'sifir',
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
    'yuz',
  };

  static bool _hasPhone(String normalized, List<String> words) {
    // Harfle ya da noktalamayla bölünmüş yazımlar dahil, metindeki toplam
    // rakam sayısı: telefon, kimlik numarası ve IBAN gibi uzun diziler.
    if (_digit.allMatches(normalized).length >= 10) return true;
    for (final match in _digitRun.allMatches(normalized)) {
      if (_digit.allMatches(match.group(0)!).length >= 7) return true;
    }
    // "sıfır beş yüz ..." gibi sözcükle yazılmış sayı dizisi.
    var run = 0;
    for (final word in words) {
      if (_numberWords.contains(word)) {
        run++;
        if (run >= 6) return true;
      } else {
        run = 0;
      }
    }
    return false;
  }

  // -------------------------------------------------------------------------
  // E-posta, bağlantı, kullanıcı adı

  static final RegExp _email = RegExp(
    r'[A-Za-z0-9._%+\-]+\s*@\s*[A-Za-z0-9\-]+(\s*\.\s*[A-Za-z0-9\-]+)+',
  );

  static final RegExp _obfuscatedEmail = RegExp(
    r'[a-z0-9._\-]+\s*[\[(]?\s*(?:at|et)\s*[\])]?\s*[a-z0-9\-]+'
    r'\s*[\[(]?\s*(?:nokta|dot|\.)\s*[\])]?\s*(?:com|net|org|tr|edu)\b',
    caseSensitive: false,
  );

  static const Set<String> _mailProviders = {
    'gmail',
    'hotmail',
    'outlook',
    'yahoo',
    'icloud',
    'yandex',
    'protonmail',
  };

  static final RegExp _url = RegExp(
    r'(?:https?://|www\.)|\b[a-z0-9\-]+\.'
    r'(?:com|net|org|tr|io|co|me|info|app|dev|xyz|edu|gov|ly|gl|be|ws)\b',
    caseSensitive: false,
  );

  static final RegExp _spelledUrl = RegExp(
    r'\b(?:nokta|dot)\s*(?:com|net|org|tr|io)\b',
    caseSensitive: false,
  );

  static final RegExp _handle = RegExp(
    r'(^|[^\p{L}\p{N}_])@[A-Za-z0-9_.]{2,}',
    unicode: true,
  );

  /// "instagram ali_k35", "telegram: ali.k" gibi sosyal medya adı + hesap.
  static final RegExp _socialAccount = RegExp(
    r'\b(?:instagram|insta|ig|twitter|tiktok|snapchat|snap|facebook|fb|'
    r'youtube|telegram|whatsapp|discord|linkedin|pinterest|twitch|steam)'
    r'\b[^.!?\n]{0,25}?(?:[a-z0-9]+[_.][a-z0-9_.]+|[a-z]+\d+|\d+[a-z]+)',
    caseSensitive: false,
  );

  static const Set<String> _handleWords = {
    'kullaniciadim',
    'kullanicim',
    'nickim',
    'nick',
    'username',
    'hesabim',
    'profilim',
    'takipci',
  };

  static bool _hasHandleWords(List<String> words) {
    for (var i = 0; i < words.length; i++) {
      if (_handleWords.contains(words[i])) return true;
      if (words[i] == 'kullanici' && i + 1 < words.length) {
        if (words[i + 1] == 'adim' || words[i + 1] == 'adi') return true;
      }
      if (words[i] == 'takip' && i + 1 < words.length) {
        if (words[i + 1] == 'et' || words[i + 1] == 'edin') return true;
      }
    }
    return false;
  }

  // -------------------------------------------------------------------------
  // Doğum tarihi

  static final RegExp _numericDate = RegExp(
    r'\b\d{1,2}\s*[./\-]\s*\d{1,2}\s*[./\-]\s*(?:\d{4}|\d{2})\b',
  );

  static const String _months =
      'ocak|subat|mart|nisan|mayis|haziran|temmuz|agustos|eylul|ekim|kasim|'
      'aralik';

  static final RegExp _dayMonth = RegExp(
    '(?:^| )\\d{1,2} (?:$_months)[a-z]*(?: \\d{4})?(?: |\$)',
  );

  static final RegExp _monthYear = RegExp(
    '(?:^| )(?:$_months)[a-z]* \\d{4}(?: |\$)',
  );

  static const Set<String> _birthWords = {
    'dogumluyum',
    'dogumluyuz',
    'dogdum',
    'dogumgunum',
    'dogumtarihim',
    'dogumyerim',
    'dogumyilim',
  };

  static bool _hasBirthDate(String normalized, List<String> words) {
    if (_numericDate.hasMatch(normalized)) return true;
    final folded = normalizeForSearch(normalized);
    if (_dayMonth.hasMatch(folded) || _monthYear.hasMatch(folded)) return true;
    for (var i = 0; i < words.length; i++) {
      if (_birthWords.contains(words[i])) return true;
      if (words[i] == 'dogum' && i + 1 < words.length) {
        final next = words[i + 1];
        if (next == 'gunum' ||
            next == 'tarihim' ||
            next == 'yerim' ||
            next == 'yilim' ||
            next == 'tarihi') {
          return true;
        }
      }
    }
    return false;
  }

  // -------------------------------------------------------------------------
  // Adres ve konum

  static final RegExp _addressNumber = RegExp(
    r'\b(?:no|numara|daire|kat)\s*[:.]?\s*\d',
  );

  static const Set<String> _alwaysAddress = {
    'adresim',
    'adresimiz',
    'mah',
    'sk',
    'cd',
    'apt',
    'mahallesi',
  };

  static const List<String> _streetRoots = [
    'mahalle',
    'sokak',
    'sokagi',
    'cadde',
    'caddesi',
    'bulvar',
    'bulvari',
  ];

  /// "gül caddesinde", "lades sokağındaki": küçük harfle de, önünde izin
  /// sözlüğünde olmayan sözcük varsa adres.
  static final RegExp _namedStreet = RegExp(
    r'^(?:caddesi|sokagi)(?:nde|nda|nden|ndan)(?:ki)?$',
  );

  static bool _hasAddress(String normalized, List<AvatarToken> tokens) {
    if (_addressNumber.hasMatch(normalizeForSearch(normalized))) return true;
    final allCaps = isAllCapsText(tokens);
    for (var i = 0; i < tokens.length; i++) {
      final word = tokens[i].folded;
      if (_alwaysAddress.contains(word)) return true;
      if (word == 'posta' &&
          i + 1 < tokens.length &&
          tokens[i + 1].folded == 'kodu') {
        return true;
      }
      if (i > 0 &&
          !tokens[i].sentenceInitial &&
          _namedStreet.hasMatch(word) &&
          !isAvatarAllowedWord(tokens[i - 1].folded)) {
        return true;
      }
      // "sokak hayvanları" adres değildir; "Gül Sokak", "Atatürk Caddesi"
      // büyük harfli özel adın ardından gelir (ikisi de büyük harfliyse ya
      // da önceki sözcük izin sözlüğünde değilse).
      if (_streetRoots.any((r) => suffixAfterRoot(word, r) != null) &&
          i > 0 &&
          !tokens[i].sentenceInitial &&
          tokens[i - 1].capitalized &&
          (tokens[i].capitalized && !allCaps ||
              !isAvatarAllowedWord(tokens[i - 1].folded))) {
        return true;
      }
    }
    return false;
  }

  static const List<String> _locationRoots = [
    'memleket',
    'ikametgah',
    'ikamet',
    'semt',
    'mahallem',
    'sokagim',
    'apartmanim',
    'sitemiz',
  ];

  static bool _isLocationWord(String word) =>
      _locationRoots.any((r) => suffixAfterRoot(word, r) != null);

  // -------------------------------------------------------------------------
  // Sağlık ve özel hayat

  static const List<String> _healthRoots = [
    'kanser',
    'diyabet',
    'tansiyon',
    'astim',
    'epilepsi',
    'depresyon',
    'anksiyete',
    'otizm',
    'alzheimer',
    'parkinson',
    'migren',
    'kemoterapi',
    'ameliyat',
    'tedavi',
    'alerji',
    'kronik',
    'obez',
    'bipolar',
    'sizofreni',
    'intihar',
    'travma',
    'protez',
    'engelli',
    'sakat',
  ];

  static const Set<String> _healthExact = {
    'hastayim',
    'hastaydim',
    'hastaligim',
    'hastaligimi',
    'hastaligimiz',
    'rahatsizim',
    'rahatsizligim',
    'rahatsizligimi',
    'sagligim',
    'dehb',
    'adhd',
    'hiv',
    'aids',
    'covid',
    'ptsd',
    'engelim',
    'tekerlekli',
    'gormuyorum',
    'duymuyorum',
  };

  static bool _isHealthWord(String word) {
    if (_healthExact.contains(word)) return true;
    return _healthRoots.any((r) => suffixAfterRoot(word, r) != null);
  }

  /// "şeker hastası", "kalp hastası", "sağlık sorunum".
  static bool _hasHealthPhrase(List<String> words) {
    for (var i = 0; i + 1 < words.length; i++) {
      final next = words[i + 1];
      if (next.startsWith('hastasi') &&
          (words[i] == 'seker' || words[i] == 'kalp')) {
        return true;
      }
      if (words[i] == 'saglik' &&
          (next.startsWith('sorun') || next.startsWith('problem'))) {
        return true;
      }
    }
    return false;
  }

  static const List<String> _privateLifeRoots = [
    'evli',
    'bekar',
    'hamile',
    'escinsel',
    'lezbiyen',
    'biseksuel',
    'heteroseksuel',
    'transseksuel',
    'lgbt',
    'queer',
    'sendika',
    'sabikali',
    'cezaevi',
    'tutuklu',
    'mahkum',
    'suclu',
  ];

  static const Set<String> _privateLifeExact = {
    'bosandim',
    'bosanmisim',
    'bosandik',
    'dulum',
    'nisanliyim',
    'cocugum',
    'cocuklarim',
    'evladim',
    'gay',
    'trans',
    'chp',
    'akp',
    'mhp',
    'hdp',
    'akparti',
    'iyiparti',
    'sabika',
    'hapis',
    'hapse',
    'partiliyim',
    'siyasi',
  };

  static bool _isPrivateLifeWord(String word) {
    // "Evliya" (veli) "evli" + ek gibi görünür.
    if (word.startsWith('evliya')) return false;
    if (_privateLifeExact.contains(word)) return true;
    return _privateLifeRoots.any((r) => suffixAfterRoot(word, r) != null);
  }

  /// "ak parti", "iyi parti", "dem parti".
  static bool _hasPrivateLifePhrase(List<String> words) {
    for (var i = 0; i + 1 < words.length; i++) {
      if (words[i + 1] == 'parti' &&
          (words[i] == 'ak' || words[i] == 'iyi' || words[i] == 'dem')) {
        return true;
      }
    }
    return false;
  }

  // -------------------------------------------------------------------------
  // Ad, soyad, ilişki, kurum

  static const Set<String> _nameIntro = {
    'adim',
    'ismim',
    'soyadim',
    'soyismim',
    'lakabim',
  };

  static const Set<String> _nameStop = {'ne', 'nedir', 'olarak', 'adim', 've'};

  static final RegExp _companySuffix = RegExp(
    r'(^|[^\p{L}])(?:a\.\s?ş(?![\p{L}])|ltd(?![\p{L}])|şti(?![\p{L}])|a\.\s?s(?![\p{L}]))',
    unicode: true,
  );

  /// İlişki sözcüğünden sonra küçük harfle de ad sayılan, sıradan anlamı
  /// nadir olan belirsiz ad ("kızım elif"; "elif harfi" değil). Öteki
  /// belirsiz adlar ("gül", "deniz") küçük harfle yakalanmaz.
  static bool _isLowercaseGivenName(List<AvatarToken> tokens, int i) =>
      tokens[i].base == 'elif' &&
      !(i + 1 < tokens.length && tokens[i + 1].folded.startsWith('harf'));

  static void _scanNames(
    String normalized,
    List<AvatarToken> tokens,
    Set<AvatarPiiCategory> found,
  ) {
    // Tamamı büyük harfli metinde büyük harf ad belirtisi değildir; ad
    // sözlüğü çalışmayı sürdürür.
    final allCaps = isAllCapsText(tokens);
    if (_companySuffix.hasMatch(trLower(normalized))) {
      found.add(AvatarPiiCategory.institutionName);
    }
    for (var i = 0; i < tokens.length; i++) {
      if (tokens[i].sentenceInitial &&
          !isRegionalName(tokens, i) &&
          SentenceInitialNameCheck.blocksAt(tokens, i)) {
        found.add(
          kTurkishProvinces.contains(tokens[i].base)
              ? AvatarPiiCategory.location
              : AvatarPiiCategory.personName,
        );
      }
    }
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];

      // "adım Ali", "ismim Ayşe".
      // "adım adım yürürüm" tanıtım değildir.
      final stepByStep =
          token.folded == 'adim' &&
          (i > 0 && tokens[i - 1].folded == 'adim' ||
              i + 1 < tokens.length && tokens[i + 1].folded == 'adim');
      if (_nameIntro.contains(token.folded) &&
          !stepByStep &&
          i + 1 < tokens.length) {
        final next = tokens[i + 1].folded;
        if (!_nameStop.contains(next) && !tokens[i + 1].sentenceInitial) {
          found.add(AvatarPiiCategory.personName);
        }
      }

      // "Kur'an", "Allah" kişi adı değil din sözcüğüdür (hassas denetim).
      final religion = isReligionWord(token.folded);

      // (b) kesme işaretiyle ek almış özel ad: "Malatya'da", "Ayşe'yi".
      if (token.hasApostrophe &&
          token.capitalized &&
          !religion &&
          (!allCaps ||
              kTurkishProvinces.contains(token.base) ||
              SentenceInitialNameCheck.classify(token.base) !=
                  AvatarWordClass.unknown) &&
          !isAvatarAllowedWord(token.base)) {
        found.add(
          kTurkishProvinces.contains(token.base)
              ? AvatarPiiCategory.location
              : AvatarPiiCategory.personName,
        );
      }

      // (a) cümle başında olmayan, büyük harfle başlayan, izin sözlüğünde
      // olmayan sözcük.
      if (!token.sentenceInitial &&
          token.capitalized &&
          !token.hasApostrophe &&
          !token.isNumber &&
          !religion &&
          !isRegionalName(tokens, i) &&
          (!allCaps ||
              kTurkishProvinces.contains(token.folded) ||
              SentenceInitialNameCheck.classify(token.folded) ==
                  AvatarWordClass.name) &&
          !isAvatarAllowedWord(token.folded)) {
        found.add(
          kTurkishProvinces.contains(token.folded)
              ? AvatarPiiCategory.location
              : AvatarPiiCategory.personName,
        );
      }

      // (c) ilişki sözcüğünden sonra gelen ad.
      if (isRelationWord(token.folded) && i + 1 < tokens.length) {
        final next = tokens[i + 1];
        if (!next.sentenceInitial) {
          final cls = SentenceInitialNameCheck.classify(
            next.hasApostrophe ? next.base : next.folded,
          );
          final isName =
              next.hasApostrophe && cls != AvatarWordClass.allowed ||
              cls == AvatarWordClass.name ||
              _isLowercaseGivenName(tokens, i + 1) ||
              (next.capitalized && !allCaps && cls != AvatarWordClass.allowed);
          if (isName) found.add(AvatarPiiCategory.relationName);
        }
      }

      // (d) kurum sözcüğünden önce gelen ad: "X okulunda".
      if (i > 0 &&
          !token.sentenceInitial &&
          kInstitutionRoots.any(
            (r) => suffixAfterRoot(token.folded, r) != null,
          )) {
        final previous = tokens[i - 1];
        // "X okulunda"; ya da ikisi de büyük harfliyse ("Mavi Şirketi",
        // "Yıldız Koleji") önceki sözcük sıradan bir sözcük olsa bile özel ad.
        if (!previous.isNumber &&
            (!isAvatarAllowedWord(previous.folded) ||
                (!allCaps && token.capitalized && previous.capitalized))) {
          found.add(AvatarPiiCategory.institutionName);
        }
      }
    }
  }
}
