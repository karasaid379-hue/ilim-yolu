/// Geliştirici erişim belirteci (ADR 0023 §5, ADR 0024 §10).
///
/// Belirteç yalnız **debug** yapısında `--dart-define` ile verilir:
/// `--dart-define=ASSISTANT_DEV_ACCESS_TOKEN=...`. Depoda, ARB'de ve logda
/// yoktur. Gerçek kullanıcı kimlik doğrulaması değildir.
library;

import 'package:flutter/foundation.dart';

/// Belirtecin dart-define anahtarı.
const String kAssistantDevTokenDefine = 'ASSISTANT_DEV_ACCESS_TOKEN';

/// Debug yapısında tanımlı belirteç; aksi hâlde null.
///
/// Değer `kDebugMode` koşulunun arkasında okunur: release yapısında koşul
/// derleme anında `false` olduğu için tanım ikiliye hiç girmez (kod
/// incelemesi küçük 11).
String? assistantDevToken() => resolveAssistantDevToken(
  debug: kDebugMode,
  defined: kDebugMode
      ? const String.fromEnvironment(kAssistantDevTokenDefine)
      : '',
);

/// [debug] değilse ya da tanım boşsa null.
String? resolveAssistantDevToken({
  required bool debug,
  required String defined,
}) {
  if (!debug) return null;
  final token = defined.trim();
  return token.isEmpty ? null : token;
}
