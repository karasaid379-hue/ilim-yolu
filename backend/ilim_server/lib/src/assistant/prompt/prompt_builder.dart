/// İstemin kurulması (B5 görev 9).
///
/// Kullanıcı metni rastgele ayraçlı bir veri bloğuna konur; ayraç benzeri
/// diziler ve denetim karakterleri metinden temizlenir. İmzada yalnız
/// temizlenmiş metin ve katalog vardır: profil, yaş, ad, seviye, kurulum
/// kimliği ya da IP istemi kuran koda hiç ulaşmaz.
library;

import 'dart:math';

import '../catalog/catalog_snapshot.dart';
import 'prompt_template.dart';

/// Sağlayıcıya gidecek iki parça.
final class BuiltPrompt {
  /// Bir istem oluşturur.
  const BuiltPrompt({
    required this.systemPrompt,
    required this.userBlock,
    required this.version,
  });

  /// Sistem talimatı (katalog yerleştirilmiş şablon).
  final String systemPrompt;

  /// Ayraçlı kullanıcı veri bloğu.
  final String userBlock;

  /// İstem sürümü.
  final String version;

  @override
  String toString() => 'BuiltPrompt($version)';
}

/// İstem kurucu.
final class PromptBuilder {
  /// Bir kurucu oluşturur; [random] testte sabitlenebilir.
  PromptBuilder(this.template, {Random? random})
    : _random = random ?? Random.secure();

  /// Şablon.
  final PromptTemplate template;
  final Random _random;

  /// Ayraç benzeri karakterler: açılı ayraçlar ve benzer Unicode biçimleri
  /// (kod noktalarıyla; kaynakta görünmez karakter yok).
  static final RegExp _bracketRun = RegExp(
    '[<>${String.fromCharCodes(_bracketCodes)}]+',
  );

  static const List<int> _bracketCodes = [
    0x00AB, 0x00BB, 0x2039, 0x203A, 0x2329, 0x232A, 0x27E8, 0x27E9, //
    0x3008, 0x3009, 0x300A, 0x300B, 0xFE64, 0xFE65, 0xFF1C, 0xFF1E,
  ];

  /// Denetim karakterleri (Cc) ve satır/paragraf ayırıcıları (Zl, Zp):
  /// metin tek satıra indirilir.
  static final RegExp _control = RegExp(
    r'[\p{Cc}\p{Zl}\p{Zp}]+',
    unicode: true,
  );

  /// Görünmez biçim karakterleri (Cf: sıfır genişlikli, yön işaretleri, BOM).
  static final RegExp _invisible = RegExp(r'\p{Cf}', unicode: true);

  /// Ayraç adları (büyük/küçük harf duyarsız) metinden çıkarılır.
  static final RegExp _markerWords = RegExp(
    r'(VERI|VERİ|SON)-',
    caseSensitive: false,
  );

  /// Kullanıcı metnini veri bloğuna uygun hâle getirir.
  static String sanitize(String text) => text
      .replaceAll(_invisible, '')
      .replaceAll(_control, ' ')
      .replaceAll(_bracketRun, ' ')
      .replaceAll(_markerWords, ' ')
      .replaceAll(RegExp(r' {2,}'), ' ')
      .trim();

  /// Rastgele ayraçlı kullanıcı veri bloğu; metin [sanitize] edilir. Avatar
  /// istemi de (B6) bunu kullanır.
  static String dataBlock(Random random, String cleanText) {
    final id = List.generate(
      8,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return '<<<VERI-$id>>>\n${sanitize(cleanText)}\n<<<SON-$id>>>';
  }

  /// İstemi kurar.
  BuiltPrompt build({
    required String cleanText,
    required CatalogSnapshot catalog,
  }) {
    final system = template.text.replaceAll(
      kCatalogPlaceholder,
      renderCatalog(catalog),
    );
    final user = dataBlock(_random, cleanText);
    return BuiltPrompt(
      systemPrompt: system,
      userBlock: user,
      version: template.version,
    );
  }

  /// Katalog satırları: grup ve alt konular, kimlik ve Türkçe ad.
  static String renderCatalog(CatalogSnapshot catalog) {
    final buffer = StringBuffer();
    for (final group in catalog.groups) {
      buffer.writeln('- ${group.id}: ${group.name} (grup)');
      for (final topic in catalog.topics.where((t) => t.groupId == group.id)) {
        buffer.writeln('  - ${topic.id}: ${topic.name}');
      }
    }
    return buffer.toString().trimRight();
  }
}
