/// Ses kökü (A6): profil ses tercihlerini ses servisine uygular, uygulamanın
/// yaşam döngüsünü ona iletir ve ekran okuyucunun açık olup olmadığını
/// sağlayıcıya yazar.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../round/round_providers.dart';
import 'sound_providers.dart';

/// Uygulamanın kökünde bir kez sarılır ([IlimAppearanceRoot] bunu kendi
/// içinde yapar; ayrıca eklemek gerekmez).
///
/// - Etkin profilin ses tercihleri değişince (ve servis değişince)
///   `AudioService.apply` çağrılır; "Sesleri kapat" da buradan geçer.
/// - `AppLifecycleListener` yaşam döngüsünü `AudioService.onLifecycle`'a
///   iletir: `inactive` sesi kısar, `hidden`/`paused` durdurur. Ses
///   kendiliğinden devam etmez; tur sürerken denetleyici yeniden başlatır.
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
        }
      },
    );
    ref
      ..listenManual(
        soundPrefsProvider,
        (_, prefs) => ref.read(audioServiceProvider).apply(prefs),
        fireImmediately: true,
      )
      ..listenManual(
        audioServiceProvider,
        (_, audio) => audio.apply(ref.read(soundPrefsProvider)),
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenReader = MediaQuery.maybeAccessibleNavigationOf(context);
    if (screenReader == null || screenReader == _screenReader) return;
    _screenReader = screenReader;
    // Ağaç kurulurken sağlayıcı değiştirilmez.
    scheduleMicrotask(() {
      if (!mounted) return;
      ref.read(screenReaderActiveProvider.notifier).update(screenReader);
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
