/// Kukla katalog ve sorular (dinî bilgi içermez).
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/content_pack_writer.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

/// Test sonunda silinen geçici klasör.
Directory tempDirectory() {
  final directory = Directory.systemTemp.createTempSync('ilim_offline_data');
  addTearDown(() => directory.deleteSync(recursive: true));
  return directory;
}

/// [directory] içindeki [name] dosyası.
File fileIn(Directory directory, [String name = 'content.db']) =>
    File(p.join(directory.path, name));

/// İki gruplu kukla katalog.
TopicCatalog dummyCatalog() => TopicCatalog(
  groups: const [
    TopicGroup(id: 'kukla', name: 'Kukla Grup', order: 0, icon: 'simge'),
    TopicGroup(id: 'ornek', name: 'Örnek Grup', order: 1),
  ],
  topics: const [
    Topic(
      id: 'kukla.ilk',
      groupId: 'kukla',
      name: 'İlk Konu',
      order: 0,
      minLevel: AgeLevel.fidan,
      icon: 'simge',
    ),
    Topic(
      id: 'ornek.iki',
      groupId: 'ornek',
      name: 'İkinci Konu',
      order: 1,
      minLevel: AgeLevel.genc,
    ),
  ],
  aliases: const {
    'kukla': ['Kukla'],
    'kukla.ilk': ["İlk'in adı", 'birinci', 'birinci'],
    'ornek.iki': ['ikinci'],
  },
);

/// Kukla kaynaklı, hadis ve ayet künyesi olan soru.
Question fullQuestion() => Question(
  id: 'kukla-0001',
  topicId: 'kukla.ilk',
  levels: const [AgeLevel.filiz, AgeLevel.yetiskin],
  difficulty: Difficulty.medium,
  text: 'IŞIK kukla sorusu hangisi?',
  choices: const ['Kukla A', 'Kukla B', 'Kukla C'],
  answerIndex: 2,
  explanation: 'Kukla açıklama.',
  explanationSimple: 'Sade kukla.',
  sources: const [
    SourceRef(title: 'Kukla Eser', locator: 's. 1'),
    SourceRef(
      title: 'Başka Eser',
      publisher: 'Kukla Yayın',
      url: 'https://example.org/kukla',
    ),
  ],
  hadith: const HadithRef(
    collection: 'Kukla Derleme',
    number: '1',
    numbering: 'kukla',
    grade: HadithGrade.sahih,
    grader: 'Kukla Kişi',
    translationSource: 'Kukla Tercüme',
  ),
  ayah: const AyahRef(
    surah: 'Kukla',
    ayah: '1-2',
    translationSource: 'Kukla Meal',
  ),
  tags: const ['kukla-etiket'],
  status: QuestionStatus.approved,
  version: 3,
);

/// En az alanlı kukla soru; [fullQuestion] ile aynı eseri paylaşır.
Question plainQuestion() => Question(
  id: 'ornek-0001',
  topicId: 'ornek.iki',
  levels: const [AgeLevel.genc],
  difficulty: Difficulty.hard,
  text: 'Örnek soru metni',
  choices: const ['Evet', 'Hayır'],
  answerIndex: 0,
  explanation: 'Örnek açıklama.',
  sources: const [SourceRef(title: 'Kukla Eser', locator: 's. 9')],
  status: QuestionStatus.draft,
  version: 1,
);

/// Üç grupta ikişer konulu kukla katalog (denge testleri için).
TopicCatalog balancedCatalog() => TopicCatalog(
  groups: [
    for (final (index, group) in _balancedGroups.indexed)
      TopicGroup(id: group, name: 'Grup $group', order: index),
  ],
  topics: [
    for (final (index, id) in balancedTopicIds.indexed)
      Topic(
        id: id,
        groupId: id.split('.').first,
        name: 'Konu $index',
        order: index,
        minLevel: AgeLevel.fidan,
      ),
  ],
);

const List<String> _balancedGroups = ['bir', 'iki', 'uc'];

/// [balancedCatalog] alt konu kimlikleri.
const List<String> balancedTopicIds = [
  'bir.a',
  'bir.b',
  'iki.a',
  'iki.b',
  'uc.a',
  'uc.b',
];

