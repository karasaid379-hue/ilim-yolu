/// Dal 2'nin `ilim_features` paketinden içe aktarabileceği tek dar giriş
/// (bkz. docs/adr/0009-feature-module-sarmalayici.md).
library;

export 'package:ilim_core/ilim_core.dart'
    show
        ContentPackManifest,
        ContentPackSource,
        FeatureModule,
        IntentContext,
        IntentParseResult,
        IntentParser,
        LeaderboardSource,
        ModuleContext,
        OutboxEntry,
        OutboxReader;

export 'src/module/ui_feature_module.dart';
