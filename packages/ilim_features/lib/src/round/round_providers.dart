/// Yarışma ekranının servis sağlayıcıları (A4 P6).
///
/// Dal 1 üretiminde ses ve titreşim sessiz, sesli okuma yoktur; gerçek ses
/// motoru A6'da bu sağlayıcıların geçersiz kılınmasıyla bağlanır. Testler
/// kayıt eden sahteler verir.
library;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart'
    show Locale, TextDirection, WidgetsBinding;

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

/// Ekran okuyucuya duyuru gönderen işlev (tur sonuçları: "Doğru, +90 puan").
typedef RoundAnnouncer = void Function(String message);

/// Tur sonuçlarını ekran okuyucuya duyurur. Varsayılanı platformun duyuru
/// servisidir (`SemanticsService.sendAnnouncement`); ekran okuyucu kapalıyken
/// etkisizdir. Testler kaydeden bir sahte verir.
///
/// Geri bildirim hapı canlı bölge olarak İŞARETLENMEZ (`IyFeedbackPill.
/// liveRegion: false`): aynı sonuç hem hapın hem bu duyurunun sesiyle iki
/// kez okunmasın; duyuru doğru şıkkı da söyler, hap söylemez.
final roundAnnouncerProvider = Provider<RoundAnnouncer>(
  (ref) => _announceToPlatform,
);

void _announceToPlatform(String message) {
  final dispatcher = WidgetsBinding.instance.platformDispatcher;
  final view = dispatcher.implicitView ?? dispatcher.views.firstOrNull;
  if (view == null) return;
  SemanticsService.sendAnnouncement(
    view,
    message,
    TextDirection.ltr,
  ).catchError((Object error) {
    // Duyuru hatası turu etkilemez.
    debugPrint('Duyuru gönderilemedi (${error.runtimeType})');
  });
}

/// Denetleyicinin ekran dışında ürettiği metinler (sesli okuma kalıbı ve
/// duyurular) için yerelleştirme. Uygulama yalnız Türkçedir; testler
/// değiştirebilir.
final roundLocalizationsProvider = Provider<AppLocalizations>(
  (ref) => lookupAppLocalizations(const Locale('tr')),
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
