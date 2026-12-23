import 'dart:convert';

import 'repo.dart';

/// `test/fixtures/scoring_v2_vectors.json` (uygulama ve Dal 2 sunucusunun
/// ortak puanlama vektörleri).
final Map<String, Object?> scoringVectors = jsonDecode(
  repoFile('packages/ilim_core/test/fixtures/scoring_v2_vectors.json'),
) as Map<String, Object?>;

/// Vektör dosyasındaki bir listeyi (nesne dizisi) okur.
List<Map<String, Object?>> vectorList(String key) =>
    (scoringVectors[key]! as List<Object?>).cast<Map<String, Object?>>();
