import 'package:ilim_server/src/neden/quotation_guard.dart';
import 'package:test/test.dart';

/// Kullanıcı kararı 2026-12-20: alıntı ya da Arapça harf içeren açıklama
/// gerçek sağlayıcıya gönderilmez. Örnekler kurgudur ya da yer tutucudur;
/// tırnak içleri gerçek meal, hadis ya da eser alıntısı değildir.
void main() {
  group('serbest (alıntı sayılmaz)', () {
    for (final text in [
      'Günde beş vakit namaz farzdır',
      "Allah'ın adını anarak başlarız",
      // Tek bir ASCII kesme işaretli çok sözcüklü metin.
      "Kurgu Kenti'nde iki kardeş her sabah komşularına yardım eder.",
      // Birden çok ASCII kesme işareti de tırnak değildir.
      "Kur'an'ı okuyan Ali'nin sesi güzeldir.",
      // Sözcük içi tipografik kesme işareti.
      'Hz. Peygamber’in örnek davranışı anlatılır.',
      'Kur’an’ın ve Peygamber’in adı geçer.',
      // Tırnak içinde sözcük yok.
      'Puan "" ile gösterilmez.',
      'Kutuda “5” top var.',
      '',
    ]) {
      test(text.isEmpty ? '(boş)' : text, () {
        expect(findQuotation(text), isNull);
        expect(containsQuotation(text), isFalse);
      });
    }
  });

  group('alıntı', () {
    for (final (text, excerpt) in [
      ('Kur\'an\'da “Örnek cümle” buyrulur.', '“Örnek cümle”'),
      ('Hadiste "örnek söz burada" denir.', '"örnek söz burada"'),
      ('Eserde «örnek alıntı» geçer.', '«örnek alıntı»'),
      ('Eserde „örnek alıntı“ geçer.', '„örnek alıntı“'),
      ('Eserde „örnek alıntı” geçer.', '„örnek alıntı”'),
      ('Eserde ‹örnek› geçer.', '‹örnek›'),
      ('Eserde »örnek alıntı« geçer.', '»örnek alıntı«'),
      ('Eserde ‘örnek alıntı’ geçer.', '‘örnek alıntı’'),
      // Kapanış ’ ek ayırsa da çift ‘ ile açılmıştır: alıntı.
      ('Eserde ‘Hz. Peygamber’in sözü’ geçer.', '‘Hz. Peygamber’'),
      // Karışık işaretler (tutucu).
      ('Eserde “örnek alıntı" geçer.', '“örnek alıntı"'),
      // Kesme işareti ve alıntı birlikte.
      ("Allah'ın adı “örnek” sözünde geçer.", '“örnek”'),
    ]) {
      test(text, () {
        expect(
          findQuotation(text),
          QuotationFinding(QuotationKind.quote, excerpt),
        );
        expect(containsQuotation(text), isTrue);
      });
    }

    test('uzun alıntı kısaltılarak gösterilir', () {
      final long = '“${'örnek ' * 20}”';
      final f = findQuotation('Eserde $long geçer.')!;
      expect(f.kind, QuotationKind.quote);
      expect(f.excerpt.runes.length, 60);
      expect(f.excerpt, endsWith('…'));
    });
  });

  group('Arapça harf', () {
    test('Arapça harfli metin alıntıdır; bölüm gösterilir', () {
      // "مثال" (örnek) yer tutucu sözcüktür.
      const text = 'Tabelada مثال مثال yazar.';
      expect(
        findQuotation(text),
        const QuotationFinding(
          QuotationKind.arabic,
          'مثال مثال',
        ),
      );
    });

    test('her bloğun ilk ve son kod noktası yakalanır', () {
      for (final cp in [
        0x0600,
        0x06FF,
        0x0750,
        0x077F,
        0x08A0,
        0x08FF,
        0xFB50,
        0xFDFF,
        0xFE70,
        0xFEFF,
      ]) {
        final text = 'a ${String.fromCharCode(cp)} b';
        expect(
          findQuotation(text)?.kind,
          QuotationKind.arabic,
          reason: cp.toRadixString(16),
        );
      }
    });

    test('blok dışındaki komşu kod noktaları Arapça sayılmaz', () {
      for (final cp in [0x05FF, 0x0700, 0x074F, 0x0780, 0x0900]) {
        final text = 'a ${String.fromCharCode(cp)} b';
        expect(findQuotation(text), isNull, reason: cp.toRadixString(16));
      }
    });

    test('Arapça harf tırnaktan önce raporlanır', () {
      const text = '“örnek” ve م';
      expect(findQuotation(text)?.kind, QuotationKind.arabic);
    });
  });
}
