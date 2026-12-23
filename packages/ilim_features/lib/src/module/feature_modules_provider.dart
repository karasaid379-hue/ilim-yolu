import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ui_feature_module.dart';

/// Kayıtlı özellik modülleri. Çevrimdışı yapıda boştur; `bootstrap` geçersiz
/// kılarak doldurur.
final featureModulesProvider = Provider<List<UiFeatureModule>>(
  (ref) => const [],
);
