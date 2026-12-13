/// Geliştirme paketi etiketi.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Geliştirme paketi yüklüyken ekranın üstünde uyarı şeridi gösterir.
class DevPackBanner extends ConsumerWidget {
  /// [child] üstüne etiket koyan bileşen.
  const DevPackBanner({required this.child, super.key});

  // Geçici sabitler: A2'de tasarım tokenlarına bağlanacak.
  /// Şerit zemini (opak).
  static const Color background = Color(0xFFC0392B);

  /// Şerit yazısı.
  static const Color foreground = Color(0xFFFFFFFF);

  /// Uygulamanın içeriği.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(contentPackStateProvider);
    if (state is! ContentPackReady || !state.manifest.dev) return child;

    return Column(
      children: [
        Material(
          color: background,
          child: SafeArea(
            bottom: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                AppLocalizations.of(context).devPackLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w600,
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
