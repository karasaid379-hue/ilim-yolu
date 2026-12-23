/// "Otomatik" görsel kalite için kare süresi ölçümü.
library;

import 'dart:ui' show FlutterView, FramePhase;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'theme_providers.dart';

/// Kendi anıyla bir kare: [at] karenin rasterının bittiği monotonik an
/// (motorun saati). Kareler toplu gelse de her biri kendi anıyla sayılır.
@immutable
final class TimedFrame {
  /// Kare.
  const TimedFrame(this.sample, this.at);

  /// Süreler.
  final FrameSample sample;

  /// Karenin anı.
  final Duration at;
}

/// Kare sürelerinin kaynağı.
abstract interface class FrameTimingSource {
  /// Ölçümü başlatır; kareler toplu olarak [onFrames]'e verilir.
  void start(void Function(List<TimedFrame> frames) onFrames);

  /// Ölçümü durdurur.
  void stop();
}

/// Flutter'ın kare süreleri ([SchedulerBinding.addTimingsCallback]): her
/// karenin build ve raster süresi ve raster bitiş anı
/// ([FramePhase.rasterFinish]). Motor bunları toplu ve seyrek (yaklaşık
/// saniyede bir) bildirir; ölçüm ek bir kare ya da zamanlayıcı kurmaz.
final class SchedulerFrameTimingSource implements FrameTimingSource {
  TimingsCallback? _callback;

  @override
  void start(void Function(List<TimedFrame> frames) onFrames) {
    stop();
    final callback = _callback = (timings) => onFrames([
      for (final t in timings)
        TimedFrame(
          FrameSample(
            buildMicros: t.buildDuration.inMicroseconds,
            rasterMicros: t.rasterDuration.inMicroseconds,
          ),
          Duration(
            microseconds: t.timestampInMicroseconds(FramePhase.rasterFinish),
          ),
        ),
    ]);
    SchedulerBinding.instance.addTimingsCallback(callback);
  }

  @override
  void stop() {
    final callback = _callback;
    if (callback == null) return;
    SchedulerBinding.instance.removeTimingsCallback(callback);
    _callback = null;
  }
}

/// Kare süresi kaynağı; testler sahte kaynak verir.
final frameTimingSourceProvider = Provider<FrameTimingSource>((ref) {
  final source = SchedulerFrameTimingSource();
  ref.onDispose(source.stop);
  return source;
});

/// Görsel kalite "Otomatik" iken kare sürelerini ölçüp
/// [autoVisualQualityProvider]'a verir.
///
/// Ölçüm yalnızca Cam temasında ve cam opak değilken çalışır
/// ([autoQualityMeasurableProvider], [IyVisualSettings.glassMode]); el ile
/// bir kademe seçiliyken, Oyun/Modern'de ve şeffaflığı azalt açıkken durur.
/// Her yeniden başlayışta ilk kareler yerleşme süresidir
/// ([AutoVisualQuality.resume]). Kare bütçesi ekranın tazeleme hızından
/// gelir (`View.display.refreshRate`).
class AutoQualityMonitor extends ConsumerStatefulWidget {
  /// İzleyici.
  const AutoQualityMonitor({required this.child, super.key});

  /// Uygulama.
  final Widget child;

  @override
  ConsumerState<AutoQualityMonitor> createState() => _AutoQualityMonitorState();
}

class _AutoQualityMonitorState extends ConsumerState<AutoQualityMonitor> {
  FrameTimingSource? _source;
  FlutterView? _view;
  bool _measurable = false;
  bool _glassVisible = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(autoQualityMeasurableProvider, (_, next) {
      _measurable = next;
      _sync();
    }, fireImmediately: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _view = View.maybeOf(context);
    _glassVisible = IyVisualSettings.of(context).glassMode != GlassMode.opaque;
    _sync();
  }

  void _sync() {
    final measure = _measurable && _glassVisible;
    if (measure) {
      if (_source != null) return;
      ref.read(autoVisualQualityProvider.notifier).resume();
      final source = ref.read(frameTimingSourceProvider);
      _source = source;
      source.start(_onFrames);
    } else {
      _source?.stop();
      _source = null;
    }
  }

  void _onFrames(List<TimedFrame> frames) {
    if (!mounted) return;
    final notifier = ref.read(autoVisualQualityProvider.notifier);
    // Her bildirimde yeniden okunur: ekranın hızı çalışırken değişir
    // (uyarlamalı ekran, pil tasarrufu) ve bu, bağımlılıkları değiştirmez.
    final refreshRate =
        _view?.display.refreshRate ?? AutoQualityPolicy.defaultRefreshRate;
    for (final frame in frames) {
      notifier.addFrame(
        frame.sample,
        elapsed: frame.at,
        refreshRate: refreshRate,
      );
    }
  }

  @override
  void dispose() {
    _source?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
