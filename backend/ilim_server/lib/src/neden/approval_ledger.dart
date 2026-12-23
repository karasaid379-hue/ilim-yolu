/// "Neden?" sade açıklama onay defteri (B5 görev 48).
///
/// Yer: `content/aciklama-onaylari/defter.jsonl`. **Salt eklemelidir**: her
/// satır bir kayıttır ve önceki kaydın özetini taşır (SHA-256 özet zinciri).
/// Bir satır değişir, silinir ya da araya satır girerse zincir kırılır.
///
/// Kayıt türleri:
/// - `onay`: soru için ilk sade sürüm onaylandı.
/// - `duzeltme`: geçerli kaydı (`onceki_kayit`) geçersiz kılar ve yeni
///   sürümü onaylar (gerekçeli).
/// - `iptal`: geçerli kaydı (`onceki_kayit`) iptal eder; sade metin
///   içerikten kaldırılır (gerekçeli).
///
/// Tutarlılık kuralı: içerikteki her `aciklama_sade` için defterdeki son
/// geçerli kayıt `onay` ya da `duzeltme` olmalı, özetler (sade metin ve
/// onaylı açıklama) ve soru sürümü (`soru_surum`) eşleşmelidir. İptal edilmiş ya da geçersiz kılınmış bir
/// sürüm YAML'da kalırsa tutarlılık denetimi kırılır.
///
/// Kayıt metin taşımaz; yalnız özet (sade ve kaynak açıklama), kimlik,
/// editör adları, tarih, model ve istem sürümü taşır.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Defter dosyasının depo köküne göre yolu.
const String kLedgerPath = 'content/aciklama-onaylari/defter.jsonl';

/// Zincirin ilk kaydının `onceki_ozet` değeri.
final String kGenesisDigest = '0' * 64;

/// Metnin özeti (UTF-8, satır sonları LF).
String textDigest(String text) =>
    sha256.convert(utf8.encode(text.replaceAll('\r\n', '\n'))).toString();

/// Kayıt türü.
enum LedgerKind {
  /// İlk onay.
  onay,

  /// Düzeltme (eski kaydı geçersiz kılar, yeni sürümü onaylar).
  duzeltme,

  /// İptal.
  iptal,
}

/// Deftere eklenecek kayıt (zincir alanları defter tarafından doldurulur).
final class LedgerEntryDraft {
  /// Bir taslak oluşturur.
  const LedgerEntryDraft({
    required this.kind,
    required this.questionId,
    required this.questionVersion,
    required this.sourceDigest,
    required this.sadeDigest,
    required this.editor,
    required this.at,
    this.secondApprover,
    this.sensitive = false,
    this.previous,
    this.reason,
    this.modelId,
    this.promptVersion,
  });

  /// Tür.
  final LedgerKind kind;

  /// Soru kimliği.
  final String questionId;

  /// Sorunun `surum` alanı.
  final int questionVersion;

  /// Onaylı açıklamanın (`aciklama`) özeti.
  final String sourceDigest;

  /// Sade metnin özeti (iptalde iptal edilen sürüm).
  final String sadeDigest;

  /// Editör.
  final String editor;

  /// İkinci onaylayan (hassas sorularda zorunlu).
  final String? secondApprover;

  /// Hadis/ayet/fıkıh sınıfı.
  final bool sensitive;

  /// `duzeltme` ve `iptal`de geçersiz kılınan kaydın sıra numarası.
  final int? previous;

  /// Gerekçe (`duzeltme` ve `iptal`de zorunlu).
  final String? reason;

  /// Taslağı üreten model (editör metninde null).
  final String? modelId;

  /// İstem sürümü (editör metninde null).
  final String? promptVersion;

  /// Kayıt anı.
  final DateTime at;
}

/// Defterdeki kayıt.
final class LedgerEntry {
  const LedgerEntry._(this.json);

  /// Kaydın JSON'u (zincir alanlarıyla).
  final Map<String, Object?> json;

