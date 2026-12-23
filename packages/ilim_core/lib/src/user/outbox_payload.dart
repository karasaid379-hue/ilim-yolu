/// Giden kutusu yükü (sürüm 2).
library;

import 'dart:convert';

import 'models.dart';

/// Biten turun giden kutusundaki olay türü.
const String roundFinishedOutboxKind = 'round_finished';

/// Giden kutusu yükünün sürümü.
///
/// - 1: tur bilgisi ve cevaplar.
/// - 2: turun puanlama ayarı (`scoring_version`, `guarantee_percent`,
///   `penalty_enabled`, `streak_step`, `streak_cap`) ile bilgi amaçlı
///   `penalty_points` ve `average_response_ms` eklendi (karar 15).
const int outboxPayloadVersion = 2;

/// Bitmiş turu giden kutusu JSON'una çevirir.
///
/// Yükte ad, yaş, seviye ve puan (ham, bonus, toplam) yoktur: kişisel veri
/// cihazdan çıkmaz, puanı sunucu cevaplar, süreler ve turun puanlama
/// ayarından yeniden hesaplar (`docs/03-puanlama-ve-siralama.md` §5–6).
/// Yaş yerine yalnız garanti payı `c` yazılır; `guarantee_percent = 80`,
/// kullanıcının 10 yaş ve altında olduğunu ele verir (Dal 2 gizlilik
/// denetimine not). `config.penalty` v1 uyumu için kalır;
/// `penalty_enabled` ile aynı değeri taşır. Boş değerli alanların anahtarı
/// yine yazılır (`null`).
String encodeRoundPayload(FinishedRound round) => jsonEncode({
  'v': outboxPayloadVersion,
  'run_id': round.runId,
  'profile_id': round.profileId,
  'config': {
    'topics': round.topicIds.toList()..sort(),
    'difficulty': round.difficulty.name,
    'question_count': round.questionCount,
    'penalty': round.penaltyEnabled,
  },
  'mode': round.mode.name,
  'source': round.source.name,
  'pack_version': round.packVersion,
  'started_at': round.startedAt.toUtc().toIso8601String(),
  'finished_at': round.finishedAt.toUtc().toIso8601String(),
  'paused': round.paused,
  'scoring_version': round.scoringVersion,
  'guarantee_percent': round.guaranteePercent,
  'penalty_enabled': round.penaltyEnabled,
  'streak_step': round.streakStep,
  'streak_cap': round.streakCap,
  'penalty_points': round.penaltyPoints,
  'average_response_ms': round.averageResponseMs,
  'answers': [
    for (final answer in round.answers)
      {
        'idx': answer.index,
        'question_id': answer.questionId,
        'choice': answer.choice,
        'reading_ms': answer.readingMs,
        'answer_ms': answer.answerMs,
      },
  ],
});
