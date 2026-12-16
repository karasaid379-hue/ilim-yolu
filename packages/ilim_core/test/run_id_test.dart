/// Tur kimliği (`run_id`) üretimi: UUID v4, enjekte edilen `Random` ile
/// deterministik, varsayılan `Random.secure()` (A4 P4, G14).
///
/// Beklenen imza (uygulayıcı bunu `package:ilim_core/ilim_core.dart` üzerinden
/// dışa açar):
///
/// ```dart
/// String generateRunId({Random? random});
/// ```
library;

import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

final _uuidV4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

/// Her `nextInt(max)` çağrısında sabit uç değeri döndüren sahte rastgelelik:
/// [ones] doğruysa `max − 1` (bütün bitler 1), değilse 0 (bütün bitler 0).
final class _ConstantRandom implements Random {
  _ConstantRandom({required this.ones});

  final bool ones;

  @override
  int nextInt(int max) => ones ? max - 1 : 0;

  @override
  bool nextBool() => ones;

  @override
  double nextDouble() => ones ? 0.999999 : 0;
}

void main() {
  group('biçim', () {
    test('36 karakter, küçük harf onaltılık, sürüm 4, varyant 10xx', () {
      final id = generateRunId();

      expect(id, hasLength(36));
      expect(id, matches(_uuidV4));
      expect(id, equals(id.toLowerCase()));
      for (final i in [8, 13, 18, 23]) {
        expect(id[i], '-', reason: 'tire $i. konumda');
      }
      expect(id[14], '4', reason: 'sürüm nibble');
      expect(
        {'8', '9', 'a', 'b'},
        contains(id[19]),
        reason: 'varyant nibble RFC 4122: 10xx',
      );
    });

    test('bütün bitler 0 ise yalnız sürüm ve varyant bitleri kurulur', () {
      expect(
        generateRunId(random: _ConstantRandom(ones: false)),
        '00000000-0000-4000-8000-000000000000',
      );
    });

    test('bütün bitler 1 ise sürüm ve varyant bitleri yine doğru', () {
      expect(
        generateRunId(random: _ConstantRandom(ones: true)),
        'ffffffff-ffff-4fff-bfff-ffffffffffff',
      );
    });

    test('500 farklı tohum: hepsi geçerli UUID v4', () {
      for (var seed = 0; seed < 500; seed++) {
        final id = generateRunId(random: Random(seed));
        expect(id, matches(_uuidV4), reason: 'tohum $seed');
      }
    });
  });

  group('deterministik rastgelelik', () {
    test('aynı tohum aynı kimliği üretir', () {
      expect(
        generateRunId(random: Random(42)),
        generateRunId(random: Random(42)),
      );
    });

    test('farklı tohum farklı kimlik üretir', () {
      expect(
        generateRunId(random: Random(1)),
        isNot(generateRunId(random: Random(2))),
      );
    });

    test('aynı Random ile art arda çağrı farklı kimlik üretir', () {
      final random = Random(7);
      final ids = [for (var i = 0; i < 100; i++) generateRunId(random: random)];

      expect(ids.toSet(), hasLength(100));
    });

    test('aynı tohumla aynı dizi yeniden üretilir', () {
      List<String> sequence() {
        final random = Random(99);
        return [for (var i = 0; i < 5; i++) generateRunId(random: random)];
      }

      expect(sequence(), sequence());
    });
  });

  group('varsayılan (Random.secure)', () {
    test('rastgele verilmezse 1000 kimlik hepsi geçerli ve benzersiz', () {
      final ids = [for (var i = 0; i < 1000; i++) generateRunId()];

      expect(ids.toSet(), hasLength(1000));
      for (final id in ids) {
        expect(id, matches(_uuidV4));
      }
    });

    test('varsayılan çağrılar tekrarlanabilir değildir', () {
      // Sabit tohumlu bir Random kullanılsaydı iki çağrı aynı olurdu.
      expect(generateRunId(), isNot(generateRunId()));
    });
  });
}
