/// Sürümlü istem şablonları (B5 görev 9; ADR 0007, `docs/08`).
///
/// Şablonlar `prompts/<sürüm>.md` dosyalarındadır; `prompts/SURUMLER.json`
/// her sürümün SHA-256 özetini tutar. Dosya içeriği sürüm artmadan
/// değişirse yükleme başarısız olur (ve `prompt_test` kırılır): yanıttaki
/// `promptVersion` her zaman tek bir içeriği gösterir. Özet, satır sonları
/// LF'ye çevrildikten sonra hesaplanır (Git satır sonu dönüşümünden bağımsız).
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Niyet istemi sürümü (yanıtta `promptVersion`). Önbellek anahtarı istem
/// sürümünü içerir; sürüm değişince eski önbellek kayıtları kullanılmaz.
/// Emekli sürümler (v1, v2) kayıtlı ve yüklenebilir kalır (geçmiş ölçümler).
const String kQuizIntentPromptVersion = 'quiz_intent_v3';

/// Şablonda katalog yer tutucusu.
const String kCatalogPlaceholder = '{{KATALOG}}';

/// İçeriğin sürüm özeti (LF'ye çevrilmiş UTF-8 metnin SHA-256'sı).
String promptDigest(String content) =>
    sha256.convert(utf8.encode(content.replaceAll('\r\n', '\n'))).toString();

/// Yüklenmiş ve özeti doğrulanmış şablon.
final class PromptTemplate {
  /// Doğrudan oluşturur (test). Özet denetlenmez.
  const PromptTemplate({required this.version, required this.text});

  /// `prompts` klasöründen [version] şablonunu yükler ve özetini
  /// `SURUMLER.json` ile karşılaştırır. Uyuşmazlık [StateError] verir.
  factory PromptTemplate.load(Directory promptsDir, String version) {
    final registry = jsonDecode(
      File('${promptsDir.path}/SURUMLER.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final entry = registry[version];
    if (entry is! Map<String, Object?>) {
      throw StateError('istem sürümü kayıtlı değil: $version');
    }
    final text = File(
      '${promptsDir.path}/$version.md',
    ).readAsStringSync().replaceAll('\r\n', '\n');
    if (promptDigest(text) != entry['sha256']) {
      throw StateError(
        'istem içeriği $version özetiyle uyuşmuyor; yeni sürüm açın',
      );
    }
    if (!text.contains(kCatalogPlaceholder)) {
      throw StateError('istemde katalog yer tutucusu yok');
    }
    return PromptTemplate(version: version, text: text);
  }

  /// Sürüm adı.
  final String version;

  /// Şablon metni (LF).
  final String text;
}
