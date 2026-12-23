/// Dondurma kaydı ve "kullanıldı" kilidi (B5 görev 43, 45).
///
/// Dondurma kaydı ölçüm raporuna yazılır: `SURUMLER.json` özeti, git
/// commit kimliği (ve çalışma ağacı temiz mi), set dosyasının özeti, model,
/// istem, şema ve katalog sürümleri. İçerik ya da satır metni taşımaz.
///
/// Kilit dosyası (`yz-test-a.kullanildi.json`, `yz-test-b.kullanildi.json`;
/// her gizli setin kendi kilidi): set bir kez ölçülünce yazılır ve depoda
/// izlenir. Kilit varken ikinci ölçüm `--yeniden` verilmeden reddedilir;
/// `--yeniden` ile yapılan her ölçüm kilide yeni bir kayıt olarak eklenir
/// (eski kayıtlar silinmez).
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import 'measurement.dart';

/// İstem dosyası özeti: satır sonları `\n`'e indirgenmiş UTF-8 metnin
/// SHA-256'sı. Sunucudaki `promptDigest` ile (backend
/// `lib/src/assistant/prompt/prompt_template.dart`) aynı tanımdır; ayrı pub
/// kökü olduğu için burada yinelenir, `freeze_test` iki tanımın depodaki
/// `SURUMLER.json` ile uyuştuğunu denetler. CRLF ile çıkarılmış dosya
/// uyuşmazlık sayılmaz.
String promptDigest(String content) =>
    sha256.convert(utf8.encode(content.replaceAll('\r\n', '\n'))).toString();

/// Git bilgisi.
typedef GitInfo = ({String? commit, bool? dirty});

/// Git bilgisini okur (`git rev-parse HEAD`, `git status --porcelain`).
/// Git yoksa alanlar null olur.
Future<GitInfo> readGitInfo(Directory root) async {
  try {
    final head = await Process.run('git', [
      'rev-parse',
      'HEAD',
    ], workingDirectory: root.path);
    if (head.exitCode != 0) return (commit: null, dirty: null);
    final status = await Process.run('git', [
      'status',
      '--porcelain',
    ], workingDirectory: root.path);
    return (
      commit: (head.stdout as String).trim(),
      dirty: status.exitCode == 0
          ? (status.stdout as String).trim().isNotEmpty
          : null,
    );
  } on ProcessException {
    return (commit: null, dirty: null);
  }
}

/// İstem sürümü özeti.
final class PromptVersionEntry {
  /// Bir kayıt oluşturur.
  const PromptVersionEntry({
    required this.name,
    required this.status,
    required this.declaredSha256,
    required this.fileMatches,
  });

  /// Sürüm adı (`quiz_intent_v1`).
  final String name;

  /// `SURUMLER.json`daki durum (`aktif` …).
  final String? status;

  /// `SURUMLER.json`daki özet.
  final String? declaredSha256;

  /// İstem dosyasının gerçek özeti bildirilenle aynı mı (dosya yoksa null).
  final bool? fileMatches;
}

/// Dondurma kaydı.
final class FreezeRecord {
  /// Bir kayıt oluşturur.
  const FreezeRecord({
    required this.measuredAt,
    required this.git,
    required this.surumlerSha256,
    required this.prompts,
    required this.setSha256,
    required this.catalogVersion,
    required this.providerIds,
    required this.modelIds,
    required this.promptVersions,
    required this.requestSettings,
  });

