/// CamZemin'in gerçek kare hızı ölçümü için hedef uygulama (yalnızca elle).
///
/// Entegrasyon testi bağlaması her kareden sonra yeni kare istediğinden
/// CamZemin'in 30 fps sınırı orada görülemez. Bu hedef normal
/// `WidgetsFlutterBinding` ile çalışır; kareleri yalnızca uygulama ister.
///
/// ```bash
/// cd apps/ilim_yolu
/// flutter drive --profile --endless-trace-buffer \
///   --target=test_driver/zemin_app.dart
/// ```
///
/// Sürücü: `test_driver/zemin_app_test.dart` (çıktı `build/perf/`).
library;

import 'package:flutter_driver/driver_extension.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  enableFlutterDriverExtension();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildIyTheme(AppTheme.cam),
      home: const IyVisualSettings(child: CamZemin()),
    ),
  );
}
