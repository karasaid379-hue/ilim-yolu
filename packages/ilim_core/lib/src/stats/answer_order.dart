/// Cevap sırasının tek tanımı: `answered_at, run_id, idx` (profil ayrımlı).
///
/// `answered_at` turun bitiş anıdır. "İlk cevap" ve "son cevap" bu sırayla
/// bulunur; SQL karşılıkları aynı üçlüyü kullanır.
library;

import '../user/models.dart';

/// [profileId]'nin turları, `(finishedAt, runId)` sırasıyla.
List<FinishedRound> chronologicalRounds(
  Iterable<FinishedRound> rounds, {
  required int profileId,
}) =>
    rounds.where((round) => round.profileId == profileId).toList()
      ..sort((a, b) {
        final byTime = a.finishedAt.compareTo(b.finishedAt);
        return byTime != 0 ? byTime : a.runId.compareTo(b.runId);
      });

/// Turun cevapları `idx` sırasıyla.
List<RoundAnswerRecord> answersInOrder(FinishedRound round) =>
    [...round.answers]..sort((a, b) => a.index.compareTo(b.index));
