/// Depo kökünü bulma.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// [start] klasöründen yukarı çıkarak içerik klasörünü barındıran kökü bulur;
/// bulunamazsa null.
Directory? findRepoRoot(Directory start) {
  var directory = start.absolute;
  while (true) {
    final marker = p.join(
      directory.path,
      'content',
      'schema',
      'konu-agaci.yaml',
    );
    if (File(marker).existsSync()) return directory;
    final parent = directory.parent;
    if (parent.path == directory.path) return null;
    directory = parent;
  }
}
