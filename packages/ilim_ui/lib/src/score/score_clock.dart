import 'package:flutter/widgets.dart';

/// Hiç bitmeyen, değeri geçen saniye olan benzetim.
class _Forever extends Simulation {
  @override
  double x(double time) => time;

  @override
  double dx(double time) => 1;

  @override
  bool isDone(double time) => false;
}

/// Tek bir [AnimationController] üstüne kurulu bileşen saati.
///
/// Bileşenin bütün efektleri (döngüler ve tek seferlik anlar) bu saatin
/// [now] değerinden türetilir; böylece her bileşende yalnızca bir denetleyici
/// çalışır. Yapacak iş yokken [stop] ile durdurulur, [now] kaldığı yerden
/// sürer.
class ScoreClock {
  /// [vsync] ile kurar.
  ScoreClock(TickerProvider vsync)
    : controller = AnimationController.unbounded(vsync: vsync);

  /// Tek denetleyici; çiziciler `repaint` olarak dinler.
  final AnimationController controller;

  double _base = 0;

  /// Saat başladığından beri geçen süre (saniye); durunca donar.
  double get now => _base + controller.value;

  /// Çalışıyor mu.
  bool get isRunning => controller.isAnimating;

  /// Durmuşsa başlatır.
  void start() {
    if (controller.isAnimating) return;
    _base += controller.value;
    controller
      ..value = 0
      ..animateWith(_Forever());
  }

  /// Durdurur; [now] korunur.
  void stop() {
    if (!controller.isAnimating) return;
    controller.stop();
  }

  /// Kaynakları bırakır.
  void dispose() => controller.dispose();
}

/// Süreyi saniyeye çevirir.
double seconds(Duration d) => d.inMicroseconds / Duration.microsecondsPerSecond;
