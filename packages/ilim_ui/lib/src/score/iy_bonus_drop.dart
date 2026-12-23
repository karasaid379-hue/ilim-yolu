import 'package:material_ui/material_ui.dart';

import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import 'score_shapes.dart';

/// Seri bonusu damlası: rozetten bara eğri bir yolla iner.
///
/// [from] (rozet) ve [to] (barın üst kenarındaki iniş noktası) bu widget'ın
/// kendi koordinatlarındadır; genellikle bir `Stack` içinde
/// `Positioned.fill` ile kullanılır. Seri bonusu bir yıldız olarak düşer
/// (kullanıcı kararı 2026-12-14: damla yerine): `motion.bonusDropFall`
/// (700 ms) boyunca yatayda doğrusal, dikeyde düşüş eğrisiyle
/// (`motion.easeDrop`) iner, dönerek ve arkasında parıltı izi bırakarak; bara
/// değince [onLanded] çağrılır ve `motion.bonusDropSplash` (300 ms) boyunca
/// yıldız patlaması çizilir; bitince [onFinished] çağrılır. Yıldızın üstünde
/// sayı yazmaz.
///
/// "Hareketi azalt" açıkken hiçbir şey çizilmez, iki geri çağrı da ilk
/// kareden sonra hemen yapılır. Dokunmayı engellemez, ekran okuyucuya
/// görünmez.
///
/// `IyScoreBar` aynı çizimi kendi saatiyle yapar; bu widget barın dışındaki
/// kullanımlar içindir (ör. sonuç ekranı).
class IyBonusDrop extends StatefulWidget {
  /// Damlayı kurar ve hemen başlatır.
  const IyBonusDrop({
    required this.from,
    required this.to,
    this.onLanded,
    this.onFinished,
    super.key,
  });

  /// Başlangıç noktası (rozetin merkezi).
  final Offset from;

  /// İniş noktası (damlanın alt ucu; bar üstü + iniş payı).
  final Offset to;

  /// Damla bara değdiğinde.
  final VoidCallback? onLanded;

  /// Sıçrama bittiğinde.
  final VoidCallback? onFinished;

  @override
  State<IyBonusDrop> createState() => _IyBonusDropState();
}

class _IyBonusDropState extends State<IyBonusDrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;
  bool _landed = false;
  bool _instant = false;
  Duration _fall = Duration.zero;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_tick)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _finish();
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      if (IyVisualSettings.of(context).reduceMotion && !_instant) {
        _instant = true;
        _controller.stop();
        _land();
        _finish();
      }
      return;
    }
    _started = true;
    final motion = IyTheme.of(context).motion;
    _fall = motion.bonusDropFall;
    if (IyVisualSettings.of(context).reduceMotion) {
      _instant = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _land();
        _finish();
      });
      return;
    }
    _controller
      ..duration = motion.bonusDropFall + motion.bonusDropSplash
      ..forward();
  }

  void _tick() {
    final elapsed = _controller.duration! * _controller.value;
    if (elapsed >= _fall) _land();
  }

  void _land() {
    if (_landed) return;
    _landed = true;
    widget.onLanded?.call();
  }

  bool _finished = false;

  void _finish() {
    if (_finished) return;
    _finished = true;
    _land();
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.infinite,
          painter: _instant
              ? null
              : _Painter(
                  controller: _controller,
                  iy: iy,
                  from: widget.from,
                  to: widget.to,
                ),
        ),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  _Painter({
    required this.controller,
    required this.iy,
    required this.from,
    required this.to,
  }) : super(repaint: controller);

  final AnimationController controller;
  final IyTheme iy;
  final Offset from, to;

  @override
  void paint(Canvas canvas, Size size) {
    final duration = controller.duration;
    if (duration == null || controller.isCompleted) return;
    final look = iy.score.drop;
    paintBonusDrop(
      canvas,
      look,
      from: from,
      to: to,
      barTop: to.dy - look.land,
      elapsed: duration * controller.value,
      fall: iy.motion.bonusDropFall,
      splash: iy.motion.bonusDropSplash,
      dropCurve: iy.motion.easeDrop,
    );
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.from != from || old.to != to || old.iy != iy;
}
