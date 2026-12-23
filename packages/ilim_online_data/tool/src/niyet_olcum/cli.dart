/// `niyet_olcum` komutları (B5 görev 43).
///
/// ```text
/// dart run tool/niyet_olcum.dart anahtar-uret --out <dosya>
/// dart run tool/niyet_olcum.dart sifrele --in <düz.jsonl> --out <set.jsonl.enc>
/// dart run tool/niyet_olcum.dart anahtar-degistir [--set test-a|test-b|test-c]
/// dart run tool/niyet_olcum.dart dogrula --set gelistirme|test-a|test-b|test-c
/// dart run tool/niyet_olcum.dart olc --set gelistirme|test-a|test-b|test-c
///     --provider fake|server [--url <sunucu>] [--aralik-ms 2500]
///     [--rapor <dosya.md>] [--yeniden] [--devam | --sifirla]
/// ```
///
/// **Gizli set:** geliştirme seti dışındaki her set ([kSecretSets]: `test-a`,
/// `test-b`, `test-c`). Aşağıdaki kurallar hepsinde aynıdır; her birinin kendi set,
/// kilit ve ara kayıt dosyası vardır.
///
/// Gizlilik kuralları:
/// - Gizli set yalnız bellekte çözülür; düz metin diske yazılmaz.
/// - Gizli set için stdout, stderr, rapor dosyası ve kilit yalnız toplam
///   taşır; satır metni, beklenen değer, satır numarası ya da istisna iletisi
///   yazılmaz (istisnalarda yalnız tür adı).
/// - `sifrele` hatada yalnız satır numarası ve hata türünü yazar.
/// - `anahtar-degistir` `--set` ile verilen gizli seti (varsayılan `test-a`)
///   `YZ_TEST_KEY` (eski) ile bellekte çözer, `YZ_TEST_KEY_YENI` ile yeniden
///   şifreler; düz metin diske yazılmaz, yalnız set adı ve satır sayısı
///   basılır. Öteki sete ve kilit dosyalarına dokunmaz.
/// - Anahtar ekrana basılmaz; yalnız `--out` dosyasına yazılır.
///
/// Ölçüm kuralları:
/// - Gizli set yalnız `--provider server` ile ölçülür; sahte sağlayıcı
///   reddedilir. Böylece kilidi yalnız gerçek ölçüm yakar.
/// - Gizli set kilide ilk istekten önce "basladi" kaydı düşer. Ölçüm bitince
///   kayıt "tamam" olur; süreç yarıda kalırsa "basladi" kalır ve sonraki
///   koşu `--yeniden` ister (rapor "önceki yarım koşu" notu taşır).
/// - Ölçüm yalnız şunlarda durur (`IncompleteMeasurement`): `rateLimited`,
///   `budgetExhausted` (kota/bütçe), `disabled`, `busy`, `badRequest`,
///   `catalogUnsupported`, `disclosureOutdated` ve art arda 5 sağlayıcı
///   hatası (`providerUnavailable` ya da çağrı hatası; kesinti belirtisi).
///   "Eksik ölçüm" der, rapor yazmaz; kayıt "eksik_altyapi" olur ve yalnız
///   bu durumda sonraki koşu `--yeniden` olmadan da izinlidir.
/// - Zaman aşımı ve tek tük `providerUnavailable` ya da çağrı hatası
///   ölçümü durdurmaz: YZ sütununda başarısızlıktır, birleşik sütun kural
///   sonucudur; rapor "sağlayıcı hatası/zaman aşımı oranı" satırını taşır.
///
/// Günlere yayılan ölçüm (ara kayıt, `resume.dart`):
/// - Her satırın ham sonucu satır bitince ara kayda eklenir
///   (`content/yz-degerlendirme/.olcum-ara/<set>.ndjson`). Altyapı
///   durumuyla durunca ara kayıt kalır, çıkış kodu [exitIncomplete] olur;
///   durduran satır yazılmaz.
/// - `--devam`: ara kaydın ayar özeti şimdikiyle aynıysa tamamlanmış
///   satırlar atlanır; farklıysa hata (ara kayıt silinmez). Ara kayıt
///   varken `--devam` ya da `--sifirla` verilmezse hata. `--sifirla` ara
///   kaydı silip baştan başlar. Rapor yalnız bütün satırlar bitince
///   yazılır; ara kayıt o zaman silinir.
/// - Gizli set: devam koşusu yeni ölçüm kaydı açmaz, kilide `devam` kaydı
///   ekler; ilk koşusu ya da önceki devamı yarıda kalmış (çökmüş) ölçüm
///   sürdürülmez.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:args/args.dart';
import 'package:crypto/crypto.dart';
import 'package:icerik_cli/icerik_cli.dart'
    show JsonSchema, TopicTree, findRepoRoot, parseTopicTree;
import 'package:ilim_core/ilim_core.dart' show TopicCatalog;
import 'package:ilim_online_contracts/ilim_online_contracts.dart'
    show kIntentSchemaVersion;
import 'package:ilim_online_data/ilim_online_data.dart';

import 'eval_set.dart';
import 'freeze.dart';
import 'measurement.dart';
import 'report.dart';
import 'resume.dart';
import 'set_cipher.dart';

/// Başarı.
const int exitOk = 0;

/// Doğrulama ya da ölçüm hatası.
const int exitFailure = 1;

/// Yanlış kullanım.
const int exitUsage = 64;

/// Ölçüm altyapı durumuyla (kota, bütçe, kesinti …) durdu; tamamlanan
/// satırlar ara kayıtta, `--devam` ile sürdürülür.
const int exitIncomplete = 3;

