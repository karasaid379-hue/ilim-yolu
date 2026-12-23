import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('alakasız metin', () {
    test('kişisel ya da hassas bilgi içermez, anlamlıdır', () {
      for (final text in [
        'Mavi bir gökyüzü ve bulut motifi isterim',
        'Sade bir avatar, kitap ve çay sevgisi',
        'Rengarenk bir kelebek',
        'Spor ve müzik',
        'Oyun oynamayı severim ve resim yaparım',
        'Yeşil doğa ve yürüyüş',
      ]) {
        expectNoPii(text);
        expectNotSensitive(text);
        expect(hasAvatarChildSignal(text), isFalse);
        expect(isMeaningful(stripSensitive(text).text), isTrue, reason: text);
      }
    });

    test('boş ve yalnız boşluk', () {
      expectNoPii('');
      expectNoPii('   \n\t ');
      expectNotSensitive('');
      expect(isMeaningful(''), isFalse);
      expect(isMeaningful('   '), isFalse);
    });

    test('yalnız noktalama ve rakam', () {
      expectNoPii('...!!!');
      expect(isMeaningful('...!!!'), isFalse);
      expect(isMeaningful('123 456'), isFalse);
    });

    test('Emoji ve Latin dışı yazı kural yaymaz', () {
      expectNoPii('😀 🎨 kitap');
      expectNoPii('привет мир');
    });
  });
}
