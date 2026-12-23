// Zorla sonlandırılacak yazıcı süreç (`interrupted_write_test.dart`).
//
// Kullanım: dart run test/support_files/kill_writer.dart <db> <işaret> <kip>
//
// `mid`: tek bir turun işlemi açıkken (tur ve cevaplar yazılmış, giden kutusu
// yazılmamış) süreç kimliğini işaret dosyasına yazar ve bekler.
// `loop`: tur üstüne tur kaydeder; beşinci kayıttan sonra işaret dosyasını
// yazar ve sonlandırılana dek sürer.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';

import '../user_support.dart';

void _signal(String path) {
  File('$path.tmp').writeAsStringSync('$pid', flush: true);
  File('$path.tmp').renameSync(path);
}

Future<void> main(List<String> args) async {
  final [databasePath, marker, mode] = args;
  final database = UserDatabase(NativeDatabase(File(databasePath)));
  // Küçük önbellek: işlem bitmeden sayfalar ana dosyaya taşar, günlük "sıcak"
  // kalır; açılışta gerçek geri alma gerekir.
  await database.customStatement('PRAGMA cache_size = 1');
  final profileId = (await DriftProfileRepository(database).all()).first.id;
  final answers = [
    for (var i = 0; i < 200; i++) answer(i, 'kukla-${'x' * 100}-$i'),
  ];
  if (mode == 'mid') {
    final rounds = DriftRoundRepository(
      database,
      encodePayload: (round) {
        _signal(marker);
        sleep(const Duration(days: 1));
        return '';
      },
    );
    await rounds.saveFinished(
      sampleRound(profileId: profileId, runId: 'yarim', answers: answers),
    );
  } else {
    final rounds = DriftRoundRepository(database);
    for (var i = 0; ; i++) {
      await rounds.saveFinished(
        sampleRound(profileId: profileId, runId: 'dongu-$i', answers: answers),
      );
      if (i == 4) _signal(marker);
    }
  }
}
