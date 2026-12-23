/// "Neden?" editör aracı komutları (B5 görev 49).
///
/// ```text
/// dart run bin/neden_araci.dart taslak --soru <id> [--hassas-ac]
///     [--saglayici fake|gemini --katman ucretsiz|ucretli] [--cikti <klasör>]
/// dart run bin/neden_araci.dart onayla --taslak <klasör/<id>.taslak.json>
/// dart run bin/neden_araci.dart duzeltme --soru <id> (--metin <dosya> | --taslak <dosya>)
/// dart run bin/neden_araci.dart iptal --soru <id>
/// dart run bin/neden_araci.dart denetle
/// ```
///
/// Kurallar:
/// - Model **yeni dinî bilgi üretmez**; çıktı her zaman taslaktır. `taslak`
///   YAML'a yazmaz; yalnız taslak dosyası ve yan yana HTML rapor üretir.
/// - Onaysız (`durum: onayli` olmayan) soruda `taslak`, `onayla` ve
///   `duzeltme` çalışmaz.
/// - Her soru hassastır (`ContentQuestion.isSensitive`; içeriğin tamamı
///   dinîdir): model taslağı **varsayılan kapalıdır**; `--hassas-ac` ile
///   açılır ve onayda farklı bir kişinin **ikinci onayı** gerekir.
/// - **Etkileşimsiz onay bayrağı yoktur.** `onayla`, `duzeltme` ve `iptal`
///   etkileşimli terminal ister; editör adını ve soru kimliğini elle yazar.
/// - YAML'a yalnız editör onayından sonra, `yaml_edit` ile yazılır; önce
///   onay defterine (salt ekleme, özet zincirli) kayıt eklenir.
/// - Otomatik denetimde hata varsa onay verilmez; editör bunu geçemez.
///   Çakışmada sadeleştirme yapılmaz, mevcut açıklama kalır. Otomatik
///   denetim güvence değildir.
/// - Varsayılan sağlayıcı sahtedir (ağ yok, açıklamayı aynen döndürür).
///   Gerçek sağlayıcıya yalnız projenin kendi yazdığı açıklama metni gider
///   (kullanıcı kararı 2026-12-20, ADR 0024 ek not). Açıklamada alıntı
///   (tırnak içi bölüm) ya da Arapça harf varsa (`quotation_guard.dart`)
///   gerçek sağlayıcı **çağrılmaz**: araç [nedenSkipped] ile durur, editör
///   elle sadeleştirir. Bu kural katmandan ve `--hassas-ac`'tan bağımsızdır.
/// - Gerçek sağlayıcı katman beyanı ister: `--katman ucretsiz` ya da
///   `--katman ucretli` (varsayılan yok). Ücretsiz katmanda Google gönderilen
///   metni ürün geliştirmede kullanabilir ve insan inceleyebilir; alıntısız,
///   kişisel veri içermeyen ve zaten yayımlanacak kendi metnimiz için kabul
///   edildi. Katmanı araç doğrulayamaz; editörün beyanıdır.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:args/args.dart';

import '../assistant/assistant_config.dart' show kGeminiModelId;
import '../assistant/llm/gemini_provider.dart';
import '../assistant/llm/llm_provider.dart';
import '../assistant/prompt/prompt_template.dart' show promptDigest;
import 'approval_ledger.dart';
import 'question_store.dart';
import 'quotation_guard.dart';
import 'review_report.dart';
import 'sade_checks.dart';

/// Başarı.
const int nedenOk = 0;

/// Ret ya da hata.
const int nedenFailure = 1;

/// Atlandı (hata değil): açıklama alıntı ya da Arapça harf içerdiği için
/// gerçek sağlayıcı çağrılmadı, taslak üretilmedi; editör elle sadeleştirir.
/// Taslak dosyası olmadığından 0 değildir (zincirlenen `onayla` çalışmaz).
const int nedenSkipped = 2;

