import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_features/ilim_features.dart';

import 'fake_module.dart';

void main() {
  test('featureModulesProvider varsayılan olarak boştur', () {
    final container = ProviderContainer.test();
    expect(container.read(featureModulesProvider), isEmpty);
  });

  test('featureModulesProvider geçersiz kılınabilir', () {
    final module = FakeModule();
    final container = ProviderContainer.test(
      overrides: [
        featureModulesProvider.overrideWithValue([module]),
      ],
    );
    expect(container.read(featureModulesProvider), [module]);
  });
}
