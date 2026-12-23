/// `verify-pack`: derleme çıktısındaki paketin yayına uygunluğu (ADR 0028).
///
/// Yazılı özetlere ve işaretlere güvenmez: dosya özetini ve içerik özetini
/// yeniden hesaplar; kimlik kümesini bildirim, veritabanı ve `content/`
/// onaylıları arasında karşılaştırır. Yayın eşikleri de (`build --release` ile
/// aynı kural) paketin içindeki veritabanından sayılır; kapatılamaz.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/content_pack_writer.dart';
import 'package:path/path.dart' as p;

import '../content_check.dart';
import '../pack/pack_builder.dart';
import '../pack/release_gate.dart';
import '../pack/trial_pack.dart';
import '../validate/soru_kurallari.dart';
import 'zip_reader.dart';

/// Doğrulama sonucu; [problems] boşsa paket kabul edilir.
typedef PackVerification = ({List<String> problems, int questionCount});

const DeepCollectionEquality _deep = DeepCollectionEquality();

/// Hedeften okunan paket dosyaları.
typedef _PackFiles = ({Uint8List manifest, Uint8List database});

/// [target] (klasör, `.apk` ya da `.aab`) içindeki paketi [content] raporuna
/// karşı doğrular.
///
/// [trial] deneme kipidir: paket `trial` işaretli olmalı ve içeriği
/// `content/` onaylılarıyla değil, yapay deneme paketiyle ([buildTrialPack])
/// birebir eşleşmelidir; yayın eşikleri uygulanmaz.
Future<PackVerification> verifyPack(
  String target,
  ContentReport content, {
  bool trial = false,
}) async {
  PackVerification rejected(List<String> problems) =>
      (problems: problems, questionCount: 0);

  final _PackFiles files;
  try {
    files = _readPack(target);
  } on FormatException catch (e) {
    return rejected([e.message]);
  } on FileSystemException catch (e) {
    return rejected(['okunamadı: ${e.message} (${e.path})']);
  }

  final ContentPackManifest manifest;
  try {
    final json = jsonDecode(utf8.decode(files.manifest));
    if (json is! Map<String, Object?>) {
      return rejected(['manifest.json bir nesne değil']);
    }
    manifest = ContentPackManifest.fromJson(json);
  } on FormatException catch (e) {
    return rejected(['manifest.json okunamadı: ${e.message}']);
  }

  final problems = <String>[
    if (manifest.contentHash == null)
      'manifest eski biçimde (contentHash yok); paketi yeniden üretin',
    if (manifest.dev) 'geliştirme paketi (dev) yayına giremez',
    if (!trial && manifest.trial) 'deneme paketi (trial) yayına giremez',
    if (trial && !manifest.trial) 'paket deneme (trial) olarak işaretli değil',
    if (manifest.schemaVersion != contentSchemaVersion)
      'şema sürümü ${manifest.schemaVersion}, beklenen $contentSchemaVersion',
    if ('${sha256.convert(files.database)}' != manifest.sha256)
      'content.db özeti manifestteki sha256 ile uyuşmuyor',
  ];

  final work = Directory.systemTemp.createTempSync('icerik_cli_verify');
  try {
    final file = File(p.join(work.path, contentDbFileName))
      ..writeAsBytesSync(files.database);
    await _checkDatabase(file, manifest, content, work, problems, trial);
  } finally {
    work.deleteSync(recursive: true);
  }
  return (problems: problems, questionCount: manifest.questionCount);
}

