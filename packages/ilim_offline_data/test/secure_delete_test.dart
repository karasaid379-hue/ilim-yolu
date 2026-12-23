// Silinen profilin adı user.db'de ve -wal dosyasında kalmamalı (K11).
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'user_support.dart';

/// [haystack] içinde [needle] dizisi var mı.
bool _containsBytes(List<int> haystack, List<int> needle) {
  outer:
  for (var i = 0; i + needle.length <= haystack.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) continue outer;
    }
    return true;
  }
  return false;
}

void main() {
  // Dosyada kolayca aranabilen, başka hiçbir veride geçmeyen ad.
  const name = 'Zqxwvkukla';
  final nameBytes = utf8.encode(name);

  for (final wal in [false, true]) {
    test('silinen profilin adı dosyada kalmaz (WAL: $wal)', () async {
      final directory = tempDirectory();
      final file = File('${directory.path}/user.db');
      final walFile = File('${file.path}-wal');
      final database = UserDatabase(
        NativeDatabase(
          file,
          setup: (raw) {
            if (wal) raw.execute('PRAGMA journal_mode = WAL');
          },
        ),
      );
      final profiles = DriftProfileRepository(database, clock: FakeClock());

      final victim = await profiles.create(
        name: name,
        age: 9,
        avatarId: 'kukla-avatar',
      );
      final kept = await profiles.create(
        name: 'Kalacak',
        age: 30,
        avatarId: 'kukla-avatar',
      );
      await profiles.saveSettings(victim.id, ProfileSettings(count: 20));

      // Silmeden önce ad gerçekten diskte olmalı; yoksa test bir şey
      // kanıtlamaz.
      if (wal) {
        expect(
          _containsBytes(walFile.readAsBytesSync(), nameBytes) ||
              _containsBytes(file.readAsBytesSync(), nameBytes),
          isTrue,
        );
      } else {
        expect(_containsBytes(file.readAsBytesSync(), nameBytes), isTrue);
      }

      await profiles.delete(victim.id);

      // Bağlantı açıkken (uygulama çalışırken) de ad kalmamalı.
      expect(_containsBytes(file.readAsBytesSync(), nameBytes), isFalse);
      if (walFile.existsSync()) {
        expect(_containsBytes(walFile.readAsBytesSync(), nameBytes), isFalse);
      }
      expect((await profiles.byId(kept.id))?.name, 'Kalacak');

      await database.close();
      expect(_containsBytes(file.readAsBytesSync(), nameBytes), isFalse);
      if (walFile.existsSync()) {
        expect(_containsBytes(walFile.readAsBytesSync(), nameBytes), isFalse);
      }
    });
  }

  test('bağlantıda secure_delete açık', () async {
    final database = memoryUserDatabase();
    final row = await database.customSelect('PRAGMA secure_delete').getSingle();
    expect(row.data.values.single, 1);
  });
}
