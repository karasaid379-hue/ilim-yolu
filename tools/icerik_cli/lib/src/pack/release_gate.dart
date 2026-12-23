/// Yayın eşikleri (`build --release`). Sayım kuralları: docs/04 ve ADR 0028.
library;

import 'package:ilim_core/ilim_core.dart';

import '../validate/metin_kurallari.dart';
import '../validate/soru_kurallari.dart';

/// En az toplam onaylı soru.
const int minApprovedTotal = 300;

/// Her ana grupta en az soru.
const int minPerGroup = 40;

/// Zorluk başına en az soru.
const Map<Difficulty, int> minPerDifficulty = {
  Difficulty.easy: 90,
  Difficulty.medium: 90,
  Difficulty.hard: 60,
};

/// Her grup × zorluk hücresinde en az soru.
const int minPerCell = 8;

/// Fidan ve Filiz seviyelerinin her birinde en az soru.
const int minPerChildLevel = 40;

/// Fidan veya Filiz'e uygun en az benzersiz soru.
const int minChildUnion = 120;

/// Fidan sorusunda en çok şık.
const int fidanMaxChoices = 3;

/// [approved] (yalnız onaylı) kümesinin karşılamadığı her koşul için bir
/// satır. Boş liste yayına uygun demektir.
List<String> releaseProblems(
  List<ParsedQuestion> approved,
  TopicCatalog catalog,
) {
  final problems = <String>[];
  void quota(String name, int count, int minimum) {
    if (count < minimum) {
      problems.add('yayın eşiği: $name $count/$minimum');
    }
  }

  quota('toplam onaylı soru', approved.length, minApprovedTotal);
  // Her sorunun tek konusu, dolayısıyla tek ana grubu vardır.
  final byGroup = {
    for (final group in catalog.groups)
      group.id: [
        for (final question in approved)
          if (catalog.topicById(question.topicId)?.groupId == group.id)
            question,
      ],
  };
  for (final MapEntry(key: group, value: questions) in byGroup.entries) {
    quota('grup $group', questions.length, minPerGroup);
  }
  for (final MapEntry(key: difficulty, value: minimum)
      in minPerDifficulty.entries) {
    quota(
      'zorluk ${difficulty.contentId}',
      approved.where((q) => q.difficulty == difficulty).length,
      minimum,
    );
  }
  for (final MapEntry(key: group, value: questions) in byGroup.entries) {
    for (final difficulty in minPerDifficulty.keys) {
      quota(
        'hücre $group × ${difficulty.contentId}',
        questions.where((q) => q.difficulty == difficulty).length,
        minPerCell,
      );
    }
  }
  for (final level in const [AgeLevel.fidan, AgeLevel.filiz]) {
    quota(
      'seviye ${level.name}',
      approved.where((q) => q.levels.contains(level)).length,
      minPerChildLevel,
    );
  }
  quota(
    'fidan ∪ filiz (benzersiz)',
    approved
        .where(
          (q) =>
              q.levels.contains(AgeLevel.fidan) ||
              q.levels.contains(AgeLevel.filiz),
        )
        .length,
    minChildUnion,
  );

  for (final question in approved) {
    if (!question.levels.contains(AgeLevel.fidan)) continue;
    final words = wordCount(question.data['soru']! as String);
    if (words > fidanMaxWords) {
      problems.add(
        'fidan sınırı: ${question.id} $words sözcük '
        '(en çok $fidanMaxWords)',
      );
    }
    final choices = (question.data['siklar']! as List<Object?>).length;
    if (choices > fidanMaxChoices) {
      problems.add(
        'fidan sınırı: ${question.id} $choices şık (2–$fidanMaxChoices)',
      );
    }
  }
  return problems;
}
