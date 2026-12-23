/// Avatar öneri istemi (B6-D5; plan §8.3).
///
/// Akıllı Rehber'in şablon ve ayraç kuralları aynen kullanılır
/// (`PromptTemplate`, `SURUMLER.json`, [PromptBuilder.dataBlock]). Modele
/// yalnız türün sunulabilir katalog kimlikleri ([AvatarCatalog.draftIdsIn])
/// gider; cihazda kalan yuvalar (kişi türü, ten, saç, saç rengi, başlık,
/// sakal, yüz) istemde hiç geçmez. İmzada temizlenmiş metin, tür ve katalog
/// vardır: kurulum kimliği, IP, yaş ya da ad buraya ulaşmaz.
library;

import 'dart:math';

import 'package:ilim_core/ilim_core.dart';

import '../../assistant/prompt/prompt_builder.dart';
import '../../assistant/prompt/prompt_template.dart';

/// Avatar istemi sürümü (yanıtta `promptVersion`).
const String kAvatarPromptVersion = 'avatar_suggest_v1';

/// Aksesuar katman gruplarının istemdeki adları.
const Map<String, String> _accessoryGroupNames = {
  'accessory.face': 'gözlük',
  'accessory.neck': 'boyun',
  'accessory.head': 'kulak',
  'accessory.hand': 'elde',
};

/// Avatar istemi kurucu.
final class AvatarPromptBuilder {
  /// Bir kurucu oluşturur; [random] testte sabitlenebilir.
  AvatarPromptBuilder(this.template, {Random? random})
    : _random = random ?? Random.secure();

  /// Şablon.
  final PromptTemplate template;
  final Random _random;

  /// İstemi kurar.
  BuiltPrompt build({
    required String cleanText,
    required AvatarKind kind,
    required AvatarCatalog catalog,
  }) => BuiltPrompt(
    systemPrompt: template.text.replaceAll(
      kCatalogPlaceholder,
      renderCatalog(kind, catalog),
    ),
    userBlock: PromptBuilder.dataBlock(_random, cleanText),
    version: template.version,
  );

  /// Türün alanları ve sunulabilir kimlikleri.
  static String renderCatalog(AvatarKind kind, AvatarCatalog catalog) {
    String ids(AvatarSlot slot) => catalog.draftIdsIn(slot).join(', ');
    final buffer = StringBuffer();
    switch (kind) {
      case AvatarKind.character:
        buffer
          ..writeln(
            '- outfitId (kıyafet, fark sayılır): ${ids(AvatarSlot.outfit)}',
          )
          ..writeln('- accessoryIds (0-2 aksesuar, fark sayılır):');
        final groups = <String, List<String>>{};
        for (final id in catalog.draftIdsIn(AvatarSlot.accessory)) {
          (groups[catalog.byId(id)!.layerGroup] ??= []).add(id);
        }
        for (final MapEntry(:key, :value) in groups.entries) {
          buffer.writeln(
            '  - ${_accessoryGroupNames[key] ?? 'diğer'}: ${value.join(', ')}',
          );
        }
        buffer
          ..writeln(
            '- backgroundId (zemin, fark sayılır): '
            '${ids(AvatarSlot.background)}',
          )
          ..writeln('- paletteId (renk): ${ids(AvatarSlot.palette)}');
      case AvatarKind.emblem:
        buffer
          ..writeln('- motifId (motif, fark sayılır): ${ids(AvatarSlot.motif)}')
          ..writeln(
            '- patternId (desen, fark sayılır): ${ids(AvatarSlot.pattern)}',
          )
          ..writeln(
            '- frameId (çerçeve, fark sayılır): ${ids(AvatarSlot.frame)}',
          )
          ..writeln('- paletteId (renk): ${ids(AvatarSlot.palette)}');
    }
    return buffer.toString().trimRight();
  }
}
