/// Konu ağacı deposu (content.db).
library;

import 'package:ilim_core/ilim_core.dart';

import 'content_database.dart';

/// [ContentRepository] uygulaması.
final class DriftContentRepository implements ContentRepository {
  /// Bir depo oluşturur.
  DriftContentRepository(this._database);

  final ContentDatabase _database;

  @override
  Future<TopicCatalog> topicCatalog() async {
    final rows = await _database.select(_database.topics).get();
    // Takma adlar paketteki yazım sırasıyla okunur.
    final aliasRows = await _database
        .customSelect(
          'SELECT topic_id, alias FROM topic_aliases ORDER BY rowid',
        )
        .get();
    final aliases = <String, List<String>>{};
    for (final row in aliasRows) {
      aliases
          .putIfAbsent(row.read<String>('topic_id'), () => [])
          .add(row.read<String>('alias'));
    }
    // Grup satırında parent_id boştur.
    return TopicCatalog(
      groups: [
        for (final row in rows)
          if (row.parentId == null)
            TopicGroup(
              id: row.id,
              name: row.name,
              order: row.sortOrder,
              icon: row.icon,
            ),
      ],
      topics: [
        for (final row in rows)
          if (row.parentId != null)
            Topic(
              id: row.id,
              groupId: row.groupId,
              name: row.name,
              order: row.sortOrder,
              minLevel: AgeLevel.values[row.minLevel!],
              icon: row.icon,
            ),
      ],
      aliases: aliases,
    );
  }
}
