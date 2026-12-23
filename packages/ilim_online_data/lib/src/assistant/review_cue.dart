/// Metinde yanlışların tekrarına işaret eden bir ipucu var mı (B5; ADR 0024
/// §8.7).
///
/// Bu bir **niyet tanıyıcı değildir**: tek başına sonucu tekrara çevirmez.
/// Model `review_mistakes`, kural ise açık bir yarışma isteği (konu, sayı …)
/// dediğinde modelin okumasının metinde dayanağı olup olmadığını denetler.
/// "namazdan 20 soru sor" gibi sıradan bir istekte ipucu yoktur; model yanılsa
/// bile yarışma isteği tekrara dönmez.
///
/// Bu yüzden bilerek geniştir: fiil listesi yerine birinci şahıs geçmiş
/// sıfat-fiil ekine bakar ("takıldığım", "bilemediklerim", "kaçırdığımız"),
/// ayrıca yetersizlik ekine ("bilemedi…", yazım hatalarıyla) ve "yanlış",
/// "hata", "eksik", "tekrar" köklerine. "yine", "bir daha", "yeniden" tek
/// başına ipucu sayılmaz: "yine namazdan 20 soru sor" yeni bir yarışmadır.
/// "bildiğim", "sevdiğim", "çalıştığım" gibi konu seçimi anlatan biçimler de
/// sayılmaz.
library;

import 'package:ilim_core/ilim_core.dart' show normalizeForSearch;
import 'package:ilim_online_contracts/ilim_online_contracts.dart'
    show normalizeAssistantText;

/// Katlanmış kökler; "yanl" ve "ynl" yaygın yazım hatalarını da kapsar.
const List<String> _stems = ['yanl', 'ynl', 'hata', 'eksik', 'tekrar'];

/// "-dığım", "-tığımız", "-dıklarım", "-diklerimiz" (katlanmış).
final RegExp _ownPastAction = RegExp('[dt][iu](?:g[iu]m|kl[ae]r[iu]m)');

/// Yanlış anlatmayan, konu seçimi anlatan "-dığım" biçimleri.
final RegExp _topicChoice = RegExp(
  '^(?:bildi|sevdi|isted|calisti|ogrendi|okudu|sectig)',
);

/// "bilemedi…", "yapamadı…" ("ramadan" hariç).
final RegExp _failedAttempt = RegExp('(?<!^r)[ae]m[ae]d');

/// [text] kullanıcının önceki denemelerinden ya da tekrardan söz ediyor mu.
/// Metin saklanmaz.
bool hasReviewCue(String text) =>
    normalizeForSearch(normalizeAssistantText(text))
        .split(' ')
        .any(
          (word) =>
              _stems.any(word.startsWith) ||
              _ownPastAction.hasMatch(word) && !_topicChoice.hasMatch(word) ||
              _failedAttempt.hasMatch(word),
        );
