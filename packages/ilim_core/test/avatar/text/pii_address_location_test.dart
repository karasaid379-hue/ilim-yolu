import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('adres (AvatarPiiCategory.address)', () {
    test('yakalanır', () {
      for (final text in [
        'Gül Sokak No 5',
        'Atatürk Caddesi üzerinde',
        'Çiçek Mahallesi',
        'Yıldız Sokağı',
        'Menekşe Bulvarı',
        'adresim burası',
        'adresimiz belli',
        'Çankaya Mah. 5. sokak',
        'daire 4',
        'kat 3 daire 5',
        'posta kodu 06000',
        'no: 12',
        'numara 7',
        'ADRESİM',
        'Gül Cd. 5',
        'ABC Apt. 5',
      ]) {
        expectPii(text, AvatarPiiCategory.address);
      }
    });

    test('yakalanmaz: sokak hayvanları, genel sözcükler', () {
      for (final text in [
        'Sokak hayvanlarını severim',
        'Mahalle maçı yapmayı severim',
        'Caddede yürümeyi severim',
        'Bahçeyle uğraşıyorum',
        'Kitap okurum',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.address)),
          reason: text,
        );
      }
    });
  });

  group('konum (AvatarPiiCategory.location)', () {
    test('kesme işaretiyle ek almış il adı', () {
      for (final text in [
        "Malatya'da yaşıyorum",
        "İstanbul'dan geliyorum",
        "Ben Ankara'dayım",
        "MALATYA'DA yaşıyorum",
        "Kayseri'de doğdum",
        "İzmir'de çalışıyorum",
      ]) {
        expectPii(text, AvatarPiiCategory.location);
      }
    });

    test('il adı büyük harfle, cümle ortasında', () {
      expectPii('Ben Malatya yaşıyorum', AvatarPiiCategory.location);
    });

    test('dolaylı konum sözcükleri', () {
      for (final text in [
        'memleketim güzel',
        'Memleketimde bahçe var',
        'ikametgahım yakın',
        'semtim sessiz',
        'mahallemde kitap okurum',
        'sokağımızda kedi var',
        'sitemiz büyük',
        'apartmanım eski',
        'MEMLEKETİM',
      ]) {
        expectPii(text, AvatarPiiCategory.location);
      }
    });

    test('yakalanmaz', () {
      for (final text in [
        'Rize çayı severim',
        'Van kedisi severim',
        'Doğa yürüyüşü yaparım',
        'Kitap okuyorum',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.location)),
          reason: text,
        );
      }
    });
  });
}
