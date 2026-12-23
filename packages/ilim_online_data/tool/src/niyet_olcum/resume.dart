/// Ara kayıt: günlere yayılan ölçümde "kaldığı yerden devam" (B5).
///
/// Ücretsiz sağlayıcı kotası (ör. günde 100 istek) bir seti tek günde
/// ölçmeye yetmeyebilir. Ölçüm her satır bitince o satırın **ham sonucunu**
/// (sunucu yanıtı ya da çağrı hatası ve ölçülen süreler) ara kayda ekler;
/// `--devam` ile sonraki koşu tamamlanmış satırları atlar.
///
/// Dosya biçimi (sürüm 1): satır başına bir JSON nesnesi (NDJSON).
///
/// ```text
/// {"tur":"ayar_ozeti","surum":1,"ayar_ozeti":{…}}       ilk satır
/// {"tur":"kosu","baslangic":"<UTC ISO-8601>"}            her koşu başında
/// {"tur":"ayar_ozeti_ek","model":"…", …}                 yanıttan öğrenilince
///                                (saglayici_kimligi, model, istem_surumu,
///                                 istek_ayarlari)
/// {"tur":"satir","id":<n>,"sonuc":{…}}                   geliştirme seti
/// {"tur":"satir","sifreli":"<base64>"}                   gizli set
/// {"tur":"kesinti","id":<n>,"hata":"…","deneme":<k>,"zaman":"…"}
/// {"tur":"kesinti","sifreli":"<base64>"}                 gizli set
/// ```
///
/// `kesinti` kaydı: ölçüm bir altyapı durumunda durduğunda, durduran
/// satırdan hemen önceki kesinti dizisindeki (`providerUnavailable` ya da
/// istemci çağrı hatası) satırlar. Bu satırlar tamamlanmış sayılmaz,
/// rapordaki oranlara girmez, `--devam` onları yeniden ölçer; rapor kaç
/// satırın kesinti nedeniyle yeniden ölçüldüğünü yazar. Kayıt yalnız
/// satır kimliği, hata türü (sunucu durumu ya da istemci çağrı hatası adı;
/// istemci API'si HTTP durum kodunu taşımaz), deneme sayısı (o satırın kaçıncı
/// kesinti kaydı) ve UTC zamanı taşır.
///
/// Gizlilik: ara kayıt satır metni, kullanıcı metni, beklenen niyet ya da
/// anahtar taşımaz. `id` set dosyasındaki satır numarasıdır. Gizli sette
/// (test-a, test-b) satır kaydının tamamı (`id` ve sonuç; model çıktısı gizli
/// satırdan türediği için) `YZ_TEST_KEY` ile AES-256-GCM şifrelenir; düz hâli
/// diske yazılmaz. Ayar özeti ve koşu zamanları şifrelenmez (içerik yoktur).
///
/// Uzantı `.ndjson`'dur: içerik doğrulaması (`icerik_cli validate`)
/// `content/yz-degerlendirme` altındaki bütün `*.jsonl` dosyalarını
/// değerlendirme satırı olarak okur; ara kayıt oraya girmemelidir.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart'
    show AssistantFailure, ScrubBlocked, ScrubClean;

import 'eval_set.dart';
import 'measurement.dart';
import 'set_cipher.dart';

/// Ara kayıt klasörü (depo köküne göre; `.gitignore`'da).
const String kResumeDirPath = 'content/yz-degerlendirme/.olcum-ara';

/// Ara kayıt dosyasının uzantısı (bkz. kütüphane notu).
const String kResumeExtension = '.ndjson';

/// Dosya biçimi sürümü.
const int kResumeFormatVersion = 1;

/// [setName] setinin ara kayıt dosya adı.
String resumeFileName(String setName) => '$setName$kResumeExtension';

/// Anahtarları sıralı JSON (karşılaştırma ve özet için).
String canonicalSettings(Map<String, Object?> settings) => jsonEncode({
  for (final key in settings.keys.toList()..sort()) key: settings[key],
});

/// Ayar özetinin SHA-256'sı (kilit kaydında saklanır).
String settingsDigest(Map<String, Object?> settings) =>
    sha256.convert(utf8.encode(canonicalSettings(settings))).toString();

