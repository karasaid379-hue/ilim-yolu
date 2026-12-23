/// İçerik depoları (content.db'nin arayüzleri).
library;

import 'question.dart';
import 'question_selection.dart';
import 'topic.dart';

/// Soru bankası.
abstract interface class QuestionRepository {
  /// [criteria] için dengeli, tekrarsız sorular; yetmiyorsa olan kadarı.
  Future<List<Question>> pick(QuestionCriteria criteria);

  /// Seviye, zorluk ve konu süzgecine uyan soru sayısı
  /// (`count` ve son turlar dikkate alınmaz). [pick] ile aynı süzgeci
  /// kullanır: `pick(c).length == min(c.count, count(c))`.
  Future<int> count(QuestionCriteria criteria);

  /// Kimlikleri verilen sorular, verilen sırayla; bulunmayanlar atlanır.
  Future<List<Question>> byIds(List<String> ids);

  /// Soru metni ve konu adında Türkçe duyarsız arama.
  Future<List<Question>> search(String query, {int limit = 20});
}

/// Konu ağacı deposu.
abstract interface class ContentRepository {
  /// Konular, takma adlar ve en küçük seviyeler.
  Future<TopicCatalog> topicCatalog();
}
