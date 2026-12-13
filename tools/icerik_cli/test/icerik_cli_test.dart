import 'package:icerik_cli/icerik_cli.dart';
import 'package:test/test.dart';

void main() {
  test('iskelet sürümü tanımlı', () {
    expect(icerikCliVersion, isNotEmpty);
  });
}
