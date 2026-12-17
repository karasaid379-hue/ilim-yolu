import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/ilim_audio.dart';

/// docs/07-ses-tasarimi.md "Olay tablosu"ndaki bir satır.
class _DocRow {
  _DocRow(this.label, this.maxMs, this.db, this.haptic);

  final String label;
  final int maxMs;
  final int db;
  final String haptic;
}

/// Tablodaki satırları okur. "Süre" sütunu "≤ 600 ms" ya da "≤ 1,5 sn"
/// biçimindedir; "Göreli düzey" sütunu "−6 dB" (U+2212) ya da "0 dB".
Map<String, _DocRow> _readDocTable() {
  final lines = File('../../docs/07-ses-tasarimi.md').readAsLinesSync();
  final start = lines.indexWhere((l) => l.startsWith('## Olay tablosu'));
  if (start < 0) throw StateError('docs/07 olay tablosu bulunamadı');
  final rows = <String, _DocRow>{};
  for (final line in lines.skip(start + 1)) {
    if (line.startsWith('## ')) break;
    if (!line.startsWith('|')) continue;
    final cells = line.split('|').map((c) => c.trim()).toList();
    // ['', olay, karakter, süre, düzey, titreşim, '']
    if (cells.length < 7) continue;
    final duration = RegExp(r'^≤\s*([\d,]+)\s*(ms|sn)$').firstMatch(cells[3]);
    final level = RegExp(r'^([−-]?)(\d+)\s*dB$').firstMatch(cells[4]);
    if (duration == null || level == null) continue; // başlık, ayraç, arka plan
    final amount = double.parse(duration.group(1)!.replaceAll(',', '.'));
    final ms = duration.group(2) == 'sn'
        ? (amount * 1000).round()
        : amount.round();
    final db = int.parse(level.group(2)!) * (level.group(1)!.isEmpty ? 1 : -1);
    rows[cells[1]] = _DocRow(cells[1], ms, db, cells[5]);
  }
  return rows;
}