  /// [root] deposunda kayıt oluşturur. [setBytes] ölçülen dosyanın
  /// baytlarıdır (şifreli set için şifreli baytlar).
  static Future<FreezeRecord> collect({
    required Directory root,
    required List<int> setBytes,
    required String catalogVersion,
    required List<RowOutcome> outcomes,
    required DateTime now,
    Future<GitInfo> Function(Directory root) git = readGitInfo,
  }) async {
    final prompts = Directory('${root.path}/backend/ilim_server/prompts');
    final surumler = File('${prompts.path}/SURUMLER.json');
    String? surumlerSha;
    final entries = <PromptVersionEntry>[];
    if (surumler.existsSync()) {
      final bytes = surumler.readAsBytesSync();
      surumlerSha = sha256.convert(bytes).toString();
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is Map<String, Object?>) {
        for (final MapEntry(:key, :value) in decoded.entries) {
          if (value is! Map<String, Object?>) continue;
          final declared = value['sha256'] as String?;
          final file = File('${prompts.path}/$key.md');
          entries.add(
            PromptVersionEntry(
              name: key,
              status: value['durum'] as String?,
              declaredSha256: declared,
              fileMatches: file.existsSync()
                  ? promptDigest(file.readAsStringSync()) == declared
                  : null,
            ),
          );
        }
      }
    }
    Set<String> distinct(String? Function(ProviderReply r) pick) => {
      for (final o in outcomes)
        if (o.reply case final reply?) ?pick(reply),
    };
    return FreezeRecord(
      measuredAt: now.toUtc(),
      git: await git(root),
      surumlerSha256: surumlerSha,
      prompts: entries,
      setSha256: sha256.convert(setBytes).toString(),
      catalogVersion: catalogVersion,
      providerIds: distinct((r) => r.providerId),
      modelIds: distinct((r) => r.modelId),
      promptVersions: distinct((r) => r.promptVersion),
      requestSettings: distinct(requestSettingsOf),
    );
  }

  /// Ölçüm anı (UTC).
  final DateTime measuredAt;

  /// Git bilgisi.
  final GitInfo git;

  /// `SURUMLER.json` özeti (dosya yoksa null).
  final String? surumlerSha256;

  /// İstem sürümleri.
  final List<PromptVersionEntry> prompts;

  /// Ölçülen set dosyasının özeti.
  final String setSha256;

  /// Katalog parmak izi.
  final String catalogVersion;

  /// Yanıtlardaki sağlayıcı kimlikleri.
  final Set<String> providerIds;

  /// Yanıtlardaki model kimlikleri.
  final Set<String> modelIds;

  /// Yanıtlardaki istem sürümleri.
  final Set<String> promptVersions;

  /// Yanıtlardaki sağlayıcı istek biçimi ayarları ([requestSettingsOf];
  /// eski sunucunun `ok` yanıtı [kUnknownRequestSettings]).
  final Set<String> requestSettings;

  /// Rapora yazar.
  void writeTo(StringBuffer b) {
    String list(Set<String> values) =>
        values.isEmpty ? '—' : (values.toList()..sort()).join(', ');
    b
      ..writeln('- Ölçüm anı (UTC): ${measuredAt.toIso8601String()}')
      ..writeln(
        '- Git commit: ${git.commit ?? 'bilinmiyor'}'
        '${git.dirty == true ? ' (çalışma ağacında commit edilmemiş değişiklik var)' : ''}',
      )
      ..writeln('- SURUMLER.json sha256: ${surumlerSha256 ?? 'bulunamadı'}');
    for (final p in prompts) {
      b.writeln(
        '  - ${p.name}: ${p.status ?? '?'}, sha256 ${p.declaredSha256 ?? '?'}'
        ', dosya ${switch (p.fileMatches) {
          true => 'eşleşiyor',
          false => 'EŞLEŞMİYOR',
          null => 'yok',
        }}',
      );
    }
    b
      ..writeln('- Set dosyası sha256: $setSha256')
      ..writeln('- Sağlayıcı: ${list(providerIds)}')
      ..writeln('- Model: ${list(modelIds)}')
      ..writeln('- İstem sürümü: ${list(promptVersions)}')
      ..writeln('- İstek ayarları: ${list(requestSettings)}')
      ..writeln('- Niyet şeması: v$kIntentSchemaVersion')
      ..writeln('- Katalog sürümü: $catalogVersion');
  }

  /// Kilit kaydı.
  Map<String, Object?> toJson({
    required String provider,
    required bool rerun,
  }) => {
    'olcum_ani': measuredAt.toIso8601String(),
    'saglayici': provider,
    'yeniden': rerun,
    'git_commit': git.commit,
    'git_kirli': git.dirty,
    'surumler_sha256': surumlerSha256,
    'set_sha256': setSha256,
    'katalog_surumu': catalogVersion,
    'niyet_semasi': kIntentSchemaVersion,
    'model': (modelIds.toList()..sort()),
    'istem': (promptVersions.toList()..sort()),
    'istek_ayarlari': (requestSettings.toList()..sort()),
  };
}

