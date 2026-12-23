/// Sunucu tarafı kişisel bilgi koruması (B5 görev 7; ADR 0024 §2 adım 5).
///
/// İstemci temizleyicisinden sonra ikinci savunmadır: istemci değiştirilmiş
/// olabilir. Kalıp tabanlıdır ve **mutlak güvence vermez** (ADR 0023 §3).
///
/// - Metin 200 Unicode karakterini (`characters`) aşarsa reddedilir;
///   **kırpılmaz**.
/// - Kişisel bilgi kalıbı bulunursa reddedilir; metin sağlayıcıya gitmez.
/// - Birinci şahıs yaş ifadesi ("8 yaşındayım", "yaşım 9"; her değerde)
///   kişisel bilgidir ve reddedilir (`rejectedPii`).
/// - Çocuk işareti, politika sürümü 2 (B6-D3): `ilim_core`
///   `hasAvatarChildSignal` (tek kaynak; istemci de aynı işlevi çağırır).
///   İstemci bu metni hiç göndermez; sunucu ikinci savunmadır.
/// - "öğretmenim" ardından ad ("öğretmenim Ahmet'e") üçüncü kişinin adıdır
///   ve reddedilir (`ilim_core` `TeacherName`; tek kaynak).
/// - "öğretmenim" (meslek) ve tek başına sınıf düzeyi ("5. sınıf soruları",
///   "3. sınıftayım", "lisedeyim") kişisel bilgi **değildir**; okul **adı**
///   kişisel bilgidir.
/// - Sunucu istemciden sıkıdır: birinci şahıs okul üyeliği ("okulum",
///   "sınıfım", "öğrenciyim") varsayılan kümede yine reddedilir (istemci bu
///   sözcükleri göndermeden siler).
///
/// Çağıran hangi türlerin denetleneceğini seçebilir ([ServerPiiGuard.detect]);
/// varsayılan hepsidir (Akıllı Rehber).
///
/// Sonuç yalnız bir türdür; eşleşen metin parçası döndürülmez ve loglanmaz.
library;

import 'package:characters/characters.dart';
import 'package:ilim_core/ilim_core.dart'
    show TeacherName, hasAvatarChildSignal;

import 'turkish_text.dart';

/// Koruma sonucu.
enum PiiVerdict {
  /// Sorun yok.
  ok,

  /// 200 karakteri aşıyor.
  tooLong,

  /// Boş ya da yalnız boşluk.
  empty,

  /// Kişisel bilgi kalıbı.
  pii,
}

/// Kişisel bilginin türü (yalnız test ve sayaç için; metin taşımaz).
enum PiiKind {
  email,
  phone,
  nationalId,
  iban,
  address,
  age,
  name,
  school,
  handle,
  link,
}

/// Bütün türler (varsayılan seçim; Akıllı Rehber).
const Set<PiiKind> kAllPiiKinds = {
  PiiKind.email,
  PiiKind.phone,
  PiiKind.nationalId,
  PiiKind.iban,
  PiiKind.address,
  PiiKind.age,
  PiiKind.name,
  PiiKind.school,
  PiiKind.handle,
  PiiKind.link,
};

/// Sunucu kişisel bilgi koruması.
final class ServerPiiGuard {
  /// Bir koruma oluşturur.
  const ServerPiiGuard();

  /// En çok karakter (Unicode karakter kümesi).
  static const int maxChars = 200;

  /// [text] metnini denetler; [kinds] denetlenecek türlerdir.
  PiiVerdict check(String text, {Set<PiiKind> kinds = kAllPiiKinds}) {
    if (text.trim().isEmpty) return PiiVerdict.empty;
    if (text.characters.length > maxChars) return PiiVerdict.tooLong;
    return detect(text, kinds: kinds) == null ? PiiVerdict.ok : PiiVerdict.pii;
  }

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

  /// Rakam grupları: boşluk, nokta, tire, eğik çizgi ya da parantezle ayrılmış.
  static final RegExp _digitRun = RegExp(r'\+?\(?\d[\d\s.\-/()]*\d');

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
  static final RegExp _addressNumber = RegExp(
    r'\b(no|numara|daire|kat)\s*[:.]?\s*\d',
  );

  static const Set<String> _ageTokens = {
    'yasindayim',
    'yasimdayim',
    'yasim',
    'yasimda',
    'yasindayiz',
  };