/// Geliştirme setinin `--set` adı. Gizli olmayan tek settir.
const String kDevSetName = 'gelistirme';

/// Geliştirme setinin yolu (depo köküne göre).
const String kDevSetPath = 'content/yz-degerlendirme/yz-gelistirme.jsonl';

/// Şifreli test-a setinin yolu.
const String kTestSetPath = 'content/yz-degerlendirme/yz-test-a.jsonl.enc';

/// test-a "kullanıldı" kilidi.
const String kTestLockPath =
    'content/yz-degerlendirme/yz-test-a.kullanildi.json';

/// Şifreli test-b setinin yolu.
const String kTestBSetPath = 'content/yz-degerlendirme/yz-test-b.jsonl.enc';

/// test-b "kullanıldı" kilidi.
const String kTestBLockPath =
    'content/yz-degerlendirme/yz-test-b.kullanildi.json';

/// Şifreli test-c setinin yolu.
const String kTestCSetPath = 'content/yz-degerlendirme/yz-test-c.jsonl.enc';

/// test-c "kullanıldı" kilidi.
const String kTestCLockPath =
    'content/yz-degerlendirme/yz-test-c.kullanildi.json';

/// Gizli (şifreli) test setleri: `--set` adı → şifreli set ve kilit dosyası.
/// Gizlilik ve kilit kuralları tek bir sete değil, [kDevSetName] dışındaki
/// her sete uygulanır.
const Map<String, ({String path, String lockPath})> kSecretSets = {
  'test-a': (path: kTestSetPath, lockPath: kTestLockPath),
  'test-b': (path: kTestBSetPath, lockPath: kTestBLockPath),
  'test-c': (path: kTestCSetPath, lockPath: kTestCLockPath),
};

/// Sunucu geliştirme erişim belirtecinin ortam değişkeni.
const String kDevTokenEnv = 'ASSISTANT_DEV_ACCESS_TOKEN';

/// Anahtar değiştirmede yeni anahtarın ortam değişkeni.
const String kNewSetKeyEnv = 'YZ_TEST_KEY_YENI';

/// Sağlayıcı kurucusu (testte sahte sağlayıcı vermek için).
typedef ProviderOverride = MeasurementProvider Function();

/// Aracı çalıştırır ve çıkış kodunu döndürür.
Future<int> runNiyetOlcum(
  List<String> arguments, {
  required StringSink out,
  required StringSink err,
  Map<String, String>? environment,
  Directory? workingDirectory,
  ProviderOverride? providerOverride,
  Future<GitInfo> Function(Directory root)? git,
  DateTime Function()? now,
  Random? random,
  Future<void> Function(Duration)? sleep,
  Directory? resumeDirectory,
}) async {
  final env = environment ?? Platform.environment;
  final parser = _parser();
  final ArgResults args;
  try {
    args = parser.parse(arguments);
  } on FormatException catch (e) {
    err
      ..writeln(e.message)
      ..writeln(_usage(parser));
    return exitUsage;
  }
  final command = args.command;
  if (command == null || args.flag('help')) {
    out.writeln(_usage(parser));
    return command == null && !args.flag('help') ? exitUsage : exitOk;
  }

  final rootOption = args.option('kok');
  final start = workingDirectory ?? Directory.current;
  final root = rootOption != null ? Directory(rootOption) : findRepoRoot(start);

  final context = _Context(
    out: out,
    err: err,
    env: env,
    root: root,
    start: start,
    providerOverride: providerOverride,
    git: git ?? readGitInfo,
    now: now ?? DateTime.now,
    random: random,
    sleep: sleep,
    resumeDirectory:
        resumeDirectory ??
        (root == null ? null : Directory('${root.path}/$kResumeDirPath')),
  );
  return switch (command.name) {
    'anahtar-uret' => context.generateKey(command),
    'sifrele' => context.encrypt(command),
    'anahtar-degistir' => context.rotateKey(command),
    'dogrula' => context.verify(command),
    'olc' => context.measure(command),
    _ => exitUsage,
  };
}

ArgParser _parser() {
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Yardım.')
    ..addOption(
      'kok',
      help: 'Depo kökü (varsayılan: bulunduğun klasörden aranır).',
    );
  parser
    ..addCommand(
      'anahtar-uret',
      ArgParser()..addOption(
        'out',
        mandatory: true,
        help: 'Anahtarın yazılacağı dosya (depo dışında, yeni dosya).',
      ),
    )
    ..addCommand(
      'sifrele',
      ArgParser()
        ..addOption(
          'in',
          mandatory: true,
          help: 'Düz JSONL (depo dışında, geçici klasörde).',
        )
        ..addOption(
          'out',
          mandatory: true,
          help: 'Şifreli çıktı (.enc ile biter).',
        ),
    )
    ..addCommand(
      'anahtar-degistir',
      ArgParser()..addOption(
        'set',
        allowed: kSecretSets.keys,
        defaultsTo: 'test-a',
        help: 'Yeniden şifrelenecek gizli set.',
      ),
    )
    ..addCommand(
      'dogrula',
      ArgParser()..addOption(
        'set',
        allowed: [kDevSetName, ...kSecretSets.keys],
        mandatory: true,
      ),
    )
    ..addCommand(
      'olc',
      ArgParser()
        ..addOption(
          'set',
          allowed: [kDevSetName, ...kSecretSets.keys],
          mandatory: true,
        )
        ..addOption(
          'provider',
          allowed: ['fake', 'server'],
          mandatory: true,
          help:
              'fake: ağ yok, yalnız geliştirme seti; server: sunucu '
              'üzerinden gerçek ölçüm.',
        )
        ..addOption('url', help: 'Sunucu adresi (--provider server).')
        ..addOption(
          'aralik-ms',
          defaultsTo: '${kDefaultServerPause.inMilliseconds}',
          help:
              'Sunucu çağrıları arası bekleme (IP başına 30/dk sınırı; '
              'kurulum kimliği her satırda yenilenir).',
        )
        ..addOption(
          'sure-ms',
          defaultsTo: '${AssistantApi.timeout.inMilliseconds}',
          help:
              'İstemci bekleme sınırı. Yalnız yavaş ücretsiz katmanda '
              'doğruluk ölçümü için artırılır; gecikme hedefi ölçülemez.',
        )
        ..addOption('rapor', help: 'Markdown raporun yazılacağı dosya.')
        ..addFlag(
          'yeniden',
          negatable: false,
          help: 'Gizli set daha önce ölçüldüyse yine de ölç (kilide eklenir).',
        )
        ..addFlag(
          'devam',
          negatable: false,
          help:
              'Ara kayıttan kaldığı yerden sürdür (ayar özeti aynı olmalı; '
              'günlere yayılan ölçüm).',
        )
        ..addFlag(
          'sifirla',
          negatable: false,
          help: 'Ara kaydı silip baştan başla.',
        ),
    );
  return parser;
}

