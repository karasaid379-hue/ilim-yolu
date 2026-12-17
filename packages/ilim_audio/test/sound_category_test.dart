import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';

void main() {
  group('SoundEvent -> SoundCategory', () {
    test('bütün olaylar tam bir kategoriyle eşleşir', () {
      for (final event in SoundEvent.values) {
        final matches = SoundCategory.values.where((c) => c == event.category);
        expect(matches, hasLength(1), reason: event.name);
      }
    });

    test('eşleme tablosu docs/07 ile aynı', () {
      const expected = <SoundEvent, SoundCategory>{
        SoundEvent.correct: SoundCategory.correct,
        SoundEvent.wrong: SoundCategory.wrong,
        SoundEvent.timeUp: SoundCategory.wrong,
        SoundEvent.buttonTap: SoundCategory.tap,
        SoundEvent.answerSelect: SoundCategory.tap,
        SoundEvent.streakX2: SoundCategory.streak,
        SoundEvent.streakX3: SoundCategory.streak,
        SoundEvent.streakX4: SoundCategory.streak,
        SoundEvent.streakX5: SoundCategory.streak,
        SoundEvent.streakX6: SoundCategory.streak,
        SoundEvent.bonusDropLanded: SoundCategory.streak,
        SoundEvent.badgeEarned: SoundCategory.badge,
        SoundEvent.roundEnd: SoundCategory.roundEnd,
        SoundEvent.starLit: SoundCategory.roundEnd,
        SoundEvent.start: SoundCategory.flow,
        SoundEvent.countdownTick: SoundCategory.flow,
        SoundEvent.countdownLast: SoundCategory.flow,
        SoundEvent.barFilled: SoundCategory.flow,
        SoundEvent.barOverflowed: SoundCategory.flow,
      };
      expect(expected.keys.toSet(), SoundEvent.values.toSet());
      for (final entry in expected.entries) {
        expect(entry.key.category, entry.value, reason: entry.key.name);
      }
    });

    test('her kategorinin en az bir olayı var', () {
      final used = SoundEvent.values.map((e) => e.category).toSet();
      expect(used, SoundCategory.values.toSet());
    });

    test('docs/07 "Olay -> ayar eşlemesi" tablosu koddaki eşlemeyle aynı', () {
      final lines = File('../../docs/07-ses-tasarimi.md').readAsLinesSync();
      final start = lines.indexWhere(
        (l) => l.startsWith('## Olay → ayar eşlemesi'),
      );
      expect(start, isNonNegative, reason: 'docs/07 eşleme tablosu yok');
      final byCategory = <String, Set<String>>{};
      for (final line in lines.skip(start + 1)) {
        if (line.startsWith('## ')) break;
        if (!line.startsWith('|')) continue;
        final cells = line.split('|').map((c) => c.trim()).toList();
        // ['', kategori, ayar, olaylar, '']
        if (cells.length < 5) continue;
        final category = cells[1].replaceAll('`', '');
        if (!SoundCategory.values.any((c) => c.name == category)) continue;
        byCategory[category] = cells[3]
            .split(',')
            .map((e) => e.trim().replaceAll('`', ''))
            .where((e) => e.isNotEmpty)
            .toSet();
      }
      expect(byCategory.keys.toSet(), {
        for (final c in SoundCategory.values) c.name,
      });
      for (final category in SoundCategory.values) {
        final inCode = {
          for (final e in SoundEvent.values)
            if (e.category == category) e.name,
        };
        expect(byCategory[category.name], inCode, reason: category.name);
      }
    });

    test('yalnız doğru, yanlış ve süre doldu geri bildirim kanalındadır', () {
      expect(SoundEvent.values.where((e) => e.isFeedback).toSet(), {
        SoundEvent.correct,
        SoundEvent.wrong,
        SoundEvent.timeUp,
      });
    });
  });

  group('BackgroundSound <-> BackgroundMode', () {
    test('üç değer birebir eşlenir ve geri döner', () {
      expect(BackgroundSound.values, hasLength(BackgroundMode.values.length));
      for (final sound in BackgroundSound.values) {
        expect(sound.mode.name, sound.name);
        expect(sound.mode.sound, sound);
      }
      for (final mode in BackgroundMode.values) {
        expect(mode.sound.mode, mode);
      }
    });

    test('göreli düzeyler docs/07 ile aynı: Doğa -18, Yumuşak ton -20', () {
      expect(BackgroundMode.off.gainDb, isNull);
      expect(BackgroundMode.nature.gainDb, -18);
      expect(BackgroundMode.softTone.gainDb, -20);
    });
  });

  group('SoundAssets', () {
    test('her olayın benzersiz, küçük harf ASCII dosya adı var', () {
      final stems = <String>{};
      for (final event in SoundEvent.values) {
        final stem = SoundAssets.stems[event];
        expect(stem, isNotNull, reason: event.name);
        expect(stem, matches(RegExp(r'^[a-z0-9_]+$')), reason: event.name);
        expect(stems.add(stem!), isTrue, reason: 'yinelenen ad: $stem');
      }
      expect(SoundAssets.stems.keys.toSet(), SoundEvent.values.toSet());
    });

    test('arka plan döngüleri: yalnız Doğa ve Yumuşak ton dosyası var', () {
      const assets = SoundAssets();
      expect(assets.loopKeys(BackgroundMode.off), isEmpty);
      for (final mode in [BackgroundMode.nature, BackgroundMode.softTone]) {
        final keys = assets.loopKeys(mode);
        expect(keys, hasLength(SoundAssets.loopExtensions.length));
        for (final key in keys) {
          expect(key, startsWith('packages/ilim_audio/assets/sounds/'));
        }
      }
    });

    test('enstrümansız alternatif tablosu boş: karar bekliyor', () {
      expect(SoundAssets.instrumentFreeStems, isEmpty);
      const assets = SoundAssets();
      for (final event in SoundEvent.values) {
        expect(assets.alternativeKey(event), isNull, reason: event.name);
      }
    });

    test('asset anahtarları pubspec asset klasöründe', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('assets/sounds/'));
    });

    test('SoundAssets\'teki her dosya adı OKU-BENI.md\'de geçer', () {
      final guide = File('assets/sounds/OKU-BENI.md').readAsStringSync();
      for (final event in SoundEvent.values) {
        expect(
          guide,
          contains(SoundAssets.stems[event]!),
          reason: '${event.name} dosyası OKU-BENI.md\'de yazılı olmalı',
        );
      }
      for (final stem in SoundAssets.loopStems.values) {
        expect(guide, contains(stem), reason: stem);
      }
    });

    test('OKU-BENI.md her olay için süre ve dB değerini SoundEvent ile aynı '
        'yazar', () {
      final guide = File('assets/sounds/OKU-BENI.md').readAsLinesSync();
      for (final event in SoundEvent.values) {
        final stem = SoundAssets.stems[event]!;
        final row = guide.firstWhere(
          (l) => l.startsWith('|') && l.contains('`$stem.wav`'),
          orElse: () => fail('OKU-BENI.md tablosunda `$stem.wav` satırı yok'),
        );
        final cells = row.split('|').map((c) => c.trim()).toList();
        // ['', dosya, olay, karakter, en uzun süre, düzey, '']
        expect(cells[4], '≤ ${event.maxMs} ms', reason: '$stem süre');
        final db = event.gainDb == 0 ? '0 dB' : '−${event.gainDb.abs()} dB';
        expect(cells[5], db, reason: '$stem düzey');
      }
    });
  });
}