  /// Sıra numarası (1'den).
  int get sequence => json['sira']! as int;

  /// Tür.
  LedgerKind get kind => LedgerKind.values.byName(json['tur']! as String);

  /// Soru kimliği.
  String get questionId => json['soru_id']! as String;

  /// Onaylandığı andaki soru sürümü (`surum`).
  int get questionVersion => json['soru_surum']! as int;

  /// Kaynak açıklama özeti.
  String get sourceDigest => json['aciklama_ozet']! as String;

  /// Sade metin özeti.
  String get sadeDigest => json['sade_ozet']! as String;

  /// Geçersiz kılınan kayıt.
  int? get previous => json['onceki_kayit'] as int?;

  /// Hassas mı.
  bool get sensitive => json['hassas'] == true;

  /// Kayıt özeti.
  String get digest => json['ozet']! as String;
}

/// Defter hatası (zincir ya da kural).
final class LedgerIssue {
  /// Bir hata oluşturur.
  const LedgerIssue(this.line, this.code, [this.questionId]);

  /// Satır (1'den); defter geneli için 0.
  final int line;

  /// Kod.
  final String code;

  /// İlgili soru.
  final String? questionId;

  @override
  String toString() =>
      'defter satır $line: $code${questionId == null ? '' : ' ($questionId)'}';
}

/// Okunmuş defter.
final class ApprovalLedger {
  ApprovalLedger._(this.file, this.entries, this.issues);

  /// [file] defterini okur ve zinciri doğrular. Dosya yoksa boş defter.
  factory ApprovalLedger.load(File file) {
    if (!file.existsSync()) return ApprovalLedger._(file, [], []);
    final entries = <LedgerEntry>[];
    final issues = <LedgerIssue>[];
    var previousDigest = kGenesisDigest;
    final lines = const LineSplitter().convert(file.readAsStringSync());
    for (final (index, line) in lines.indexed) {
      final number = index + 1;
      if (line.trim().isEmpty) {
        issues.add(LedgerIssue(number, 'bos-satir'));
        continue;
      }
      final Object? decoded;
      try {
        decoded = jsonDecode(line);
      } on FormatException {
        issues.add(LedgerIssue(number, 'json'));
        continue;
      }
      if (decoded is! Map<String, Object?>) {
        issues.add(LedgerIssue(number, 'json'));
        continue;
      }
      final digest = decoded['ozet'];
      final body = Map<String, Object?>.of(decoded)..remove('ozet');
      if (digest != _digestOf(body)) {
        issues.add(LedgerIssue(number, 'ozet-bozuk'));
      }
      if (decoded['onceki_ozet'] != previousDigest) {
        issues.add(LedgerIssue(number, 'zincir-kirik'));
      }
      if (decoded['sira'] != number) {
        issues.add(LedgerIssue(number, 'sira-bozuk'));
      }
      if (_canonical(decoded) != line) {
        issues.add(LedgerIssue(number, 'bicim'));
      }
      if (!_wellFormed(decoded)) {
        issues.add(LedgerIssue(number, 'alan'));
        previousDigest = digest is String ? digest : previousDigest;
        continue;
      }
      previousDigest = digest! as String;
      entries.add(LedgerEntry._(Map.unmodifiable(decoded)));
    }
    final ledger = ApprovalLedger._(file, entries, issues);
    ledger._replay();
    return ledger;
  }

  /// Defter dosyası.
  final File file;

  /// Geçerli biçimli kayıtlar (sıralı).
  final List<LedgerEntry> entries;

  /// Zincir ve kural hataları.
  final List<LedgerIssue> issues;

  final Map<String, LedgerEntry> _current = {};
  final Map<String, Set<String>> _retired = {};

  /// Sorunun geçerli (onaylı) kaydı; yoksa ya da iptal edildiyse null.
  LedgerEntry? currentFor(String questionId) => _current[questionId];

