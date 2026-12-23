/// Akıllı Rehber metninin korumalardan ÖNCE normalleştirilmesi (kod
/// incelemesi küçük 2; ADR 0024 §2).
///
/// İstemci temizleyicisi (`PiiScrubber`) ve sunucu hattı (`ParsePipeline`)
/// aynı işlevi kullanır; sağlayıcıya giden metin normalleştirilmiş metindir.
/// Amaç, görünmez karakterler ya da farklı yazımlarla kişisel bilgi ve
/// uygunsuz sözcük denetimlerini atlatmayı önlemektir:
///
/// 1. Biçim karakterleri (`\p{Cf}`: sıfır genişlikli boşluk ve birleştirici,
///    yumuşak tire, yön işaretleri, BOM …) silinir.
/// 2. Tam genişlikli ASCII (`！`…`～`, rakamlar dahil) ve Arapça-Hint
///    rakamları ASCII'ye katlanır.
/// 3. Birleşik yazılmış Türkçe harfler (taban harf + birleşen işaret, NFD)
///    tek karaktere birleştirilir (NFC'nin Türkçe alfabe ve şapkalı ünlüler
///    için alt kümesi; paket bağımlılığı yoktur). Tabloda olmayan birleşen
///    işaretler olduğu gibi kalır.
library;

final RegExp _format = RegExp(r'\p{Cf}', unicode: true);

/// Taban harf + birleşen işaret → birleşik harf.
const Map<String, String> _compose = {
  'ç': 'ç',
  'Ç': 'Ç',
  'ş': 'ş',
  'Ş': 'Ş',
  'ğ': 'ğ',
  'Ğ': 'Ğ',
  'ö': 'ö',
  'Ö': 'Ö',
  'ü': 'ü',
  'Ü': 'Ü',
  'İ': 'İ',
  'â': 'â',
  'Â': 'Â',
  'î': 'î',
  'Î': 'Î',
  'û': 'û',
  'Û': 'Û',
};

final RegExp _composable = RegExp('[cCsSgGoOuUIaAi][̧̂̆̇̈]');

/// [text] metnini normalleştirir (bkz. kütüphane açıklaması).
String normalizeAssistantText(String text) {
  final withoutFormat = text.replaceAll(_format, '');
  final buffer = StringBuffer();
  for (final rune in withoutFormat.runes) {
    buffer.writeCharCode(_foldRune(rune));
  }
  return buffer.toString().replaceAllMapped(
    _composable,
    (m) => _compose[m.group(0)!] ?? m.group(0)!,
  );
}

int _foldRune(int rune) {
  // Tam genişlikli ASCII: U+FF01..U+FF5E → U+0021..U+007E.
  if (rune >= 0xFF01 && rune <= 0xFF5E) return rune - 0xFF01 + 0x21;
  // Tam genişlikli boşluk.
  if (rune == 0x3000) return 0x20;
  // Arapça-Hint ve Doğu Arapça-Hint rakamları.
  if (rune >= 0x0660 && rune <= 0x0669) return rune - 0x0660 + 0x30;
  if (rune >= 0x06F0 && rune <= 0x06F9) return rune - 0x06F0 + 0x30;
  return rune;
}
