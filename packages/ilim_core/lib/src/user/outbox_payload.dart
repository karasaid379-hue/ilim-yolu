/// Giden kutusu yükü (sürüm 1).
library;

import 'dart:convert';

import 'models.dart';

/// Biten turun giden kutusundaki olay türü.
const String roundFinishedOutboxKind = 'round_finished';

/// Giden kutusu yükünün sürümü.
const int outboxPayloadVersion = 1;

/// Bitmiş turu giden kutusu JSON'una çevirir.
///
/// Yükte ad, yaş, seviye ve puan yoktur: kişisel veri cihazdan çıkmaz,
/// puanı sunucu cevaplar ve sürelerden yeniden hesaplar
/// (`docs/03-puanlama-ve-siralama.md` §5–6).
String encodeRoundPayload(FinishedRound round) => jsonEncode({
  'v': outboxPayloadVersion,
  'run_id': round.runId,
  'profile_id': round.profileId,
  'config': {
    'topics': round.topicIds.toList()..sort(),
    'difficulty': round.difficulty.name,
    'question_count': round.questionCount,
    'penalty': round.penalty,
  },
  'mode': round.mode.name,
  'source': round.source.name,
  'pack_version': round.packVersion,
  'started_at': round.startedAt.toUtc().toIso8601String(),
  'finished_at': round.finishedAt.toUtc().toIso8601String(),
  'paused': round.paused,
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