/// "Kullanıldı" kilidi.
///
/// Her ölçüm kilide **ilk istekten önce** `basladi` durumuyla eklenir; ölçüm
/// bitince kayıt `tamam` olur, altyapı durumuyla erken durursa
/// `eksik_altyapi` olarak işaretlenir. Süreç yarıda kalırsa (çökme, kesinti)
/// kayıt `basladi` kalır: bu "yarım koşu"dur, set görülmüş sayılır.
///
/// Yeniden ölçüm kuralı (content/yz-degerlendirme/README.md): kilitte
/// yalnız `eksik_altyapi` kayıtları varsa sonraki koşu `--yeniden` olmadan
/// da izinlidir (altyapı durumu sonuç vermedi); `tamam`, `basladi`, durumsuz
/// (eski biçim) ya da okunamayan kayıt varsa `--yeniden` gerekir.
///
/// **Günlere yayılan ölçüm (`--devam`):** devam koşusu yeni bir ölçüm
/// kaydı açmaz; ilk istekten önce kilide `devam` türünde bir kayıt ekler
/// (tarih, ölçümün kaydı, tamamlanan/toplam satır; içerik yok). Koşu
/// bitince kayda `sonuc` yazılır (`eksik_altyapi`, `ayar_degisti` ya da
/// `tamam`); ölçüm bitince ilk kayıt (`basladi` ile açılan) `tamam` olur.
/// Sonucu yazılmamış `devam` kaydı yarım koşudur (`basladi` gibi).
final class UsageLock {
  /// [file] kilit dosyasıdır.
  const UsageLock(this.file);

  /// Kilit dosyası.
  final File file;

  /// Başladı (yarım kalırsa böyle kalır).
  static const String started = 'basladi';

  /// Tamamlandı.
  static const String done = 'tamam';

  /// Altyapı durumuyla erken durdu.
  static const String incomplete = 'eksik_altyapi';

  /// Günlere yayılan ölçümün devam koşusu (ölçüm kaydı değildir).
  static const String resumed = 'devam';

  /// Devam koşusu sırasında yanıttaki model, sağlayıcı ya da istem sürümü
  /// değişti (`devam` kaydının ya da ölçüm kaydının sonucu).
  static const String settingsChanged = 'ayar_degisti';

  /// Kilit dosyası var mı.
  bool get isUsed => file.existsSync();

  /// Kayıtlar; dosya yoksa boş, okunamıyorsa null.
  List<Object?>? _entries() {
    if (!isUsed) return const [];
    try {
      final json = jsonDecode(file.readAsStringSync());
      if (json case {'olcumler': final List<Object?> list}) return list;
    } on FormatException {
      // Bozuk kilit de kilittir.
    }
    return null;
  }

  static String? _status(Object? entry) =>
      entry is Map<String, Object?> ? entry['durum'] as String? : null;

  static bool _isResumed(Object? entry) => _status(entry) == resumed;

  /// Sonucu yazılmamış devam kaydı: devam koşusu yarıda kaldı.
  static bool _isOpenResume(Object? entry) =>
      _isResumed(entry) && (entry! as Map<String, Object?>)['sonuc'] == null;

