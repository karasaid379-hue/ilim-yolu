import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('konu kataloğunu paketten aynen okur', () async {
    final source = dummyCatalog();
    final repository = DriftContentRepository(await openPack(source, const []));

    final catalog = await repository.topicCatalog();

    expect(catalog.groups, source.groups);
    expect(catalog.topics, source.topics);
    // Yinelenen takma ad pakete bir kez yazılır; sıra korunur.
    expect(catalog.aliases, {
      'kukla': ['Kukla'],
      'kukla.ilk': ["İlk'in adı", 'birinci'],
      'ornek.iki': ['ikinci'],
    });
  });

  test('boş katalog okunur', () async {
    final repository = DriftContentRepository(
      await openPack(
        TopicCatalog(groups: const [], topics: const []),
        const [],
      ),
    );

    final catalog = await repository.topicCatalog();

    expect(catalog.groups, isEmpty);
    expect(catalog.topics, isEmpty);
  });
}
