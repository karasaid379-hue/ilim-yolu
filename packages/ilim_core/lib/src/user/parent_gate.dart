/// Ebeveyn kapısının saf mantığı.
///
/// Bu kapı kimlik doğrulaması değildir; çocukların ayarları yanlışlıkla
/// değiştirmesini zorlaştırır (`docs/09-gizlilik-ve-magaza.md` §5). Yeni
/// profil, profil silme, yaş düzenleme ve profil değiştirme bu kapıdan geçer.
library;

import 'dart:math';

import 'package:meta/meta.dart';

import 'device_settings.dart';

/// Kapının sorusu: iki basamaklı × tek basamaklı çarpma. Ekranda sayılar
/// yazıyla sorulur ("on yedi çarpı dört"), cevap rakamla yazılır.
@immutable
final class ParentGateQuestion {
  /// Soru. [left] 10–99, [right] 2–9 olmalıdır.
  ParentGateQuestion(this.left, this.right) {
    if (left < 10 || left > 99) {
      throw ArgumentError.value(left, 'left', 'iki basamaklı olmalı');
    }
    if (right < 2 || right > 9) {
      throw ArgumentError.value(right, 'right', '2–9 olmalı');
    }
  }

  /// [random] ile yeni bir soru. 0 ve 1 ile çarpma sorulmaz.
  factory ParentGateQuestion.random(Random random) =>
      ParentGateQuestion(10 + random.nextInt(90), 2 + random.nextInt(8));

  /// Sol çarpan (10–99).
  final int left;

  /// Sağ çarpan (2–9).
  final int right;

  /// Doğru cevap.
  int get answer => left * right;

  /// [input] doğru cevap mı (baştaki ve sondaki boşluklar yok sayılır).
  bool accepts(String input) => int.tryParse(input.trim()) == answer;

  @override
  bool operator ==(Object other) =>
      other is ParentGateQuestion && other.left == left && other.right == right;

  @override
  int get hashCode => Object.hash(left, right);

  @override
  String toString() => 'ParentGateQuestion($left × $right)';
}

/// Bir cevabın sonucu.
sealed class ParentGateOutcome {
  const ParentGateOutcome();
}

/// Cevap doğru; işlem yapılabilir.
final class ParentGateOpened extends ParentGateOutcome {
  /// Sonuç.
  const ParentGateOpened();
}

/// Cevap yanlış; [attemptsLeft] deneme kaldı ve yeni bir soru soruldu.
final class ParentGateWrong extends ParentGateOutcome {
  /// Sonuç.
  const ParentGateWrong(this.attemptsLeft);

  /// Bekleme başlamadan önce kalan deneme.
  final int attemptsLeft;
}

/// Bekleme sürüyor; [remaining] kadar sonra yeniden denenebilir.
final class ParentGateLocked extends ParentGateOutcome {
  /// Sonuç.
  const ParentGateLocked(this.remaining);

  /// Kalan bekleme.
  final Duration remaining;
}

/// Monotonik geçen süre (ör. uygulama açılışında başlatılmış bir
/// `Stopwatch`'ın `elapsed` değeri). Cihaz saati kullanılmaz: saati geri
/// almak beklemeyi kısaltmaz.
typedef MonotonicElapsed = Duration Function();

/// Ebeveyn kapısının durum makinesi. Uygulama açıkken tek bir örnek
/// kullanılır; böylece kapı kapatılıp yeniden açılınca bekleme sıfırlanmaz.
///
/// - Her açılışta ([begin]) ve her yanlıştan sonra yeni bir rastgele soru.
/// - Art arda [maxFailures] yanlışta [lockDuration] bekleme.
/// - Yanlış sayacı ve "bekleme var" bilgisi [DeviceSettingsRepository]'de
///   kalıcıdır. Bekleme süresi saklanmaz: uygulama yeniden açılınca bekleme
///   tam baştan başlar.
/// - Doğru cevap ya da biten bekleme sayacı sıfırlar.
final class ParentGateLogic {
  /// Mantık. Testler [random] ve [elapsed]'i sabitler.
  ParentGateLogic({
    required this._settings,
    required this._random,
    required this._elapsed,
  });

  /// Beklemeye kadar art arda yanlış sayısı.
  static const int maxFailures = 3;

  /// Bekleme süresi.
  static const Duration lockDuration = Duration(seconds: 30);

  final DeviceSettingsRepository _settings;
  final Random _random;
  final MonotonicElapsed _elapsed;

  ParentGateRecord? _record;
  Duration? _lockStart;
  ParentGateQuestion? _question;

  /// Şu anki soru; [begin] çağrılmadan önce `null`.
  ParentGateQuestion? get question => _question;

  /// Art arda yanlış sayısı.
  int get failures => _record?.failures ?? 0;

  /// Kalan bekleme; bekleme yoksa sıfır.
  Duration get remaining {
    final start = _lockStart;
    if (start == null) return Duration.zero;
    final left = lockDuration - (_elapsed() - start);
    return left > Duration.zero ? left : Duration.zero;
  }

  /// Bekleme sürüyor mu.
  bool get isLocked => remaining > Duration.zero;

  /// Kapı açılırken çağrılır: kalıcı durumu (ilk kez) okur, biten beklemeyi
  /// kaldırır ve yeni bir soru seçer.
  Future<ParentGateQuestion> begin() async {
    await _load();
    await _expireIfDone();
    return _question = ParentGateQuestion.random(_random);
  }

  /// Bekleme bittiyse kilidi kaldırır ve yeni soru verir; bekleme
  /// sürüyorsa `null`.
  Future<ParentGateQuestion?> refresh() async {
    await _load();
    if (isLocked) return null;
    if (_lockStart != null) {
      await _expireIfDone();
      return _question = ParentGateQuestion.random(_random);
    }
    return _question ??= ParentGateQuestion.random(_random);
  }

  /// [input] cevabını değerlendirir. Bekleme sürerken cevap sayılmaz.
  Future<ParentGateOutcome> submit(String input) async {
    await _load();
    await _expireIfDone();
    if (isLocked) return ParentGateLocked(remaining);
    final question = _question ?? await begin();
    if (question.accepts(input)) {
      _question = null;
      await _save(ParentGateRecord.initial);
      return const ParentGateOpened();
    }
    final failures = this.failures + 1;
    _question = ParentGateQuestion.random(_random);
    if (failures >= maxFailures) {
      _lockStart = _elapsed();
      await _save(ParentGateRecord(failures: failures, lockedOut: true));
      return const ParentGateLocked(lockDuration);
    }
    await _save(ParentGateRecord(failures: failures));
    return ParentGateWrong(maxFailures - failures);
  }

  Future<void> _load() async {
    if (_record != null) return;
    final record = await _settings.parentGate();
    _record = record;
    // Yeniden açılışta bekleme tam baştan başlar.
    if (record.lockedOut) _lockStart = _elapsed();
  }

  Future<void> _expireIfDone() async {
    if (_lockStart == null || isLocked) return;
    _lockStart = null;
    await _save(ParentGateRecord.initial);
  }

  Future<void> _save(ParentGateRecord record) async {
    _record = record;
    await _settings.saveParentGate(record);
  }
}
