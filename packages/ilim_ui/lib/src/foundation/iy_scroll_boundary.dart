import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart' show PipelineOwner, RenderProxyBox;
import 'package:material_ui/material_ui.dart';

/// Kaydırılan içeriğin boyama sınırı: yalnızca kaydırma sürerken açıktır.
///
/// Açıkken içerik her karede yeniden boyanmaz, hazır katmanı kayar.
/// Dururken sınır yoktur ve çizim sarılmamış hâliyle birebir aynıdır: kesirli
/// konumdaki kalıcı bir katman, kenar yumuşatmasını bir renk seviyesi
/// oynatabilir.
///
/// En yakın [Scrollable]'ı izler; kaydırıcının çocuğu olarak konur.
class IyScrollBoundary extends SingleChildRenderObjectWidget {
  /// İçeriği sarar.
  const IyScrollBoundary({required super.child, super.key});

  ValueListenable<bool> _scrolling(BuildContext context) =>
      Scrollable.of(context).position.isScrollingNotifier;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScrollBoundary(_scrolling(context));

  @override
  void updateRenderObject(
    BuildContext context,
    // ignore: library_private_types_in_public_api
    _RenderScrollBoundary renderObject,
  ) => renderObject.scrolling = _scrolling(context);
}

class _RenderScrollBoundary extends RenderProxyBox {
  _RenderScrollBoundary(this._scrolling);

  ValueListenable<bool> _scrolling;
  bool _active = false;

  set scrolling(ValueListenable<bool> value) {
    if (identical(value, _scrolling)) return;
    if (attached) _scrolling.removeListener(_sync);
    _scrolling = value;
    if (attached) {
      _scrolling.addListener(_sync);
      _sync();
    }
  }

  void _sync() {
    if (_active == _scrolling.value) return;
    _active = _scrolling.value;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get isRepaintBoundary => _active;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scrolling.addListener(_sync);
    _sync();
  }

  @override
  void detach() {
    _scrolling.removeListener(_sync);
    super.detach();
  }
}
