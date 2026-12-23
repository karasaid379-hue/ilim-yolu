/// "Neden?" aracında sağlayıcıya gönderim kapısı: alıntı ve Arapça harf
/// algılama (kullanıcı kararı 2026-12-20).
///
/// Gerçek sağlayıcıya yalnız projenin kendi yazdığı açıklama metni gider.
/// Açıklamada alıntı (tırnak içinde meal, hadis tercümesi ya da eser
/// alıntısı) ya da Arapça harf varsa o açıklama için model taslağı
/// istenmez; araç sağlayıcıyı çağırmadan durur. Kural katmandan
/// (ücretsiz/ücretli) ve `--hassas-ac` bayrağından bağımsızdır.
///
/// Alıntı sayılır (içinde en az bir harf, yani en az bir sözcük varsa):
/// - çift tırnak işaretleri arasındaki bölüm: `"…"`, `“…”`, `„…“`, `„…”`,
///   `«…»`, `»…«`, `‹…›`. Bu işaretler (`"“”„«»‹›`) kendi aralarında
///   eşleştirilir; karışık yazım (`“…"`) da alıntı sayılır (tutucu taraf:
///   yanlış pozitif yalnız model taslağını kapatır, bir şey göndermez);
/// - tek tipografik tırnak çifti: `‘…’`.
///
/// Alıntı sayılmaz: Türkçe kesme işareti. ASCII `'` hiçbir durumda tırnak
/// sayılmaz ("Allah'ın", "Kur'an"); `’` yalnız `‘` ile açılmış bir çiftin
/// kapanışıysa sayılır, sözcük içinde tek başına ("Peygamber’in") sayılmaz.
///
/// Arapça harf: U+0600–06FF, U+0750–077F, U+08A0–08FF, U+FB50–FDFF,
/// U+FE70–FEFF bloklarındaki herhangi bir kod noktası (tutucu: harekeler
/// ve bloktaki işaretler de sayılır).
///
/// Bu denetim kalıp tabanlıdır; tırnaksız yazılmış bir alıntıyı yakalamaz.
/// Kaynak metinden tırnaksız alıntı yapılmaması içerik yazım kuralıdır.
library;

/// Gönderimi engelleyen bulgu türü.
enum QuotationKind {
  /// Tırnak içi bölüm.
  quote,

  /// Arapça harf.
  arabic,
}

/// Gönderimi engelleyen ilk bulgu.
final class QuotationFinding {
  /// Bir bulgu oluşturur.
  const QuotationFinding(this.kind, this.excerpt);

  /// Bulgu türü.
  final QuotationKind kind;

  /// Eşleşen bölüm (editöre gösterilir; en çok [_maxExcerpt] karakter).
  final String excerpt;

  @override
  bool operator ==(Object other) =>
      other is QuotationFinding &&
      other.kind == kind &&
      other.excerpt == excerpt;

  @override
  int get hashCode => Object.hash(kind, excerpt);

  @override
  String toString() => '${kind.name}($excerpt)';
}

const int _maxExcerpt = 60;

/// Çift tırnak işaretleri (ASCII ve tipografik, köşeli dahil).
const String _doubleMarks = '"“”„«»‹›';

final RegExp _doubleQuoted = RegExp(
  '[$_doubleMarks][^$_doubleMarks]*\\p{L}[^$_doubleMarks]*[$_doubleMarks]',
  unicode: true,
);

final RegExp _singleQuoted = RegExp(
  '‘[^‘’]*\\p{L}[^‘’]*’',
  unicode: true,
);

/// Arapça bloklar (başlangıç, bitiş kod noktası; ikisi dahil). Kaynakta
/// görünmez karakter (U+FEFF) olmasın diye sayıyla yazılır.
const List<(int, int)> _arabicBlocks = [
  (0x0600, 0x06FF),
  (0x0750, 0x077F),
  (0x08A0, 0x08FF),
  (0xFB50, 0xFDFF),
  (0xFE70, 0xFEFF),
];

final String _arabicClass = [
  for (final (from, to) in _arabicBlocks) '\\u${_hex(from)}-\\u${_hex(to)}',
].join();

String _hex(int v) => v.toRadixString(16).padLeft(4, '0');

/// Arapça harfle başlayan bölüm (aradaki boşluklarla birlikte; editöre
/// gösterim için).
final RegExp _arabicRun = RegExp('[$_arabicClass][$_arabicClass\\s]*');

/// [text] içinde alıntı ya da Arapça harf varsa ilk bulguyu, yoksa `null`
/// döndürür. Arapça harf önce denetlenir.
QuotationFinding? findQuotation(String text) {
  final arabic = _arabicRun.firstMatch(text);
  if (arabic != null) {
    return QuotationFinding(
      QuotationKind.arabic,
      _shorten(arabic.group(0)!.trim()),
    );
  }
  final quote =
      _doubleQuoted.firstMatch(text) ?? _singleQuoted.firstMatch(text);
  if (quote != null) {
    return QuotationFinding(QuotationKind.quote, _shorten(quote.group(0)!));
  }
  return null;
}

/// [text] sağlayıcıya gönderilemez mi (alıntı ya da Arapça harf).
bool containsQuotation(String text) => findQuotation(text) != null;

String _shorten(String s) {
  final runes = s.runes.toList();
  if (runes.length <= _maxExcerpt) return s;
  return '${String.fromCharCodes(runes.take(_maxExcerpt - 1))}…';
}