void main() {
  group('SoundEvent adları (docs/07 olay tablosu)', () {
    test('olay kümesi tablodaki olaylarla birebir aynı', () {
      expect(SoundEvent.values.map((e) => e.name).toSet(), {
        'start',
        'countdownTick',
        'countdownLast',
        'correct',
        'wrong',
        'timeUp',
        'streakX2',
        'streakX3',
        'streakX4',
        'streakX5',
        'streakX6',
        'bonusDropLanded',
        'barFilled',
        'barOverflowed',
        'starLit',
        'roundEnd',
        'buttonTap',
        'answerSelect',
        'badgeEarned',
      });
    });

    test('seri olayı seviyeden seçilir; x2 … x6 dışı reddedilir', () {
      expect(SoundEvent.streak(2), SoundEvent.streakX2);
      expect(SoundEvent.streak(3), SoundEvent.streakX3);
      expect(SoundEvent.streak(4), SoundEvent.streakX4);
      expect(SoundEvent.streak(5), SoundEvent.streakX5);
      expect(SoundEvent.streak(6), SoundEvent.streakX6);
      // Rozet yok (seri 0 ve 1) ya da tavanın üstü: ses olayı yoktur.
      for (final bad in [-1, 0, 1, 7, 100]) {
        expect(
          () => SoundEvent.streak(bad),
          throwsArgumentError,
          reason: '$bad',
        );
      }
    });
  });

  group('SoundEvent özellikleri docs/07 ile aynı', () {
    final table = _readDocTable();

    // Kodda olay -> tablodaki satır etiketi.
    const rowOf = <SoundEvent, String>{
      SoundEvent.start: 'Başlat',
      SoundEvent.countdownTick: 'Geri sayım 3, 2',
      SoundEvent.countdownLast: 'Geri sayım 1',
      SoundEvent.correct: 'Doğru',
      SoundEvent.wrong: 'Yanlış',
      SoundEvent.timeUp: 'Süre doldu',
      SoundEvent.streakX2: 'Seri x2 … x6',
      SoundEvent.streakX3: 'Seri x2 … x6',
      SoundEvent.streakX4: 'Seri x2 … x6',
      SoundEvent.streakX5: 'Seri x2 … x6',
      SoundEvent.streakX6: 'Seri x2 … x6',
      SoundEvent.bonusDropLanded: 'Bonus damlası bara indi',
      SoundEvent.barFilled: 'Bar doldu (tur içinde bir kez)',
      SoundEvent.barOverflowed: 'Bar taştı (tur içinde bir kez)',
      SoundEvent.starLit: 'Yıldız yandı',
      SoundEvent.roundEnd: 'Tur sonu',
      SoundEvent.buttonTap: 'Düğme dokunuşu',
      SoundEvent.answerSelect: 'Şık seçme',
      SoundEvent.badgeEarned: 'Rozet kazanma',
    };

    test(
      'her olayın tablo satırı bulundu (tablo yeniden adlandırıldıysa uyar)',
      () {
        expect(rowOf.keys.toSet(), SoundEvent.values.toSet());
        for (final label in rowOf.values.toSet()) {
          expect(table.keys, contains(label), reason: 'docs/07 satırı: $label');
        }
      },
    );

    for (final event in SoundEvent.values) {
      test('${event.name}: en uzun süre ve göreli düzey', () {
        final row = table[rowOf[event]]!;
        expect(
          event.maxDuration,
          Duration(milliseconds: row.maxMs),
          reason: 'süre (${row.label})',
        );
        expect(event.gainDb, row.db, reason: 'düzey (${row.label})');
      });

      test('${event.name}: titreşim', () {
        final row = table[rowOf[event]]!;
        final expected = switch (row.haptic) {
          'hafif' => HapticKind.light,
          'orta' => HapticKind.medium,
          '–' => HapticKind.none,
          // "hafif (yalnızca x3 ve x6)": yalnız x3 ve x6 titreşir.
          final s when s.startsWith('hafif (yalnızca x3 ve x6)') =>
            (event == SoundEvent.streakX3 || event == SoundEvent.streakX6)
                ? HapticKind.light
                : HapticKind.none,
          final other => fail('tanınmayan titreşim değeri: $other'),
        };
        expect(event.haptic, expected, reason: row.label);
      });
    }

    test(
      'cezalandırmayan yanlış: yanlış sesi doğrunun sesinden kısık ve kısa',
      () {
        expect(SoundEvent.wrong.gainDb, lessThan(SoundEvent.correct.gainDb));
        expect(
          SoundEvent.wrong.maxDuration,
          lessThanOrEqualTo(const Duration(milliseconds: 350)),
        );
        expect(SoundEvent.wrong.haptic, HapticKind.none);
        expect(SoundEvent.timeUp.haptic, HapticKind.none);
      },
    );

    test('hiçbir efekt 1,5 sn\'yi aşmaz; en uzunu tur sonu cıngılıdır', () {
      for (final e in SoundEvent.values) {
        expect(
          e.maxDuration,
          lessThanOrEqualTo(const Duration(milliseconds: 1500)),
          reason: e.name,
        );
        expect(e.maxDuration, greaterThan(Duration.zero), reason: e.name);
      }
      expect(
        SoundEvent.roundEnd.maxDuration,
        const Duration(milliseconds: 1500),
      );
    });
  });

  group('Seri perde merdiveni', () {
    const ladder = [
      SoundEvent.streakX2,
      SoundEvent.streakX3,
      SoundEvent.streakX4,
      SoundEvent.streakX5,
      SoundEvent.streakX6,
    ];

    test('her seviyede tam bir perde yukarı; x6 en parlak', () {
      for (var i = 1; i < ladder.length; i++) {
        expect(
          ladder[i].pitchSteps - ladder[i - 1].pitchSteps,
          1,
          reason: '${ladder[i - 1].name} -> ${ladder[i].name}',
        );
      }
      expect(ladder.first.pitchSteps, greaterThanOrEqualTo(0));
      final highest = ladder
          .map((e) => e.pitchSteps)
          .reduce((a, b) => a > b ? a : b);
      expect(SoundEvent.streakX6.pitchSteps, highest);
    });

    test('seri olmayan olaylarda perde kayması yok', () {
      for (final e in SoundEvent.values.where((e) => !ladder.contains(e))) {
        expect(e.pitchSteps, 0, reason: e.name);
      }
    });

    test('seri sesleri aynı düzeyde ve aynı en uzun sürede', () {
      for (final e in ladder) {
        expect(e.gainDb, -3, reason: e.name);
        expect(
          e.maxDuration,
          const Duration(milliseconds: 500),
          reason: e.name,
        );
      }
    });

    test('titreşim yalnızca x3 ve x6\'da', () {
      expect(ladder.where((e) => e.haptic != HapticKind.none).toList(), [
        SoundEvent.streakX3,
        SoundEvent.streakX6,
      ]);
    });
  });

  group('HapticKind', () {
    test('üç düzey: yok, hafif, orta', () {
      expect(HapticKind.values.map((k) => k.name), ['none', 'light', 'medium']);
    });
  });

  group('BackgroundMode', () {
    test('Kapalı, Doğa, Yumuşak ton (varsayılan kapalı ilk değerdir)', () {
      expect(BackgroundMode.values.map((m) => m.name), [
        'off',
        'nature',
        'softTone',
      ]);
    });
  });
}
