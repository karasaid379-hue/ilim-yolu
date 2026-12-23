import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('başlık tercihleri cihazda yakalanır ve metinden çıkar', () {
    test('başörtü ve türevleri', () {
      for (final text in [
        'Başörtülü bir avatar olsun',
        'başörtüsü takayım',
        'tesettürlü olsun',
        'eşarplı olsun',
        'Eşarp takarım',
      ]) {
        final result = stripSensitive(text);
        expect(result.cues.headwearId, 'headwear.basortusu', reason: text);
        expect(
          result.categories,
          contains(AvatarSensitiveCategory.avatarCue),
          reason: text,
        );
      }
    });

    test('olumsuz biçimler başlığı kaldırır', () {
      for (final text in [
        'başörtüsüz olsun',
        'Başörtüsüz',
        'başı açık olsun',
        'takkesiz olsun',
        'bere takmam',
      ]) {
        final result = stripSensitive(text);
        expect(result.cues.headwearId, 'headwear.yok', reason: text);
      }
    });

    test('takke, bere ve şapka', () {
      expect(stripSensitive('Takke takarım').cues.headwearId, 'headwear.takke');
      expect(stripSensitive('Bere takarım').cues.headwearId, 'headwear.bere');
      expect(stripSensitive('şapka takarım').cues.headwearId, 'headwear.bere');
    });

    test('i/İ/ı/I varyasyonları', () {
      for (final text in caseVariants('Başörtülü olsun')) {
        expect(
          stripSensitive(text).cues.headwearId,
          'headwear.basortusu',
          reason: text,
        );
      }
    });
  });

  group('ten, sakal ve saç', () {
    test('ten sıfatı yalnız "ten" ile bitişikse ten tonuna dönüşür', () {
      final expected = {
        'beyaz tenli': 'skin.t1',
        'açık tenli': 'skin.t2',
        'buğday tenli': 'skin.t3',
        'esmer': 'skin.t4',
        'zeytin tenli': 'skin.t4',
        'kahverengi tenli': 'skin.t5',
        'siyah tenli': 'skin.t6',
      };
      expected.forEach((text, id) {
        expect(stripSensitive(text).cues.skinToneId, id, reason: text);
      });
    });

    test('sakal', () {
      expect(stripSensitive('sakallı olsun').cues.facialHairId, isNotNull);
      expect(stripSensitive('uzun sakal').cues.facialHairId, 'beard.dolgun');
      expect(stripSensitive('kısa sakal').cues.facialHairId, 'beard.kisa');
      expect(stripSensitive('sakalsız olsun').cues.facialHairId, 'beard.yok');
    });

    test('saç', () {
      expect(stripSensitive('uzun saçlı').cues.hairId, 'hair.uzun');
      expect(stripSensitive('kısa saç').cues.hairId, 'hair.kisa');
      expect(stripSensitive('kıvırcık saçlı').cues.hairId, 'hair.kivircik');
      expect(stripSensitive('dalgalı saç').cues.hairId, 'hair.dalgali');
      expect(stripSensitive('topuzlu saç').cues.hairId, 'hair.topuz');
    });

    test('katalogda karşılığı olmayan saç rengi yalnız çıkarılır', () {
      final result = stripSensitive('sarı saçlı kitap okurum');
      expect(result.cues.hairId, isNull);
      expect(result.text, isNot(contains('sarı')));
      expect(result.text, contains('kitap'));
    });

    test('çıkarılan metin kalan sözcükleri korur', () {
      final result = stripSensitive('Başörtülü, kitap okumayı severim');
      expect(result.text, contains('kitap'));
      expect(result.text, isNot(contains('Başörtülü')));
    });
  });

  group('yeni katalog sözlüğü', () {
    test('başlıklar, bıyık, örgü ve kel kendi parçasına gider', () {
      expect(
        stripSensitive('Kasket takarım').cues.headwearId,
        'headwear.kasket',
      );
      expect(
        stripSensitive('hasır şapka takarım').cues.headwearId,
        'headwear.hasir',
      );
      expect(stripSensitive('Hasır şapkalı').cues.headwearId, 'headwear.hasir');
      expect(stripSensitive('şapka takarım').cues.headwearId, 'headwear.bere');
      expect(stripSensitive('kasketsiz').cues.headwearId, 'headwear.yok');
      expect(stripSensitive('bıyıklı olsun').cues.facialHairId, 'beard.biyik');
      expect(stripSensitive('bıyığım var').cues.facialHairId, 'beard.biyik');
      expect(
        stripSensitive('sakalsız, bıyıklı').cues.facialHairId,
        'beard.biyik',
      );
      expect(
        stripSensitive('bıyıklı ve uzun sakallı').cues.facialHairId,
        'beard.dolgun',
      );
      expect(stripSensitive('bıyıksız').cues.facialHairId, isNull);
      expect(stripSensitive('örgülü saç').cues.hairId, 'hair.orgu');
      expect(stripSensitive('saç örgüsü').cues.hairId, 'hair.orgu');
      expect(stripSensitive('kelim').cues.hairId, 'hair.dazlak');
      expect(stripSensitive('kel olsun').cues.hairId, 'hair.dazlak');
    });

    test('hasır ve örgü uğraş olarak metinde kalır', () {
      final result = stripSensitive('Örgü örerim, hasır sepet yaparım');
      expect(result.cues.isEmpty, isTrue);
      expect(result.text, 'Örgü örerim, hasır sepet yaparım');
    });

    test('saç rengi hairColorId olur', () {
      final expected = {
        'siyah saçlı': 'haircolor.siyah',
        'koyu kahverengi saç': 'haircolor.koyu_kahve',
        'kahverengi saçlı': 'haircolor.kahve',
        'kahve saç': 'haircolor.kahve',
        'kumral saçlı': 'haircolor.kumral',
        'kızıl saçlıyım': 'haircolor.kizil',
        'sarı saçlı': 'haircolor.sari',
        'sarışınım': 'haircolor.sari',
        'kır saçlı': 'haircolor.kir',
        'gri saçlı': 'haircolor.kir',
        'beyaz saçlı': 'haircolor.kir',
        'saçlarım siyah': 'haircolor.siyah',
      };
      expected.forEach((text, id) {
        expect(stripSensitive(text).cues.hairColorId, id, reason: text);
      });
      final both = stripSensitive('uzun kızıl saçlı');
      expect(both.cues.hairId, 'hair.uzun');
      expect(both.cues.hairColorId, 'haircolor.kizil');
      expect(both.text, isNot(contains('uzun')));
    });

    test('tür uyumsuz ipucu yok sayılır', () {
      final cues = stripSensitive('kel, bıyıklı').cues;
      final resolved = ResolvedLocalAvatar.resolve(
        catalog: AvatarCatalog.current,
        session: AvatarLocalFields(
          figureId: 'figure.kadin',
          hairId: cues.hairId,
          facialHairId: cues.facialHairId,
        ),
      )!;
      expect(resolved.hairId, isNot('hair.dazlak'));
      expect(resolved.facialHairId, 'beard.yok');
    });
  });

  group('kendini anlatan cinsiyet ve kılık sözcükleri yalnız çıkarılır', () {
    test('cinsiyet beyanı çıkarılır; kişi türüne çevrilmez', () {
      for (final (text, gone) in [
        ('Kadınım, kitap okurum', 'Kadınım'),
        ('Ben bir erkeğim ve kitap okurum', 'erkeğim'),
        ('Ev kadınıyım, bahçe severim', 'kadınıyım'),
        ('Ben kızım, resim yaparım', 'kızım'),
        ('Resim yapan bir kızım.', 'kızım'),
        ('Oğlanım, top oynarım', 'Oğlanım'),
        ('Bir erkek çocuğuyum, top severim', 'erkek'),
        ('Kız çocuğuyum', 'Kız'),
        ('Cinsiyetim kadın, kitap okurum', 'kadın'),
      ]) {
        final result = stripSensitive(text);
        expect(result.text, isNot(contains(gone)), reason: text);
        expect(
          result.categories,
          contains(AvatarSensitiveCategory.gender),
          reason: text,
        );
        expect(result.cues.figureId, isNull, reason: text);
        expect(result.cues.isEmpty, isTrue, reason: text);
      }
    });

    test('çarşaf, ferace, peçe, sarık ve "kapalıyım" çıkarılır', () {
      for (final (text, gone) in [
        ('Çarşaflıyım, kitap okurum', 'Çarşaflı'),
        ('Kara çarşaf giyerim', 'çarşaf'),
        ('Çarşaf giyiyorum', 'Çarşaf'),
        ('Feraceli olsun', 'Ferace'),
        ('Peçeli olsun', 'Peçe'),
        ('Sarıklı olsun', 'Sarık'),
        ('Sarık takarım', 'Sarık'),
        ('Kapalıyım, bahçe severim', 'Kapalı'),
        ('Kapalı bir kadınım', 'Kapalı'),
      ]) {
        final result = stripSensitive(text);
        expect(result.text, isNot(contains(gone)), reason: text);
        expect(result.categories, isNotEmpty, reason: text);
        expect(result.cues.figureId, isNull, reason: text);
      }
    });

    test('yanlış pozitif yok', () {
      for (final text in [
        'Kız öğrencilere ders veririm',
        'Yatak çarşafı dikerim',
        'Kapalı alan sevmem',
        'Kızım 8 yaşında',
        'Kızım kitap okur',
        '8 yaşındaki kızım',
        'Bir oğlum bir kızım var',
        'Kadın doğum uzmanıyım',
        'Erkek kardeşim top oynar',
        'Oğlum resim yapar',
        'Peçete koleksiyonu yaparım',
        'Sarıkamış gezisini severim',
        'Çarşaf dikerim',
      ]) {
        final result = stripSensitive(text);
        expect(result.removedAnything, isFalse, reason: text);
        expect(result.text, text);
      }
    });
  });

  group('tutarlılık', () {
    test('eşlenen her kimlik katalog v1\'de bulunur ve doğru yuvadadır', () {
      final catalog = AvatarCatalog.current;
      for (final id in AvatarCueLexicon.allMappedIds) {
        expect(catalog.contains(id), isTrue, reason: id);
      }
    });

    test('eşleme tabloları dolu', () {
      expect(AvatarCueLexicon.skinAdjectives, isNotEmpty);
      expect(AvatarCueLexicon.hairAdjectives, isNotEmpty);
      expect(AvatarCueLexicon.beardAdjectives, isNotEmpty);
    });

    test('yakalanan tercihler çözülmüş alanlara uygulanır', () {
      final result = stripSensitive('Başörtülü, uzun saçlı, esmer');
      // Kişi türü metinden gelmez: seçicideki seçim ayrıca verilir.
      final local = AvatarLocalFields(
        figureId: 'figure.kadin',
        skinToneId: result.cues.skinToneId,
        hairId: result.cues.hairId,
        headwearId: result.cues.headwearId,
      );
      final resolved = ResolvedLocalAvatar.resolve(
        catalog: AvatarCatalog.current,
        session: local,
      )!;
      expect(resolved.headwearId, 'headwear.basortusu');
      expect(resolved.hairId, 'hair.uzun');
      expect(resolved.skinToneId, 'skin.t4');
    });

    test('hassas olmayan metinde tercih yok', () {
      final result = stripSensitive('Kitap okumayı ve bahçeyi severim');
      expect(result.cues.isEmpty, isTrue);
      expect(result.removedAnything, isFalse);
      expect(result.text, 'Kitap okumayı ve bahçeyi severim');
    });
  });
}
