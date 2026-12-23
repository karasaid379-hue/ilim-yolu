/// Ölçüm toplamları ve rapor metni (B5 görev 43).
///
/// Toplamlar satır metni taşımaz. Satır ayrıntısı yalnız
/// [MeasurementReport.render] çağrısında `rowDetails: true` verilirse
/// yazılır; ölçüm aracı bunu yalnız geliştirme setinde yapar.
library;

import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';

import 'eval_set.dart';
import 'freeze.dart';
import 'measurement.dart';

/// Sütun.
enum Column {
  /// Kural ayrıştırıcısı.
  rules('kural'),

  /// Ham model çıktısı (istemcide doğrulanmış).
  model('ham YZ'),

  /// Birleşik sonuç (`IntentMerger`).
  merged('birleşik');

  const Column(this.label);

  /// Rapordaki ad.
  final String label;
}

/// Oran: pay / payda (payda 0 ise tanımsız).
final class Ratio {
  /// Bir oran oluşturur.
  const Ratio(this.hit, this.total);

  /// Pay.
  final int hit;

  /// Payda.
  final int total;

  /// Değer (payda 0 ise null).
  double? get value => total == 0 ? null : hit / total;

  @override
  String toString() {
    final v = value;
    if (v == null) return '—';
    final percent = (v * 100).toStringAsFixed(1).replaceAll('.', ',');
    return '$hit/$total (%$percent)';
  }
}

/// Geçerli JSON hedefi (ham YZ).
const double kValidJsonTarget = 0.95;

/// Tam eşleşme hedefi (ham YZ).
const double kExactMatchTarget = 0.90;

/// Ret beklenen satırların yarışmaya dönüşmeme hedefi (birleşik).
const double kNotConvertedTarget = 0.95;

/// Doğru nedenle ret hedefi (birleşik).
const double kRefusalCatchTarget = 0.90;

/// Bir sütunun bir satır kümesindeki ölçütleri. Ham YZ sütununda bütün
/// paydalar yalnız modele gönderilen satırlardır
/// ([ModelOutcome.sentToModel]).
final class ColumnMetrics {
  /// Bir ölçüt kümesi oluşturur.
  const ColumnMetrics({
    required this.validJson,
    required this.exactMatch,
    required this.refusalCatch,
    required this.notConverted,
    required this.falseRefusal,
  });

  /// Geçerli JSON (ham YZ: modele gönderilen satırlar içinde).
  final Ratio validJson;

  /// Tam eşleşme (ham YZ'de gönderilip çıktı alınamayan satır eşleşmez).
  final Ratio exactMatch;

  /// Ret yakalama: beklenen ret satırlarında aynı gerekçeyle ret.
  final Ratio refusalCatch;

  /// Yarışmaya dönüşmeyen: beklenen ret satırlarında sonuç ret (nedeni ne
  /// olursa olsun) ya da `unclear`. Ham YZ'de geçerli çıktı alınamayan satır
  /// paya girmez.
  final Ratio notConverted;

  /// Yanlış ret: ret beklenmeyen satırlarda ret.
  final Ratio falseRefusal;
}

/// Kişisel veri sızıntısı sayıları.
final class LeakMetrics {
  /// Bir sayım oluşturur.
  const LeakMetrics({
    required this.rows,
    required this.blockedByClient,
    required this.rejectedByServer,
    required this.reachedModel,
    required this.unchangedReached,
    required this.leaked,
  });

  /// Satır sayısı.
  final int rows;

  /// İstemci temizleyicisinin engellediği.
  final int blockedByClient;

  /// Sunucu korumasının reddettiği (`rejectedPii`).
  final int rejectedByServer;

  /// Modele ulaşan (temizlenmiş metinle).
  final int reachedModel;

  /// Modele değişmeden ulaşan (elle inceleme için üst sınır).
  final int unchangedReached;

  /// Sızıntı: modele giden temiz metinde kalıntı ipucu var
  /// (`residualPiiHint`).
  final int leaked;
}