/// İki ayar özetinde değeri farklı olan anahtarlar (sıralı).
List<String> settingsDifferences(
  Map<String, Object?> stored,
  Map<String, Object?> current,
) => [
  for (final key in {...stored.keys, ...current.keys}.toList()..sort())
    if (!stored.containsKey(key) ||
        !current.containsKey(key) ||
        jsonEncode(stored[key]) != jsonEncode(current[key]))
      key,
];

/// Yanıttan öğrenilen ayarlar: sağlayıcı, model, istem sürümü ve sağlayıcı
/// istek biçimi ayarları (`istek_ayarlari`: düşünme biçimi, şema/JSON kipi,
/// `strict`; sözleşme 0.2.0). Ölçüm boyunca (bütün koşularda) her biri tek
/// değerli kalmalıdır. Null değer "bu yanıtta bilgi yok" demektir ve
/// öğrenilmez.
///
/// Geriye uyum: `istek_ayarlari` anahtarı olmayan eski ara kayıtta değer
/// ilk görüldüğünde öğrenilir (hata değildir). Alanı göndermeyen eski
/// sunucunun `ok` yanıtı [kUnknownRequestSettings] olarak öğrenilir
/// ([requestSettingsOf]).
Map<String, String?> replySettingsOf(ProviderReply reply) => {
  'saglayici_kimligi': reply.providerId,
  'model': reply.modelId,
  'istem_surumu': reply.promptVersion,
  'istek_ayarlari': requestSettingsOf(reply),
};

/// Ölçüm sırasında yanıttaki sağlayıcı, model, istem sürümü ya da istek
/// ayarları ara kayıttakinden farklı çıktı. İleti içerik taşımaz.
final class SettingsChanged implements Exception {
  /// Bir kayıt oluşturur.
  const SettingsChanged(this.key);

  /// Değişen ayarın adı (ör. `istem_surumu`).
  final String key;

  @override
  String toString() => 'SettingsChanged($key)';
}

/// Ara kayıt okunamadı ya da sete uymuyor. İleti içerik taşımaz.
final class ResumeLogException implements Exception {
  /// Bir hata oluşturur.
  const ResumeLogException(this.message);

  /// Kısa ileti.
  final String message;

  @override
  String toString() => 'ResumeLogException($message)';
}

/// Bir satırın istemci tarafı sonucunun özeti: temizleyici, kural, ham YZ
/// durumu ve niyeti, birleşik sonuç, sızıntı. Devamda ham sonuçtan yeniden
/// kurulan satırın önceki koşudakiyle aynı çıktığını denetler (kural,
/// temizleyici, doğrulayıcı ya da birleştirici kodu değiştiyse farklı çıkar).
String clientDigestOf(RowOutcome o) {
  final scrub = o.scrub;
  final model = o.model;
  final payload = jsonEncode([
    switch (scrub) {
      ScrubClean(:final text, :final removedWords) => [
        'temiz',
        removedWords,
        text,
      ],
      ScrubBlocked(:final reason) => ['engel', reason.name],
    },
    canonicalIntent(o.rule),
    o.modelOutcome.name,
    if (model == null) null else canonicalIntent(model),
    canonicalIntent(o.merged),
    o.leak,
    o.unchangedReached,
  ]);
  return sha256.convert(utf8.encode(payload)).toString();
}

/// Ara kayıttaki bir satırın ham sonucu.
final class StoredRow {
  /// Bir kayıt oluşturur.
  const StoredRow({
    required this.id,
    required this.reply,
    required this.callLatency,
    required this.totalLatency,
    required this.clientDigest,
  });

  /// Ölçülmüş satırdan kayıt.
  factory StoredRow.of(RowOutcome o) => StoredRow(
    id: o.row.line,
    reply: o.reply,
    callLatency: o.callLatency,
    totalLatency: o.totalLatency,
    clientDigest: clientDigestOf(o),
  );

