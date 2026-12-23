/// Kancalar: ebeveyn kapısı ve Akıllı Rehber alt sayfası.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../assistant/assistant_sheet.dart';
import '../parent_gate/parent_gate_dialog.dart' show ParentGatePassed;
import 'parent_gate_action.dart';

export 'parent_gate_action.dart';

/// Ebeveyn kapısı. Bu kapı kimlik doğrulaması değildir; çocukların ayarları
/// yanlışlıkla değiştirmesini zorlaştırır.
abstract interface class ParentGate {
  /// Kapıyı gösterir; geçildiyse kanıtı ([ParentGatePassed]), geçilmediyse
  /// (yanlış cevap, Vazgeç, bekleme) `null`.
  Future<ParentGatePassed?> confirm(
    BuildContext context,
    ParentGateAction action,
  );
}

/// Her işlemi reddeden güvenli varsayılan; uygulama gerçek kapıyla
/// (`DialogParentGate`) geçersiz kılar.
final class ClosedParentGate implements ParentGate {
  /// Kapı.
  const ClosedParentGate();

  @override
  Future<ParentGatePassed?> confirm(
    BuildContext context,
    ParentGateAction action,
  ) async => null;
}

/// Ebeveyn kapısı.
final parentGateProvider = Provider<ParentGate>(
  (ref) => const ClosedParentGate(),
);

/// Akıllı Rehber alt sayfasını açan işlev; `null` ise komut çubuğu
/// dokunulmaz.
typedef AssistantLauncher = void Function(BuildContext context);

/// Akıllı Rehber'i açan kanca: varsayılanı Rehber alt sayfasıdır.
final assistantLauncherProvider = Provider<AssistantLauncher?>(
  (ref) =>
      (context) => unawaited(showAssistantSheet(context)),
);
