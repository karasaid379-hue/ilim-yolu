/// Çevrimiçi anlamada sunucuya gidilip gidilmeyeceğinin ortak kararları (B5;
/// ADR 0024 §8.2, §8.9, §8.10).
///
/// Uygulamadaki `LlmIntentParser` ve ölçüm aracı (`tool/niyet_olcum.dart`)
/// aynı fonksiyonları kullanır: ölçümün birleşik sütunu kullanıcının gördüğü
/// sonuçtur.
library;

import 'package:ilim_core/ilim_core.dart'
    show IntentParseResult, RefusalReason, Refused, Unclear;

import 'pii_scrubber.dart';

/// Kural sonucu sunucuya gidilmeden kesin mi (ADR 0024 §8.10).
///
/// Kesin retler (`fetva`, `personal_data`, `inappropriate`): politika ve
/// anlama uçları çağrılmaz, metin cihazdan çıkmaz. `knowledge_question` ve
/// `off_topic` retlerinde model de sorulur; bu yalnız ret **nedenini**
/// değiştirebilir, ret hiçbir koşulda geri alınmaz (`IntentMerger`).
bool isRuleResultFinal(IntentParseResult rule) =>
    rule is Refused &&
    switch (rule.reason) {
      RefusalReason.fetva ||
      RefusalReason.personalData ||
      RefusalReason.inappropriate => true,
      RefusalReason.knowledgeQuestion || RefusalReason.offTopic => false,
    };

/// İstemci temizleyicisi çağrıyı [reason] nedeniyle engellediğinde
/// kullanılacak sonuç.
///
/// Engelin nedeni kişisel veriyse ve kural isteği anlamadıysa sonuç
/// `refuse`/`personal_data` olur: kullanıcı kişisel bilgi yazmaması gerektiğini
/// görür. Kural başka bir sonuç verdiyse (yarışma isteği ya da ret) o kalır.
/// Öteki engellerde (çocuk işareti dahil) kural sonucu birebirdir.
IntentParseResult resultWhenBlocked(
  IntentParseResult rule,
  ScrubBlockReason reason,
) => reason == ScrubBlockReason.personalData && rule is Unclear
    ? Refused(reason: RefusalReason.personalData)
    : rule;