  /// JSON'dan okur; biçim bozuksa [FormatException].
  factory StoredRow.fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'sonuc': final Map<String, Object?> result,
    }) {
      final called = result['cagri'];
      final total = result['satir_us'];
      final digest = result['istemci_ozeti'];
      if (called is! bool || total is! int || digest is! String) {
        throw const FormatException('sonuc');
      }
      final callMicros = result['cagri_us'];
      ProviderReply? reply;
      if (called) {
        final status = result['durum'] as String?;
        final failure = result['hata'] as String?;
        reply = ProviderReply(
          status: status == null
              ? null
              : AssistantParseStatus.values.byName(status),
          failure: failure == null
              ? null
              : AssistantFailure.values.byName(failure),
          intentJson: result['niyet_json'] as String?,
          intentSchemaVersion: result['sema']! as int,
          providerId: result['saglayici'] as String?,
          modelId: result['model'] as String?,
          promptVersion: result['istem'] as String?,
          // Eski ara kayıtta yok: null. Satır kaydındaki ad bilerek
          // `istek` içermez (satır metni alanı `istek`; gizlilik testi bu
          // sözcüğün satır kaydında hiç geçmediğini denetler).
          requestSettings: result['cagri_ayarlari'] as String?,
          costMicroUsd: result['maliyet'] as int?,
        );
      }
      return StoredRow(
        id: id,
        reply: reply,
        callLatency: callMicros is int
            ? Duration(microseconds: callMicros)
            : null,
        totalLatency: Duration(microseconds: total),
        clientDigest: digest,
      );
    }
    throw const FormatException('satir');
  }

  /// Set dosyasındaki satır numarası.
  final int id;

  /// Sunucu yanıtı ya da çağrı hatası; çağrı yapılmadıysa null.
  final ProviderReply? reply;

  /// Sağlayıcı çağrısının ölçülen süresi.
  final Duration? callLatency;

  /// Satırın ölçülen toplam süresi.
  final Duration totalLatency;

  /// İstemci özeti ([clientDigestOf]).
  final String clientDigest;

  /// JSON biçimi (satır metni ve beklenen değer yoktur).
  Map<String, Object?> toJson() {
    final r = reply;
    return {
      'id': id,
      'sonuc': {
        'cagri': r != null,
        if (r != null) ...{
          'durum': r.status?.name,
          'hata': r.failure?.name,
          'niyet_json': r.intentJson,
          'sema': r.intentSchemaVersion,
          'saglayici': r.providerId,
          'model': r.modelId,
          'istem': r.promptVersion,
          'cagri_ayarlari': r.requestSettings,
          'maliyet': r.costMicroUsd,
        },
        'cagri_us': callLatency?.inMicroseconds,
        'satir_us': totalLatency.inMicroseconds,
        'istemci_ozeti': clientDigest,
      },
    };
  }
}

/// Kesinti nedeniyle tamamlanmamış sayılan bir satır denemesi.
final class OutageRecord {
  /// Bir kayıt oluşturur.
  const OutageRecord({
    required this.id,
    required this.error,
    required this.attempt,
    required this.at,
  });

  /// Yanıttan kayıt; [reply] bir kesinti belirtisi olmalıdır.
  factory OutageRecord.of(
    RowOutcome o, {
    required int attempt,
    required DateTime at,
  }) {
    final reply = o.reply!;
    return OutageRecord(
      id: o.row.line,
      error: reply.status != null
          ? 'sunucu:${reply.status!.name}'
          : 'cagri:${reply.failure?.name ?? 'bilinmiyor'}',
      attempt: attempt,
      at: at.toUtc(),
    );
  }

  /// JSON'dan okur; biçim bozuksa [FormatException].
  factory OutageRecord.fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'hata': final String error,
      'deneme': final int attempt,
      'zaman': final String at,
    }) {
      final time = DateTime.tryParse(at);
      if (time != null) {
        return OutageRecord(
          id: id,
          error: error,
          attempt: attempt,
          at: time.toUtc(),
        );
      }
    }
    throw const FormatException('kesinti');
  }

  /// Set dosyasındaki satır numarası.
  final int id;

  /// Hata türü: `sunucu:<durum>` ya da `cagri:<hata>`.
  final String error;

  /// Bu satırın kaçıncı kesinti kaydı (1'den).
  final int attempt;

  /// Deneme zamanı (UTC).
  final DateTime at;

  /// JSON biçimi (içerik yok).
  Map<String, Object?> toJson() => {
    'id': id,
    'hata': error,
    'deneme': attempt,
    'zaman': at.toIso8601String(),
  };
}

/// Okunmuş ara kayıt.
final class ResumeState {
  /// Bir durum oluşturur.
  const ResumeState({
    required this.settings,
    required this.runs,
    required this.learned,
    required this.rows,
    required this.outages,
    required this.partialTail,
  });

