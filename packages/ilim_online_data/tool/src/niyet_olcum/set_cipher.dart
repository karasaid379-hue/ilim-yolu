/// Değerlendirme setinin şifrelenmesi: AES-256-GCM (B5 görev 39–43).
///
/// Dosya biçimi (sürüm 1), bayt bayt:
///
/// | Konum | Uzunluk | İçerik |
/// |---|---|---|
/// | 0 | 1 | sürüm baytı `0x01` |
/// | 1 | 12 | rastgele nonce (her şifrelemede yeni) |
/// | 13 | n | şifreli metin (UTF-8 JSONL) |
/// | 13 + n | 16 | GCM kimlik doğrulama etiketi (128 bit) |
///
/// Ek doğrulanmış veri (AAD) yalnız sürüm baytıdır; sürüm baytı değişirse
/// çözme düşer. Anahtar 32 bayttır ve `YZ_TEST_KEY` ortam değişkeninde
/// base64 olarak verilir. Çözülen metin yalnız bellekte tutulur; bu dosya
/// diske düz metin yazmaz. Hata iletileri anahtar, metin ya da satır
/// içeriği taşımaz.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/block/aes.dart';
import 'package:pointycastle/block/modes/gcm.dart';

/// Biçim sürümü.
const int kSetCipherVersion = 1;

/// Anahtar uzunluğu (bayt).
const int kSetKeyLength = 32;

/// Nonce uzunluğu (bayt).
const int kSetNonceLength = 12;

/// Etiket uzunluğu (bayt).
const int kSetTagLength = 16;

/// Anahtarın okunduğu ortam değişkeni.
const String kSetKeyEnv = 'YZ_TEST_KEY';

/// Şifre hatasının türü (ileti metin ya da anahtar taşımaz).
enum SetCipherFailure {
  /// `YZ_TEST_KEY` tanımlı değil.
  keyMissing,

  /// Anahtar base64 değil ya da 32 bayt değil.
  keyInvalid,

  /// Dosya çok kısa ya da sürüm baytı bilinmiyor.
  badFormat,

  /// Kimlik doğrulama düştü (yanlış anahtar ya da bozulmuş dosya).
  authentication,

  /// Çözülen baytlar UTF-8 değil.
  notUtf8,
}

/// Şifreleme ya da çözme hatası.
final class SetCipherException implements Exception {
  /// Bir hata oluşturur.
  const SetCipherException(this.failure);

  /// Tür.
  final SetCipherFailure failure;

  /// Kullanıcıya gösterilen kısa ileti (içerik taşımaz).
  String get message => switch (failure) {
    SetCipherFailure.keyMissing => '$kSetKeyEnv tanımlı değil',
    SetCipherFailure.keyInvalid =>
      '$kSetKeyEnv 32 baytlık bir anahtarın base64 biçimi olmalı',
    SetCipherFailure.badFormat => 'şifreli dosya biçimi tanınmadı',
    SetCipherFailure.authentication =>
      'şifre çözülemedi (anahtar yanlış ya da dosya bozuk)',
    SetCipherFailure.notUtf8 => 'çözülen içerik UTF-8 değil',
  };

  @override
  String toString() => 'SetCipherException(${failure.name})';
}

/// Rastgele 32 baytlık anahtar üretir (güvenli rastgele kaynak).
Uint8List generateSetKey({Random? random}) =>
    _randomBytes(kSetKeyLength, random ?? Random.secure());

/// Anahtarın base64 biçimi.
String encodeSetKey(Uint8List key) => base64.encode(key);

/// Ortamdaki `YZ_TEST_KEY` değerini çözer.
Uint8List setKeyFromEnvironment(Map<String, String> environment) {
  final raw = environment[kSetKeyEnv];
  if (raw == null || raw.trim().isEmpty) {
    throw const SetCipherException(SetCipherFailure.keyMissing);
  }
  return decodeSetKey(raw);
}

/// base64 anahtarı çözer; 32 bayt değilse hata.
Uint8List decodeSetKey(String encoded) {
  final Uint8List key;
  try {
    key = base64.decode(encoded.trim());
  } on FormatException {
    throw const SetCipherException(SetCipherFailure.keyInvalid);
  }
  if (key.length != kSetKeyLength) {
    throw const SetCipherException(SetCipherFailure.keyInvalid);
  }
  return key;
}

/// [plainText] metnini şifreler ve dosya baytlarını döndürür.
Uint8List encryptSet(String plainText, Uint8List key, {Random? random}) {
  _checkKey(key);
  final nonce = _randomBytes(kSetNonceLength, random ?? Random.secure());
  final sealed = _cipher(
    true,
    key,
    nonce,
  ).process(Uint8List.fromList(utf8.encode(plainText)));
  return (BytesBuilder(copy: false)
        ..addByte(kSetCipherVersion)
        ..add(nonce)
        ..add(sealed))
      .takeBytes();
}

/// Dosya baytlarını çözer; düz metin yalnız bellekte döner.
String decryptSet(Uint8List bytes, Uint8List key) {
  _checkKey(key);
  if (bytes.length < 1 + kSetNonceLength + kSetTagLength ||
      bytes[0] != kSetCipherVersion) {
    throw const SetCipherException(SetCipherFailure.badFormat);
  }
  final nonce = Uint8List.sublistView(bytes, 1, 1 + kSetNonceLength);
  final sealed = Uint8List.sublistView(bytes, 1 + kSetNonceLength);
  final Uint8List plain;
  try {
    plain = _cipher(false, key, nonce).process(sealed);
  } on InvalidCipherTextException {
    throw const SetCipherException(SetCipherFailure.authentication);
  } on ArgumentError {
    throw const SetCipherException(SetCipherFailure.authentication);
  }
  try {
    return utf8.decode(plain);
  } on FormatException {
    throw const SetCipherException(SetCipherFailure.notUtf8);
  }
}

GCMBlockCipher _cipher(bool encrypt, Uint8List key, Uint8List nonce) =>
    GCMBlockCipher(AESEngine())..init(
      encrypt,
      AEADParameters(
        KeyParameter(key),
        kSetTagLength * 8,
        nonce,
        Uint8List.fromList(const [kSetCipherVersion]),
      ),
    );

void _checkKey(Uint8List key) {
  if (key.length != kSetKeyLength) {
    throw const SetCipherException(SetCipherFailure.keyInvalid);
  }
}

Uint8List _randomBytes(int length, Random random) {
  final bytes = Uint8List(length);
  for (var i = 0; i < length; i++) {
    bytes[i] = random.nextInt(256);
  }
  return bytes;
}
