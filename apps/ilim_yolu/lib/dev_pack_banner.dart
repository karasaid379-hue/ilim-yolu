/// Geliştirme paketi etiketi.
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Geliştirme paketi yüklüyken ekranın üstünde uyarı şeridi gösterir.
///
/// Şerit renkleri tokenlardan gelir ve temadan bağımsızdır: zemin Modern
/// paletin hata rengi (opak), yazı onun üstündeki `onAccent` rengidir. Şerit
/// koyu kırmızı olduğundan durum çubuğu simgeleri açık renkli çizilir.
class DevPackBanner extends ConsumerWidget {
  /// [child] üstüne etiket koyan bileşen.
  const DevPackBanner({required this.child, super.key});

  /// Durum çubuğu simgeleri: koyu şerit üstünde açık renkli.
  static const SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  /// Şerit zemini (opak, tokenlardan).
  static Color get background => IyColors.forPalette(IyPalette.modern).error;

  /// Şerit yazısı (tokenlardan).
  static Color get foreground => IyColors.forPalette(IyPalette.modern).onAccent;

  /// Uygulamanın içeriği.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(contentPackStateProvider);
    if (state is! ContentPackReady || !state.manifest.dev) return child;

    final iy = IyTheme.of(context);
    return Column(
      children: [
        AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: Material(
            color: background,
            child: SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: iy.spacing.s,
                  vertical: iy.spacing.xxs,
                ),
                child: Text(
                  AppLocalizations.of(context).devPackLabel,
                  textAlign: TextAlign.center,
                  style: iy.type.label.copyWith(color: foreground),
                ),
              ),
            ),
          ),
        ),
        // Üst güvenli alanı şerit kullandı.
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}