String _usage(ArgParser parser) =>
    'Kullanım: dart run tool/niyet_olcum.dart <komut> [seçenekler]\n'
    '  anahtar-uret --out <dosya>\n'
    '  sifrele --in <düz.jsonl> --out <set.jsonl.enc>   ($kSetKeyEnv gerekir)\n'
    '  anahtar-degistir [--set test-a|test-b|test-c]   '
    '($kSetKeyEnv eski, $kNewSetKeyEnv yeni anahtar; varsayılan test-a)\n'
    '  dogrula --set gelistirme|test-a|test-b|test-c\n'
    '  olc --set gelistirme|test-a|test-b|test-c --provider fake|server [--url <adres>] '
    '[--aralik-ms ${kDefaultServerPause.inMilliseconds}] [--rapor <dosya.md>] '
    '[--yeniden] [--devam | --sifirla]\n'
    '  (gizli setler test-a ve test-b yalnız --provider server ile ölçülür; '
    'altyapı durumuyla durunca çıkış kodu $exitIncomplete, --devam ile '
    'sürdür)\n'
    '${parser.usage}';

final class _Context {
  _Context({
    required this.out,
    required this.err,
    required this.env,
    required this.root,
    required this.start,
    required this.providerOverride,
    required this.git,
    required this.now,
    required this.random,
    required this.sleep,
    required this.resumeDirectory,
  });

  final StringSink out;
  final StringSink err;
  final Map<String, String> env;
  final Directory? root;
  final Directory start;
  final ProviderOverride? providerOverride;
  final Future<GitInfo> Function(Directory root) git;
  final DateTime Function() now;
  final Random? random;
  final Future<void> Function(Duration)? sleep;
  final Directory? resumeDirectory;

  String _abs(String path) {
    final file = File(path);
    return (file.isAbsolute ? file : File('${start.path}/$path')).absolute.path;
  }

