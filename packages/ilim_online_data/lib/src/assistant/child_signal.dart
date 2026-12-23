/// Çocuk işareti, politika sürümü 2 (B6-D3; ADR 0023 §9, B6 planı §2.2).
///
/// Yetişkin profilde yazılan komut, yazanın kendisinin 18 yaşından küçük
/// olduğunu söylüyorsa istek sunucuya **hiç gitmez**; kural sonucu kullanılır
/// ve kartın altında "cihazında anlaşıldı" notu gösterilir.
///
/// **Kural tek kaynaktadır:** `ilim_core` `hasAvatarChildSignal` (sunucu ve
/// istemci aynı işlevi çağırır). Sayılanlar: birinci şahıs 1–17 yaş,
/// "ilkokuldayım", "ortaokuldayım", "anaokulundayım" ve birinci şahısla
/// söylenen 1–12. sınıf öğrenciliği (yükseköğretim bağlamı hariç).
/// "öğretmenim" (meslek), tek başına "3. sınıftayım" ve "lisedeyim" işaret
/// **değildir**.
///
/// Kalıp tabanlıdır ve **mutlak güvence vermez**. Sonuç yalnız evet/hayırdır;
/// eşleşen parça döndürülmez, hiçbir şey saklanmaz ya da loglanmaz.
library;

import 'package:ilim_core/ilim_core.dart' show hasAvatarChildSignal;

/// [text] yazanın kendisinin 18 yaşından küçük olduğunu söylüyor mu
/// (politika sürümü `kChildSignalPolicyVersion`).
bool hasChildSignal(String text) => hasAvatarChildSignal(text);

/// Katlanmış [word] birinci şahıs okul/sınıf sözcüğü mü ("sınıfım",
/// "sınıftayım", "okulumdaki", "ilkokuldayım", "lisedeyim").
///
/// Bu bir çocuk işareti **değildir**: veri en aza indirme için istemci
/// temizleyicisinin gönderilecek metinden sildiği sözcüklerdir. "öğretmenim"
/// meslek bildirdiği için listede yoktur (politika sürümü 2).
bool isFirstPersonSchoolWord(String word) =>
    _firstPersonSchoolPrefixes.any(word.startsWith) ||
    _levelCopula.hasMatch(word);

const List<String> _firstPersonSchoolPrefixes = [
  'sinifim', // sınıfım, sınıfımda, sınıfımdaki, sınıfımız …
  'siniftayi', // sınıftayım, sınıftayız
  'sinifindayi', // sınıfındayım
  'okulum', // okulum, okulumda, okulumdaki, okulumuz …
];

/// "ilkokuldayım", "ortaokuldayız", "anaokulundayım", "lisedeyim".
final RegExp _levelCopula = RegExp(
  r'^(?:ilkokul|ortaokul|anaokul|anaokulun|lise)(?:da|de)(?:yim|yiz)$',
);
