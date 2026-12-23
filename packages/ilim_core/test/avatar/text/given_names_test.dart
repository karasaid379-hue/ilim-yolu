import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  test('yaklaşık 1.000 yaygın ad', () {
    final total = kCommonGivenNames.length + kAmbiguousGivenNames.length;
    expect(total, greaterThanOrEqualTo(800));
    expect(total, lessThanOrEqualTo(1500));
  });

  test('ad kümeleri ve izin sözlüğü çakışmaz (belirsiz adlar hariç)', () {
    expect(kCommonGivenNames.intersection(kAmbiguousGivenNames), isEmpty);
    final allowedAndCommon = kCommonGivenNames.where(
      kAvatarAllowWords.contains,
    );
    expect(allowedAndCommon, isEmpty, reason: allowedAndCommon.join(', '));
  });

  test('girdiler katlanmış ve boşluksuz', () {
    for (final name in [...kCommonGivenNames, ...kAmbiguousGivenNames]) {
      expect(name, isNotEmpty);
      expect(name, matches(RegExp(r'^[a-z0-9]+$')), reason: name);
    }
  });

  test('bilinen adlar ve belirsiz adlar yerinde', () {
    for (final name in ['ahmet', 'mehmet', 'ayse', 'fatma', 'mustafa']) {
      expect(kCommonGivenNames, contains(name));
    }
    for (final name in ['deniz', 'gul', 'papatya']) {
      expect(kAmbiguousGivenNames, contains(name));
    }
  });

  test('katalog sözcük dağarcığı hiçbir zaman kesin ad sayılmaz', () {
    // Avatar katalogundaki ve uğraş sözcüklerindeki sıradan sözcükler.
    for (final word in [
      'lale',
      'deniz',
      'dag',
      'kus',
      'kedi',
      'kelebek',
      'yaprak',
      'yildiz',
      'hilal',
      'kitap',
      'bahce',
      'gunes',
      'bulut',
    ]) {
      expect(
        kCommonGivenNames.contains(word),
        isFalse,
        reason: '$word kesin ad olamaz',
      );
    }
  });
}
