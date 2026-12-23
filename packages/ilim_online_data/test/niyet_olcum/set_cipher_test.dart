import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/block/aes.dart';
import 'package:pointycastle/block/modes/gcm.dart';
import 'package:test/test.dart';

import '../../tool/src/niyet_olcum/set_cipher.dart';

String _toHex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// Şifreli set biçimi (README'de belgeli): sürüm baytı + 12 bayt nonce +
/// şifreli metin + 16 bayt GCM etiketi; AAD sürüm baytıdır.
void main() {
  final key = Uint8List.fromList(List.generate(32, (i) => i * 7 % 256));
  const plain =
      '{"istek": "örnek satır", "beklenen": {}}\nikinci satır ğüşıöç\n';

  group('AES-256-GCM ilkeli (pointycastle) bilinen vektörler', () {
    // GCM belirtimi (McGrew & Viega), AES-256 sınama durumları 13 ve 14:
    // sıfır anahtar, sıfır 96 bit IV.
    Uint8List seal(Uint8List plainBytes) =>
        (GCMBlockCipher(AESEngine())..init(
              true,
              AEADParameters(
                KeyParameter(Uint8List(32)),
                128,
                Uint8List(12),
                Uint8List(0),
              ),
            ))
            .process(plainBytes);

    test('durum 13: boş metin, etiket', () {
      expect(_toHex(seal(Uint8List(0))), '530f8afbc74536b9a963b4f1c4cb738b');
    });

    test('durum 14: 16 sıfır bayt', () {
      expect(
        _toHex(seal(Uint8List(16))),
        'cea7403d4d606b6e074ec5d3baf39d18'
        'd0d1c8a799996bf0265b98b5d48ab919',
      );
    });
  });

  group('dosya biçimi', () {
    test('gidiş-dönüş; çözülen metin aynı', () {
      final sealed = encryptSet(plain, key);
      expect(decryptSet(sealed, key), plain);
    });

    test('düzen: sürüm 1, 12 bayt nonce, metin, 16 bayt etiket', () {
      final sealed = encryptSet(plain, key, random: Random(1));
      final plainBytes = utf8.encode(plain);
      expect(sealed[0], kSetCipherVersion);
      expect(sealed.length, 1 + 12 + plainBytes.length + 16);
      // Şifreli metin düz metni içermez.
      expect(
        utf8.decode(sealed, allowMalformed: true),
        isNot(contains('örnek')),
      );
    });

    test('elle kurulan GCM ile aynı: AAD yalnız sürüm baytı', () {
      final sealed = encryptSet(plain, key, random: Random(3));
      final nonce = sealed.sublist(1, 13);
      final expected =
          (GCMBlockCipher(AESEngine())..init(
                true,
                AEADParameters(
                  KeyParameter(key),
                  128,
                  nonce,
                  Uint8List.fromList([1]),
                ),
              ))
              .process(Uint8List.fromList(utf8.encode(plain)));
      expect(sealed.sublist(13), expected);
    });

    test('her şifrelemede yeni nonce', () {
      final a = encryptSet(plain, key);
      final b = encryptSet(plain, key);
      expect(a.sublist(1, 13), isNot(b.sublist(1, 13)));
      expect(a, isNot(b));
    });

    test('her bayt değişikliği çözmeyi düşürür (etiket, nonce, metin)', () {
      final sealed = encryptSet(plain, key);
      for (final index in [1, 12, 13, sealed.length ~/ 2, sealed.length - 1]) {
        final copy = Uint8List.fromList(sealed);
        copy[index] ^= 0x01;
        expect(
          () => decryptSet(copy, key),
          throwsA(
            isA<SetCipherException>().having(
              (e) => e.failure,
              'failure',
              SetCipherFailure.authentication,
            ),
          ),
          reason: 'bayt $index',
        );
      }
    });

    test('yanlış anahtar: kimlik doğrulama hatası, ileti içerik taşımaz', () {
      final sealed = encryptSet(plain, key);
      final wrong = Uint8List.fromList(key)..[0] ^= 0xff;
      try {
        decryptSet(sealed, wrong);
        fail('çözmemeliydi');
      } on SetCipherException catch (e) {
        expect(e.failure, SetCipherFailure.authentication);
        expect(e.message, isNot(contains('örnek')));
        expect(e.toString(), isNot(contains('örnek')));
      }
    });

    test('bilinmeyen sürüm ya da kısa dosya: biçim hatası', () {
      final sealed = encryptSet(plain, key)..[0] = 2;
      expect(
        () => decryptSet(sealed, key),
        throwsA(
          isA<SetCipherException>().having(
            (e) => e.failure,
            'failure',
            SetCipherFailure.badFormat,
          ),
        ),
      );
      expect(
        () => decryptSet(Uint8List(20), key),
        throwsA(isA<SetCipherException>()),
      );
    });

    test('boş metin de şifrelenir', () {
      final sealed = encryptSet('', key);
      expect(sealed.length, 1 + 12 + 16);
      expect(decryptSet(sealed, key), '');
    });
  });

  group('anahtar', () {
    test('üretilen anahtar 32 bayt, base64 gidiş-dönüş', () {
      final generated = generateSetKey();
      expect(generated, hasLength(32));
      expect(decodeSetKey(encodeSetKey(generated)), generated);
      expect(generateSetKey(), isNot(generated));
    });

    test('ortamda yoksa keyMissing; bozuksa keyInvalid', () {
      SetCipherFailure failureOf(Map<String, String> env) {
        try {
          setKeyFromEnvironment(env);
        } on SetCipherException catch (e) {
          return e.failure;
        }
        throw StateError('hata bekleniyordu');
      }

      expect(failureOf(const {}), SetCipherFailure.keyMissing);
      expect(failureOf(const {kSetKeyEnv: '  '}), SetCipherFailure.keyMissing);
      expect(failureOf(const {kSetKeyEnv: '%%%'}), SetCipherFailure.keyInvalid);
      expect(
        failureOf({kSetKeyEnv: base64.encode(List.filled(16, 1))}),
        SetCipherFailure.keyInvalid,
      );
      expect(setKeyFromEnvironment({kSetKeyEnv: base64.encode(key)}), key);
    });

    test('32 bayt olmayan anahtarla şifreleme reddedilir', () {
      expect(
        () => encryptSet(plain, Uint8List(16)),
        throwsA(isA<SetCipherException>()),
      );
    });
  });
}
