import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_visual_settings.dart';
import '../tokens/iy_cam_zemin.dart';
import '../tokens/iy_colors.dart';
import '../tokens/iy_nur_orgu.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_type.dart';
import 'cam_zemin_text_scrim.dart';
import 'nur_orgu_painter.dart';

/// "Pil dostu" kalitede gösterilen statik zeminler.
const String kNurGeceAsset = 'assets/backgrounds/nur-gece.jpg';

/// Gündüz statik zemini.
const String kNurGunduzAsset = 'assets/backgrounds/nur-gunduz.jpg';

/// Cam zemininin o an hangi biçimde çizildiği.
enum _Mode {
  /// Kare zamanlayıcısıyla hareketli (en çok 30 fps).
  animated,

  /// Durağan kare ("hareketi azalt" ya da [CamZemin.still]).
  still,

  /// Düz degrade ("şeffaflığı azalt").
  flat,

  /// Statik resim ("Pil dostu").
  image,
}

/// Cam temasının hareketli zemini (v3, Nur Örgüsü): hatem kafesi, kafeste
/// yayılan ışıklar (halka dalgası, yol ışığı, şerit süpürmesi, yıldız
/// parıltısı), iki Nur yıldızı ve faset yıldızlar.
///
/// - `Ticker` yerine tek bir periyodik zamanlayıcı (34 ms) kullanır: zaman
///   yalnızca bu vuruşlarda ilerler ve çizici yalnızca o zaman kirlenir.
///   Böylece motor saniyede en çok 30 kare üretir. (`Ticker` her vsync'te
///   kare ister; çizim atlansa bile 60/120 Hz'de sahne üretilirdi.) [speed]
///   ile yavaşlatılır (soru ekranında 0,5).
/// - Uygulama arka plandayken ya da `TickerMode` kapalıyken zamanlayıcı
///   iptal edilir; geri gelince zaman kaldığı yerden sürer.
/// - Hareketi azalt → durağan kare; şeffaflığı azalt → düz degrade;
///   Pil dostu → `nur-gece.jpg` / `nur-gunduz.jpg`.
/// - Gece ya da gündüz: [brightness] verilmezse tema paletinden (Cam değilse
///   [IyVisualSettings] içindeki Cam parlaklığından) okunur.
///
/// Zemine cam yüzey olmadan doğrudan konan gövde metni [CamZeminTextScrim]
/// içine alınır (gecede ışıklar parlarken zemin tek başına 4.5:1'i sağlamaz).
///
/// Süsleme olduğu için erişilebilirlik ağacına girmez.
class CamZemin extends StatefulWidget {
  /// Hareketli zemin.
  const CamZemin({this.speed = 1, this.brightness, super.key}) : at = null;

  /// [at] anında donmuş kare (golden testleri ve önizleme için).
  const CamZemin.still({required Duration this.at, this.brightness, super.key})
    : speed = 0;

  /// Zaman çarpanı (1 tam hız).
  final double speed;

  /// Gece ya da gündüz; `null` ise bağlamdan okunur.
  final Brightness? brightness;

  /// Donmuş kare anı; `null` ise hareketli.
  final Duration? at;

  @override
  State<CamZemin> createState() => _CamZeminState();
}

class _CamZeminState extends State<CamZemin> {
  late final AppLifecycleListener _lifecycle;
  final ValueNotifier<double> _time = ValueNotifier<double>(0);

  bool _background = false;
  bool _tickerEnabled = true;
  _Mode _mode = _Mode.animated;

  /// Kare zamanlayıcısı; yalnızca hareketli kipte, ön planda ve `TickerMode`
  /// açıkken vardır.
  Timer? _timer;

  /// Zamanlayıcının son işlenen vuruşu ([Timer.tick]).
  int _lastTick = 0;

  /// Zeminin kendi saati (sn); [CamZemin.speed] ile ilerler, arka planda durur.
  double _clock = 0;

  /// Kare aralığı: saniyede en çok [IyNurOrguTokens.frameRate] kare. Tam
  /// milisaniyeye yukarı yuvarlanır (Dart VM zamanlayıcıları milisaniye
  /// çözünürlüklüdür; aşağı yuvarlamak 30'u aşardı): 34 ms ≈ 29,4 fps.
  static final Duration _frameInterval = Duration(
    milliseconds: (Duration.millisecondsPerSecond / IyNurOrguTokens.frameRate)
        .ceil(),
  );

  static final double _frameSeconds =
      _frameInterval.inMicroseconds / Duration.microsecondsPerSecond;