  /// Sorunun iptal edilmiş ya da geçersiz kılınmış sade özetleri.
  Set<String> retiredDigestsFor(String questionId) =>
      _retired[questionId] ?? const {};

  /// Soru kimlikleri (defterde geçen).
  Set<String> get questionIds => {for (final e in entries) e.questionId};

  /// Zincir sağlam mı ve kural hatası yok mu.
  bool get isValid => issues.isEmpty;

  void _replay() {
    for (final e in entries) {
      final current = _current[e.questionId];
      switch (e.kind) {
        case LedgerKind.onay:
          if (current != null) {
            issues.add(LedgerIssue(e.sequence, 'cift-onay', e.questionId));
            continue;
          }
          _current[e.questionId] = e;
        case LedgerKind.duzeltme || LedgerKind.iptal:
          if (current == null || e.previous != current.sequence) {
            issues.add(
              LedgerIssue(e.sequence, 'onceki-kayit-gecersiz', e.questionId),
            );
            continue;
          }
          (_retired[e.questionId] ??= {}).add(current.sadeDigest);
          if (e.kind == LedgerKind.iptal) {
            _current.remove(e.questionId);
          } else {
            _current[e.questionId] = e;
          }
      }
    }
  }

  /// Taslağı zincire bağlayıp dosyaya **ekler** (salt ekleme). Kural
  /// ihlalinde [StateError]; zincir bozuksa ekleme yapılmaz.
  LedgerEntry append(LedgerEntryDraft draft) {
    if (!isValid) {
      throw StateError('defter tutarsız; önce düzeltilmeli (denetle)');
    }
    final current = _current[draft.questionId];
    switch (draft.kind) {
      case LedgerKind.onay:
        if (current != null) {
          throw StateError('soru için geçerli onay var; düzeltme kullanın');
        }
      case LedgerKind.duzeltme || LedgerKind.iptal:
        if (current == null || draft.previous != current.sequence) {
          throw StateError('geçersiz kılınacak geçerli kayıt yok');
        }
        if (draft.reason == null || draft.reason!.trim().length < 3) {
          throw StateError('gerekçe zorunlu');
        }
    }
    if (draft.editor.trim().length < 2) throw StateError('editör adı zorunlu');
    if (draft.sensitive) {
      final second = draft.secondApprover?.trim() ?? '';
      if (second.length < 2 ||
          second.toLowerCase() == draft.editor.trim().toLowerCase()) {
        throw StateError('hassas soruda farklı bir ikinci onaylayan zorunlu');
      }
    }

    final body = <String, Object?>{
      'sira': entries.length + 1,
      'tur': draft.kind.name,
      'soru_id': draft.questionId,
      'soru_surum': draft.questionVersion,
      'aciklama_ozet': draft.sourceDigest,
      'sade_ozet': draft.sadeDigest,
      'onceki_kayit': draft.previous,
      'gerekce': draft.reason,
      'editor': draft.editor.trim(),
      'ikinci_onaylayan': draft.secondApprover?.trim(),
      'hassas': draft.sensitive,
      'model': draft.modelId,
      'istem_surumu': draft.promptVersion,
      'tarih': draft.at.toUtc().toIso8601String(),
      'onceki_ozet': entries.isEmpty ? kGenesisDigest : entries.last.digest,
    };
    final json = {...body, 'ozet': _digestOf(body)};
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '${_canonical(json)}\n',
      mode: FileMode.append,
      flush: true,
    );
    final entry = LedgerEntry._(Map.unmodifiable(json));
    entries.add(entry);
    // Durumu yeniden kur.
    _current.clear();
    _retired.clear();
    _replay();
    return entry;
  }

  static bool _wellFormed(Map<String, Object?> json) {
    final kind = json['tur'];
    if (kind is! String || !LedgerKind.values.any((k) => k.name == kind)) {
      return false;
    }
    bool digest(Object? v) =>
        v is String && RegExp(r'^[0-9a-f]{64}$').hasMatch(v);
    if (json['soru_id'] is! String ||
        json['soru_surum'] is! int ||
        !digest(json['aciklama_ozet']) ||
        !digest(json['sade_ozet']) ||
        json['editor'] is! String ||
        json['tarih'] is! String ||
        json['sira'] is! int) {
      return false;
    }
    if (kind != LedgerKind.onay.name) {
      final reason = json['gerekce'];
      if (json['onceki_kayit'] is! int ||
          reason is! String ||
          reason.trim().isEmpty) {
        return false;
      }
    }
    if (json['hassas'] == true && json['ikinci_onaylayan'] is! String) {
      return false;
    }
    return true;
  }
}

