import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

Directory _repoRoot() {
  var dir = Directory.current;
  while (!File('${dir.path}/design/tokens/ilim-yolu.tokens.json')
      .existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) fail('depo kökü bulunamadı');
    dir = parent;
  }
  return dir;
}

void main() {
  group('AppTheme.forAge', () {
    test('sınır değerleri', () {
      expect(AppTheme.forAge(0), AppTheme.oyun);
      expect(AppTheme.forAge(14), AppTheme.oyun);
      expect(AppTheme.forAge(15), AppTheme.cam);
      expect(AppTheme.forAge(29), AppTheme.cam);
      expect(AppTheme.forAge(30), AppTheme.modern);
      expect(AppTheme.forAge(99), AppTheme.modern);
    });

    test('tokens.json shared.ageTheme ile eşleşir', () {
      final json = jsonDecode(
        File('${_repoRoot().path}/design/tokens/ilim-yolu.tokens.json')
            .readAsStringSync(),
      ) as Map<String, Object?>;
      final rules =
          ((json['shared']! as Map<String, Object?>)['ageTheme']!
                  as List<Object?>)
              .cast<Map<String, Object?>>();
      for (var age = 0; age <= 99; age++) {
        final expected = rules.firstWhere(
          (r) => age <= (r['maxAge']! as num),
        )['theme'];
        expect(AppTheme.forAge(age).name, expected, reason: 'yaş $age');
      }
    });

    test('tryParse', () {
      expect(AppTheme.tryParse('cam'), AppTheme.cam);
      expect(AppTheme.tryParse('yok'), isNull);
      expect(AppTheme.tryParse(null), isNull);
      expect(
        VisualQuality.tryParse('batterySaver'),
        VisualQuality.batterySaver,
      );
      expect(VisualQuality.tryParse('x'), isNull);
    });
  });

  group('AvatarId', () {
    test('10 karakter ve 6 amblem', () {
      expect(AvatarId.characters, hasLength(10));
      expect(AvatarId.emblems, hasLength(6));
    });

    test('design/assets/avatars dosya adlarıyla birebir eşleşir', () {
      final dir = Directory('${_repoRoot().path}/design/assets/avatars');
      final files =
          dir
              .listSync()
              .whereType<File>()
              .map((f) => f.uri.pathSegments.last)
              .where((n) => n.endsWith('.svg'))
              .toList()
            ..sort();
      final ids = AvatarId.values.map((a) => a.fileName).toList()..sort();
      expect(ids, files);
    });

    test('tryParse ve fileName', () {
      expect(AvatarId.tryParse('erkek-cocuk'), AvatarId.erkekCocuk);
      expect(AvatarId.erkekCocuk.fileName, 'erkek-cocuk.svg');
      expect(AvatarId.tryParse('yok'), isNull);
      expect(AvatarId.tryParse(null), isNull);
    });

    test('AvatarSource kapalı hiyerarşi', () {
      const AvatarSource a = BuiltInAvatar(AvatarId.dede);
      final b = ImageAvatar(Uint8List.fromList([1, 2]));
      String describe(AvatarSource s) => switch (s) {
        BuiltInAvatar(:final id) => id.slug,
        ImageAvatar(:final bytes) => '${bytes.length}',
        ComposedAvatar(:final spec) => spec.kind.name,
      };
      expect(describe(a), 'dede');
      expect(describe(b), '2');
      expect(a, const BuiltInAvatar(AvatarId.dede));
    });

    test('ImageAvatar: aynı baytlar eşit, hashCode tutarlı', () {
      final a = ImageAvatar(Uint8List.fromList([1, 2, 3]));
      final same = ImageAvatar(Uint8List.fromList([1, 2, 3]));
      final other = ImageAvatar(Uint8List.fromList([1, 2, 4]));
      final shorter = ImageAvatar(Uint8List.fromList([1, 2]));
      expect(a, same);
      expect(a.hashCode, same.hashCode);
      expect(a, isNot(other));
      expect(a, isNot(shorter));
      expect(a, isNot(const BuiltInAvatar(AvatarId.dede)));
      expect({a, same, other}.length, 2);
    });
  });
}
