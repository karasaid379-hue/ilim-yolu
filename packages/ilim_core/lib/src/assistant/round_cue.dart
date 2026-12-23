/// Yarışma sözcüğü denetimi: `RuleBasedIntentParser`'ın kullandığı tek
/// sözcük listesi (ADR 0024 §8.1).
///
/// Dal 2'nin birleştiricisi, kural ayrıştırıcısının `create_round` sonucunun
/// metindeki açık bir yarışma isteğinden mi ("soru sor", "yarışma hazırla")
/// yoksa yalnız konu ya da ayar bulunmasından mı (varsayılan) geldiğini
/// ayırmak için [hasExplicitRoundCue]'yu kullanır. Sözcük listesi yalnız
/// buradadır; ayrıştırıcı da aynı denetimi kullanır.
library;

import 'text/turkish_tokens.dart';

const Set<String> _quizVerbs = {
  'sor',
  'sorar',
  'sorsana',
  'sorsan',
  'sorabilir',
  'sorabilirmisin',
  'sorarmisin',
};

const List<String> _quizPrefixes = [
  'soru',
  'yarisma',
  'hazirla',
  'olustur',
  'baslat',
  'test',
  'quiz',
  'sinav',
];

/// Katlanmış ([tokenize] çıktısı) bir sözcük yarışma sözcüğü mü: "sor" fiil
/// biçimleri ya da "soru", "yarışma", "hazırla", "oluştur", "başlat",
/// "test", "quiz", "sınav" önekleri.
bool isRoundCueToken(String token) =>
    _quizVerbs.contains(token) ||
    // "sorumlu muyum" bir hüküm sorusudur, soru isteği değil.
    !token.startsWith('soruml') && _quizPrefixes.any(token.startsWith);

/// [text] açık bir yarışma isteği sözcüğü içeriyor mu. Kural ayrıştırıcısı
/// ile aynı normalleştirme, parçalama ve sözcük listesi kullanılır; metin
/// saklanmaz.
bool hasExplicitRoundCue(String text) => tokenize(text).any(isRoundCueToken);