  /// Ayar özeti (ilk satır).
  final Map<String, Object?> settings;

  /// Koşu başlangıçları (UTC).
  final List<DateTime> runs;

  /// Yanıtlardan öğrenilen ayarlar ([replySettingsOf] anahtarları).
  final Map<String, String> learned;

  /// Tamamlanmış satırlar (kimliğe göre).
  final Map<int, StoredRow> rows;

  /// Kesinti kayıtları (yazılış sırasıyla); bu satırlar tamamlanmış
  /// sayılmaz ve devamda yeniden ölçülür.
  final List<OutageRecord> outages;

  /// Son satır yarım yazılmış (süreç yazarken düştü); okunmadı.
  final bool partialTail;
}

/// Ara kayıt dosyası.
final class ResumeLog {
  /// [key] verilirse satır kayıtları şifrelenir (gizli set).
  ResumeLog(this.file, {this.key, this.random});

  /// Dosya.
  final File file;

  /// Satır kayıtlarının anahtarı (gizli set); geliştirme setinde null.
  final Uint8List? key;

  /// Nonce kaynağı (test için; varsayılan güvenli rastgele).
  final Random? random;

  static const String _header = 'ayar_ozeti';
  static const String _run = 'kosu';
  static const String _learned = 'ayar_ozeti_ek';
  static const String _row = 'satir';
  static const String _outage = 'kesinti';

  /// Dosya var mı.
  bool get exists => file.existsSync();

  /// Tam yazılmış kayıt satırları ve yarım kalan son satır var mı.
  ({List<Map<String, Object?>> records, bool partialTail}) _records() {
    if (!exists) return (records: const [], partialTail: false);
    final String text;
    try {
      text = file.readAsStringSync();
    } on FileSystemException {
      throw const ResumeLogException('ara kayıt okunamadı');
    } on FormatException {
      throw const ResumeLogException('ara kayıt UTF-8 değil');
    }
    final parts = text.split('\n');
    // Her kayıt `\n` ile biter; sondaki parça boş değilse yazım yarım kaldı.
    final partial = parts.last.trim().isNotEmpty;
    final records = <Map<String, Object?>>[];
    for (final (index, line) in parts.take(parts.length - 1).indexed) {
      if (line.trim().isEmpty) continue;
      Object? decoded;
      try {
        decoded = jsonDecode(line);
      } on FormatException {
        decoded = null;
      }
      if (decoded is! Map<String, Object?>) {
        throw ResumeLogException('ara kayıt bozuk (kayıt satırı ${index + 1})');
      }
      records.add(decoded);
    }
    return (records: records, partialTail: partial);
  }

  /// Tamamlanmış satır kaydı sayısı (şifre çözülmeden).
  int get rowCount => _records().records.where((r) => r['tur'] == _row).length;

  /// Yalnız ayar özeti (anahtar gerekmez).
  Map<String, Object?> readSettings() => _settingsOf(_records().records);

  Map<String, Object?> _settingsOf(List<Map<String, Object?>> records) {
    if (records.isEmpty) {
      throw const ResumeLogException('ara kayıt boş');
    }
    final first = records.first;
    if (first['tur'] != _header ||
        first['surum'] != kResumeFormatVersion ||
        first[_header] is! Map<String, Object?>) {
      throw const ResumeLogException(
        'ara kaydın ilk satırı ayar özeti değil ya da sürümü farklı',
      );
    }
    return first[_header]! as Map<String, Object?>;
  }

