/// `integration_test/offline_smoke_test.dart` için `flutter drive` sürücüsü.
///
/// tool/emulator_akisi.sh önceden derlenmiş test APK'sını
/// `--use-application-binary` ile bununla koşar; emülatör açıkken derleme
/// yapılmaz.
library;

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver();
