import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// A4 P5 tokenları: okuma evresi (karar 1), "+puan" yükselmesi ve tam ekran
/// katmanların bulanıklığı. Değerler tuvalden ve kullanıcı kararlarından
/// okunur; `tokens_match_test` her JSON yaprağının Dart karşılığını ayrıca
/// doğrular.
void main() {
  final json = jsonDecode(
    File('../../design/tokens/ilim-yolu.tokens.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final motion =
      ((json['shared']! as Map<String, Object?>)['motion']!)
          as Map<String, Object?>;
  final backdrop =
      ((((json['themes']! as Map<String, Object?>)['cam']!
                  as Map<String, Object?>)['glass']!
              as Map<String, Object?>)['backdrop']!)
          as Map<String, Object?>;

  group('okuma evresi (karar 1: 3 sn – 20 sn)', () {
    test('IyMotion.readingMin 3000, readingMax 20000 ms', () {
      const m = IyMotion();
      expect(m.readingMin, const Duration(milliseconds: 3000));
      expect(m.readingMax, const Duration(milliseconds: 20000));
    });

    test('tokens.json: readingMin / readingMax var; eski sabit 2,5 sn yok', () {
      expect(motion['readingMin'], 3000);
      expect(motion['readingMax'], 20000);
      expect(
        motion.containsKey('readingPhase'),
        isFalse,
        reason: '2026-12-15 kararı sabit 2,5 sn\'nin yerini aldı',
      );
    });

    test('IyMotion, ilim_core okuma süresi politikasıyla aynı sınırlar', () {
      const policy = ReadingTimePolicy();
      const m = IyMotion();
      expect(m.readingMin.inMilliseconds, policy.minMs);
      expect(m.readingMax.inMilliseconds, policy.maxMs);
    });
  });

  group('+puan yükselmesi (tuval rise)', () {
    test('Cam ve Oyun 1100 ms, Modern 1000 ms', () {
      const m = IyMotion();
      expect(m.pointsRise, const Duration(milliseconds: 1100));
      expect(m.pointsRiseModern, const Duration(milliseconds: 1000));
      expect(motion['pointsRise'], 1100);
      expect(motion['pointsRiseModern'], 1000);
    });

    test('tuvaldeki rise süreleriyle aynı (Cam, Oyun 1.1s; Modern 1s)', () {
      int seconds(String file) {
        final css = File('../../design/canvas-kaynak/$file').readAsStringSync();
        final match = RegExp(r'\.rise\{animation:rise ([\d.]+)s')
            .firstMatch(css);
        expect(match, isNotNull, reason: '$file .rise');
        return (double.parse(match!.group(1)!) * 1000).round();
      }

      const m = IyMotion();
      expect(seconds('Cam-Soru.dc.html'), m.pointsRise.inMilliseconds);
      expect(seconds('Oyun-Soru.dc.html'), m.pointsRise.inMilliseconds);
      expect(seconds('Modern-Soru.dc.html'), m.pointsRiseModern.inMilliseconds);
    });

    test('tuvaldeki flash .9s = IyMotion.flash (tam ekran parlama)', () {
      final css = File('../../design/canvas-kaynak/Cam-Soru.dc.html')
          .readAsStringSync();
      final match = RegExp(r'\.flash\{animation:flash ([\d.]+)s')
          .firstMatch(css);
      expect(match, isNotNull);
      expect(
        (double.parse(match!.group(1)!) * 1000).round(),
        const IyMotion().flash.inMilliseconds,
      );
    });
  });

  group('tur zamanlaması IyMotion ile aynı', () {
    test(
      'geri sayım adımı ve geri bildirim süresi (ilim_core RoundTimings)',
      () {
        const timings = RoundTimings();
        const m = IyMotion();
        expect(timings.countdownStep, m.countdownStep);
        expect(timings.feedbackHold, m.feedbackHold);
        expect(timings.countdownSteps, 3);
      },
    );

    test('parlama ve yükselme geri bildirim süresinden uzun değil', () {
      const m = IyMotion();
      expect(m.flash, lessThanOrEqualTo(m.feedbackHold));
      expect(m.pointsRise, lessThanOrEqualTo(m.feedbackHold));
      expect(m.pointsRiseModern, lessThanOrEqualTo(m.feedbackHold));
    });
  });

  group('IyGlassBackdrop: tam ekran katmanlar', () {
    test('questionCard 22 sigma, doygunluk 1.6 (Cam-Soru .g)', () {
      expect(
        IyGlassBackdrop.questionCard,
        const GlassBlur(blur: 22, saturate: 1.6),
      );
    });

    test('overlay 10 sigma (Cam-Soru tur sonu örtüsü)', () {
      expect(IyGlassBackdrop.overlay, const GlassBlur(blur: 10));
    });

    test('tokens.json themes.cam.glass.backdrop ile aynı', () {
      final card = backdrop['questionCard']! as Map<String, Object?>;
      final overlay = backdrop['overlay']! as Map<String, Object?>;
      expect(card['blur'], IyGlassBackdrop.questionCard.blur);
      expect(card['saturate'], IyGlassBackdrop.questionCard.saturate);
      expect(overlay['blur'], IyGlassBackdrop.overlay.blur);
      expect(overlay['saturate'], IyGlassBackdrop.overlay.saturate);
    });

    test('tuval değerleriyle eşleşir: .g kartı ve tur sonu örtüsü', () {
      final html = File('../../design/canvas-kaynak/Cam-Soru.dc.html')
          .readAsStringSync();
      // `.g{... backdrop-filter:blur(22px) saturate(160%) ...}`
      final card = RegExp(
        r'\.g\{[^}]*?(?<!-webkit-)backdrop-filter:blur\((\d+)px\) saturate\((\d+)%\)',
      ).firstMatch(html);
      expect(card, isNotNull, reason: '.g backdrop-filter');
      expect(double.parse(card!.group(1)!), IyGlassBackdrop.questionCard.blur);
      expect(
        int.parse(card.group(2)!) / 100,
        IyGlassBackdrop.questionCard.saturate,
      );

      // Tur sonu örtüsü: z-index:3, rgba(3,18,32,.5), blur(10px).
      final end = RegExp(
        r'background: rgba\(3,18,32,\.5\); -webkit-backdrop-filter: blur\((\d+)px\); backdrop-filter: blur\((\d+)px\)',
      ).firstMatch(html);
      expect(end, isNotNull, reason: 'tur sonu örtüsü');
      expect(double.parse(end!.group(2)!), IyGlassBackdrop.overlay.blur);
    });

    test('mevcut sabitler değişmedi', () {
      expect(IyGlassBackdrop.sheet, const GlassBlur(blur: 26, saturate: 1.6));
      expect(IyGlassBackdrop.answer, const GlassBlur(blur: 18, saturate: 1.6));
      expect(IyGlassBackdrop.feedback, const GlassBlur(blur: 16));
      expect(IyGlassBackdrop.streak, const GlassBlur(blur: 12));
      expect(IyGlassBackdrop.control, const GlassBlur(blur: 14));
      expect(IyGlassBackdrop.switchTrack, const GlassBlur(blur: 12));
      expect(IyGlassBackdrop.orb, const GlassBlur(blur: 14, saturate: 1.8));
    });
  });
}
