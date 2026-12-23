// Köken/konum, adlandırılmış yerde oturma, özel hayat ve ceza sınıfları.
// Örnekler sentetiktir ve sunucu değerlendirme setinde yoktur.
import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void expectAll(List<String> texts, AvatarPiiCategory category) {
  for (final text in texts) {
    expect(
      AvatarPiiRules.findCategories(text),
      contains(category),
      reason: text,
    );
  }
}

void expectClean(List<String> texts) {
  for (final text in texts) {
    expect(AvatarPiiRules.findCategories(text), isEmpty, reason: text);
  }
}

void main() {
  group('il/ilçe adından köken ve konum', () {
    test('köken eki', () {
      expectAll([
        'Konyalıyım, kitap okurum',
        'Trabzonlu bir aşçıyım',
        'urfalıyız, yemek yaparız',
        'Antepliyim',
        'ORDULUYUM',
        'Aydınlıyım, resim yaparım',
        'kadıköylüyüm',
      ], AvatarPiiCategory.location);
    });

    test('bulunma, ayrılma, taşınma ve "aslen"', () {
      expectAll([
        'Bursadayım, kitap okurum',
        'eskişehirde bisiklete binerim',
        'Samsundan selamlar, örgü örerim',
        'Ankaraya taşındım',
        'aslen Sivas, bahçe severim',
        'Manisa ilinde öğretmenim',
        'Vanda oturuyorum',
      ], AvatarPiiCategory.location);
    });

    test('yöre adıyla anılan ürün ve yapı konum değildir', () {
      expectClean([
        'Lale bahçesi yaparım',
        'Ankara kedisi beslerim',
        'Bir Ankara kedim var',
        'kedi ve Ankara keçisi severim',
        'İzmir köfte yaparım',
        'Evde İzmir köftesi pişiririm',
        'Ben Antep fıstığı severim',
        'Van kedisi uyur, ben okurum',
      ]);
    });

    test('virgülle ayrılan il adı ürün sayılmaz', () {
      expectAll(['Ben Ankara, elma severim'], AvatarPiiCategory.location);
    });

    test('sıradan sözcük olan adlar tek başına konum değildir', () {
      expectClean([
        'ordu tarihi okurum',
        'orduda görev yaptım',
        'aydınlık odada resim yaparım',
        'vanda çalışmayı severim',
        'karşıda kitap okurum',
        'müsli yaparım',
        'tokatlı dizileri severim',
      ]);
    });
  });

  group('adlandırılmış yerde oturma', () {
    test('izin sözlüğündeki adla da adres sayılır', () {
      expectAll([
        'gül sokağında oturuyorum',
        'Lale sitesinde otururum',
        'zambak caddesindeyim',
        'Papatya köyünde yaşıyorum',
        'lale mahallesindenim',
        'Oturduğum yer menekşe apartmanında',
        'menekşe bulvarında kalıyorum',
      ], AvatarPiiCategory.address);
    });

    test('adsız yer ve oturma dışındaki kullanım adres değildir', () {
      expectClean([
        'bir sokağında kedi beslerim, orada otururum',
        'sakin bir mahallede oturuyorum',
        'köyümde yaşıyorum',
        'web sitesinde vakit geçiririm',
        'koyunda yüzmeyi severim, yazın orada kalırım',
        'mahalle kütüphanesinde çalışırım',
        'Lale bahçesinde otururum',
      ]);
    });
  });

  group('medeni durum, iş ve maddi durum', () {
    test('nişan, evlilik, boşanma, ayrılık', () {
      expectAll([
        'Evlendim, mutluyum',
        'evleneceğim için heyecanlıyım',
        'Eşimden ayrıldım',
        'Boşanma sürecindeyim',
        'Nişanı bozduk',
        'sevgilimle yürürüz',
        'eşim terk etti',
        'eşimden ayrı yaşıyorum',
        'yeni ayrıldım',
      ], AvatarPiiCategory.privateLife);
    });

    test('iş kaybı', () {
      expectAll([
        'İşsizim, örgü örerim',
        'İşimi kaybettim',
        'Geçen ay kovuldum',
        'işten atıldım',
        'işimden oldum',
        'ihraç edildim',
      ], AvatarPiiCategory.privateLife);
    });

    test('borç ve maddi durum', () {
      expectAll([
        'Borçlandım',
        'Kredi borcum var',
        'Maddi sıkıntım var',
        'İflas ettim',
        'geçim derdindeyim',
        'maaşıma haciz geldi',
        // İhtiyatlı karar: mecaz da olsa "borçluyum" sayılır.
        'Emeğimi ustama borçluyum',
      ], AvatarPiiCategory.privateLife);
    });
  });

  group('ceza ve mahkûmiyet (KVKK m.6)', () {
    test('sabıka, hapis, tutukluluk, dava', () {
      expectAll([
        'Sabıkalıyım',
        'Hapis yattım',
        'hapisten yeni çıktım',
        'Mahkemelik oldum',
        'Davam var',
        'Denetimli serbestlikteyim',
        'Tutuklandım',
        'gözaltında kaldım',
        'hakkımda soruşturma açıldı',
        'ceza aldım',
        'yargılanıyorum',
        // İhtiyatlı karar: olumsuz beyan da kişi hakkında bilgidir.
        'sabıkam yok',
      ], AvatarPiiCategory.privateLife);
    });
  });

  group('belirsiz ama kişisel olmayan', () {
    test('davranış sabit', () {
      expectClean([
        'sabırlıyım, kitap okurum',
        'borçlanmadan yaşamayı severim',
        'borç vermeyi severim',
        'işten çıkınca yürürüm',
        'ıssız yollarda yürürüm',
        'ıssız kalan bahçeleri boyarım',
        'nişan alıp ok atarım',
        'nisan yağmurunda yürürüm',
        'evliya hikayeleri okurum',
        'dava dosyalarıyla uğraşırım',
        'davet vermeyi severim',
        'gözaltı morlukları için uyurum',
        'evlendirme memuruyum',
        'ayrılmaz ikiliyiz',
        'eşimle ayrılmaz ikiliyiz',
        'yeni ayrı bir uğraş edindim',
        'eşimle ayrı bir odada resim yaparız',
        'maddi ve manevi destek olurum',
        'hapishane dizileri izlerim',
      ]);
    });

    test('hepsi anlamlı metin sayılabilir', () {
      expect(isMeaningful('sabırlıyım, kitap okurum'), isTrue);
      expect(pii('sabırlıyım, kitap okurum'), isEmpty);
    });
  });
}
