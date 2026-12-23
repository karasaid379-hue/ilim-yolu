import 'package:ilim_online_client/ilim_online_client.dart';
import 'package:test/test.dart';

void main() {
  test('istemci, sözleşme tiplerini yeniden dışa aktarır', () {
    // Sözleşme paketinden gelen tipler istemci girişinden erişilebilir.
    final info = VersionInfo(
      apiVersion: kApiVersion,
      minimumSupportedAppVersion: '1.0.0',
      latestAppVersion: '1.0.0',
      maintenance: false,
    );
    expect(info.apiVersion, '1');
    expect(AppVersion.tryParse(info.latestAppVersion), isNotNull);
    expect(QuizModeDto.values, isNotEmpty);
  });

  test('istemci Serverpod istemci sınıfını sunar', () {
    final client = Client('http://localhost:8080/');
    expect(client, isA<ServerpodClientShared>());
    client.close();
  });
}
