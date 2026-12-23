import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../components/iy_pressable.dart';
import '../components/iy_result_glyph.dart';
import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';

/// "Soru soru puan" bölümünün bir satırı. Değerler hazır gelir; burada hesap
/// yoktur.
@immutable
final class IyScoreRow {
  /// Satır.
  const IyScoreRow({
    required this.number,
    required this.kind,
    required this.resultLabel,
    required this.pointsLabel,
    required this.semanticLabel,
    this.bonusLabel,
    this.timeLabel,
  });

  /// Soru sırası (1'den).
  final int number;

  /// Sonuç simgesi.
  final IyResultGlyphKind kind;

  /// "Doğru", "Yanlış", "Süre doldu".
  final String resultLabel;

  /// Net puan ("100", "−33", "0").
  final String pointsLabel;

  /// Seri bonusu ("+3"); yoksa `null`.
  final String? bonusLabel;

  /// Cevap süresi ("2,3 sn"); yoksa `null`.
  final String? timeLabel;

  /// Ekran okuyucu etiketi.
  final String semanticLabel;
}

/// Sonuç ekranında her sorunun puanı: Modern diline yakın, ince çizgili ve
/// tipografi ağırlıklı bir liste. Dört temada da tema tokenlarıyla çizilir.
/// Çok soruda katlı başlar; başlık dokunuşla açar.
class IyAnswerScoreList extends StatefulWidget {
  /// Liste.
  const IyAnswerScoreList({required this.rows, super.key});

  /// Satırlar, soru sırasıyla.
  final List<IyScoreRow> rows;

  @override
  State<IyAnswerScoreList> createState() => _IyAnswerScoreListState();
}

class _IyAnswerScoreListState extends State<IyAnswerScoreList> {
  late bool _open = widget.rows.length <= IyDetail.scoreListOpenLimit;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final numbers = const [FontFeature.tabularFigures()];
    final small = iy.type.caption.copyWith(color: c.textMuted, height: 1.2);
    final body = iy.type.body.copyWith(
      color: c.text,
      height: 1.2,
      fontFeatures: numbers,
    );

    Widget row(IyScoreRow r) {
      final bonus = r.bonusLabel;
      final time = r.timeLabel;
      return Semantics(
        container: true,
        label: r.semanticLabel,
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: iy.spacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: iy.spacing.s,
              children: [
                SizedBox(
                  width: scaler.scale(IyDetail.scoreListNumberWidth),
                  child: Text(
                    '${r.number}',
                    style: small.copyWith(fontFeatures: numbers),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: iyResultGlyph(
                    palette: iy.palette,
                    kind: r.kind,
                    color: c.text,
                    pill: false,
                  ),
                ),
                Expanded(
                  child: Text(
                    time == null ? r.resultLabel : '${r.resultLabel} · $time',
                    style: small.copyWith(color: c.text),
                  ),
                ),
                if (bonus != null)
                  Text(bonus, style: small.copyWith(fontFeatures: numbers)),
                Text(
                  r.pointsLabel,
                  style: body.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final header = IyPressable(
      onPressed: () => setState(() => _open = !_open),
      semanticLabel: l10n.resultPointsTitle,
      semanticHint: _open ? l10n.resultPointsHide : l10n.resultPointsShow,
      focusRadius: BorderRadius.circular(iy.radii.tile),
      builder: (context, state) => Row(
        spacing: iy.spacing.s,
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Text(
                l10n.resultPointsTitle,
                style: iy.type.label.copyWith(color: c.text),
              ),
            ),
          ),
          RotatedBox(
            quarterTurns: _open ? 2 : 0,
            child: IyGlyphIcon(
              IyGlyph.chevronDown,
              size: IyDetail.chipChevronSize,
              color: c.text,
            ),
          ),
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        if (_open)
          for (final r in widget.rows) ...[
            Divider(height: 1, thickness: 1, color: c.border),
            row(r),
          ],
      ],
    );
  }
}
