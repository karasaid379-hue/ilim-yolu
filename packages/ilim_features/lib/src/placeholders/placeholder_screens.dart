/// Sonraki aşamaların ekranları için yer tutucular (A5 tur sonucu ve
/// sıralama).
library;

import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_page.dart';

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final gutter = pageGutter(context);
    return IlimPage(
      body: Padding(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.l, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: iy.spacing.xxl,
          children: [
            const IlimBackButton(),
            PageText(message, style: iy.type.body),
          ],
        ),
      ),
    );
  }
}

/// `/sonuc/:runId` yer tutucusu (A5'te tur sonucu ekranı).
class ResultPlaceholderScreen extends StatelessWidget {
  /// Ekran. [runId] sonucu gösterilecek turun kimliğidir.
  const ResultPlaceholderScreen({required this.runId, super.key});

  /// Turun kimliği.
  final String runId;

  @override
  Widget build(BuildContext context) =>
      _Placeholder(message: AppLocalizations.of(context).resultPlaceholder);
}

/// `/siralama` yer tutucusu (A5).
class LeaderboardPlaceholderScreen extends StatelessWidget {
  /// Ekran.
  const LeaderboardPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    message: AppLocalizations.of(context).leaderboardPlaceholder,
  );
}