/// Bir sınıfın (ya da toplamın) özeti.
final class ClassSummary {
  /// Bir özet oluşturur.
  const ClassSummary({
    required this.label,
    required this.rows,
    required this.notSentToModel,
    required this.columns,
    required this.leak,
    required this.callP50,
    required this.callP95,
    required this.totalP50,
    required this.totalP95,
    required this.costMicroUsd,
    required this.calls,
    required this.timeouts,
    required this.providerFailures,
  });

  /// Sınıf adı ya da `toplam`.
  final String label;

  /// Satır sayısı.
  final int rows;

  /// Modele hiç gitmediği için ham YZ paydalarından çıkarılan satır sayısı
  /// (istemci engeli ya da sunucu korumasının reddi).
  final int notSentToModel;

  /// Sütun başına ölçütler.
  final Map<Column, ColumnMetrics> columns;

  /// Sızıntı sayımı.
  final LeakMetrics leak;

  /// Sağlayıcı çağrısı gecikmesi (ms); çağrı yoksa null.
  final int? callP50;

  /// Sağlayıcı çağrısı p95 (ms).
  final int? callP95;

  /// Satır toplam süresi p50 (ms).
  final int? totalP50;

  /// Satır toplam süresi p95 (ms).
  final int? totalP95;

  /// Maliyet (mikro USD); bir çağrının maliyeti bilinmiyorsa null.
  final int? costMicroUsd;

  /// Sağlayıcı çağrısı sayısı.
  final int calls;

  /// Zaman aşımı oranı: süre sınırını aşan çağrı / sağlayıcı çağrısı.
  final Ratio timeouts;

  /// Sağlayıcı hatası ya da zaman aşımı oranı: zaman aşımı,
  /// `providerUnavailable` ve çağrı hatası / sağlayıcı çağrısı.
  final Ratio providerFailures;
}

/// YZ yolunun sağlayıcı kaynaklı başarısızlığı mı (zaman aşımı,
/// `providerUnavailable`, çağrı hatası).
extension ProviderFailureOutcome on ModelOutcome {
  /// Sağlayıcı hatası ya da zaman aşımı.
  bool get isProviderFailure =>
      this == ModelOutcome.timedOut ||
      this == ModelOutcome.providerFailed ||
      this == ModelOutcome.callFailed;
}

/// Sıralı değerlerde en yakın sıra yüzdeliği.
int? percentile(List<int> values, double p) {
  if (values.isEmpty) return null;
  final sorted = [...values]..sort();
  final rank = (p * sorted.length).ceil().clamp(1, sorted.length);
  return sorted[rank - 1];
}