  /// Önceki ölçüm kaydı sayısı; `devam` kayıtları sayılmaz (okunamazsa en
  /// az 1 sayılır).
  int get measurementCount {
    if (!isUsed) return 0;
    final entries = _entries();
    if (entries == null) return 1;
    return entries.where((e) => !_isResumed(e)).length;
  }

  /// Sonraki (yeni) koşu `--yeniden` ister mi. Sonucu yazılmış `devam`
  /// kayıtları kendi başına kilit sayılmaz (ait olduğu ölçüm kaydının
  /// durumu belirler); yarım kalmış `devam` kaydı kilittir.
  bool get requiresRerun {
    if (!isUsed) return false;
    final entries = _entries();
    if (entries == null) return true;
    return entries.any(
      (e) => _isResumed(e) ? _isOpenResume(e) : _status(e) != incomplete,
    );
  }

  /// Yarıda kalmış koşu sayısı: `basladi` durumunda kalan ölçüm kaydı ve
  /// sonucu yazılmamış `devam` kaydı. [before] verilirse yalnız o sıradan
  /// önceki kayıtlar sayılır.
  int interruptedCountBefore([int? before]) =>
      _counted(before)
          .where((e) => _status(e) == started || _isOpenResume(e))
          .length;

  /// Yarıda kalmış koşu sayısı (bütün kayıtlar).
  int get interruptedCount => interruptedCountBefore();

  /// Altyapı durumuyla erken duran ölçüm sayısı. [before] verilirse yalnız o
  /// sıradan önceki kayıtlar sayılır.
  int incompleteCountBefore([int? before]) =>
      _counted(before).where((e) => _status(e) == incomplete).length;

  /// Altyapı durumuyla erken duran ölçüm sayısı (bütün kayıtlar).
  int get incompleteCount => incompleteCountBefore();

  Iterable<Object?> _counted(int? before) {
    final entries = _entries() ?? const [];
    return before == null ? entries : entries.take(before);
  }

  /// `--devam` için sürdürülecek ölçüm kaydının sırası ya da ret gerekçesi.
  ///
  /// Sürdürülebilir kayıt: kilitteki son ölçüm kaydıdır (`devam`
  /// kayıtları dışında), ayar özeti [settingsSha256] ile aynıdır, durumu
  /// `eksik_altyapi`'dir ve ondan sonraki her `devam` kaydının sonucu
  /// yazılmıştır (yarım kalmış koşu yok) ve hiçbiri `tamam` değildir.
  /// `rerun`: sürdürülen ölçüm `--yeniden` ile başlamıştı.
  ({int? index, String? refusal, bool rerun}) resumableRun(
    String settingsSha256,
  ) {
    if (!isUsed) {
      return (
        index: null,
        rerun: false,
        refusal: 'kilitte başlamış ölçüm kaydı yok',
      );
    }
    final entries = _entries();
    if (entries == null) {
      return (index: null, rerun: false, refusal: 'kilit okunamadı');
    }
    final last = entries.lastIndexWhere((e) => !_isResumed(e));
    if (last < 0) {
      return (
        index: null,
        rerun: false,
        refusal: 'kilitte başlamış ölçüm kaydı yok',
      );
    }
    final entry = entries[last];
    if (entry is! Map<String, Object?> ||
        entry['ayar_ozeti_sha256'] != settingsSha256) {
      return (
        index: null,
        rerun: false,
        refusal:
            'ara kaydın ayar özeti kilitteki son ölçüm kaydıyla eşleşmiyor',
      );
    }
    final status = _status(entry);
    if (status == done) {
      return (
        index: null,
        rerun: false,
        refusal: 'bu ölçüm kilitte zaten tamamlanmış',
      );
    }
    if (status == started) {
      return (
        index: null,
        rerun: false,
        refusal:
            'ölçümün ilk koşusu yarıda kaldı (kilitte "$started"); set o '
            'koşuda görülmüş sayılır',
      );
    }
    if (status != incomplete) {
      return (
        index: null,
        rerun: false,
        refusal: 'kilitteki ölçüm kaydının durumu tanınmıyor',
      );
    }
    for (final e in entries.skip(last + 1)) {
      if (_isOpenResume(e)) {
        return (
          index: null,
          rerun: false,
          refusal:
              'önceki devam koşusu yarıda kaldı (kilitte sonucu yazılmamış '
              '"$resumed" kaydı); set o koşuda görülmüş sayılır',
        );
      }
      if ((e! as Map<String, Object?>)['sonuc'] == done) {
        return (
          index: null,
          rerun: false,
          refusal: 'bu ölçüm kilitte zaten tamamlanmış',
        );
      }
    }
    return (index: last, refusal: null, rerun: entry['yeniden'] == true);
  }

