/// Ebeveyn kapısının sağlayıcıları.
///
/// Bu kapı kimlik doğrulaması değildir; çocukların ayarları yanlışlıkla
/// değiştirmesini zorlaştırır.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';

import '../data/data_providers.dart';

/// Kapı sorularının rastgelelik kaynağı; testler tohumlu bir [Random] verir.
final parentGateRandomProvider = Provider<Random>((ref) => Random.secure());

/// Uygulama açıldığından beri geçen monotonik süre. Cihaz saati
/// kullanılmaz; testler elle ilerletilen bir işlev verir.
final monotonicElapsedProvider = Provider<MonotonicElapsed>((ref) {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsed;
});

/// Uygulama boyunca tek kapı durumu: kapı kapatılıp yeniden açılınca
/// bekleme sıfırlanmaz; uygulama yeniden açılınca tam baştan başlar.
final parentGateLogicProvider = Provider<ParentGateLogic>(
  (ref) => ParentGateLogic(
    settings: ref.watch(deviceSettingsRepositoryProvider),
    random: ref.watch(parentGateRandomProvider),
    elapsed: ref.watch(monotonicElapsedProvider),
  ),
);
