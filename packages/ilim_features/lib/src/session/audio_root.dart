/// Ses kökü (A6): profil ses tercihlerini ses servisine uygular, uygulamanın
/// yaşam döngüsünü ona iletir, ekran okuyucunun açık olup olmadığını
/// sağlayıcıya yazar, menülerde düğme tıkını ve arka plan sesini verir.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../round/round_controller.dart';
import '../round/round_providers.dart';
import 'sound_providers.dart';

/// Uygulamanın kökünde bir kez sarılır ([IlimAppearanceRoot] bunu kendi
/// içinde yapar; ayrıca eklemek gerekmez).
///
/// - Etkin profilin ses tercihleri değişince (ve servis değişince)
///   `AudioService.apply` çağrılır; "Sesleri kapat" da buradan geçer.
/// - `AppLifecycleListener` yaşam döngüsünü `AudioService.onLifecycle`'a
///   iletir: `inactive` sesi kısar, `hidden`/`paused` durdurur. Ses
///   kendiliğinden devam etmez; kök (ve tur sürerken denetleyici) yeniden
///   başlatır.
/// - Arka plan sesi uygulama genelindedir: açılışta, uygulamaya dönüşte ve
///   arka plan seçimi ya da ekran okuyucu durumu değişince başlatılır. Ara
///   verilmiş tur "Devam Et"i beklerken başlatılmaz.
/// - Alt ağaçtaki düğmelere dokunuş `buttonTap` çalar ([IyTapFeedback]);
///   yarışma ekranı kendi seslerini kendisi verir.
/// - `MediaQuery.accessibleNavigation` ([screenReaderActiveProvider]) tur
///   başında denetleyici tarafından okunur.
///
/// Titreşim tercihi servise değil, titreşimi veren denetleyiciye uygulanır
/// (`RoundController`; `HapticService` arayüzünde tercih yoktur).
class IlimAudioRoot extends ConsumerStatefulWidget {
  /// Kök.
  const IlimAudioRoot({required this.child, super.key});

  /// Uygulama.
  final Widget child;

  @override
  ConsumerState<IlimAudioRoot> createState() => _IlimAudioRootState();
}

class _IlimAudioRootState extends ConsumerState<IlimAudioRoot> {
  late final AppLifecycleListener _lifecycle;
  bool? _screenReader;

  void _tap() => ref.read(audioServiceProvider).play(SoundEvent.buttonTap);

  /// Ara verilmiş (ya da çıkış onayında bekleyen) bir tur var mı. Denetleyici
  /// yoksa kurulmaz.
  bool get _roundOnHold {
    if (!ref.read(roundControllerProvider.exists)) return false;
    final round = ref.read(roundControllerProvider);
    return round.stage == RoundStage.running &&
        (round.phase == RoundPhase.paused || round.exitConfirmOpen);
  }

  /// Arka plan sesini başlatır; çalıp çalmayacağına (seçim, susturma, ekran
  /// okuyucu) ses servisi karar verir.
  void _startBackground() {
    if (_roundOnHold) return;
    ref
        .read(audioServiceProvider)
        .startBackground(screenReader: _screenReader ?? false);
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        ref.read(audioServiceProvider).onLifecycle(state);
        // Kullanıcı Türkçe sesi cihaz ayarından yükleyip dönmüş olabilir:
        // Ses ekranındaki yardım kartı yeniden denetlenir.
        if (state == AppLifecycleState.resumed) {
          ref.invalidate(readAloudCapabilitiesProvider);
          _startBackground();
        }
      },
    );
    ref
      ..listenManual(soundPrefsProvider, (previous, prefs) {
        ref.read(audioServiceProvider).apply(prefs);
        // Arka plan seçimi bir kullanıcı eylemidir: kulaklık çıkarılınca
        // susmuş ses de yeni seçimle yeniden başlar.
        if (previous != null && previous.background != prefs.background) {
          _startBackground();
        }
      }, fireImmediately: true)
      ..listenManual(audioServiceProvider, (_, audio) {
        audio.apply(ref.read(soundPrefsProvider));
        _startBackground();
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenReader = MediaQuery.maybeAccessibleNavigationOf(context);
    final first = _screenReader == null;
    if (!first && (screenReader == null || screenReader == _screenReader)) {
      return;
    }
    _screenReader = screenReader ?? false;
    // Ağaç kurulurken sağlayıcı değiştirilmez.
    scheduleMicrotask(() {
      if (!mounted) return;
      ref
          .read(screenReaderActiveProvider.notifier)
          .update(_screenReader ?? false);
      _startBackground();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      IyTapFeedback(onTap: _tap, child: widget.child);
}