  bool _insideRoot(String absolutePath) {
    final base = root;
    if (base == null) return false;
    String norm(String p) =>
        p.replaceAll(r'\', '/').replaceAll(RegExp('/+'), '/').toLowerCase();
    final rootPath = norm(base.absolute.path);
    final target = norm(absolutePath);
    return target == rootPath || target.startsWith('$rootPath/');
  }

  // ---------------------------------------------------------------- anahtar

  int generateKey(ArgResults command) {
    final path = _abs(command.option('out')!);
    if (_insideRoot(path)) {
      err.writeln(
        'HATA: anahtar depo içine yazılmaz; depo dışında bir yol ver.',
      );
      return exitFailure;
    }
    final file = File(path);
    if (file.existsSync()) {
      err.writeln('HATA: dosya zaten var; üzerine yazılmaz.');
      return exitFailure;
    }
    try {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(
        '${encodeSetKey(generateSetKey(random: random))}\n',
      );
    } on FileSystemException catch (e) {
      err.writeln('HATA: anahtar yazılamadı (${e.runtimeType}).');
      return exitFailure;
    }
    out
      ..writeln('Anahtar yazıldı: $path')
      ..writeln(
        'Anahtar ekrana basılmadı. Kullanmak için dosyadaki değeri '
        '$kSetKeyEnv ortam değişkenine ver; dosyayı depoya koyma.',
      );
    return exitOk;
  }

  // --------------------------------------------------------------- şifrele

  Future<int> encrypt(ArgResults command) async {
    final loaded = _loadSchema();
    if (loaded == null) return exitFailure;
    final inPath = _abs(command.option('in')!);
    final outPath = _abs(command.option('out')!);
    if (_insideRoot(inPath)) {
      err.writeln(
        'HATA: düz set depo içinde olmamalı; geçici bir klasörden ver.',
      );
      return exitFailure;
    }
    if (!outPath.endsWith('.enc')) {
      err.writeln('HATA: çıktı dosyası .enc ile bitmeli.');
      return exitFailure;
    }
    try {
      final key = setKeyFromEnvironment(env);
      final input = File(inPath);
      if (!input.existsSync()) {
        err.writeln('HATA: girdi dosyası bulunamadı.');
        return exitFailure;
      }
      final source = input.readAsStringSync();
      final set = parseEvalSet(
        source,
        schema: loaded.schema,
        catalog: loaded.tree.catalog,
      );
      if (set.errors.isNotEmpty) {
        // Yalnız satır numarası ve hata türü; satır içeriği yazılmaz.
        for (final error in set.errors) {
          err.writeln('satır ${error.line}: ${error.code}');
        }
        err.writeln('HATA: ${set.errors.length} hata; dosya şifrelenmedi.');
        return exitFailure;
      }
      if (set.rows.isEmpty) {
        err.writeln('HATA: set boş.');
        return exitFailure;
      }
      final sealed = encryptSet(source, key, random: random);
      // Gidiş-dönüş denetimi: yazılan dosya aynı anahtarla çözülebilmeli.
      if (decryptSet(sealed, key) != source) {
        err.writeln('HATA: şifreleme doğrulanamadı.');
        return exitFailure;
      }
      final output = File(outPath);
      output.parent.createSync(recursive: true);
      output.writeAsBytesSync(sealed, flush: true);
      out.writeln('Şifrelendi: $outPath (${set.rows.length} satır)');
      _writeDistribution(set);
      out.writeln('Düz dosyayı şimdi sil; depoya ekleme.');
      return exitOk;
    } on SetCipherException catch (e) {
      err.writeln('HATA: ${e.message}');
      return exitFailure;
    } on Object catch (e) {
      err.writeln('HATA: şifreleme düştü (${e.runtimeType}).');
      return exitFailure;
    }
  }

  // ------------------------------------------------------ anahtar değiştir

  /// Gizli seti (`--set`, varsayılan test-a) eski anahtarla çözer, yeni
  /// anahtarla yeniden şifreler. Düz metin yalnız bellekte kalır; dosya önce
  /// geçici adla yazılır, yeni anahtarla çözülebildiği görülünce yerine
  /// taşınır.
  Future<int> rotateKey(ArgResults command) async {
    final setName = command.option('set')!;
    final base = root;
    if (base == null) {
      err.writeln('HATA: depo kökü bulunamadı.');
      return exitFailure;
    }
    final rawNew = env[kNewSetKeyEnv];
    if (rawNew == null || rawNew.trim().isEmpty) {
      err.writeln('HATA: $kNewSetKeyEnv tanımlı değil.');
      return exitFailure;
    }
    final loaded = _loadSchema();
    if (loaded == null) return exitFailure;
    final file = File('${base.path}/${kSecretSets[setName]!.path}');
    if (!file.existsSync()) {
      err.writeln('HATA: şifreli test seti bulunamadı ($setName).');
      return exitFailure;
    }
    final tmp = File('${file.path}.yeni');
    try {
      final oldKey = setKeyFromEnvironment(env);
      final Uint8List newKey;
      try {
        newKey = decodeSetKey(rawNew);
      } on SetCipherException {
        err.writeln(
          'HATA: $kNewSetKeyEnv 32 baytlık bir anahtarın base64 biçimi olmalı.',
        );
        return exitFailure;
      }
      if (_sameBytes(oldKey, newKey)) {
        err.writeln('HATA: yeni anahtar eskisiyle aynı.');
        return exitFailure;
      }
      final plain = decryptSet(file.readAsBytesSync(), oldKey);
      final set = parseEvalSet(
        plain,
        schema: loaded.schema,
        catalog: loaded.tree.catalog,
      );
      if (set.errors.isNotEmpty || set.rows.isEmpty) {
        err.writeln('HATA: çözülen set geçersiz; anahtar değiştirilmedi.');
        return exitFailure;
      }
      final sealed = encryptSet(plain, newKey, random: random);
      if (decryptSet(sealed, newKey) != plain) {
        err.writeln('HATA: yeniden şifreleme doğrulanamadı.');
        return exitFailure;
      }
      tmp.writeAsBytesSync(sealed, flush: true);
      tmp.renameSync(file.path);
      out
        ..writeln(
          'Anahtar değiştirildi: ${set.rows.length} satır (set: $setName, '
          '${kSecretSets[setName]!.path})',
        )
        ..writeln(
          'Eski anahtar artık bu dosyayı açmaz. Yeni anahtarın yedeğini '
          'doğrula, sonra eski anahtar dosyasını sil. Öteki gizli set aynı '
          'anahtarla şifrelendiyse önce onu da --set ile değiştir.',
        );
      return exitOk;
    } on SetCipherException catch (e) {
      err.writeln('HATA: ${e.message}');
      return exitFailure;
    } on Object catch (e) {
      err.writeln('HATA: anahtar değiştirme düştü (${e.runtimeType}).');
      return exitFailure;
    } finally {
      if (tmp.existsSync()) tmp.deleteSync();
    }
  }

  static bool _sameBytes(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  // --------------------------------------------------------------- doğrula

  Future<int> verify(ArgResults command) async {
    final setName = command.option('set')!;
    final loaded = _loadSchema();
    if (loaded == null) return exitFailure;
    try {
      final source = _readSet(setName);
      if (source == null) return exitFailure;
      final set = parseEvalSet(
        source.text,
        schema: loaded.schema,
        catalog: loaded.tree.catalog,
      );
      out.writeln('Set: $setName');
      out.writeln('Geçerli satır: ${set.rows.length}/${set.lineCount}');
      _writeDistribution(set);
      if (set.errors.isNotEmpty) {
        if (setName != kDevSetName) {
          out.writeln('Hata türleri:');
          for (final e in set.errorCodes.entries) {
            out.writeln('  ${e.key}: ${e.value}');
          }
        } else {
          for (final error in set.errors) {
            out.writeln('satır ${error.line}: ${error.code}');
          }
        }
        return exitFailure;
      }
      return exitOk;
    } on SetCipherException catch (e) {
      err.writeln('HATA: ${e.message}');
      return exitFailure;
    } on Object catch (e) {
      err.writeln('HATA: doğrulama düştü (${e.runtimeType}).');
      return exitFailure;
    }
  }

  // ------------------------------------------------------------------- ölç

  Future<int> measure(ArgResults command) async {
    final setName = command.option('set')!;
    // Geliştirme seti dışındaki her set gizlidir (yanlışlıkla açılmasın).
    final isSecret = setName != kDevSetName;
    final providerName = command.option('provider')!;
    final rerun = command.flag('yeniden');
    final resume = command.flag('devam');
    final reset = command.flag('sifirla');
    final interval = int.tryParse(command.option('aralik-ms')!);
    if (interval == null || interval < 0) {
      err.writeln('HATA: --aralik-ms negatif olmayan bir tam sayı olmalı.');
      return exitUsage;
    }
    if (resume && reset) {
      err.writeln('HATA: --devam ile --sifirla birlikte verilmez.');
      return exitUsage;
    }
    if (resume && rerun) {
      err.writeln(
        'HATA: --devam ile --yeniden birlikte verilmez: --devam başlamış '
        'ölçümü sürdürür, --yeniden yeni ölçüm başlatır.',
      );
      return exitUsage;
    }
    if (isSecret && providerName == 'fake') {
      err.writeln(
        'HATA: $setName sahte sağlayıcıyla ölçülmez; --provider server ver. '
        'Kilidi yalnız gerçek ölçüm yakar.',
      );
      return exitUsage;
    }
    final loaded = _loadSchema();
    if (loaded == null) return exitFailure;
    // Kilit yalnız gizli setlerde vardır ve her setin kendi dosyasıdır.
    final lockPath = isSecret ? kSecretSets[setName]!.lockPath : null;
    final lock = lockPath == null
        ? null
        : UsageLock(File('${root!.path}/$lockPath'));
    if (lock != null && !resume && lock.requiresRerun && !rerun) {
      final interrupted = lock.interruptedCount;
      err.writeln(
        'HATA: $setName daha önce ölçüldü ya da ölçümü yarıda kaldı '
        '(${lock.measurementCount} kayıt'
        '${interrupted > 0 ? ', $interrupted yarım koşu' : ''}; '
        '$lockPath). Yeniden ölçmek için --yeniden ver.',
      );
      return exitFailure;
    }

    // Ara kayıt: varsa üzerine yanlışlıkla yazılmaz.
    final logFile = File('${resumeDirectory!.path}/${resumeFileName(setName)}');
    final logPath = logFile.path;
    Map<String, Object?>? storedSettings;
    int? resumeRun;
    var resumedRerun = false;
    try {
      final probe = ResumeLog(logFile);
      // --sifirla ara kaydı okumaz (bozuk kayıt da silinebilsin).
      final storedRows = reset ? 0 : probe.rowCount;
      if (!resume && !reset && storedRows > 0) {
        err.writeln(
          'HATA: ara kayıt var ($storedRows satır tamamlanmış; $logPath). '
          'Kaldığı yerden sürdürmek için --devam, baştan başlamak için '
          '--sifirla ver (ara kayıt silinir).',
        );
        return exitFailure;
      }
      if (resume) {
        if (!probe.exists) {
          err.writeln(
            'HATA: --devam verildi ama ara kayıt yok ($logPath). İlk koşuyu '
            '--devam olmadan başlat.',
          );
          return exitFailure;
        }
        storedSettings = probe.readSettings();
        if (lock != null) {
          final check = lock.resumableRun(settingsDigest(storedSettings));
          if (check.refusal != null) {
            err.writeln(
              'HATA: $setName sürdürülemez: ${check.refusal} '
              '($lockPath). Ara kayıt silinmedi. Baştan ölçmek için '
              '--sifirla ver (kilit gerektiriyorsa --yeniden ile).',
            );
            return exitFailure;
          }
          resumeRun = check.index;
          resumedRerun = check.rerun;
        }
      }
    } on ResumeLogException catch (e) {
      err.writeln(
        'HATA: ${e.message} ($logPath). Ara kayıt silinmedi; baştan '
        'başlamak için --sifirla ver.',
      );
      return exitFailure;
    }

    // Önceki kayıtlar (rapora not olarak). Devamda yalnız sürdürülen
    // ölçüm kaydından öncekiler.
    final previousInterrupted = lock?.interruptedCountBefore(resumeRun) ?? 0;
    final previousIncomplete = lock?.incompleteCountBefore(resumeRun) ?? 0;
    int? lockIndex;
    int? resumeIndex;
    var completed = 0;
    var total = 0;
    // Kesinti belirtisi (providerUnavailable, çağrı hatası) taşıyan satırlar
    // dizi başarılı bir yanıtla kırılana dek bekletilir: ölçüm bu dizide
    // durursa onlar da kesintinin parçasıdır; ara kayda tamamlanmış satır
    // olarak değil `kesinti` kaydı olarak yazılır, oranlara girmez ve devamda
    // yeniden ölçülür ("satırlar başarısız sayılmadı" kuralı). Durduran
    // satır hiç yazılmaz.
    final pending = <RowOutcome>[];
    ResumeLog? openLog;
    final outageAttempts = <int, int>{};

    MeasurementProvider? provider;
    try {
      final source = _readSet(setName);
      if (source == null) return exitFailure;
      final catalog = loaded.tree.catalog;
      final set = parseEvalSet(
        source.text,
        schema: loaded.schema,
        catalog: catalog,
      );
      if (set.errors.isNotEmpty) {
        err.writeln('HATA: set geçersiz (${set.errors.length} hata).');
        if (isSecret) {
          for (final e in set.errorCodes.entries) {
            err.writeln('  ${e.key}: ${e.value}');
          }
        } else {
          for (final error in set.errors) {
            err.writeln('  satır ${error.line}: ${error.code}');
          }
        }
        return exitFailure;
      }
      total = set.rows.length;

      provider =
          providerOverride?.call() ??
          _provider(providerName, command, Duration(milliseconds: interval));
      if (provider == null) return exitUsage;
      await provider.prepare(catalog);

      final settings = _settingsSummary(
        setName: setName,
        setText: source.text,
        rowCount: set.rows.length,
        catalog: catalog,
        provider: provider,
        command: command,
      );
      final log = ResumeLog(
        logFile,
        key: isSecret ? setKeyFromEnvironment(env) : null,
        random: random,
      );
      final outageRecords = <OutageRecord>[];
      final measurer = Measurer(
        catalog: catalog,
        provider: provider,
        sleep: sleep,
      );
      final restored = <int, RowOutcome>{};
      final learned = <String, String>{};
      final runs = <DateTime>[];
      if (resume) {
        final diff = settingsDifferences(storedSettings!, settings);
        if (diff.isNotEmpty) {
          err.writeln(
            'HATA: ayar özeti ara kayıttakinden farklı (${diff.join(', ')}); '
            'devam reddedildi. Set ya da istem/ayar değişmiş. Ara kayıt '
            'silinmedi ($logPath); baştan başlamak için --sifirla ver.',
          );
          return exitFailure;
        }
        final state = log.read();
        if (state.partialTail) log.dropPartialTail();
        final byLine = {for (final row in set.rows) row.line: row};
        for (final stored in state.rows.values) {
          final row = byLine[stored.id];
          if (row == null) {
            throw const ResumeLogException('ara kayıttaki satır sette yok');
          }
          final outcome = measurer.restore(
            row,
            reply: stored.reply,
            callLatency: stored.callLatency,
            totalLatency: stored.totalLatency,
          );
          if (clientDigestOf(outcome) != stored.clientDigest) {
            throw const ResumeLogException(
              'ara kayıttaki satırın istemci sonucu yeniden kurulamadı '
              '(kural, temizleyici ya da doğrulayıcı kodu değişmiş)',
            );
          }
          restored[stored.id] = outcome;
        }
        for (final outage in state.outages) {
          if (!byLine.containsKey(outage.id)) {
            throw const ResumeLogException('ara kayıttaki satır sette yok');
          }
          outageRecords.add(outage);
          outageAttempts.update(
            outage.id,
            (n) => max(n, outage.attempt),
            ifAbsent: () => outage.attempt,
          );
        }
        learned.addAll(state.learned);
        runs.addAll(state.runs);
      } else {
        // İlk koşu ya da --sifirla: eski ara kayıt silinir.
        log.start(settings);
      }
      completed = restored.length;
      openLog = log;

      if (lock != null) {
        if (resume) {
          // Yeni ölçüm kaydı açılmaz; ilk istekten ÖNCE "devam" kaydı.
          resumeIndex = lock.beginResume(
            setName,
            run: resumeRun!,
            at: now(),
            completed: completed,
            total: total,
          );
        } else {
          // İlk istekten ÖNCE: süreç yarıda kalırsa kayıt "basladi" kalır.
          lockIndex = lock.begin(setName, {
            'baslangic_ani': now().toUtc().toIso8601String(),
            'saglayici': provider.id,
            'yeniden': rerun,
            'ayar_ozeti_sha256': settingsDigest(settings),
          });
        }
      }
      final runStart = now().toUtc();
      log.beginRun(runStart);
      runs.add(runStart);
      if (resume) {
        out.writeln(
          'Devam: $completed/$total satır ara kayıttan alındı; kalan '
          '${total - completed} satır ölçülüyor.',
        );
      }

      void write(RowOutcome outcome) {
        log.appendRow(StoredRow.of(outcome));
        completed++;
      }

      void flush() {
        pending.forEach(write);
        pending.clear();
      }

      final fresh = await measurer.measureAll(
        set.rows,
        skipLines: restored.keys.toSet(),
        onOutcome: (outcome) {
          final reply = outcome.reply;
          if (reply != null) {
            final added = <String, String>{};
            for (final MapEntry(:key, :value) in replySettingsOf(
              reply,
            ).entries) {
              if (value == null) continue;
              final known = learned[key];
              if (known == null) {
                added[key] = value;
              } else if (known != value) {
                throw SettingsChanged(key);
              }
            }
            if (added.isNotEmpty) {
              log.learn(added);
              learned.addAll(added);
            }
            if (isOutageSignal(reply)) {
              pending.add(outcome);
              return;
            }
            // Zaman aşımı diziyi ne uzatır ne kırar (Measurer ile aynı).
            if (reply.failure != AssistantFailure.timeout) flush();
          }
          write(outcome);
        },
      );
      flush();
      final outcomes = [...restored.values, ...fresh]
        ..sort((a, b) => a.row.line.compareTo(b.row.line));
      final days = {
        for (final at in runs) DateTime.utc(at.year, at.month, at.day),
      }.length;
      final outageRows = {for (final o in outageRecords) o.id}.length;
      final freeze = await FreezeRecord.collect(
        root: root!,
        setBytes: source.bytes,
        catalogVersion: catalogVersionOf(catalog),
        outcomes: outcomes,
        now: now(),
        git: git,
      );
      final report = MeasurementReport(
        setName: setName,
        providerId: provider.id,
        outcomes: outcomes,
        freeze: freeze,
        catalog: catalog,
        schedule: (
          runs: runs.length,
          days: days,
          outageRows: outageRows,
          outageAttempts: outageRecords.length,
        ),
      );
      final notes = StringBuffer();
      if (previousInterrupted > 0) {
        notes.writeln(
          '- Not: önceki yarım koşu var ($previousInterrupted kayıt, '
          'kilitte "${UsageLock.started}"). Set o koşuda görülmüş olabilir.',
        );
      }
      if (previousIncomplete > 0) {
        notes.writeln(
          '- Not: önceki altyapı nedeniyle eksik koşu '
          '($previousIncomplete kayıt, kilitte "${UsageLock.incomplete}").',
        );
      }
      final text = notes.isEmpty
          ? report.render(rowDetails: !isSecret)
          : '${report.render(rowDetails: !isSecret)}\n## Önceki koşular\n\n'
                '$notes';
      out.write(text);
      final reportPath = command.option('rapor');
      if (reportPath != null) {
        final file = File(_abs(reportPath));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(text);
        out.writeln('\nRapor yazıldı: ${file.path}');
      }
      if (lock != null) {
        lock.finish(setName, resumeRun ?? lockIndex!, {
          // Devamda ölçümün ilk koşusundaki --yeniden bilgisi korunur.
          ...freeze.toJson(
            provider: provider.id,
            rerun: resume ? resumedRerun : rerun,
          ),
          'ayar_ozeti_sha256': settingsDigest(settings),
          'kosu_sayisi': runs.length,
          'gun_sayisi': days,
        });
        if (resumeIndex != null) {
          lock.endResume(
            setName,
            resumeIndex,
            result: UsageLock.done,
            completed: total,
          );
        }
        out.writeln('$setName "kullanıldı" olarak işaretlendi: $lockPath');
      }
      // Ölçüm bitti: ara kayıt artık gerekmez.
      log.delete();
      return exitOk;
    } on SetCipherException catch (e) {
      err.writeln('HATA: ${e.message}');
      return exitFailure;
    } on MeasurementSetupException catch (e) {
      err.writeln('HATA: ${e.message}');
      return exitFailure;
    } on ResumeLogException catch (e) {
      err.writeln(
        'HATA: ${e.message} ($logPath). Ara kayıt silinmedi; baştan '
        'başlamak için --sifirla ver.',
      );
      return exitFailure;
    } on SettingsChanged catch (e) {
      // Yalnız ayar adı; değer ve satır içeriği yok.
      if (lock != null && lockIndex != null) {
        lock.markIncomplete(
          setName,
          lockIndex,
          kind: UsageLock.settingsChanged,
          measured: completed,
          total: total,
        );
      }
      if (lock != null && resumeIndex != null) {
        lock.endResume(
          setName,
          resumeIndex,
          result: UsageLock.settingsChanged,
          completed: completed,
        );
      }
      err.writeln(
        'HATA: sunucu yanıtındaki "${e.key}" ara kayıttakinden farklı; '
        'ölçüm durdu ($completed/$total satır tamamlanmıştı, bu satır '
        'yazılmadı). İstem/ayar ölçüm boyunca değişmemeli. Ara kayıt '
        'silinmedi ($logPath); baştan başlamak için --sifirla ver.',
      );
      return exitFailure;
    } on IncompleteMeasurement catch (e) {
      // Yalnız durum adı ve sayılar; satır içeriği yok.
      // Tamamlanan: ara kayda yazılmış satırlar. Bekleyen kesinti satırları
      // `kesinti` kaydı olarak yazılır (tamamlanmış sayılmaz).
      final outageRows = pending.length;
      final log = openLog;
      if (log != null) {
        final at = now();
        for (final o in pending) {
          final attempt = (outageAttempts[o.row.line] ?? 0) + 1;
          outageAttempts[o.row.line] = attempt;
          log.appendOutage(OutageRecord.of(o, attempt: attempt, at: at));
        }
      }
      pending.clear();
      if (lock != null && lockIndex != null) {
        lock.markIncomplete(
          setName,
          lockIndex,
          kind: e.kind,
          measured: completed,
          total: e.total,
        );
      }
      if (lock != null && resumeIndex != null) {
        lock.endResume(
          setName,
          resumeIndex,
          result: UsageLock.incomplete,
          kind: e.kind,
          completed: completed,
        );
      }
      err
        ..writeln(
          'EKSİK ÖLÇÜM: altyapı durumu "${e.kind}" görüldü'
          '${e.kind == kOutageKind ? ' (art arda $kOutageStreakLimit '
                    'sağlayıcı hatası)' : ''}; ölçüm durdu '
          '(${e.measured}/${e.total} satır işlenmişti).',
        )
        ..writeln(
          'Satırlar başarısız sayılmadı, rapor yazılmadı'
          '${isSecret ? ', $setName kilidi yakılmadı (kayıt '
                    '"${resumeIndex != null ? UsageLock.resumed : UsageLock.incomplete}")' : ''}.',
        )
        ..writeln(
          '$completed/${e.total} satır tamamlandı ve ara kayıtta '
          'saklandı ($logPath). Durduran satır yazılmadı'
          '${outageRows > 0 ? '; ondan hemen önceki $outageRows sağlayıcı '
                    'hatası satırı kesintinin parçası sayıldı, "kesinti" '
                    'olarak kaydedildi (oranlara girmez, devamda yeniden '
                    'ölçülür)' : ''}. Kota yenilenince '
          '(günlük kotada yarın) ya da sorun giderilince aynı komutu '
          '--devam ile çalıştırarak sürdür; baştan başlamak için --sifirla.',
        );
      return exitIncomplete;
    } on Object catch (e) {
      // İstisna iletisi satır metni taşıyabilir: yalnız tür adı.
      err.writeln('HATA: ölçüm düştü (${e.runtimeType}).');
      return exitFailure;
    } finally {
      await provider?.close();
    }
  }

  /// Ara kaydın ayar özeti: ölçüm sonucunu etkileyen ve ölçüm boyunca
  /// değişmemesi gereken her şey. Satır içeriği yoktur. Sağlayıcı kimliği,
  /// model, istem sürümü ve sağlayıcı istek biçimi ayarları yalnız yanıtta
  /// gelir; onlar ara kayda yanıttan öğrenilince eklenir ([replySettingsOf]).
  Map<String, Object?> _settingsSummary({
    required String setName,
    required String setText,
    required int rowCount,
    required TopicCatalog catalog,
    required MeasurementProvider provider,
    required ArgResults command,
  }) {
    final surumler = File(
      '${root!.path}/backend/ilim_server/prompts/SURUMLER.json',
    );
    final server = provider is ServerMeasurementProvider ? provider : null;
    return {
      'set': setName,
      // Çözülmüş metnin özeti: anahtar değişse de aynı kalır.
      'set_icerik_sha256': sha256.convert(utf8.encode(setText)).toString(),
      'satir_sayisi': rowCount,
      'katalog_surumu': catalogVersionOf(catalog),
      'niyet_semasi': kIntentSchemaVersion,
      'surumler_sha256': surumler.existsSync()
          ? promptDigest(surumler.readAsStringSync())
          : null,
      'olcum_saglayicisi': provider.id,
      'sunucu_saglayici_adi': server?.providerDisplayName,
      'bilgilendirme_surumu': server?.disclosureVersion,
      'istemci_sure_ms': provider.id == 'server'
          ? int.tryParse(command.option('sure-ms') ?? '')
          : null,
    };
  }

  MeasurementProvider? _provider(
    String name,
    ArgResults command,
    Duration pause,
  ) {
    if (name == 'fake') return FakeRuleEchoProvider();
    final raw = command.option('url');
    final url = raw == null ? null : _normalizeUrl(raw);
    if (url == null) {
      err.writeln('HATA: --provider server için geçerli bir --url gerekir.');
      return null;
    }
    final token = env[kDevTokenEnv];
    final limitMs = int.tryParse(command.option('sure-ms') ?? '');
    if (limitMs == null || limitMs < 1000 || limitMs > 120000) {
      err.writeln('HATA: --sure-ms 1000 ile 120000 arasında olmalı.');
      return null;
    }
    if (limitMs != AssistantApi.timeout.inMilliseconds) {
      out.writeln(
        'NOT: istemci sınırı $limitMs ms; gecikme hedefi bu ölçümle '
        'doğrulanamaz.',
      );
    }
    return ServerMeasurementProvider(
      AssistantApi(
        ServerpodAssistantTransport.connect(url, devToken: token),
        limit: Duration(milliseconds: limitMs),
      ),
      pause: pause,
      random: random,
    );
  }

  static String? _normalizeUrl(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }
    final text = uri.toString();
    return text.endsWith('/') ? text : '$text/';
  }