/// Yanlış kullanım.
const int nedenUsage = 64;

/// İstem sürümü.
const String kNedenPromptVersion = 'neden_sade_v2';

/// Gemini anahtarının ortam değişkeni (yalnız bu araç ve
/// `--saglayici gemini`; sunucu anahtarı `passwords.yaml`/`getPassword`
/// ile okumaya devam eder).
const String kNedenGeminiKeyEnv = 'GEMINI_API_KEY';

/// Ücretli katman değeri.
const String kNedenPaidTier = 'ucretli';

/// Ücretsiz katman değeri (alıntısız açıklamada serbest; karar 2026-12-20).
const String kNedenFreeTier = 'ucretsiz';

/// Sahte (ağsız) sağlayıcı kimliği.
const String kNedenFakeProvider = 'fake';

/// Model çağrısı süre sınırı.
const Duration kNedenTimeout = Duration(seconds: 30);

/// Modelden istenen çıktı şeması.
const Map<String, Object?> kNedenSchema = {
  'type': 'object',
  'properties': {
    'aciklama_sade': {'type': 'string'},
  },
  'required': ['aciklama_sade'],
};

/// Sağlayıcı kurucusu (testte sahte sağlayıcı).
typedef NedenProviderFactory = LlmProvider Function(String id);

/// Aracı çalıştırır.
Future<int> runNedenAraci(
  List<String> arguments, {
  required StringSink out,
  required StringSink err,
  required String? Function() readLine,
  required bool interactive,
  Directory? workingDirectory,
  NedenProviderFactory? providerFactory,
  Map<String, String>? environment,
  DateTime Function()? now,
  Random? random,
}) async {
  final parser = _parser();
  final ArgResults args;
  try {
    args = parser.parse(arguments);
  } on FormatException catch (e) {
    err
      ..writeln(e.message)
      ..writeln(_usage(parser));
    return nedenUsage;
  }
  final command = args.command;
  if (command == null) {
    out.writeln(_usage(parser));
    return args.flag('help') ? nedenOk : nedenUsage;
  }
  final rootOption = args.option('kok');
  final root = rootOption != null
      ? Directory(rootOption)
      : findContentRoot(workingDirectory ?? Directory.current);
  if (root == null) {
    err.writeln('HATA: depo kökü bulunamadı (--kok ver).');
    return nedenFailure;
  }
  final tool = _Tool(
    root: root,
    out: out,
    err: err,
    readLine: readLine,
    interactive: interactive,
    env: environment ?? Platform.environment,
    providerFactory: providerFactory,
    now: now ?? DateTime.now,
    random: random ?? Random.secure(),
  );
  try {
    return switch (command.name) {
      'taslak' => await tool.draft(command),
      'onayla' => tool.approve(command),
      'duzeltme' => tool.correct(command),
      'iptal' => tool.cancel(command),
      'denetle' => tool.audit(),
      _ => nedenUsage,
    };
  } on _Abort catch (e) {
    err.writeln('HATA: ${e.message}');
    return nedenFailure;
  }
}

/// [start] klasöründen yukarı doğru `content/schema/konu-agaci.yaml`
/// bulunan klasörü arar.
Directory? findContentRoot(Directory start) {
  var dir = start.absolute;
  while (true) {
    if (File('${dir.path}/content/schema/konu-agaci.yaml').existsSync()) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) return null;
    dir = parent;
  }
}

