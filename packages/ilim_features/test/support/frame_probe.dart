/// Kare başına iş sayacı: kaç öğe yeniden kuruldu, kaç çizim nesnesi yeniden
/// boyandı. Süre ölçmez; sonuç makineden ve yükten bağımsızdır.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Bir ölçümün sonucu; sayılar bütün karelerin toplamıdır.
final class FrameWork {
  FrameWork._(this.frames);

  /// Ölçülen kare sayısı.
  final int frames;

  /// Yeniden kurulan öğeler (bileşen türüne göre).
  final Map<String, int> builds = {};

  /// Yeniden boyanan çizim nesneleri (türe göre).
  final Map<String, int> paints = {};

  static int _sum(Map<String, int> map) => map.values.fold(0, (a, b) => a + b);

  /// Kare başına yeniden kurulan öğe.
  double get buildsPerFrame => _sum(builds) / frames;

  /// Kare başına yeniden boyanan çizim nesnesi.
  double get paintsPerFrame => _sum(paints) / frames;

  @override
  String toString() {
    String top(Map<String, int> map) {
      final sorted = map.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return [for (final e in sorted.take(8)) '${e.key} ${e.value}'].join(', ');
    }

    return 'kare başına kurulum ${buildsPerFrame.toStringAsFixed(1)}, '
        'boyama ${paintsPerFrame.toStringAsFixed(1)}\n'
        '  kurulum: ${top(builds)}\n  boyama: ${top(paints)}';
  }
}

/// [frames] kez [advance] çağırır (her biri tam bir kare çizer) ve o
/// karelerdeki işi sayar.
Future<FrameWork> measureFrames(
  int frames,
  Future<void> Function() advance,
) async {
  final work = FrameWork._(frames);
  final oldPaint = debugOnProfilePaint;
  final oldBuild = debugOnRebuildDirtyWidget;
  debugOnProfilePaint = (object) => work.paints.update(
    '${object.runtimeType}',
    (n) => n + 1,
    ifAbsent: () => 1,
  );
  debugOnRebuildDirtyWidget = (element, _) => work.builds.update(
    '${element.widget.runtimeType}',
    (n) => n + 1,
    ifAbsent: () => 1,
  );
  try {
    for (var i = 0; i < frames; i++) {
      await advance();
    }
  } finally {
    debugOnProfilePaint = oldPaint;
    debugOnRebuildDirtyWidget = oldBuild;
  }
  return work;
}

/// Son çizilen karede ekran dışı tampon isteyen katmanlar (`saveLayer`).
/// Çizicilerin tuvalde açtığı `saveLayer`'lar buna girmez.
({int blurs, int opacities, int masks}) offscreenLayers(WidgetTester tester) {
  var blurs = 0, opacities = 0, masks = 0;
  void visit(Layer? layer) {
    switch (layer) {
      case BackdropFilterLayer():
        blurs++;
      case OpacityLayer(alpha: final alpha?) when alpha > 0 && alpha < 255:
        opacities++;
      case ShaderMaskLayer() || ColorFilterLayer() || ImageFilterLayer():
        masks++;
      case _:
        break;
    }
    if (layer is ContainerLayer) {
      for (var c = layer.firstChild; c != null; c = c.nextSibling) {
        visit(c);
      }
    }
  }

  // ignore: invalid_use_of_protected_member
  visit(tester.binding.renderViews.first.layer);
  return (blurs: blurs, opacities: opacities, masks: masks);
}