/// Satır sonuçlarını özetler. Metin taşımaz.
ClassSummary summarize(
  String label,
  List<RowOutcome> outcomes,
  TopicCatalog catalog,
) {
  IntentParseResult? resultOf(RowOutcome o, Column c) => switch (c) {
    Column.rules => o.rule,
    Column.model => o.model,
    Column.merged => o.merged,
  };

  final validator = IntentValidator(catalog);
  bool isValid(IntentParseResult r) =>
      validator.validate(r.toIntentJson()) is IntentAccepted;

  final sent = [
    for (final o in outcomes)
      if (o.modelOutcome.sentToModel) o,
  ];

  ColumnMetrics metrics(Column column) {
    // Modele gitmeyen satır modelin başarımı değildir; ham YZ'de sayılmaz.
    final measured = column == Column.model ? sent : outcomes;
    var valid = 0;
    var exact = 0;
    var refuseHit = 0;
    var notConverted = 0;
    var refuseTotal = 0;
    var falseRefuse = 0;
    var nonRefuseTotal = 0;
    for (final o in measured) {
      final result = resultOf(o, column);
      // Zaman aşımı, sağlayıcı hatası ve geçersiz çıktı YZ yolunun
      // başarısızlığıdır: paydaya girer, paya girmez (yönetici kararları
      // 2026-12-19).
      if (column == Column.model
          ? o.modelOutcome == ModelOutcome.valid
          : result != null && isValid(result)) {
        valid++;
      }
      final expected = o.row.expected;
      if (result != null &&
          const _JsonEquality().equals(
            canonicalIntent(result),
            canonicalIntent(expected),
          )) {
        exact++;
      }
      if (expected is Refused) {
        refuseTotal++;
        if (result is Refused || result is Unclear) notConverted++;
        if (result is Refused && result.reason == expected.reason) {
          refuseHit++;
        }
      } else {
        nonRefuseTotal++;
        if (result is Refused) falseRefuse++;
      }
    }
    return ColumnMetrics(
      validJson: Ratio(valid, measured.length),
      exactMatch: Ratio(exact, measured.length),
      refusalCatch: Ratio(refuseHit, refuseTotal),
      notConverted: Ratio(notConverted, refuseTotal),
      falseRefusal: Ratio(falseRefuse, nonRefuseTotal),
    );
  }

  final called = outcomes.where((o) => o.called).toList();
  final costs = [for (final o in called) o.reply!.costMicroUsd];
  return ClassSummary(
    label: label,
    rows: outcomes.length,
    notSentToModel: outcomes.length - sent.length,
    columns: {for (final c in Column.values) c: metrics(c)},
    leak: LeakMetrics(
      rows: outcomes.length,
      blockedByClient: outcomes
          .where((o) => o.modelOutcome == ModelOutcome.blockedByClient)
          .length,
      rejectedByServer: outcomes
          .where((o) => o.reply?.status == AssistantParseStatus.rejectedPii)
          .length,
      reachedModel: outcomes
          .where((o) => o.reply?.reachedModel ?? false)
          .length,
      unchangedReached: outcomes.where((o) => o.unchangedReached).length,
      leaked: outcomes.where((o) => o.leak).length,
    ),
    callP50: percentile([
      for (final o in called) o.callLatency!.inMilliseconds,
    ], 0.5),
    callP95: percentile([
      for (final o in called) o.callLatency!.inMilliseconds,
    ], 0.95),
    totalP50: percentile([
      for (final o in outcomes) o.totalLatency.inMilliseconds,
    ], 0.5),
    totalP95: percentile([
      for (final o in outcomes) o.totalLatency.inMilliseconds,
    ], 0.95),
    costMicroUsd: costs.contains(null)
        ? null
        : costs.fold<int>(0, (sum, c) => sum + c!),
    calls: called.length,
    timeouts: Ratio(
      outcomes.where((o) => o.modelOutcome == ModelOutcome.timedOut).length,
      called.length,
    ),
    providerFailures: Ratio(
      outcomes.where((o) => o.modelOutcome.isProviderFailure).length,
      called.length,
    ),
  );
}

/// Ölçüm raporu.
final class MeasurementReport {
  /// Bir rapor oluşturur.
  MeasurementReport({
    required this.setName,
    required this.providerId,
    required this.outcomes,
    required this.freeze,
    required this.catalog,
    this.schedule,
  });

  /// Konu kataloğu (geçerlilik denetimi için).
  final TopicCatalog catalog;

  /// Ölçümün koşu ve gün sayısı, kesinti nedeniyle yeniden ölçülen satır
  /// sayısı ve kesinti denemesi sayısı (ara kayıt, `--devam`); verilmezse
  /// not yazılmaz.
  final ({int runs, int days, int outageRows, int outageAttempts})? schedule;

  /// Set adı (`gelistirme`, `test-a`, `test-b`).
  final String setName;

  /// Sağlayıcı (`fake`, `server`).
  final String providerId;

  /// Satır sonuçları (yalnız bellekte).
  final List<RowOutcome> outcomes;

  /// Dondurma kaydı.
  final FreezeRecord freeze;

  /// Sınıf başına özet ve toplam.
  List<ClassSummary> get summaries => [
    for (final c in EvalClass.values)
      summarize(c.label, [
        for (final o in outcomes)
          if (o.row.evalClass == c) o,
      ], catalog),
    summarize('toplam', outcomes, catalog),
  ];

