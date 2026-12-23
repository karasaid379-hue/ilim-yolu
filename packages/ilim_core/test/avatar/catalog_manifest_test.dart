import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

/// `catalog_v1.g.dart`, `design/assets/avatar-parts/parcalar.json` ile
/// birebir tutarlı olmalı (B6-V1: katalog bu dosyadan üretilir).
void main() {
  final json =
      jsonDecode(
            File('../../design/assets/avatar-parts/parcalar.json')
                .readAsStringSync(),
          )!
          as Map<String, Object?>;
  final catalog = AvatarCatalog.forVersion(1)!;

  test('katalog sürümü bildirimdekiyle aynı', () {
    expect(json['catalogVersion'], catalog.version);
  });

  test('yuvalar AvatarSlot ile aynı (ad, önek, deviceOnly) ve aynı sırada', () {
    final slots = (json['slots']! as List<Object?>)
        .cast<Map<String, Object?>>();
    expect(slots.map((s) => s['name']).toList(), [
      for (final s in AvatarSlot.values) s.name,
    ]);
    for (final s in slots) {
      final slot = AvatarSlot.values.byName(s['name']! as String);
      expect(slot.idPrefix, s['prefix'], reason: slot.name);
      expect(slot.deviceOnly, s['deviceOnly'], reason: slot.name);
    }
  });

  test('parçalar bildirimle birebir aynı (kimlik, yuva, grup, kurallar)', () {
    final parts = (json['parts']! as List<Object?>)
        .cast<Map<String, Object?>>();
    expect(catalog.parts.length, parts.length);
    for (var i = 0; i < parts.length; i++) {
      final j = parts[i];
      final part = catalog.parts[i];
      expect(part.id, j['id'], reason: 'sıra $i');
      expect(part.slot.name, j['slot'], reason: part.id);
      expect(part.layerGroup, j['layerGroup'], reason: part.id);
      expect(part.deviceOnly, part.slot.deviceOnly, reason: part.id);
      expect(part.retired, (j['retired'] as bool?) ?? false, reason: part.id);
      expect(part.replacementId, j['replacementId'], reason: part.id);
      expect(
        part.figures,
        ((j['figures'] as List<Object?>?) ?? const []).cast<String>(),
        reason: part.id,
      );
      expect(
        part.compatibleWith,
        ((j['compatibleWith'] as List<Object?>?) ?? const []).cast<String>(),
        reason: part.id,
      );
      expect(
        part.incompatibleWith,
        ((j['incompatibleWith'] as List<Object?>?) ?? const []).cast<String>(),
        reason: part.id,
      );
    }
  });

  test('kişi türüne özgü varsayılanlar bildirimle aynı', () {
    final byFigure = json['defaultsByFigure']! as Map<String, Object?>;
    expect(catalog.defaultsByFigure.keys.toSet(), byFigure.keys.toSet());
    for (final e in byFigure.entries) {
      final expected = (e.value! as Map<String, Object?>)
          .cast<String, String>();
      expect(
        {
          for (final d in catalog.defaultsByFigure[e.key]!.entries)
            d.key.name: d.value,
        },
        expected,
        reason: e.key,
      );
    }
  });

  test('varsayılanlar bildirimle aynı', () {
    final defaults = (json['defaults']! as Map<String, Object?>)
        .cast<String, String>();
    expect(defaults.length, AvatarSlot.values.length);
    for (final slot in AvatarSlot.values) {
      expect(catalog.defaultFor(slot), defaults[slot.name], reason: slot.name);
    }
  });
}