/// Her konuda her zorluktan üç soru (54 soru). Numarası 0 olanlar fidan ve
/// filiz, diğerleri filiz ve üstü seviyededir.
List<Question> balancedQuestions() => [
  for (final topicId in balancedTopicIds)
    for (final difficulty in Difficulty.concrete)
      for (var n = 0; n < 3; n++)
        Question(
          id: '$topicId-${difficulty.name}-$n',
          topicId: topicId,
          levels: n == 0
              ? const [AgeLevel.fidan, AgeLevel.filiz]
              : const [AgeLevel.filiz, AgeLevel.genc, AgeLevel.yetiskin],
          difficulty: difficulty,
          text: 'Kukla soru $topicId ${difficulty.name} $n',
          choices: const ['Kukla A', 'Kukla B'],
          answerIndex: 0,
          explanation: 'Kukla açıklama.',
          status: QuestionStatus.approved,
          version: 1,
        ),
];

/// Verilen içerikle paket yazar ve salt okunur açar; test sonunda kapatır.
Future<ContentDatabase> openPack(
  TopicCatalog catalog,
  List<Question> questions,
) async {
  final directory = Directory.systemTemp.createTempSync('ilim_offline_data');
  final file = fileIn(directory);
  await const ContentPackWriter().write(
    file,
    catalog: catalog,
    questions: questions,
    packVersion: '9.9.9',
    dev: false,
  );
  final database = ContentDatabase.openReadOnly(file);
  // Kapatma ile silme aynı geri çağrıda: Windows açık dosyayı sildirmez.
  addTearDown(() async {
    await database.close();
    directory.deleteSync(recursive: true);
  });
  return database;
}

/// Uygulamayla gelen paket dosyalarının bellek içi karşılığı.
final class FakeAssets {
  /// Ada göre dosyalar.
  final Map<String, Uint8List> files = {};

  /// Okunan adlar, sırayla.
  final List<String> reads = [];

  /// Gerçek yazıcıyla üretilmiş paket ve bildirimi.
  static Future<FakeAssets> pack({
    String version = '1.0.0',
    bool dev = false,
    List<Question>? questions,
  }) async {
    final directory = Directory.systemTemp.createTempSync('ilim_offline_data');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = fileIn(directory);
    final content = questions ?? [fullQuestion(), plainQuestion()];
    await const ContentPackWriter().write(
      file,
      catalog: dummyCatalog(),
      questions: content,
      packVersion: version,
      dev: dev,
    );
    final assets = FakeAssets()
      ..files[contentDbFileName] = file.readAsBytesSync();
    assets._setManifest(
      ContentPackManifest(
        packVersion: version,
        schemaVersion: contentSchemaVersion,
        questionCount: content.length,
        sha256: '${sha256.convert(assets.files[contentDbFileName]!)}',
        createdAt: DateTime.utc(2026),
        dev: dev,
      ).toJson(),
    );
    return assets;
  }

  /// [PackAssetReader] uygulaması.
  Future<Uint8List?> read(String name) async {
    reads.add(name);
    return files[name];
  }

  /// Geçerli bildirim.
  ContentPackManifest get manifest => ContentPackManifest.fromJson(_json);

  /// Bildirimin [changes] alanlarını değiştirir.
  void writeManifest(Map<String, Object?> changes) =>
      _setManifest({..._json, ...changes});

  /// Paket dosyasını değiştirir ve bildirimin özetini ona uydurur.
  void replacePack(Uint8List bytes) {
    files[contentDbFileName] = bytes;
    writeManifest({'sha256': '${sha256.convert(bytes)}'});
  }

  /// Paket üzerinde [sql] çalıştırır; [directory] çalışma klasörüdür.
  void alterPack(String sql, {required Directory directory}) {
    final file = fileIn(directory)..writeAsBytesSync(files[contentDbFileName]!);
    sqlite3.open(file.path)
      ..execute(sql)
      ..close();
    replacePack(file.readAsBytesSync());
  }

  Map<String, Object?> get _json =>
      jsonDecode(utf8.decode(files[manifestFileName]!)) as Map<String, Object?>;

  void _setManifest(Map<String, Object?> json) => files[manifestFileName] =
      Uint8List.fromList(utf8.encode(jsonEncode(json)));
}
