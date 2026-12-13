import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_yolu/bootstrap.dart';

/// Test sonunda kapanan bellek içi veri ortamı.
OfflineDataEnvironment memoryEnvironment({
  ContentPackState contentPackState = const ContentPackState.unavailable(
    ContentPackProblem.missing,
  ),
}) {
  final environment = OfflineDataEnvironment.inMemory(
    contentPackState: contentPackState,
  );
  addTearDown(environment.close);
  return environment;
}

/// [environment] ile çalışan [OfflineDataFactory].
OfflineDataFactory factoryFor(OfflineDataEnvironment environment) =>
    () async => environment;

/// Kukla paket bildirimi.
ContentPackManifest dummyManifest({required bool dev}) => ContentPackManifest(
  packVersion: '9.9.9',
  schemaVersion: contentSchemaVersion,
  questionCount: 0,
  sha256: '0' * 64,
  createdAt: DateTime.utc(2026),
  dev: dev,
);
