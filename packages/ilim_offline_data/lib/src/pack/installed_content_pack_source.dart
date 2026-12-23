/// Cihazda kurulu paketi bildiren kaynak.
library;

import 'package:ilim_core/ilim_core.dart';

/// Uygulamayla gelip kurulan paketin [ContentPackSource] görünümü.
final class InstalledContentPackSource implements ContentPackSource {
  /// Kurulum durumu [state] olan kaynak.
  const InstalledContentPackSource(this._state);

  final ContentPackState _state;

  @override
  String get id => 'installed';

  @override
  Future<ContentPackManifest?> latest() async => switch (_state) {
    ContentPackReady(:final manifest) => manifest,
    ContentPackUnavailable() => null,
  };
}