ArgParser _parser() {
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false)
    ..addOption('kok', help: 'Depo kökü.');
  parser
    ..addCommand(
      'taslak',
      ArgParser()
        ..addOption('soru', mandatory: true, help: 'Soru kimliği.')
        ..addFlag(
          'hassas-ac',
          negatable: false,
          help:
              'Model taslağını aç (her soru hassastır; onayda ikinci '
              'onay gerekir).',
        )
        ..addOption(
          'saglayici',
          allowed: [kNedenFakeProvider, 'gemini'],
          defaultsTo: kNedenFakeProvider,
        )
        ..addOption(
          'katman',
          allowed: [kNedenFreeTier, kNedenPaidTier],
          help:
              'Gerçek sağlayıcının katmanı (zorunlu beyan, varsayılan yok). '
              'Alıntı ya da Arapça harf içeren açıklama hiçbir katmanda '
              'gönderilmez.',
        )
        ..addOption('cikti', help: 'Taslak klasörü (varsayılan build/neden).'),
    )
    ..addCommand(
      'onayla',
      ArgParser()..addOption('taslak', mandatory: true),
    )
    ..addCommand(
      'duzeltme',
      ArgParser()
        ..addOption('soru', mandatory: true)
        ..addOption('metin', help: 'Editörün düzelttiği metnin dosyası.')
        ..addOption('taslak', help: 'Yeni model taslağı (taslak.json).'),
    )
    ..addCommand('iptal', ArgParser()..addOption('soru', mandatory: true))
    ..addCommand('denetle', ArgParser());
  return parser;
}

String _usage(ArgParser parser) =>
    'Kullanım: dart run bin/neden_araci.dart <komut>\n'
    '  taslak --soru <id> [--hassas-ac] '
    '[--saglayici fake|gemini --katman $kNedenFreeTier|$kNedenPaidTier] '
    '[--cikti <klasör>]\n'
    '  onayla --taslak <dosya>\n'
    '  duzeltme --soru <id> (--metin <dosya> | --taslak <dosya>)\n'
    '  iptal --soru <id>\n'
    '  denetle\n'
    'Onay, düzeltme ve iptal etkileşimli terminal ister; onay bayrağı yoktur.\n'
    '${parser.usage}';

final class _Abort implements Exception {
  const _Abort(this.message);
  final String message;
}

final class _Tool {
  _Tool({
    required this.root,
    required this.out,
    required this.err,
    required this.readLine,
    required this.interactive,
    required this.env,
    required this.providerFactory,
    required this.now,
    required this.random,
  });

  final Directory root;
  final StringSink out;
  final StringSink err;
  final String? Function() readLine;
  final bool interactive;
  final Map<String, String> env;
  final NedenProviderFactory? providerFactory;
  final DateTime Function() now;
  final Random random;

  Directory get _questions => Directory('${root.path}/content/sorular');
  File get _ledgerFile => File('${root.path}/$kLedgerPath');
  Directory get _prompts =>
      Directory('${root.path}/backend/ilim_server/prompts');

  QuestionStore _store() => QuestionStore.load(_questions);

  ContentQuestion _approvedQuestion(QuestionStore store, String id) {
    final q = store.byId(id);
    if (q == null) throw _Abort('soru bulunamadı: $id');
    if (!q.isApproved) {
      throw _Abort(
        'soru onaylı değil (durum: ${q.status}); araç yalnız onaylı '
        'sorularda çalışır',
      );
    }
    return q;
  }

  ApprovalLedger _ledger() {
    final ledger = ApprovalLedger.load(_ledgerFile);
    if (!ledger.isValid) {
      for (final issue in ledger.issues) {
        err.writeln('  $issue');
      }
      throw const _Abort('onay defteri tutarsız; önce "denetle" ile incele');
    }
    return ledger;
  }

  SadeCheckReport _check(ContentQuestion q, String sade) => checkSade(
    original: q.explanation,
    sade: sade,
    context: [q.text, ?q.correctChoice],
  );

  // ---------------------------------------------------------------- taslak