  // Cihaz uyurken zamanlayıcı birçok vuruşu kaçırırsa zaman sıçramasın diye
  // tek adımda ilerlenecek en uzun süre (iki kare).
  static final double _maxStep = _frameSeconds * 2;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    final state = SchedulerBinding.instance.lifecycleState;
    _background =
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached;
  }

  void _onLifecycle(AppLifecycleState state) {
    final background = switch (state) {
      AppLifecycleState.resumed || AppLifecycleState.inactive => false,
      AppLifecycleState.hidden ||
      AppLifecycleState.paused ||
      AppLifecycleState.detached => true,
    };
    if (background == _background) return;
    _background = background;
    _syncTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Zamanlayıcı `Ticker` olmadığından `TickerMode` elle izlenir (bağımlılık
    // kurulur; değişince bu yöntem yeniden çağrılır).
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _resolveMode();
  }

  @override
  void didUpdateWidget(CamZemin oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.at != widget.at) _resolveMode();
  }

  void _resolveMode() {
    final visual = IyVisualSettings.of(context);
    final at = widget.at;
    final previous = _mode;
    // Şeffaflığı azalt ve yüksek kontrast (ayrı özellikler) sade, düz degrade
    // zemini seçer: yüksek kontrastta metin desenli zeminin üstünde değil
    // düz renkte durur.
    if (visual.reduceTransparency || visual.highContrast) {
      _mode = _Mode.flat;
    } else if (visual.quality == VisualQuality.batterySaver) {
      _mode = _Mode.image;
    } else if (at != null || visual.reduceMotion) {
      _mode = _Mode.still;
      _time.value = at != null
          ? at.inMicroseconds / Duration.microsecondsPerSecond
          : IyNurOrguTokens.stillAt;
    } else {
      _mode = _Mode.animated;
      // Durağan kareden (hareketi azalt kapatıldı) harekete geçince ekrandaki
      // andan sürülür; zaman durağan kareden saatin eski değerine sıçramaz.
      if (previous == _Mode.still) _clock = _time.value;
    }
    _syncTimer();
  }

  void _syncTimer() {
    final run = _mode == _Mode.animated && !_background && _tickerEnabled;
    if (run && _timer == null) {
      _lastTick = 0;
      _timer = Timer.periodic(_frameInterval, _tick);
      _activeTimers++;
    } else if (!run && _timer != null) {
      _stopTimer();
    }
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _activeTimers--;
  }

  /// Her vuruş bir kare: zaman ilerler, çizici yalnızca bu değişiklikle
  /// kirlenir ve motor yalnızca o zaman sahne üretir (vsync başına değil).
  /// [Timer.tick] kaçırılan vuruşları da sayar; süre ondan hesaplanır.
  void _tick(Timer timer) {
    final step = ((timer.tick - _lastTick) * _frameSeconds).clamp(
      0.0,
      _maxStep,
    );
    _lastTick = timer.tick;
    _clock += step * widget.speed;
    _time.value = _clock;
  }

  Brightness _brightness(BuildContext context) {
    final explicit = widget.brightness;
    if (explicit != null) return explicit;
    final palette = Theme.of(context).extension<IyColors>()?.palette;
    if (palette != null && palette.isCam) {
      return palette == IyPalette.camDay ? Brightness.light : Brightness.dark;
    }
    return IyVisualSettings.of(context).camBrightness;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    if (_timer != null) _stopTimer();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = IyCamZeminLook.of(_brightness(context));
    final Widget child;
    if (_mode == _Mode.image) {
      child = Image.asset(
        look.brightness == Brightness.light ? kNurGunduzAsset : kNurGeceAsset,
        package: kIyFontPackage,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        excludeFromSemantics: true,
        gaplessPlayback: true,
      );
    } else {
      child = RepaintBoundary(
        child: CustomPaint(
          painter: NurOrguPainter(
            time: _time,
            look: look,
            layers: _mode == _Mode.flat
                ? NurOrguLayers.gradientOnly
                : NurOrguLayers.full,
          ),
          child: const SizedBox.expand(),
        ),
      );
    }
    return ExcludeSemantics(child: child);
  }
}

/// Çalışan [CamZemin] kare zamanlayıcısı sayısı.
int _activeTimers = 0;

/// Şu an çalışan [CamZemin] kare zamanlayıcısı sayısı (test için).
@visibleForTesting
int get debugCamZeminActiveTimers => _activeTimers;