  // ------------------------------------------------------------ yardımcı

  ({JsonSchema schema, TopicTree tree})? _loadSchema() {
    final base = root;
    if (base == null) {
      err.writeln('HATA: depo kökü bulunamadı (--kok ver).');
      return null;
    }
    final treeFile = File('${base.path}/content/schema/konu-agaci.yaml');
    final schemaFile = File('${base.path}/content/schema/niyet.schema.json');
    if (!treeFile.existsSync() || !schemaFile.existsSync()) {
      err.writeln('HATA: konu ağacı ya da niyet şeması bulunamadı.');
      return null;
    }
    final tree = parseTopicTree(
      treeFile.readAsStringSync(),
      'konu-agaci.yaml',
    ).tree;
    if (tree == null) {
      err.writeln('HATA: konu ağacı okunamadı.');
      return null;
    }
    return (
      schema: JsonSchema(
        jsonDecode(schemaFile.readAsStringSync()) as Map<String, Object?>,
      ),
      tree: tree,
    );
  }

  /// Seti okur. Gizli setler yalnız bellekte çözülür.
  ({String text, Uint8List bytes})? _readSet(String setName) {
    final isSecret = setName != kDevSetName;
    final path = isSecret ? kSecretSets[setName]!.path : kDevSetPath;
    final file = File('${root!.path}/$path');
    if (!file.existsSync()) {
      err.writeln('HATA: set dosyası bulunamadı: $path');
      return null;
    }
    final bytes = file.readAsBytesSync();
    if (!isSecret) {
      return (text: file.readAsStringSync(), bytes: bytes);
    }
    final key = setKeyFromEnvironment(env);
    return (text: decryptSet(bytes, key), bytes: bytes);
  }

  void _writeDistribution(EvalSet set) {
    out.writeln('Sınıf dağılımı:');
    for (final e in set.distribution.entries) {
      out.writeln('  ${e.key.label}: ${e.value}');
    }
  }
}
