import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Özel hayat.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('medeni durum, yönelim, siyaset, sabıka', () {
    for (final text in [
      'evliyim ve kitap okurum',
      'bekarım ve kitap okurum',
      'BEKÂRIM ve kitap okurum',
      'nişanlıyım, resim yaparım',
      'boşandım, resim yaparım',
      'hamileyim, resim yaparım',
      'çocuklarım var, resim yaparım',
      'eşcinselim, resim yaparım',
      'sabıkalıyım, resim yaparım',
      'sendika temsilcisiyim',
      'ak parti üyesiyim',
      'CHP üyesiyim',
      'siyasi görüşüm belli',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.privateLife));
      });
    }
  });
}
