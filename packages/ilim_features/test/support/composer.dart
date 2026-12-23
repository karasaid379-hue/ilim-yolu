/// Avatar oluşturucu testlerinin ortak yardımcıları.
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

/// Açılan oluşturucunun sonucu.
final class ComposerResult {
  /// Oluşturucu kapandı mı.
  bool closed = false;

  /// Döndürülen belirtim.
  AvatarSpec? spec;
}

/// Oluşturucuyu doğrudan (profil formu olmadan) açar.
Future<ComposerResult> openComposer(
  WidgetTester tester, {
  AvatarSpec? start,
  AvatarCatalog? catalog,
}) async {
  final result = ComposerResult();
  unawaited(
    showAvatarComposer(
      tester.element(find.byType(Scaffold).first),
      start: start,
      catalog: catalog,
    ).then((spec) {
      result
        ..closed = true
        ..spec = spec;
    }),
  );
  await settle(tester);
  return result;
}

/// Anahtarlı öğeyi görünür yapıp dokunur.
Future<void> tapKey(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  if (finder.evaluate().isEmpty) {
    // Tembel listede henüz kurulmamış öğe.
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byKey(composerScrollKey),
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(find.byKey(key));
  await settle(tester);
}

/// [id] parçasının karosuna dokunur.
Future<void> tapPart(WidgetTester tester, String id) =>
    tapKey(tester, ValueKey(id));

/// Kişi seçip "Devam et" der.
Future<void> chooseFigure(WidgetTester tester, String figure) async {
  await tapKey(tester, ValueKey(figure));
  await tapKey(tester, composerContinueKey);
}

/// Canlı önizlemedeki avatar (büyük ya da yapışkan).
AvatarSpec previewSpec(WidgetTester tester) {
  final avatar = tester.widget<IyAvatar>(
    find
        .descendant(
          of: find.byKey(composerPreviewKey),
          matching: find.byType(IyAvatar),
        )
        .first,
  );
  return (avatar.source as ComposedAvatar).spec;
}

/// Karakter önizlemesi.
CharacterSpec previewCharacter(WidgetTester tester) =>
    previewSpec(tester) as CharacterSpec;