  /// Bitişik yazılmış yaş ("8yaşındayım").
  static final RegExp _gluedAge = RegExp(
    r'^\d{1,3}(?:yasindayim|yasimdayim|yasim|yasimda|yasindayiz)$',
  );
  static final RegExp _ageOfRelative = RegExp(
    r'\b(cocugum|oglum|kizim|kardesim|yegenim|torunum)\b[^.?!]{0,20}\byasinda\b',
  );

  /// "adım adım" tanıtım değildir (ikinci "adım" dayanak alınmaz).
  static final RegExp _myName = RegExp(
    r'(?<!\badim\s+)\b(?:benim\s+)?(adim|ismim)\s+([a-z]+)',
  );
  static const Set<String> _nameStop = {'adim', 'olarak', 'ne', 'nedir'};

  static const Set<String> _schoolTokens = {
    'sinifim',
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

  /// Birinci şahıs okul üyeliği ek çeşitlemeleri ("sınıfımdaki",
  /// "okulumuzdaki"). Sınıf düzeyi ("sınıftayım", "lisedeyim") burada yoktur.
  static const List<String> _firstPersonSchoolPrefixes = ['sinifim', 'okulum'];

  static bool _isSchoolToken(String token) =>
      _schoolTokens.contains(token) ||
      _firstPersonSchoolPrefixes.any(token.startsWith);
  static const List<String> _schoolSuffixes = [
    'ilkokulu',
    'ortaokulu',
    'lisesi',
    'koleji',
    'universitesi',
    'anaokulu',
  ];

  /// [kinds] içindeki türlerden ilk bulunanı; yoksa `null`.
  PiiKind? detect(String text, {Set<PiiKind> kinds = kAllPiiKinds}) {
    bool wanted(PiiKind kind) => kinds.contains(kind);

    if (wanted(PiiKind.email) && _email.hasMatch(text)) return PiiKind.email;
    if (wanted(PiiKind.iban) && _iban.hasMatch(text)) return PiiKind.iban;
    if (wanted(PiiKind.handle) && _handle.hasMatch(text)) {
      return PiiKind.handle;
    }
    if (wanted(PiiKind.link) && _link.hasMatch(text)) return PiiKind.link;

    for (final match in _digitRun.allMatches(text)) {
      final run = match.group(0)!;
      final digits = run.replaceAll(RegExp(r'\D'), '');
      final groups = RegExp(r'\d+').allMatches(run).map((m) => m.group(0)!);
      final hasLongGroup = groups.any((g) => g.length >= 3);
      if (wanted(PiiKind.nationalId) &&
          digits.length == 11 &&
          groups.length == 1) {
        return PiiKind.nationalId;
      }
      // "10 20 30 40 50" gibi soru sayısı listeleri telefon sayılmaz: en az
      // bir grup üç ya da daha çok haneli olmalı.
      if (wanted(PiiKind.phone) && digits.length >= 10 && hasLongGroup) {
        return PiiKind.phone;
      }
    }

    final folded = foldTurkish(text);
    final tokens = foldedTokens(text);

    if (wanted(PiiKind.address) &&
        (tokens.any(_addressTokens.contains) ||
            _addressNumber.hasMatch(folded))) {
      return PiiKind.address;
    }
    if (wanted(PiiKind.age) &&
        (tokens.any(_ageTokens.contains) ||
            tokens.any(_gluedAge.hasMatch) ||
            _ageOfRelative.hasMatch(folded))) {
      return PiiKind.age;
    }
    if (wanted(PiiKind.name)) {
      for (final match in _myName.allMatches(folded)) {
        if (!_nameStop.contains(match.group(2))) return PiiKind.name;
      }
      if (TeacherName.appearsIn(text)) return PiiKind.name;
    }
    // Okul adı, birinci şahıs okul üyeliği ve çocuk işareti v2 (tek kaynak:
    // ilim_core; "ben 12 yaşında", "3. sınıf öğrencisiyim").
    if (wanted(PiiKind.school) &&
        (tokens.any(_isSchoolToken) ||
            tokens.any((t) => _schoolSuffixes.any(t.endsWith)) ||
            hasAvatarChildSignal(text))) {
      return PiiKind.school;
    }
    return null;
  }
}
