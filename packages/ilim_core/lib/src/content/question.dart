/// Soru ve kaynak değer sınıfları.
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import 'levels.dart';

/// Sorunun onay durumu.
enum QuestionStatus {
  /// Taslak.
  draft('taslak'),

  /// Editör incelemesinde.
  inReview('inceleme'),

  /// Onaylı.
  approved('onayli'),

  /// Geri çekilmiş.
  withdrawn('geri_cekildi');

  const QuestionStatus(this.contentId);

  /// İçerik dosyalarındaki Türkçe kimlik.
  final String contentId;

  /// İçerik kimliğinden durum; tanınmıyorsa null.
  static QuestionStatus? fromContentId(String id) =>
      values.firstWhereOrNull((status) => status.contentId == id);
}

/// Sorunun dayandığı kaynak.
@immutable
final class SourceRef {
  /// Bir kaynak atfı oluşturur.
  const SourceRef({
    required this.title,
    this.author,
    this.publisher,
    this.year,
    this.url,
    this.license,
    this.locator,
  });

  /// Eser adı.
  final String title;

  /// Yazar.
  final String? author;

  /// Yayınevi.
  final String? publisher;

  /// Basım yılı.
  final int? year;

  /// Bağlantı.
  final String? url;

  /// Lisans.
  final String? license;

  /// Eser içindeki yer (baskı, cilt, sayfa, bölüm).
  final String? locator;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SourceRef &&
          other.title == title &&
          other.author == author &&
          other.publisher == publisher &&
          other.year == year &&
          other.url == url &&
          other.license == license &&
          other.locator == locator;

  @override
  int get hashCode =>
      Object.hash(title, author, publisher, year, url, license, locator);

  @override
  String toString() => 'SourceRef($title)';
}

/// Hadis künyesi.
@immutable
final class HadithRef {
  /// Bir hadis künyesi oluşturur.
  const HadithRef({
    required this.collection,
    required this.number,
    required this.numbering,
    required this.grade,
    required this.grader,
    required this.translationSource,
  });

  /// Hadis eseri.
  final String collection;

  /// Hadis numarası.
  final String number;

  /// Numaralandırma sistemi.
  final String numbering;

  /// Sıhhat derecesi.
  final HadithGrade grade;

  /// Dereceyi veren.
  final String grader;

  /// Türkçe metnin kaynağı.
  final String translationSource;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HadithRef &&
          other.collection == collection &&
          other.number == number &&
          other.numbering == numbering &&
          other.grade == grade &&
          other.grader == grader &&
          other.translationSource == translationSource;

  @override
  int get hashCode => Object.hash(
    collection,
    number,
    numbering,
    grade,
    grader,
    translationSource,
  );

  @override
  String toString() => 'HadithRef($collection $number)';
}

/// Ayet künyesi.
@immutable
final class AyahRef {
  /// Bir ayet künyesi oluşturur.
  const AyahRef({
    required this.surah,
    required this.ayah,
    required this.translationSource,
  });

  /// Sure adı.
  final String surah;

  /// Ayet numarası veya aralığı.
  final String ayah;

  /// Meal kaynağı.
  final String translationSource;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AyahRef &&
          other.surah == surah &&
          other.ayah == ayah &&
          other.translationSource == translationSource;

  @override
  int get hashCode => Object.hash(surah, ayah, translationSource);

  @override
  String toString() => 'AyahRef($surah $ayah)';
}

/// Tek doğru şıklı, 2–4 şıklı soru.
@immutable
final class Question {
  /// Bir soru oluşturur. Koleksiyonlar kopyalanır.
  ///
  /// [difficulty] karışık olamaz; 2–4 şık, geçerli [answerIndex] ve en az bir
  /// seviye gerekir. Aksi halde [ArgumentError].
  factory Question({
    required String id,
    required String topicId,
    required Iterable<AgeLevel> levels,
    required Difficulty difficulty,
    required String text,
    required Iterable<String> choices,
    required int answerIndex,
    required String explanation,
    required QuestionStatus status,
    required int version,
    String? explanationSimple,
    Iterable<SourceRef> sources = const [],
    HadithRef? hadith,
    AyahRef? ayah,
    Iterable<String> tags = const [],
  }) {
    if (difficulty == Difficulty.mixed) {
      throw ArgumentError.value(
        difficulty,
        'difficulty',
        'soru karışık olamaz',
      );
    }
    final levelSet = Set<AgeLevel>.unmodifiable(levels);
    if (levelSet.isEmpty) {
      throw ArgumentError.value(levels, 'levels', 'en az bir seviye gerekir');
    }
    final choiceList = List<String>.unmodifiable(choices);
    if (choiceList.length < 2 || choiceList.length > 4) {
      throw ArgumentError.value(
        choiceList.length,
        'choices',
        '2–4 şık gerekir',
      );
    }
    RangeError.checkValidIndex(answerIndex, choiceList, 'answerIndex');
    return Question._(
      id: id,
      topicId: topicId,
      levels: levelSet,
      difficulty: difficulty,
      text: text,
      choices: choiceList,
      answerIndex: answerIndex,
      explanation: explanation,
      explanationSimple: explanationSimple,
      sources: List.unmodifiable(sources),
      hadith: hadith,
      ayah: ayah,
      tags: List.unmodifiable(tags),
      status: status,
      version: version,
    );
  }

  const Question._({
    required this.id,
    required this.topicId,
    required this.levels,
    required this.difficulty,
    required this.text,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
    required this.explanationSimple,
    required this.sources,
    required this.hadith,
    required this.ayah,
    required this.tags,
    required this.status,
    required this.version,
  });

  /// [level] seviyesinde gösterilecek "Neden?" metni: Fidan ve Filiz'de
  /// editör onaylı sade açıklama varsa o, yoksa [explanation].
  String explanationFor(AgeLevel level) => switch (level) {
    AgeLevel.fidan || AgeLevel.filiz => explanationSimple ?? explanation,
    AgeLevel.genc || AgeLevel.yetiskin => explanation,
  };

  /// Değişmeyen kimlik (`namaz-0001`).
  final String id;

  /// Alt konu kimliği.
  final String topicId;

  /// Uygun seviyeler.
  final Set<AgeLevel> levels;

  /// Zorluk ([Difficulty.mixed] olamaz).
  final Difficulty difficulty;

  /// Soru metni.
  final String text;

  /// Şıklar.
  final List<String> choices;

  /// Doğru şıkkın sıfırdan başlayan sırası.
  final int answerIndex;

  /// Açıklama.
  final String explanation;

  /// Küçük yaşlar için sade açıklama.
  final String? explanationSimple;

  /// Kaynaklar.
  final List<SourceRef> sources;

  /// Hadis künyesi.
  final HadithRef? hadith;

  /// Ayet künyesi.
  final AyahRef? ayah;

  /// Etiketler.
  final List<String> tags;

  /// Onay durumu.
  final QuestionStatus status;

  /// Soru sürümü.
  final int version;

  static const DeepCollectionEquality _equality = DeepCollectionEquality();

  List<Object?> get _values => [
    id,
    topicId,
    levels,
    difficulty,
    text,
    choices,
    answerIndex,
    explanation,
    explanationSimple,
    sources,
    hadith,
    ayah,
    tags,
    status,
    version,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Question && _equality.equals(other._values, _values);

  @override
  int get hashCode => _equality.hash(_values);

  @override
  String toString() => 'Question($id)';
}