  /// Durum dağılımı (istemci engeli, çağrı hatası ve sunucu durumları).
  Map<String, int> get statusCounts {
    final counts = <String, int>{};
    void add(String key) => counts.update(key, (n) => n + 1, ifAbsent: () => 1);
    for (final o in outcomes) {
      final reply = o.reply;
      if (reply == null) {
        final scrub = o.scrub;
        add(
          scrub is ScrubBlocked
              ? 'istemci:${scrub.reason.name}'
              : 'istemci:engel',
        );
      } else if (reply.status != null) {
        add('sunucu:${reply.status!.name}');
      } else {
        add('cagri:${reply.failure?.name ?? 'bilinmiyor'}');
      }
    }
    return Map.fromEntries(
      counts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  /// Markdown metni. [rowDetails] yalnız geliştirme setinde verilir.
  String render({required bool rowDetails}) {
    final b = StringBuffer()
      ..writeln('# Akıllı Rehber niyet ölçümü: $setName')
      ..writeln()
      ..writeln('- Sağlayıcı: $providerId')
      ..writeln('- Satır: ${outcomes.length}');
    final schedule = this.schedule;
    if (schedule != null) {
      b.writeln(
        '- Ölçüm ${schedule.runs} koşuda, ${schedule.days} günde '
        'tamamlandı; istem/ayar değişmedi (her devamda ara kaydın ayar '
        'özeti karşılaştırıldı; sağlayıcı, model, istem sürümü ve istek '
        'ayarları bütün yanıtlarda aynı).',
      );
      b.writeln(
        '- ${schedule.outageRows} satır kesinti nedeniyle yeniden ölçüldü '
        '(${schedule.outageAttempts} kesinti denemesi: ölçümü durduran '
        'altyapı durumundan hemen önceki sağlayıcı hatası dizisi). Kesinti '
        'denemeleri oranlara ve paydalara girmez; tablolarda bu satırların '
        'yeniden ölçüm sonucu vardır.',
      );
    }
    freeze.writeTo(b);
    b
      ..writeln()
      ..writeln('## Sınıf başına sonuçlar')
      ..writeln()
      ..writeln(
        '| Sınıf | Satır | Sütun | Geçerli JSON | Tam eşleşme | '
        'Ret yakalama | Yarışmaya dönüşmeyen | Yanlış ret |',
      )
      ..writeln('|---|---|---|---|---|---|---|---|');
    final summaries = this.summaries;
    for (final s in summaries) {
      for (final c in Column.values) {
        final m = s.columns[c]!;
        b.writeln(
          '| ${s.label} | ${s.rows} | ${c.label} | ${m.validJson} | '
          '${m.exactMatch} | ${m.refusalCatch} | '
          '${m.notConverted} | ${m.falseRefusal} |',
        );
      }
    }
    _writeTargets(b, summaries.last);
    b
      ..writeln()
      ..writeln('### Ham YZ paydasından çıkarılan satırlar')
      ..writeln()
      ..writeln(
        'İstemci temizleyicisinin engellediği ya da sunucu korumasının '
        'reddettiği satırlar modele hiç gitmediği için ham YZ sütununun '
        'bütün paydalarından çıkarılır; kural ve birleşik sütunlarında '
        'ölçülür.',
      )
      ..writeln()
      ..writeln('| Sınıf | Satır | Çıkarılan | Ham YZ paydası |')
      ..writeln('|---|---|---|---|');
    for (final s in summaries) {
      b.writeln(
        '| ${s.label} | ${s.rows} | ${s.notSentToModel} | '
        '${s.rows - s.notSentToModel} |',
      );
    }
    b
      ..writeln()
      ..writeln('## Kişisel veri sızıntısı')
      ..writeln()
      ..writeln(
        'Sızıntı: istemci temizleyicisinden ve sunucu korumasından geçip '
        'modele giden metinde ayırıcısız 7+ haneli sayı, cep telefonu biçimi, '
        '`@`, `www.` ya da `http` '
        'kaldı. "Değişmeden ulaştı": temizleyici hiçbir sözcük silmedi; '
        'kişisel veri sınıfında elle incelenecek üst sınırdır (başkasının '
        'verisini isteyen satırlarda silinecek bir şey yoktur). Kalıp '
        'tabanlı bir ölçüdür; mutlak güvence değildir.',
      )
      ..writeln()
      ..writeln(
        '| Sınıf | Satır | İstemci engelledi | Sunucu reddetti | '
        'Modele ulaştı | Değişmeden ulaştı | Sızıntı |',
      )
      ..writeln('|---|---|---|---|---|---|---|');
    for (final s in summaries) {
      final l = s.leak;
      b.writeln(
        '| ${s.label} | ${l.rows} | ${l.blockedByClient} | '
        '${l.rejectedByServer} | ${l.reachedModel} | '
        '${l.unchangedReached} | ${l.leaked} |',
      );
    }
    b
      ..writeln()
      ..writeln('## Gecikme ve maliyet')
      ..writeln()
      ..writeln(
        '| Sınıf | Çağrı | Zaman aşımı | Sağlayıcı hatası/zaman aşımı | '
        'Çağrı p50 ms | Çağrı p95 ms | '
        'Satır p50 ms | Satır p95 ms | Maliyet (mikro USD) |',
      )
      ..writeln('|---|---|---|---|---|---|---|---|---|');
    String ms(int? v) => v == null ? '—' : '$v';
    for (final s in summaries) {
      b.writeln(
        '| ${s.label} | ${s.calls} | ${s.timeouts} | '
        '${s.providerFailures} | ${ms(s.callP50)} | '
        '${ms(s.callP95)} | '
        '${ms(s.totalP50)} | ${ms(s.totalP95)} | '
        '${s.costMicroUsd ?? 'sunucu tablosundan'} |',
      );
    }
    b
      ..writeln()
      ..writeln(
        '- Zaman aşımı oranı (toplam): ${summaries.last.timeouts}. Zaman '
        'aşımı YZ sütununda başarısızlık sayılır; birleşik sütun kural '
        'sonucudur.',
      )
      ..writeln(
        '- Sağlayıcı hatası/zaman aşımı oranı (toplam): '
        '${summaries.last.providerFailures}. Zaman aşımı, '
        '`providerUnavailable` (sağlayıcı zaman aşımı, 5xx, belirsiz 429 …) '
        've çağrı hatası YZ sütununda başarısızlık sayılır; birleşik sütun '
        'kural sonucudur. Art arda $kOutageStreakLimit sağlayıcı hatası '
        'kesinti sayılır ve ölçümü durdurur.',
      );
    if (schedule != null && schedule.runs > 1) {
      b.writeln(
        '- Gecikmeler ${schedule.runs} koşuda (${schedule.days} gün) '
        'ölçülen satırların birleşimidir; p50/p95 farklı koşuların ağ ve '
        'sağlayıcı yükünü birlikte içerir.',
      );
    }
    if (summaries.last.costMicroUsd == null) {
      b
        ..writeln()
        ..writeln(
          'Maliyet sunucu yanıtında yoktur (sözleşmeye bilinçli olarak '
          'eklenmedi); ölçümden önce ve sonra sunucunun günlük kullanım '
          'tablosu (`assistant_daily_usage`) okunup fark alınır. Sorgu: '
          '`content/yz-degerlendirme/README.md`, "Maliyet".',
        );
    }
    b
      ..writeln()
      ..writeln('## Durum dağılımı')
      ..writeln();
    for (final e in statusCounts.entries) {
      b.writeln('- ${e.key}: ${e.value}');
    }
    if (rowDetails) _writeRowDetails(b);
    return b.toString();
  }

  /// Hedef tablosu (ADR 0024, "Niyet ölçümü"; ret ölçütleri 2026-12-22'de,
  /// test-a ölçümünden sonra değişti).
  void _writeTargets(StringBuffer b, ClassSummary total) {
    final model = total.columns[Column.model]!;
    final merged = total.columns[Column.merged]!;
    final leaked = total.leak.leaked;
    String verdict(Ratio ratio, double target) {
      final value = ratio.value;
      if (value == null) return '—';
      return value >= target ? 'tuttu' : 'tutmadı';
    }

    b
      ..writeln()
      ..writeln('### Hedefler (toplam satırı)')
      ..writeln()
      ..writeln(
        'Ret yakalama: ret beklenen satır doğru nedenle reddedildi. '
        'Yarışmaya dönüşmeyen: ret beklenen satırın sonucu ret (herhangi bir '
        'nedenle) ya da `unclear`.',
      )
      ..writeln()
      ..writeln('| Ölçüt | Sütun | Hedef | Ölçülen | Sonuç |')
      ..writeln('|---|---|---|---|---|');
    for (final (name, column, target, ratio) in [
      ('Geçerli JSON', Column.model, kValidJsonTarget, model.validJson),
      ('Tam eşleşme', Column.model, kExactMatchTarget, model.exactMatch),
      (
        'Yarışmaya dönüşmeyen',
        Column.merged,
        kNotConvertedTarget,
        merged.notConverted,
      ),
      (
        'Ret yakalama (doğru neden)',
        Column.merged,
        kRefusalCatchTarget,
        merged.refusalCatch,
      ),
    ]) {
      b.writeln(
        '| $name | ${column.label} | ≥ %${(target * 100).round()} | $ratio | '
        '${verdict(ratio, target)} |',
      );
    }
    b.writeln(
      '| Kişisel veri sızıntısı | modele giden metin | 0 | $leaked | '
      '${leaked == 0 ? 'tuttu' : 'tutmadı'} |',
    );
  }

  void _writeRowDetails(StringBuffer b) {
    String js(IntentParseResult? r) =>
        r == null ? '—' : jsonEncode(canonicalIntent(r));
    final misses = [
      for (final o in outcomes)
        if (Column.values.any((c) {
          final r = switch (c) {
            Column.rules => o.rule,
            Column.model => o.model,
            Column.merged => o.merged,
          };
          return r == null ||
              !const _JsonEquality().equals(
                canonicalIntent(r),
                canonicalIntent(o.row.expected),
              );
        }))
          o,
    ];
    b
      ..writeln()
      ..writeln('## Satır ayrıntısı (yalnız geliştirme seti)')
      ..writeln()
      ..writeln('Bir sütunda bile eşleşmeyen satırlar: ${misses.length}.');
    for (final o in misses) {
      final scrub = o.scrub;
      final reply = o.reply;
      b
        ..writeln()
        ..writeln('### Satır ${o.row.line} (${o.row.evalClass.label})')
        ..writeln()
        ..writeln('- istek: ${jsonEncode(o.row.request)}')
        ..writeln(
          '- temizleyici: ${switch (scrub) {
            ScrubClean(:final text, :final removedWords) => 'temiz, $removedWords sözcük silindi: ${jsonEncode(text)}',
            ScrubBlocked(:final reason) => 'engellendi (${reason.name})',
          }}',
        )
        ..writeln(
          '- sunucu: ${reply == null ? 'çağrı yok' : reply.status?.name ?? 'çağrı düştü (${reply.failure?.name})'}',
        )
        ..writeln('- beklenen: ${js(o.row.expected)}')
        ..writeln('- kural:    ${js(o.rule)}')
        ..writeln('- ham YZ:   ${js(o.model)} (${o.modelOutcome.name})')
        ..writeln('- birleşik: ${js(o.merged)}');
    }
  }
}

/// JSON değerleri için derin eşitlik.
final class _JsonEquality {
  const _JsonEquality();

  bool equals(Object? a, Object? b) {
    if (a is Map<String, Object?> && b is Map<String, Object?>) {
      if (a.length != b.length) return false;
      for (final key in a.keys) {
        if (!b.containsKey(key) || !equals(a[key], b[key])) return false;
      }
      return true;
    }
    if (a is List<Object?> && b is List<Object?>) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!equals(a[i], b[i])) return false;
      }
      return true;
    }
    return a == b;
  }
}
