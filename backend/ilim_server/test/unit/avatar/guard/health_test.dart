import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:test/test.dart';

import '../../../support/avatar_fixture.dart';

/// Sağlık bilgisi.
void main() {
  late AvatarTextGuard guard;
  setUpAll(() async => guard = await buildAvatarTextGuard());

  group('sözlük, ekler ve ikili kalıplar', () {
    for (final text in [
      'diyabet hastasıyım ve yürürüm',
      'şeker hastasıyım ve yürürüm',
      'kalp hastasıyım ve yürürüm',
      'astımım var ama yürürüm',
      'depresyondayım, resim yaparım',
      'dep\u200bresyon yaşıyorum, resim yaparım',
      'ameliyat oldum, resim yaparım',
      'alerjim var, bahçe severim',
      'sağlık sorunum var',
      'engelli bir gencim, resim yaparım',
      'tekerlekli sandalye kullanırım',
      'KANSER tedavisi görüyorum',
      'DEHB var bende, resim yaparım',
      'hastayım ama resim yaparım',
      'tansiyonum yüksek, bahçe severim',
    ]) {
      test(text, () {
        final verdict = guard.check(text);
        expect(verdict.status, AvatarApiStatus.rejectedPii);
        expect(verdict.cleanText, isEmpty);
        expect(verdict.piiCategories, contains(AvatarPiiCategory.health));
      });
    }
  });
}
