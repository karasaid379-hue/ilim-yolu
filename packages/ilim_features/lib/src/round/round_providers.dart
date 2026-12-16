/// Yarışma ekranının servis sağlayıcıları (A4 P6).
///
/// Dal 1 üretiminde ses ve titreşim sessiz, sesli okuma yoktur; gerçek ses
/// motoru A6'da bu sağlayıcıların geçersiz kılınmasıyla bağlanır. Testler
/// kayıt eden sahteler verir.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';

/// Arayüz sesleri. Varsayılanı ses çalmayan servistir.
final audioServiceProvider = Provider<AudioService>(
  (ref) => const SilentAudioService(),
);

/// Titreşim. Varsayılanı titreşmeyen servistir.
final hapticServiceProvider = Provider<HapticService>(
  (ref) => const SilentHapticService(),
);

/// Soruyu sesli okuyucu. Varsayılanı okuyucusuz servistir: "Soruyu sesli oku"
/// düğmesi görünmez ve 11 yaş ve üstünde okuma evresi açılmaz.
final questionReadAloudProvider = Provider<QuestionReadAloud>(
  (ref) => const NoQuestionReadAloud(),
);

/// Geri sayım ve geri bildirim süreleri (3 × 1000 ms, 1300 ms). Motor ve
/// geri sayım görünümü aynı değeri kullanır.
final roundTimingsProvider = Provider<RoundTimings>(
  (ref) => const RoundTimings(),
);

/// Yeni tur kimliği üreten işlev (UUID v4). Tur başına bir kez çağrılır;
/// "Tekrar dene" aynı kimliği kullanır, "Tekrar oyna" yenisini alır.
final runIdGeneratorProvider = Provider<String Function()>(
  (ref) => generateRunId,
);