Future<void> _checkDatabase(
  File file,
  ContentPackManifest manifest,
  ContentReport content,
  Directory work,
  List<String> problems,
  bool trial,
) async {
  final Map<String, String> meta;
  final Map<String, String> statuses;
  final String hash;
  final List<ParsedQuestion> approved;
  ContentDatabase? database;
  try {
    database = ContentDatabase.openReadOnly(file);
    meta = {
      for (final row in await database.select(database.packMeta).get())
        row.key: row.value,
    };
    final rows = await database.select(database.questions).get();
    statuses = {for (final row in rows) row.id: row.status};
    approved = [
      for (final row in rows)
        if (row.status == QuestionStatus.approved.contentId)
          _packedQuestion(
            id: row.id,
            topicId: row.topicId,
            levels: row.levels,
            difficulty: row.difficulty,
            text: row.text$,
            choicesJson: row.choicesJson,
          ),
    ];
    hash = await contentHashOf(database);
  } on ContentSchemaMismatch catch (e) {
    problems.add('content.db şema sürümü tanınmıyor (${e.found})');
    return;
  } on Exception catch (e) {
    problems.add('content.db okunamadı: $e');
    return;
  } finally {
    await database?.close();
  }

  if (meta[PackMetaKeys.dev] != 'false') {
    problems.add('content.db geliştirme paketi olarak işaretli (pack_meta)');
  }
  if (!trial && meta.containsKey(PackMetaKeys.trial)) {
    problems.add('content.db deneme paketi olarak işaretli (pack_meta)');
  }
  if (trial && meta[PackMetaKeys.trial] != 'true') {
    problems.add('content.db deneme paketi olarak işaretli değil (pack_meta)');
  }
  if (meta[PackMetaKeys.packVersion] != manifest.packVersion) {
    problems.add('paket sürümü manifest ile veritabanında farklı');
  }
  if (manifest.questionCount != statuses.length ||
      meta[PackMetaKeys.questionCount] != '${statuses.length}') {
    problems.add('soru sayısı tutmuyor (veritabanında ${statuses.length})');
  }
  final unapproved = [
    for (final MapEntry(:key, :value) in statuses.entries)
      if (value != QuestionStatus.approved.contentId) key,
  ]..sort();
  if (unapproved.isNotEmpty) {
    problems.add('onaylı olmayan soru var: ${_preview(unapproved)}');
  }
  if (hash != manifest.contentHash) {
    problems.add('contentHash veritabanı içeriğiyle uyuşmuyor');
  }
  final ids = statuses.keys.toList()..sort();
  _compareIds(
    'manifest approvedQuestionIds',
    manifest.approvedQuestionIds,
    'veritabanı',
    ids,
    problems,
  );
  if (!_deep.equals(manifest.approvedQuestionIds, ids) &&
      _deep.equals(manifest.approvedQuestionIds.toSet(), ids.toSet())) {
    problems.add('manifest approvedQuestionIds sıralı değil');
  }

  final tree = content.tree;
  // Sayımlar bildirimden ya da content/'ten değil, paketin içinden.
  if (!trial && tree != null) {
    problems.addAll(releaseProblems(approved, tree.catalog));
  }
  // Deneme paketi yalnız konu ağacını kullanır.
  if (tree == null || (!trial && content.errorCount > 0)) {
    problems.add(
      'content/ doğrulanamıyor (${content.errorCount} hata); önce validate',
    );
    return;
  }
  final directory = Directory(p.join(work.path, 'beklenen'));
  final expected = trial
      ? await buildTrialPack(
          catalog: tree.catalog,
          out: directory,
          packVersion: manifest.packVersion,
          createdAt: manifest.createdAt,
        )
      : await buildPack(
          catalog: tree.catalog,
          questions: selectForPack(content.questions, includeDrafts: false),
          out: directory,
          includeDrafts: false,
          packVersion: manifest.packVersion,
          createdAt: manifest.createdAt,
          sources: content.sources,
        );
  final wantedName = trial ? 'deneme soruları' : 'content/ onaylıları';
  _compareIds(
    'veritabanı',
    ids,
    wantedName,
    expected.approvedQuestionIds,
    problems,
  );
  for (final (name, actual, wanted) in <(String, Object?, Object?)>[
    ('contentHash', hash, expected.contentHash),
    ('contentLocale', manifest.contentLocale, expected.contentLocale),
    ('topicCounts', manifest.topicCounts, expected.topicCounts),
    ('difficultyCounts', manifest.difficultyCounts, expected.difficultyCounts),
    ('sources', manifest.sources, expected.sources),
  ]) {
    if (!_deep.equals(actual, wanted)) {
      problems.add(
        trial
            ? '$name deneme paketiyle uyuşmuyor'
            : '$name content/ ile uyuşmuyor',
      );
    }
  }
}

