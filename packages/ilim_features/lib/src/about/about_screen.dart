/// "Hakkında": uygulama sürümü, soru paketinin kaynak künyesi, gizlilik
/// özeti ve lisanslar.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/ilim_page.dart';
import '../common/link_row.dart';
import '../common/settings_widgets.dart';
import '../data/data_providers.dart';
import '../recovery/old_data.dart';
import '../routing/paths.dart';

/// Uygulamanın sürümü (`pubspec.yaml` `version`; ör. `1.0.0+1`). `bootstrap`
/// verir; verilmemişse sürüm satırı gösterilmez.
final appVersionProvider = Provider<String?>((ref) => null);

/// Lisanslar satırının anahtarı (testler).
const Key aboutLicensesKey = ValueKey('hakkinda-lisanslar');

/// `1.0.0+1` → `1.0.0 (1)`.
String displayVersion(String version) {
  final parts = version.split('+');
  return parts.length == 2 ? '${parts.first} (${parts.last})' : version;
}

/// Hakkında ekranı. Yalnız paketteki ve uygulamadaki veriyi gösterir; eksik
/// künye tahmin edilmez. Dış bağlantı açmaz.
class AboutScreen extends ConsumerWidget {
  /// Ekran.
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final gutter = pageGutter(context);
    final version = ref.watch(appVersionProvider);
    final pack = ref.watch(contentPackStateProvider);
    final text = iy.type.body.copyWith(color: iy.colors.text);
    final hasOldCopy = ref.watch(hasOldUserDataProvider).value ?? false;

    return IlimPage(
      veil: true,
      body: PageScroll(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.l, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.l,
          children: [
            IlimPageHeader(
              title: l10n.aboutTitle,
              back: const IlimBackButton(),
            ),
            SettingsSection(
              title: l10n.appTitle,
              note: version == null
                  ? null
                  : l10n.aboutVersion(displayVersion(version)),
              children: [Text(l10n.aboutDescription, style: text)],
            ),
            SettingsSection(
              title: l10n.aboutPackTitle,
              note: pack is ContentPackReady
                  ? l10n.aboutPackVersion(pack.manifest.packVersion)
                  : null,
              children: switch (pack) {
                ContentPackReady(:final manifest) =>
                  manifest.sources.isEmpty
                      ? [Text(l10n.aboutNoSources, style: text)]
                      : [
                          for (final source in manifest.sources)
                            _Source(source: source),
                          Text(
                            l10n.aboutSourcesDisclaimer,
                            style: iy.type.caption.copyWith(
                              color: iy.colors.textMuted,
                            ),
                          ),
                        ],
                ContentPackUnavailable() => [
                  Text(l10n.aboutPackUnavailable, style: text),
                ],
              },
            ),
            SettingsSection(
              title: l10n.aboutPrivacyTitle,
              children: [
                Text(l10n.aboutPrivacyLocal, style: text),
                Text(l10n.aboutPrivacyNoAds, style: text),
                Text(l10n.aboutPrivacyNoBackup, style: text),
              ],
            ),
            // Yalnız kurtarmadan kalan bir eski kopya varken.
            if (hasOldCopy) const OldDataCopyRow(),
            IlimLinkRow(
              key: aboutLicensesKey,
              glyph: IyGlyph.book,
              title: l10n.licensesTitle,
              note: l10n.licensesLink,
              onPressed: () => context.push(licensesPath),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bir kaynağın künyesi: yalnız dolu alanlar yazılır.
class _Source extends StatelessWidget {
  const _Source({required this.source});

  final PackSourceCredit source;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final caption = iy.type.caption.copyWith(color: iy.colors.textMuted);
    final publisher = source.publisher;
    final edition = source.edition;
    final license = source.license;
    final attribution = source.attribution;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.xxs,
        children: [
          Text(
            source.title,
            style: iy.type.body.copyWith(
              color: iy.colors.text,
              // Kart başlığından kalın olmaz.
              fontWeight: iy.palette == IyPalette.oyun
                  ? iy.type.body.fontWeight
                  : FontWeight.w700,
            ),
          ),
          if (publisher != null)
            Text(l10n.aboutSourcePublisher(publisher), style: caption),
          if (edition != null)
            Text(l10n.aboutSourceEdition(edition), style: caption),
          if (license != null)
            Text(l10n.aboutSourceLicense(license), style: caption),
          if (attribution != null) Text(attribution, style: caption),
        ],
      ),
    );
  }
}
