import 'dart:convert';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

void main() {
  VersionInfo sample({bool maintenance = false}) => VersionInfo(
    apiVersion: kApiVersion,
    minimumSupportedAppVersion: '1.0.0',
    latestAppVersion: '1.2.3',
    maintenance: maintenance,
  );

  test('API sürümü sabiti "1"', () {
    expect(kApiVersion, '1');
  });

  test('anahtar kümesi tam olarak dört alan (+ __className__)', () {
    expect(sample().toJson().keys.toSet(), {
      '__className__',
      'apiVersion',
      'minimumSupportedAppVersion',
      'latestAppVersion',
      'maintenance',
    });
  });

  test('JSON gidiş-dönüş alanları korur', () {
    final copy = VersionInfo.fromJson(
      jsonDecode(jsonEncode(sample(maintenance: true).toJson()))
          as Map<String, dynamic>,
    );
    expect(copy.apiVersion, '1');
    expect(copy.minimumSupportedAppVersion, '1.0.0');
    expect(copy.latestAppVersion, '1.2.3');
    expect(copy.maintenance, isTrue);
  });

  test('sürüm alanları AppVersion ile ayrıştırılabilir ve sıralıdır', () {
    final info = sample();
    final minimum = AppVersion.parse(info.minimumSupportedAppVersion);
    final latest = AppVersion.parse(info.latestAppVersion);
    expect(latest >= minimum, isTrue);
  });
}
