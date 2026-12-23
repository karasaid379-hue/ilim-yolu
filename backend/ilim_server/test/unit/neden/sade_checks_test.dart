import 'package:ilim_server/src/neden/sade_checks.dart';
import 'package:test/test.dart';

/// B5 görev 46: sade açıklamanın otomatik denetimi. Örnekler sabittir ve
/// kurgudur (yer ve kişi adları uydurma, "Örnek davranış" yer tutucu);
/// gerçek dinî bilgi içermez.
void main() {
  List<String> codes(SadeCheckReport r, FindingSeverity severity) => [
    for (final f in r.findings)
      if (f.severity == severity) '${f.code}:${f.detail}',
  ];

  test('bilgi eklemeyen sadeleştirme hatasız', () {
    final r = checkSade(
      original:
          'Kurgu Kenti\'nde yaşayan iki kardeş her sabah komşularına '
          'yardım eder. Yardımlaşmak güzel bir davranıştır.',
      sade: 'İki kardeş komşularına yardım eder. Yardımlaşmak güzeldir.',
    );
    expect(r.hasErrors, isFalse, reason: '${r.findings}');
  });

  group('sayılar', () {
    test('yeni rakam hata', () {
      final r = checkSade(
        original: 'Kutuda iki top var.',
        sade: 'Kutuda 3 top var.',
      );
      expect(codes(r, FindingSeverity.error), contains('yeni-sayi:3'));
    });

    test('yazıyla yeni sayı hata; rakam ↔ yazı eşleşir', () {
      final r = checkSade(
        original: 'Kutuda beş top ve 2 kalem var.',
        sade: 'Kutuda 5 top, iki kalem ve yedi silgi var.',
      );
      expect(codes(r, FindingSeverity.error), ['yeni-sayi:yedi']);
    });

    test('"bir" sayı sayılmaz; "ön" "on" değildir', () {
      final r = checkSade(
        original: 'Kapının önünde top var.',
        sade: 'Kapının önünde bir top var.',
      );
      expect(r.hasErrors, isFalse, reason: '${r.findings}');
    });

    test('çok anlamlı sayı sözcüğü yalnız uyarı', () {
      final r = checkSade(
        original: 'Ellerini yıka.',
        sade: 'Elini ve yüz yıka.',
      );
      expect(codes(r, FindingSeverity.warning), contains('yeni-sayi:yüz'));
      expect(r.hasErrors, isFalse);
    });

    test('ekli yazıyla sayılar okunur', () {
      for (final (sade, word) in [
        ('Kırkta bir verilir.', 'Kırkta'),
        ('Ayın beşinde gelir.', 'beşinde'),
        ('Yedisi de güzeldir.', 'Yedisi'),
        ('Üçünü de okudu.', 'Üçünü'),
        ('Dördü de geldi.', 'Dördü'),
        ('Yirmisinde başlar.', 'Yirmisinde'),
      ]) {
        final r = checkSade(original: 'Kardeşler gelir.', sade: sade);
        expect(
          codes(r, FindingSeverity.error),
          contains('yeni-sayi:$word'),
          reason: sade,
        );
      }
    });

    test('ekli sayı onaylı açıklamadaki rakamla eşleşir', () {
      final r = checkSade(
        original: 'Malın 40\'ta biri verilir.',
        sade: 'Kırkta biri verilir.',
      );
      expect(r.hasErrors, isFalse, reason: '${r.findings}');
    });

    test('birleşik sayı tek değerdir: "on iki" = 12', () {
      final ok = checkSade(
        original: 'Yılda 12 ay vardır.',
        sade: 'Yılda on iki ay vardır.',
      );
      expect(ok.hasErrors, isFalse, reason: '${ok.findings}');
      final changed = checkSade(
        original: 'Yılda 12 ay vardır.',
        sade: 'Yılda on bir ay vardır.',
      );
      expect(codes(changed, FindingSeverity.error), ['yeni-sayi:on bir']);
      final hundreds = checkSade(
        original: 'Kutuda 250 boncuk var.',
        sade: 'Kutuda iki yüz elli boncuk var.',
      );
      expect(hundreds.hasErrors, isFalse, reason: '${hundreds.findings}');
    });

    test('"iki üç" birleşik değildir; zamir ve benzer sözcükler sayı '
        'değildir', () {
      final r = checkSade(
        original: 'İki üç gün sürer.',
        sade:
            'İki üç gün sürer. Ona ve onu sevdik, onda kaldı. Bina '
            'beşikte, ikindi vakti.',
      );
      expect(
        codes(r, FindingSeverity.error).where((c) => c.startsWith('yeni-sayi')),
        isEmpty,
        reason: '${r.findings}',
      );
    });

    test('sayı olmayan biçimler uyarı da üretmez (altında, yüzü, bire bir, '
        'birlikte, biri)', () {
      final r = checkSade(
        original: 'Kardeşler birlikte okur.',
        sade:
            'Ağacın altında oturdu. Masanın altındaki kitabı aldı, köprünün '
            'altından geçti, kutunun altına koydu. Onun yüzü güldü; bu '
            'yüzünden sevindi, yüzünü yıkadı, yüzüne baktı. Bire bir '
            'anlattı. Birlikte okudular. Biri geldi, birisi de baktı.',
      );
      expect(
        r.findings.where((f) => f.code == 'yeni-sayi'),
        isEmpty,
        reason: '${r.findings}',
      );
    });

    test(
      'gerçek sayı yine yakalanır: "altı rekât", "altı ay", ekli "altısı"',
      () {
        final changed = checkSade(
          original: 'Bu namaz dört rekâttır.',
          sade: 'Bu namaz altı rekâttır.',
        );
        expect(
          changed.findings.map((f) => '${f.code}:${f.detail}'),
          contains('yeni-sayi:altı'),
        );
        final kept = checkSade(
          original: 'Bu namaz altı rekâttır.',
          sade: 'Bu namaz altı rekâttır.',
        );
        expect(
          kept.findings.where((f) => f.code == 'yeni-sayi'),
          isEmpty,
          reason: '${kept.findings}',
        );
        final months = checkSade(
          original: 'Yolculuk iki ay sürer.',
          sade: 'Yolculuk altı ay sürer.',
        );
        expect(
          months.findings.map((f) => '${f.code}:${f.detail}'),
          contains('yeni-sayi:altı'),
        );
        final suffixed = checkSade(
          original: 'Kardeşler gelir.',
          sade: 'Altısı da gelir.',
        );
        expect(
          suffixed.findings.map((f) => '${f.code}:${f.detail}'),
          contains('yeni-sayi:Altısı'),
        );
      },
    );

    test('izinli bağlam (soru, doğru şık) sayıyı içerebilir', () {
      final r = checkSade(
        original: 'Doğru cevap budur.',
        sade: 'Doğru cevap 4 tür.',
        context: ['Kaç tane var?', '4'],
      );
      expect(r.hasErrors, isFalse, reason: '${r.findings}');
    });
  });

  group('özel adlar', () {
    test('cümle içinde yeni özel ad hata', () {
      final r = checkSade(
        original: 'Kardeşler komşulara yardım eder.',
        sade: 'Kardeşler Deneme Köyü\'nde yardım eder.',
      );
      final errors = codes(r, FindingSeverity.error);
      expect(errors, contains('yeni-ozel-ad:Deneme'));
      expect(errors, contains('yeni-ozel-ad:Köyü\'nde'));
    });

    test('cümle başında kesmesiz yeni büyük harfli sözcük uyarı', () {
      final r = checkSade(
        original: 'kardeşler yardım eder.',
        sade: 'Bugün kardeşler yardım eder.',
      );
      expect(codes(r, FindingSeverity.warning), ['yeni-ozel-ad:Bugün']);
      expect(r.hasErrors, isFalse);
    });

    test('cümle başında ekli özel ad hata', () {
      final r = checkSade(
        original: 'kardeşler yardım eder.',
        sade: 'Kurgukent\'te kardeşler yardım eder.',
      );
      expect(
        codes(r, FindingSeverity.error),
        contains('yeni-ozel-ad:Kurgukent\'te'),
      );
    });

    test('ekli ve şapkalı biçimler aynı ad sayılır', () {
      final r = checkSade(
        original: 'Kurgû Kenti\'nde Örnekcan yaşar.',
        sade: 'Örnekcan, Kurgu Kenti\'nde yaşar.',
      );
      expect(r.hasErrors, isFalse, reason: '${r.findings}');
    });
  });

  group('hüküm terimleri', () {
    test('kaynakta olmayan hüküm terimi hata', () {
      final r = checkSade(
        original: 'Örnek davranış güzeldir.',
        sade: 'Örnek davranış farzdır.',
      );
      expect(codes(r, FindingSeverity.error), contains('hukum-terimi:farz'));
    });

    test('her hüküm kökü yakalanır', () {
      for (final (word, stem) in [
        ('vaciptir', 'vacip'),
        ('sünnettir', 'sunnet'),
        ('haramdır', 'haram'),
        ('mekruhtur', 'mekruh'),
        ('helaldir', 'helal'),
        ('caizdir', 'caiz'),
        ('bozar', 'bozar'),
        ('bozulur', 'bozar'),
        ('günahtır', 'gunah'),
        ('müstehaptır', 'mustehap'),
      ]) {
        final r = checkSade(
          original: 'Örnek davranış vardır.',
          sade: 'Örnek davranış $word.',
        );
        expect(
          codes(r, FindingSeverity.error),
          contains('hukum-terimi:$stem'),
          reason: word,
        );
      }
    });

    test('kaynaktaki terim korunursa hata yok; düşerse HATA (yumuşatma '
        'yasağı)', () {
      final kept = checkSade(
        original: 'Örnek davranış sünnettir.',
        sade: 'Örnek davranış sünnet.',
      );
      expect(kept.hasErrors, isFalse, reason: '${kept.findings}');
      final dropped = checkSade(
        original: 'Örnek davranış sünnettir.',
        sade: 'Örnek davranış güzeldir.',
      );
      expect(
        codes(dropped, FindingSeverity.error),
        contains('hukum-terimi-dustu:sunnet'),
      );
      expect(dropped.hasErrors, isTrue);
    });

    test('terim değişirse (sünnet → farz) hata', () {
      final r = checkSade(
        original: 'Örnek davranış sünnettir.',
        sade: 'Örnek davranış farzdır.',
      );
      expect(codes(r, FindingSeverity.error), contains('hukum-terimi:farz'));
      expect(
        codes(r, FindingSeverity.error),
        contains('hukum-terimi-dustu:sunnet'),
      );
    });

    test('ünsüz yumuşamalı ve çeşitlemeli biçimler yakalanır', () {
      for (final (word, term) in [
        ('sevabı', 'sevap'),
        ('menduptur', 'mendup'),
        ('mendubu', 'mendup'),
        ('müfsiddir', 'mufsit'),
        ('fasiddir', 'fasit'),
        ('müstahaptır', 'mustehap'),
        ('müstahabdır', 'mustehap'),
        ('kerahatle', 'kerahet'),
        ('rükündür', 'rukun'),
        ('rüknü', 'rukun'),
        ('nafiledir', 'nafile'),
        ('kefareti', 'kefaret'),
        ('fidyesi', 'fidye'),
        ('bozan', 'bozar'),
        ('bozma', 'bozar'),
        ('bozuyor', 'bozar'),
        ('bozacak', 'bozar'),
      ]) {
        final r = checkSade(
          original: 'Örnek davranış vardır.',
          sade: 'Örnek davranış $word.',
        );
        expect(
          codes(r, FindingSeverity.error),
          contains('hukum-terimi:$term'),
          reason: word,
        );
      }
    });

    test('yumuşamalı biçim aynı terim sayılır (sevap ↔ sevabı)', () {
      final r = checkSade(
        original: 'Örnek davranış sevaptır.',
        sade: 'Örnek davranışın sevabı vardır.',
      );
      expect(r.hasErrors, isFalse, reason: '${r.findings}');
    });

    test('gündelik karşılıkla değiştirmek: terim düşer (hata), karşılık '
        'uyarı', () {
      for (final (everyday, term) in [
        ('yasaktır', 'yasak'),
        ('zorunludur', 'zorunlu'),
        ('mecburidir', 'mecbur'),
        ('geçersizdir', 'gecersiz'),
        ('şarttır', 'sart'),
      ]) {
        final r = checkSade(
          original: 'Örnek davranış farzdır.',
          sade: 'Örnek davranış $everyday.',
        );
        expect(
          codes(r, FindingSeverity.error),
          contains('hukum-terimi-dustu:farz'),
          reason: everyday,
        );
        expect(
          codes(r, FindingSeverity.warning),
          contains('hukum-karsiligi:$term'),
          reason: everyday,
        );
      }
    });

    test('gündelik karşılık düşerse yalnız uyarı', () {
      final r = checkSade(
        original: 'Bu kapı yasaktır.',
        sade: 'Bu kapıdan geçilmez.',
      );
      expect(
        codes(r, FindingSeverity.warning),
        contains('hukum-karsiligi-dustu:yasak'),
      );
      expect(r.hasErrors, isFalse, reason: '${r.findings}');
    });

    group('istisnalar hüküm terimi sayılmaz', () {
      for (final sade in [
        'Kardeşler Mescid-i Haram\'ı gördü.',
        'Kardeşler Mescidi Haram\'ı gördü.',
        'Batılı bir gezgin geldi.',
        'Farz edelim ki iki top var.',
        'Bunu farz edersek iki top kalır.',
      ]) {
        test(sade, () {
          final r = checkSade(original: sade, sade: sade);
          expect(r.findings, isEmpty, reason: '${r.findings}');
          final added = checkSade(original: 'İki top var.', sade: sade);
          expect(
            codes(added, FindingSeverity.error).where(
              (c) => c.startsWith('hukum-terimi'),
            ),
            isEmpty,
            reason: '${added.findings}',
          );
        });
      }

      test('istisnaya benzeyen hüküm kullanımı yakalanır', () {
        final r = checkSade(
          original: 'Örnek davranış vardır.',
          sade: 'Örnek davranış haramdır; bu farz edildi.',
        );
        final errors = codes(r, FindingSeverity.error);
        expect(errors, contains('hukum-terimi:haram'));
        expect(errors, contains('hukum-terimi:farz'));
      });
    });
  });

  group('korunan bölümler', () {
    const original = 'Kitapta "örnek alıntı metni burada" yazar.';

    test('tırnak içi bölüm birebir korunursa hata yok', () {
      final r = checkSade(
        original: original,
        sade: 'Kitap der ki: "örnek alıntı metni burada"',
      );
      expect(r.hasErrors, isFalse, reason: '${r.findings}');
    });

    test('değişen alıntı: eksik ve değişti hataları', () {
      final r = checkSade(
        original: original,
        sade: 'Kitap der ki: "örnek alıntı burada"',
      );
      final errors = codes(r, FindingSeverity.error);
      expect(errors, contains('korunan-bolum-eksik:örnek alıntı metni burada'));
      expect(errors, contains('korunan-bolum-degisti:örnek alıntı burada'));
    });

    test('kıvrık tırnak ve «» de korunur; yeni alıntı hata', () {
      expect(
        protectedSections('A “bir” B «iki» C ‘üç’'),
        containsAll(['bir', 'iki', 'üç']),
      );
      final r = checkSade(
        original: 'Düz açıklama.',
        sade: 'Düz açıklama. «yeni alıntı»',
      );
      expect(
        codes(r, FindingSeverity.error),
        contains('korunan-bolum-degisti:yeni alıntı'),
      );
    });

    test('Arapça harfli bölüm birebir', () {
      const arabic = 'مثال';
      expect(protectedSections('Yazı: $arabic sonu'), contains(arabic));
      final ok = checkSade(original: 'Yazı: $arabic.', sade: '$arabic yazısı.');
      expect(ok.hasErrors, isFalse, reason: '${ok.findings}');
      final missing = checkSade(original: 'Yazı: $arabic.', sade: 'Yazı.');
      expect(
        codes(missing, FindingSeverity.error),
        contains('korunan-bolum-eksik:$arabic'),
      );
    });
  });

  group('uzunluk', () {
    test('240 karakter sınır; aşan ve boş hata', () {
      final base = 'a' * 240;
      expect(
        checkSade(original: base, sade: base).hasErrors,
        isFalse,
      );
      expect(
        codes(
          checkSade(original: base, sade: '${base}b'),
          FindingSeverity.error,
        ),
        contains('uzunluk:241 > 240'),
      );
      expect(
        codes(checkSade(original: 'x', sade: '  '), FindingSeverity.error),
        contains('uzunluk:boş'),
      );
    });

    test('Türkçe harfler tek karakter sayılır', () {
      final text = 'ğ' * 240;
      expect(checkSade(original: text, sade: text).hasErrors, isFalse);
    });
  });

  test('uyarı metni sabit ve güvence vermez', () {
    expect(kAutomaticCheckDisclaimer, contains('güvence değildir'));
  });
}
