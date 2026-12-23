import 'package:flutter/widgets.dart';

/// Altındaki bütün [IyPressable] tabanlı bileşenlerin dokunuş geri bildirimi
/// (ör. düğme tıkı). Tasarım sistemi sesi tanımaz; ne yapılacağını kuran
/// söyler.
///
/// En yakın atanın [onTap] değeri geçerlidir: `null` vermek o alt ağacı
/// sessiz bırakır (kendi sesini kendisi çalan ekranlar için).
class IyTapFeedback extends InheritedWidget {
  /// Geri bildirim kapsamı.
  const IyTapFeedback({required this.onTap, required super.child, super.key});

  /// Etkin bir bileşene her dokunuşta, eyleminden önce çağrılır.
  final VoidCallback? onTap;

  /// En yakın kapsamın geri bildirimi; kapsam yoksa `null`.
  static VoidCallback? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IyTapFeedback>()?.onTap;

  @override
  bool updateShouldNotify(IyTapFeedback oldWidget) => onTap != oldWidget.onTap;
}