/// Sıralı anahtarlı, boşluksuz JSON.
String _canonical(Map<String, Object?> json) {
  final keys = json.keys.toList()..sort();
  return jsonEncode({for (final k in keys) k: json[k]});
}

String _digestOf(Map<String, Object?> body) =>
    sha256.convert(utf8.encode(_canonical(body))).toString();

/// İçerikteki bir sorunun denetim için gereken alanları.
final class ContentExplanation {
  /// Bir kayıt oluşturur.
  const ContentExplanation({
    required this.questionId,
    required this.version,
    required this.explanation,
    required this.simple,
  });

  /// Soru kimliği.
  final String questionId;

  /// Soru sürümü (`surum`).
  final int version;

  /// Onaylı açıklama (`aciklama`).
  final String explanation;

  /// Sade açıklama (`aciklama_sade`); yoksa null.
  final String? simple;
}

/// İçerik ile defter tutarlı mı. Hatalar: zincir hataları ve
/// - `onaysiz-sade`: sade metin var, geçerli kayıt yok;
/// - `iptal-edilmis-surum`: sade metin iptal edilmiş/geçersiz kılınmış sürüm;
/// - `ozet-uyusmuyor`: sade metin onaylanandan farklı;
/// - `kaynak-degisti`: onaylı açıklama onaydan sonra değişti;
/// - `surum-degisti`: soru sürümü (`surum`) onaydan sonra değişti (soru
///   yeniden gözden geçirildi; sade açıklama da yeniden onaylanmalı);
/// - `icerikte-yok`: defterde geçerli onay var, içerikte sade metin yok.
List<LedgerIssue> checkConsistency(
  ApprovalLedger ledger,
  Iterable<ContentExplanation> content,
) {
  final issues = [...ledger.issues];
  final seen = <String>{};
  for (final item in content) {
    seen.add(item.questionId);
    final current = ledger.currentFor(item.questionId);
    final simple = item.simple;
    if (simple == null) {
      if (current != null) {
        issues.add(LedgerIssue(0, 'icerikte-yok', item.questionId));
      }
      continue;
    }
    final digest = textDigest(simple);
    if (ledger.retiredDigestsFor(item.questionId).contains(digest) &&
        current?.sadeDigest != digest) {
      issues.add(LedgerIssue(0, 'iptal-edilmis-surum', item.questionId));
      continue;
    }
    if (current == null) {
      issues.add(LedgerIssue(0, 'onaysiz-sade', item.questionId));
      continue;
    }
    if (current.sadeDigest != digest) {
      issues.add(LedgerIssue(0, 'ozet-uyusmuyor', item.questionId));
    }
    if (current.sourceDigest != textDigest(item.explanation)) {
      issues.add(LedgerIssue(0, 'kaynak-degisti', item.questionId));
    }
    if (current.questionVersion != item.version) {
      issues.add(LedgerIssue(0, 'surum-degisti', item.questionId));
    }
  }
  for (final id in ledger.questionIds) {
    if (!seen.contains(id) && ledger.currentFor(id) != null) {
      issues.add(LedgerIssue(0, 'icerikte-yok', id));
    }
  }
  return issues;
}
