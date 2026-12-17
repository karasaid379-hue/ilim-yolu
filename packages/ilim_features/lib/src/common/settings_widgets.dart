/// Ayar ekranlarının (Görünüm, Ses) ortak yapı taşları.
library;

import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'controls.dart';
import 'labels.dart';

/// Başlık, isteğe bağlı kısa not ve denetimlerden oluşan kart. [title]
/// verilmezse başlıksız karttır (denetimlerin kendi başlığı vardır).
class SettingsSection extends StatelessWidget {
  /// Kart.
  const SettingsSection({
    required this.children,
    this.title,
    this.note,
    super.key,
  });

  /// Kart başlığı; ekran okuyucuya başlık olarak duyurulur.
  final String? title;

  /// Başlığın altındaki kısa not.
  final String? note;

  /// Kartın içeriği.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final title = this.title;
    return IySurface(
      padding: EdgeInsets.all(iy.spacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.s,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: IlimRowLabel(title: title, note: note),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// Seçili seçeneğin tek satırlık açıklaması.
class SettingsNote extends StatelessWidget {
  /// Not.
  const SettingsNote(this.text, {this.spoken, super.key});

  /// Görünen metin.
  final String text;

  /// Ekran okuyucu metni; verilmezse [spokenText] ile türetilir.
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return Semantics(
      label: spoken ?? spokenText(AppLocalizations.of(context), text),
      excludeSemantics: true,
      child: Text(
        text,
        style: iy.type.caption.copyWith(color: iy.colors.textMuted),
      ),
    );
  }
}