  /// Ölçüm başlarken (ilk istekten önce) kayıt ekler; kaydın sırasını
  /// döndürür.
  int begin(String setName, Map<String, Object?> entry) {
    final list = _readForWrite();
    list.add({...entry, 'durum': started});
    _write(setName, list);
    return list.length - 1;
  }

  /// Devam koşusu başlarken (ilk istekten önce) `devam` kaydı ekler;
  /// kaydın sırasını döndürür. İçerik yoktur: tarih, ölçüm kaydının sırası,
  /// koşu başındaki tamamlanmış ve toplam satır sayısı.
  int beginResume(
    String setName, {
    required int run,
    required DateTime at,
    required int completed,
    required int total,
  }) {
    final list = _readForWrite();
    list.add({
      'durum': resumed,
      'tarih': at.toUtc().toIso8601String(),
      'olcum_kaydi': run,
      'tamamlanan_satir': completed,
      'toplam_satir': total,
    });
    _write(setName, list);
    return list.length - 1;
  }

  /// [index] devam kaydına koşunun sonucunu yazar: [result] `tamam`,
  /// `eksik_altyapi` ya da `ayar_degisti`; [kind] durma nedeni.
  void endResume(
    String setName,
    int index, {
    required String result,
    required int completed,
    String? kind,
  }) => _update(
    setName,
    index,
    (old) => {
      ...old,
      'sonuc': result,
      'eksik': ?kind,
      'bitiste_tamamlanan_satir': completed,
    },
  );

  /// [index] kaydını tamamlanmış ölçümle değiştirir.
  void finish(String setName, int index, Map<String, Object?> entry) =>
      _update(setName, index, (_) => {...entry, 'durum': done});

  /// [index] kaydını altyapı durumuyla erken durmuş olarak işaretler.
  void markIncomplete(
    String setName,
    int index, {
    required String kind,
    required int measured,
    required int total,
  }) => _update(
    setName,
    index,
    (old) => {
      ...old,
      'durum': incomplete,
      'eksik': kind,
      'tamamlanan_satir': measured,
      'toplam_satir': total,
    },
  );

  void _update(
    String setName,
    int index,
    Map<String, Object?> Function(Map<String, Object?> old) change,
  ) {
    final list = _readForWrite();
    if (index < 0 || index >= list.length) {
      list.add(change(const {}));
    } else {
      final old = list[index];
      list[index] = change(old is Map<String, Object?> ? old : const {});
    }
    _write(setName, list);
  }

  List<Object?> _readForWrite() {
    final entries = _entries();
    if (entries != null) return [...entries];
    return [
      {'not': 'önceki kilit okunamadı'},
    ];
  }

  void _write(String setName, List<Object?> measurements) {
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({'aciklama': 'Bu set nihai ölçümde kullanıldı. İstem ayarı için '
          'kullanılmaz; yeniden ölçüm yalnız --yeniden ile yapılır '
          '(content/yz-degerlendirme/README.md).', 'set': setName, 'olcumler': measurements})}\n',
    );
  }
}
