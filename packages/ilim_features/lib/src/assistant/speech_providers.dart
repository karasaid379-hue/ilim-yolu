/// Sesli komutun sağlayıcıları (ADR 0016).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';

import '../session/profile_providers.dart';

/// Konuşma tanıyıcı. Dal 1'de tanıyıcı yoktur ([NoSpeechRecognizer]) ve
/// mikrofon gizlidir; Dal 2 gömülü çevrimdışı motorla geçersiz kılar.
final speechRecognizerProvider = Provider<SpeechRecognizer>(
  (ref) => const NoSpeechRecognizer(),
);

/// Rehber'de mikrofon görünür mü: her yaşta yalnızca tanıyıcı cihaz
/// üstünde çalışıyor, `tr-TR` destekliyor ve izin reddedilmemişse
/// ([VoicePolicy]). Kural geçersiz kılınamaz; Dal 2 yalnızca tanıyıcıyı
/// değiştirir.
final micVisibleProvider = FutureProvider.autoDispose<bool>((ref) async {
  // Profil yokken Rehber açılmaz; yine de mikrofon gösterilmez.
  if (ref.watch(ageRulesProvider) == null) return false;
  final recognizer = ref.watch(speechRecognizerProvider);
  final capabilities = await recognizer.capabilities();
  final permission = await recognizer.permission();
  return const VoicePolicy().micVisible(
    capabilities: capabilities,
    permission: permission,
  );
});
