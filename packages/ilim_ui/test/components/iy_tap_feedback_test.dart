import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../helpers/scene.dart';

void main() {
  testWidgets('dokunuş önce geri bildirimi, sonra eylemi çağırır', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpIy(
      tester,
      IyTapFeedback(
        onTap: () => calls.add('tık'),
        child: IyButton(label: 'Aç', onPressed: () => calls.add('eylem')),
      ),
      palette: IyPalette.camNight,
    );
    await tester.tap(find.byType(IyButton));
    expect(calls, ['tık', 'eylem']);
  });

  testWidgets('devre dışı düğme geri bildirim vermez', (tester) async {
    var ticks = 0;
    await pumpIy(
      tester,
      IyTapFeedback(
        onTap: () => ticks++,
        child: const IyButton(label: 'Kapalı', onPressed: null),
      ),
      palette: IyPalette.camNight,
    );
    await tester.tap(find.byType(IyButton));
    expect(ticks, 0);
  });

  testWidgets('en yakın kapsam geçerli: null alt ağacı sessiz bırakır', (
    tester,
  ) async {
    var ticks = 0;
    var taps = 0;
    await pumpIy(
      tester,
      IyTapFeedback(
        onTap: () => ticks++,
        child: IyTapFeedback(
          onTap: null,
          child: IyButton(label: 'Sessiz', onPressed: () => taps++),
        ),
      ),
      palette: IyPalette.camNight,
    );
    await tester.tap(find.byType(IyButton));
    expect(taps, 1);
    expect(ticks, 0);
  });
}