  Future<int> draft(ArgResults command) async {
    final store = _store();
    final q = _approvedQuestion(store, command.option('soru')!);
    final providerId = command.option('saglayici')!;
    final realProvider = providerId != kNedenFakeProvider;
    // Alıntı kapısı her şeyden önce: --hassas-ac ve katman bunu aşamaz.
    final quotation = findQuotation(q.explanation);
    if (realProvider && quotation != null) {
      out
        ..writeln(
          'ATLANDI: Bu açıklama alıntı içeriyor '
          '(${_quotationLabel(quotation)}); model taslağı istenmez, elle '
          'sadeleştir. Sağlayıcı çağrılmadı, taslak yazılmadı.',
        )
        ..writeln(
          'Elle sadeleştirme: sahte sağlayıcıyla (ağsız) taslak üret, '
          'taslaktaki "aciklama_sade" alanını düzenle ve "onayla" ile '
          'onayla; tırnak içi ve Arapça bölümler birebir kalır.',
        );
      return nedenSkipped;
    }
    final openSensitive = command.flag('hassas-ac');
    if (q.isSensitive && !openSensitive) {
      throw const _Abort(
        'dinî içerik: model taslağı her soruda varsayılan kapalı. '
        'Açmak için --hassas-ac ver; onayda ikinci onay gerekir.',
      );
    }
    final tier = realProvider
        ? _requireTierForRealProvider(providerId, command.option('katman'))
        : null;
    final prompt = _loadPrompt();
    final provider = _provider(providerId);
    final delimiter = List.generate(
      8,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final userText =
        '<<<VERI-$delimiter>>>\n${q.explanation}\n<<<SON-$delimiter>>>';

    final LlmCompletion completion;
    try {
      completion = await provider.structuredCompletion(
        systemPrompt: prompt,
        userText: userText,
        jsonSchema: kNedenSchema,
        timeout: kNedenTimeout,
      );
    } on LlmProviderException catch (e) {
      throw _Abort('model çağrısı başarısız ($e)');
    }
    if (tier == kNedenFreeTier) {
      out.writeln(
        'Ücretsiz katman: Google gönderilen metni ürün geliştirmede '
        'kullanabilir ve insan inceleyebilir; yalnız alıntısız kendi '
        'açıklamamız gönderildi.',
      );
    }
    final sade = _parseOutput(completion.text);
    if (sade == null) throw const _Abort('model çıktısı geçersiz; taslak yok');

    final checks = _check(q, sade);
    final created = now().toUtc();
    final dir = Directory(command.option('cikti') ?? '${root.path}/build/neden')
      ..createSync(recursive: true);
    final draftFile = File('${dir.path}/${q.id}.taslak.json');
    final reportFile = File('${dir.path}/${q.id}.html');
    draftFile.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({
        'tur': 'neden-taslak',
        'soru_id': q.id,
        'soru_surum': q.version,
        'aciklama_ozet': textDigest(q.explanation),
        'aciklama_sade': sade,
        'hassas': q.isSensitive,
        'saglayici': provider.id,
        'model': provider.modelId,
        'istem_surumu': kNedenPromptVersion,
        'olusturma': created.toIso8601String(),
        'denetim': [
          for (final f in checks.findings) {'kod': f.code, 'onem': f.severity.name, 'ayrinti': f.detail},
        ],
      })}\n',
    );
    reportFile.writeAsStringSync(
      renderReviewReport(
        ReviewInput(
          questionId: q.id,
          questionText: q.text,
          sources: q.sources,
          providerId: provider.id,
          modelId: provider.modelId,
          promptVersion: kNedenPromptVersion,
          original: q.explanation,
          sade: sade,
          checks: checks,
          sensitive: q.isSensitive,
          createdAt: created,
        ),
      ),
    );
    out
      ..writeln('Taslak (YAML\'a yazılmadı): ${draftFile.path}')
      ..writeln('İnceleme raporu: ${reportFile.path}');
    _printFindings(checks);
    out.writeln(kAutomaticCheckDisclaimer);
    return nedenOk;
  }

  String _loadPrompt() {
    final registry = jsonDecode(
      File('${_prompts.path}/SURUMLER.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final entry = registry[kNedenPromptVersion];
    final text = File(
      '${_prompts.path}/$kNedenPromptVersion.md',
    ).readAsStringSync().replaceAll('\r\n', '\n');
    if (entry is! Map<String, Object?> ||
        promptDigest(text) != entry['sha256']) {
      throw const _Abort(
        'istem içeriği SURUMLER.json özetiyle uyuşmuyor; yeni sürüm açın',
      );
    }
    return text;
  }

  /// Gerçek sağlayıcı açık katman beyanı ister (varsayılan yok). Katmanı
  /// araç doğrulayamaz; editörün beyanıdır. İki katman da yalnız alıntısız
  /// açıklamayı alır (alıntı kapısı bundan önce çalışır).
  static String _requireTierForRealProvider(String providerId, String? tier) {
    if (tier == null) {
      throw _Abort(
        'gerçek sağlayıcı ($providerId) katman beyanı ister: '
        '"--katman $kNedenFreeTier" ya da "--katman $kNedenPaidTier".',
      );
    }
    return tier;
  }

  static String _quotationLabel(QuotationFinding f) => switch (f.kind) {
    QuotationKind.quote => 'tırnak içi bölüm: ${f.excerpt}',
    QuotationKind.arabic => 'Arapça harf: ${f.excerpt}',
  };

  LlmProvider _provider(String id) {
    final factory = providerFactory;
    if (factory != null) return factory(id);
    if (id == kNedenFakeProvider) return EchoSadeProvider();
    final key = env[kNedenGeminiKeyEnv];
    if (key == null || key.trim().isEmpty) {
      throw const _Abort('$kNedenGeminiKeyEnv tanımlı değil');
    }
    return GeminiProvider(apiKey: key, modelId: kGeminiModelId);
  }

  static String? _parseOutput(String text) {
    final Object? json;
    try {
      json = jsonDecode(text.trim());
    } on FormatException {
      return null;
    }
    if (json is! Map<String, Object?> ||
        json.length != 1 ||
        json['aciklama_sade'] is! String) {
      return null;
    }
    final value = (json['aciklama_sade']! as String).trim();
    return value.isEmpty ? null : value;
  }

  // ---------------------------------------------------------------- onayla

  int approve(ArgResults command) {
    _requireInteractive();
    final file = File(command.option('taslak')!);
    if (!file.existsSync()) throw const _Abort('taslak dosyası bulunamadı');
    final draft = jsonDecode(file.readAsStringSync());
    if (draft is! Map<String, Object?> ||
        draft['tur'] != 'neden-taslak' ||
        draft['soru_id'] is! String ||
        draft['aciklama_sade'] is! String) {
      throw const _Abort('taslak dosyası tanınmadı');
    }
    final store = _store();
    final q = _approvedQuestion(store, draft['soru_id']! as String);
    if (draft['aciklama_ozet'] != textDigest(q.explanation) ||
        draft['soru_surum'] != q.version) {
      throw const _Abort(
        'onaylı açıklama ya da soru sürümü taslaktan sonra değişti; '
        'yeni taslak üret',
      );
    }
    final ledger = _ledger();
    if (ledger.currentFor(q.id) != null) {
      throw const _Abort('bu soruda geçerli bir onay var; "duzeltme" kullan');
    }
    final sade = draft['aciklama_sade']! as String;
    _confirmAndWrite(
      q: q,
      ledger: ledger,
      sade: sade,
      kind: LedgerKind.onay,
      modelId: draft['model'] as String?,
      promptVersion: draft['istem_surumu'] as String?,
    );
    return nedenOk;
  }

  // -------------------------------------------------------------- duzeltme

  int correct(ArgResults command) {
    _requireInteractive();
    final textPath = command.option('metin');
    final draftPath = command.option('taslak');
    if ((textPath == null) == (draftPath == null)) {
      throw const _Abort('--metin ya da --taslak seçeneklerinden biri gerekli');
    }
    final store = _store();
    final q = _approvedQuestion(store, command.option('soru')!);
    final ledger = _ledger();
    final current = ledger.currentFor(q.id);
    if (current == null) {
      throw const _Abort('düzeltilecek geçerli onay yok; "onayla" kullan');
    }
    String sade;
    String? modelId;
    String? promptVersion;
    if (textPath != null) {
      sade = File(textPath).readAsStringSync().trim();
    } else {
      final draft = jsonDecode(File(draftPath!).readAsStringSync());
      if (draft is! Map<String, Object?> ||
          draft['tur'] != 'neden-taslak' ||
          draft['soru_id'] != q.id ||
          draft['aciklama_sade'] is! String ||
          draft['aciklama_ozet'] != textDigest(q.explanation) ||
          draft['soru_surum'] != q.version) {
        throw const _Abort(
          'taslak bu soruya, güncel açıklamaya ya da güncel soru sürümüne '
          'ait değil',
        );
      }
      sade = draft['aciklama_sade']! as String;
      modelId = draft['model'] as String?;
      promptVersion = draft['istem_surumu'] as String?;
    }
    _confirmAndWrite(
      q: q,
      ledger: ledger,
      sade: sade,
      kind: LedgerKind.duzeltme,
      previous: current.sequence,
      modelId: modelId,
      promptVersion: promptVersion,
    );
    return nedenOk;
  }

  // ----------------------------------------------------------------- iptal

  int cancel(ArgResults command) {
    _requireInteractive();
    final store = _store();
    final id = command.option('soru')!;
    final q = store.byId(id);
    if (q == null) throw _Abort('soru bulunamadı: $id');
    final ledger = _ledger();
    final current = ledger.currentFor(q.id);
    if (current == null) throw const _Abort('iptal edilecek geçerli onay yok');
    out
      ..writeln('Soru: ${q.id}')
      ..writeln(
        'İptal edilecek sade açıklama: ${q.simple ?? '(içerikte yok)'}',
      );
    final editor = _ask('Editör adı: ');
    final reason = _ask('İptal gerekçesi: ');
    if (reason.length < 3) throw const _Abort('gerekçe zorunlu');
    _confirmId(q.id, 'İptal için soru kimliğini yaz (${q.id}): ');
    final second = q.isSensitive ? _secondApproval(q.id, editor) : null;
    final updated = editSimple(q, null);
    ledger.append(
      LedgerEntryDraft(
        kind: LedgerKind.iptal,
        questionId: q.id,
        questionVersion: q.version,
        sourceDigest: textDigest(q.explanation),
        sadeDigest: current.sadeDigest,
        editor: editor,
        secondApprover: second,
        sensitive: q.isSensitive,
        previous: current.sequence,
        reason: reason,
        at: now(),
      ),
    );
    writeAtomically(q.file, updated);
    out.writeln('İptal edildi; sade açıklama içerikten kaldırıldı.');
    return nedenOk;
  }

  // --------------------------------------------------------------- denetle

  int audit() {
    final ledger = ApprovalLedger.load(_ledgerFile);
    final issues = checkConsistency(
      ledger,
      _store().questions.map((q) => q.toExplanation()),
    );
    if (issues.isEmpty) {
      out.writeln(
        'Onay defteri ve içerik tutarlı (${ledger.entries.length} kayıt).',
      );
      return nedenOk;
    }
    for (final issue in issues) {
      err.writeln('  $issue');
    }
    err.writeln('HATA: ${issues.length} tutarsızlık.');
    return nedenFailure;
  }

  // ------------------------------------------------------------ ortak akış

  void _confirmAndWrite({
    required ContentQuestion q,
    required ApprovalLedger ledger,
    required String sade,
    required LedgerKind kind,
    int? previous,
    String? modelId,
    String? promptVersion,
  }) {
    final checks = _check(q, sade);
    out
      ..writeln('Soru: ${q.id}')
      ..writeln('Onaylı açıklama: ${q.explanation}')
      ..writeln('Sade açıklama:   $sade');
    _printFindings(checks);
    out.writeln(kAutomaticCheckDisclaimer);
    if (checks.hasErrors) {
      throw const _Abort('otomatik denetimde hata var; onay verilmez');
    }
    final editor = _ask('Editör adı: ');
    if (editor.length < 2) throw const _Abort('editör adı zorunlu');
    String? reason;
    if (kind == LedgerKind.duzeltme) {
      reason = _ask('Düzeltme gerekçesi: ');
      if (reason.length < 3) throw const _Abort('gerekçe zorunlu');
    }
    _confirmId(
      q.id,
      'Metni kaynağıyla karşılaştırdım; onaylamak için soru kimliğini yaz '
      '(${q.id}): ',
    );
    final second = q.isSensitive ? _secondApproval(q.id, editor) : null;

    // Önce yeni YAML bellekte hazırlanır ve doğrulanır, sonra deftere
    // eklenir, en son dosya yazılır.
    final updated = editSimple(q, sade);
    ledger.append(
      LedgerEntryDraft(
        kind: kind,
        questionId: q.id,
        questionVersion: q.version,
        sourceDigest: textDigest(q.explanation),
        sadeDigest: textDigest(sade),
        editor: editor,
        secondApprover: second,
        sensitive: q.isSensitive,
        previous: previous,
        reason: reason,
        modelId: modelId,
        promptVersion: promptVersion,
        at: now(),
      ),
    );
    writeAtomically(q.file, updated);
    out.writeln('Onaylandı: defterde kayıt ve ${q.file.path} güncellendi.');
  }

  String _secondApproval(String id, String editor) {
    out.writeln('Hassas soru (hadis/ayet/fıkıh): ikinci onay gerekli.');
    final second = _ask('İkinci onaylayan adı (farklı kişi): ');
    if (second.length < 2 ||
        second.toLowerCase() == editor.trim().toLowerCase()) {
      throw const _Abort('ikinci onay farklı bir kişiden olmalı');
    }
    _confirmId(id, 'İkinci onay için soru kimliğini yaz ($id): ');
    return second;
  }

  void _confirmId(String id, String prompt) {
    if (_ask(prompt) != id) throw const _Abort('onay verilmedi');
  }

  String _ask(String prompt) {
    out.write(prompt);
    final line = readLine();
    if (line == null) throw const _Abort('girdi bitti; onay verilmedi');
    return line.trim();
  }

  void _requireInteractive() {
    if (!interactive) {
      throw const _Abort(
        'onay, düzeltme ve iptal etkileşimli terminal ister (onay bayrağı '
        'yoktur). Git Bash/mintty yerine PowerShell ya da cmd kullan.',
      );
    }
  }

  void _printFindings(SadeCheckReport checks) {
    if (checks.findings.isEmpty) {
      out.writeln('Otomatik denetim: bulgu yok.');
      return;
    }
    for (final f in checks.findings) {
      out.writeln(
        '  ${f.severity == FindingSeverity.error ? 'HATA' : 'uyarı'}: '
        '${f.code}: ${f.detail}',
      );
    }
  }
}

/// Ağsız sahte sağlayıcı: açıklamayı değiştirmeden döndürür (akışı denemek
/// için; sadeleştirme yapmaz).
final class EchoSadeProvider implements LlmProvider {
  @override
  String get id => kNedenFakeProvider;

  @override
  String get modelId => 'fake-yanki';

  @override
  String get displayName => 'Sahte (yankı)';

  @override
  String get requestSettings => RequestSettings.fake;

  @override
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  }) async {
    final lines = const LineSplitter().convert(userText);
    final body = lines.length >= 2
        ? lines.sublist(1, lines.length - 1).join('\n')
        : userText;
    return LlmCompletion(
      text: jsonEncode({'aciklama_sade': body}),
      finishReason: 'STOP',
    );
  }
}