/// Veritabanı satırının yayın eşiklerinin okuduğu alanları.
ParsedQuestion _packedQuestion({
  required String id,
  required String topicId,
  required int levels,
  required String difficulty,
  required String text,
  required String choicesJson,
}) {
  final choices = jsonDecode(choicesJson);
  final parsed = Difficulty.fromContentId(difficulty);
  if (choices is! List<Object?> || parsed == null) {
    throw FormatException('$id: satır bozuk');
  }
  return ParsedQuestion(
    file: contentDbFileName,
    line: 1,
    id: id,
    topicId: topicId,
    levels: {
      for (final level in AgeLevel.values)
        if (levels & levelBit(level) != 0) level,
    },
    difficulty: parsed,
    status: QuestionStatus.approved,
    data: {'soru': text, 'siklar': choices},
  );
}

void _compareIds(
  String firstName,
  List<String> first,
  String secondName,
  List<String> second,
  List<String> problems,
) {
  final extra = first.toSet().difference(second.toSet()).toList()..sort();
  final missing = second.toSet().difference(first.toSet()).toList()..sort();
  if (extra.isNotEmpty) {
    problems.add(
      '$firstName içinde olup $secondName içinde olmayan: ${_preview(extra)}',
    );
  }
  if (missing.isNotEmpty) {
    problems.add(
      '$secondName içinde olup $firstName içinde olmayan: ${_preview(missing)}',
    );
  }
}

String _preview(List<String> ids) => ids.length <= 5
    ? ids.join(', ')
    : '${ids.take(5).join(', ')} … '
          '(${ids.length})';

_PackFiles _readPack(String target) {
  if (FileSystemEntity.isDirectorySync(target)) {
    final files = <String, File>{
      for (final entry in Directory(target).listSync(recursive: true))
        if (entry is File)
          p.posix.joinAll(p.split(p.relative(entry.path, from: target))): entry,
    };
    final (manifest, database) = _locate(files.keys.toList());
    return (
      manifest: files[manifest]!.readAsBytesSync(),
      database: files[database]!.readAsBytesSync(),
    );
  }
  final extension = p.extension(target).toLowerCase();
  if (!File(target).existsSync() ||
      (extension != '.apk' && extension != '.aab')) {
    throw FormatException('hedef bir klasör, .apk ya da .aab değil: $target');
  }
  final zip = ZipReader(File(target).readAsBytesSync());
  final (manifest, database) = _locate([for (final e in zip.entries) e.name]);
  Uint8List read(String name) =>
      zip.read(zip.entries.singleWhere((e) => e.name == name));
  return (manifest: read(manifest), database: read(database));
}

/// [names] içindeki tek paketin bildirim ve veritabanı yolları.
(String, String) _locate(List<String> names) {
  final databases = [
    for (final name in names)
      if (p.posix.basename(name) == contentDbFileName) name,
  ];
  final databaseFolders = {for (final name in databases) p.posix.dirname(name)};
  final manifests = [
    for (final name in names)
      if (p.posix.basename(name) == manifestFileName &&
          (databaseFolders.contains(p.posix.dirname(name)) ||
              p.posix.dirname(name).endsWith('assets/content')))
        name,
  ];
  final folders = {
    ...databaseFolders,
    for (final name in manifests) p.posix.dirname(name),
  };
  if (folders.isEmpty) {
    throw const FormatException('hedefte içerik paketi yok');
  }
  if (folders.length > 1 || databases.length > 1 || manifests.length > 1) {
    throw FormatException(
      'hedefte birden çok içerik paketi var: ${folders.join(', ')}',
    );
  }
  if (databases.isEmpty || manifests.isEmpty) {
    throw const FormatException(
      'paket eksik: content.db ve manifest.json birlikte olmalı',
    );
  }
  return (manifests.single, databases.single);
}
