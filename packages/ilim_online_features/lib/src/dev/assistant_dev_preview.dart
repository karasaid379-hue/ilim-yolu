/// Geliştirici önizlemesi (yalnız debug yapısı): son çözümlemenin temiz
/// metni, model niyeti, istemci doğrulaması, alan başına kaynak ve karta
/// giden niyet.
///
/// Veri yalnız bellektedir (`LlmIntentParser.lastTrace`); yazılmaz,
/// loglanmaz, sunucuya gitmez. Modül bu sayfayı yalnız `kDebugMode` iken
/// rotalara ekler.
library;

import 'package:ilim_online_data/ilim_online_data.dart' show FieldSource;
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/online_localizations.dart';
import '../assistant/llm_intent_parser.dart';
import '../l10n/online_l10n_scope.dart';

/// Önizleme sayfasının yolu.
const String assistantDevPreviewPath = '/gelistirici/cevrimici-anlama';

/// Önizleme sayfası.
class AssistantDevPreviewScreen extends StatelessWidget {
  /// Sayfa. [trace] son çözümlemenin izidir; yoksa boş bilgi gösterilir.
  const AssistantDevPreviewScreen({required this.trace, super.key});

  /// Son çözümlemenin izi.
  final LlmParseTrace? trace;

  @override
  Widget build(BuildContext context) => OnlineL10nScope(
    // Sayfa kendi zeminini çizer; Material yalnız metin stili ve seçim için.
    child: Material(
      type: MaterialType.transparency,
      child: _Page(trace: trace),
    ),
  );
}

class _Page extends StatelessWidget {
  const _Page({required this.trace});

  final LlmParseTrace? trace;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = OnlineLocalizations.of(context);
    final c = iy.colors;
    final trace = this.trace;
    String orNone(String? value) =>
        value == null || value.isEmpty ? l10n.devPreviewNone : value;
    String sourceName(FieldSource source) => switch (source) {
      FieldSource.rules => l10n.devPreviewSourceRules,
      FieldSource.model => l10n.devPreviewSourceModel,
      FieldSource.unset => l10n.devPreviewSourceUnset,
    };
    final sources = trace?.sources;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.bgTop, c.bgMid, c.bgBottom],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(iy.spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: iy.spacing.l,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.devPreviewTitle,
                  style: iy.type.title.copyWith(color: c.onBackground),
                ),
              ),
              IySurface(
                padding: EdgeInsets.all(iy.spacing.l),
                child: trace == null
                    ? Text(
                        l10n.devPreviewEmpty,
                        style: iy.type.body.copyWith(color: c.text),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: iy.spacing.m,
                        children: [
                          _Entry(l10n.devPreviewOutcome, trace.outcome),
                          _Entry(
                            l10n.devPreviewCleanText,
                            orNone(trace.cleanText),
                          ),
                          _Entry(
                            l10n.devPreviewModelIntent,
                            orNone(trace.modelIntentJson),
                          ),
                          _Entry(
                            l10n.devPreviewValidation,
                            orNone(trace.validation),
                          ),
                          _Entry(
                            l10n.devPreviewSources,
                            sources == null
                                ? l10n.devPreviewNone
                                : [
                                    for (final MapEntry(:key, :value)
                                        in sources.entries)
                                      '${key.name}: ${sourceName(value)}',
                                  ].join('\n'),
                          ),
                          _Entry(
                            l10n.devPreviewResult,
                            orNone(trace.resultJson),
                          ),
                          Text(
                            trace.usedModel
                                ? l10n.devPreviewModelUsed
                                : l10n.devPreviewModelNotUsed,
                            style: iy.type.body.copyWith(
                              color: c.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
              ),
              IyButton(
                label: l10n.devPreviewBack,
                variant: IyButtonVariant.secondary,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: iy.spacing.xxs,
      children: [
        Text(
          label,
          style: iy.type.caption.copyWith(
            color: c.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        SelectableText(value, style: iy.type.body.copyWith(color: c.text)),
      ],
    );
  }
}