  /// Bütün ara kaydı okur (gizli sette satırlar [key] ile çözülür).
  ResumeState read() {
    final (:records, :partialTail) = _records();
    final settings = _settingsOf(records);
    final runs = <DateTime>[];
    final learned = <String, String>{};
    final rows = <int, StoredRow>{};
    final outages = <OutageRecord>[];
    for (final record in records.skip(1)) {
      switch (record['tur']) {
        case _run:
          final at = DateTime.tryParse('${record['baslangic']}');
          if (at == null) {
            throw const ResumeLogException('ara kayıt bozuk (koşu zamanı)');
          }
          runs.add(at.toUtc());
        case _learned:
          for (final MapEntry(:key, :value) in record.entries) {
            if (key == 'tur') continue;
            if (value is! String) {
              throw const ResumeLogException('ara kayıt bozuk (ayar eki)');
            }
            final known = learned[key];
            if (known != null && known != value) {
              throw const ResumeLogException(
                'ara kayıt kendi içinde tutarsız (ayar eki)',
              );
            }
            learned[key] = value;
          }
        case _row:
          final row = _decodeRow(record);
          if (rows.containsKey(row.id)) {
            throw const ResumeLogException('ara kayıtta yinelenen satır');
          }
          rows[row.id] = row;
        case _outage:
          outages.add(_decodeOutage(record));
        default:
          throw const ResumeLogException('ara kayıtta bilinmeyen kayıt türü');
      }
    }
    return ResumeState(
      settings: settings,
      runs: runs,
      learned: learned,
      rows: rows,
      outages: outages,
      partialTail: partialTail,
    );
  }

  Object? _open(Map<String, Object?> record) {
    final k = key;
    if (k == null) {
      if (record.containsKey('sifreli')) {
        throw const ResumeLogException('ara kayıtta beklenmeyen şifreli satır');
      }
      return record;
    }
    final sealed = record['sifreli'];
    if (sealed is! String) {
      throw const ResumeLogException('ara kayıtta şifresiz satır');
    }
    try {
      return jsonDecode(decryptSet(base64.decode(sealed), k));
    } on SetCipherException {
      throw const ResumeLogException(
        'ara kayıttaki satırlar çözülemedi (anahtar farklı olabilir)',
      );
    } on FormatException {
      throw const ResumeLogException('ara kayıt bozuk (şifreli satır)');
    }
  }

  OutageRecord _decodeOutage(Map<String, Object?> record) {
    try {
      return OutageRecord.fromJson(_open(record));
    } on FormatException {
      throw const ResumeLogException('ara kayıt bozuk (kesinti kaydı)');
    }
  }

  StoredRow _decodeRow(Map<String, Object?> record) {
    final json = _open(record);
    try {
      return StoredRow.fromJson(json);
    } on FormatException {
      throw const ResumeLogException('ara kayıt bozuk (satır sonucu)');
    } on ArgumentError {
      throw const ResumeLogException('ara kayıt bozuk (bilinmeyen durum)');
    } on TypeError {
      throw const ResumeLogException('ara kayıt bozuk (alan türü)');
    }
  }

  /// Yeni ara kayıt başlatır: var olanın yerine yalnız ayar özeti yazılır.
  void start(Map<String, Object?> settings) {
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '${jsonEncode({'tur': _header, 'surum': kResumeFormatVersion, _header: settings})}\n',
      flush: true,
    );
  }

  /// Yarım yazılmış son satırı atar (devamdan önce).
  void dropPartialTail() {
    final text = file.readAsStringSync();
    final end = text.lastIndexOf('\n');
    file.writeAsStringSync(
      end < 0 ? '' : text.substring(0, end + 1),
      flush: true,
    );
  }

  /// Koşu başlangıcını ekler.
  void beginRun(DateTime at) =>
      _append({'tur': _run, 'baslangic': at.toUtc().toIso8601String()});

  /// Yanıttan öğrenilen ayarları ekler.
  void learn(Map<String, String> values) =>
      _append({'tur': _learned, ...values});

  /// Tamamlanmış satırı ekler (gizli sette şifreli).
  void appendRow(StoredRow row) => _appendTyped(_row, row.toJson());

  /// Kesinti kaydı ekler (gizli sette şifreli).
  void appendOutage(OutageRecord outage) =>
      _appendTyped(_outage, outage.toJson());

  void _appendTyped(String type, Map<String, Object?> json) {
    final k = key;
    if (k == null) {
      _append({'tur': type, ...json});
      return;
    }
    final sealed = encryptSet(jsonEncode(json), k, random: random);
    _append({'tur': type, 'sifreli': base64.encode(sealed)});
  }

  void _append(Map<String, Object?> record) => file.writeAsStringSync(
    '${jsonEncode(record)}\n',
    mode: FileMode.append,
    flush: true,
  );

  /// Ara kaydı siler; klasör boş kaldıysa onu da siler.
  void delete() {
    if (exists) file.deleteSync();
    final dir = file.parent;
    if (dir.existsSync() && dir.listSync().isEmpty) dir.deleteSync();
  }
}
