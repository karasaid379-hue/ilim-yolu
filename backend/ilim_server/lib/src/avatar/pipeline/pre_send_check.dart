/// Sağlayıcıya göndermeden hemen önce (plan §4.2 katman 3, §8.1 adım 18).
///
/// Kurulmuş kullanıcı bloğunun **içindeki** veri yeniden denetlenir; ayraç
/// kimliği (rastgele onaltılık) denetime girmez. Blok beklenen biçimde
/// değilse de gönderilmez.
library;

import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import '../guard/avatar_text_guard.dart';

/// Son denetim.
final class PreSendCheck {
  /// Bir denetim oluşturur.
  const PreSendCheck(this.guard);

  /// Metin korumaları.
  final AvatarTextGuard guard;

  /// `PromptBuilder`'ın kullanıcı bloğu biçimi.
  static final RegExp _block = RegExp(
    r'^<<<VERI-([0-9a-f]+)>>>\n([^\n]*)\n<<<SON-\1>>>$',
  );

  /// Gönderilebilirse `null`, değilse `rejectedPii`.
  AvatarApiStatus? check(String userBlock) {
    final data = _block.firstMatch(userBlock)?.group(2);
    if (data == null || !guard.check(data).passed) {
      return AvatarApiStatus.rejectedPii;
    }
    return null;
  }
}
