/// Dal 2'nin `ilim_features` paketinden içe aktarabileceği tek dar giriş
/// (bkz. docs/adr/0009-feature-module-sarmalayici.md).
library;

export 'package:ilim_core/ilim_core.dart'
    show
        ContentPackManifest,
        ContentPackSource,
        FeatureModule,
        IntentAccepted,
        IntentContext,
        IntentError,
        IntentErrorCode,
        IntentJsonKeys,
        IntentParseResult,
        IntentParser,
        IntentRejected,
        IntentSource,
        IntentValidation,
        IntentValidator,
        LeaderboardSource,
        MixedTopics,
        ModuleContext,
        nearestValidCount,
        OutboxEntry,
        OutboxReader,
        Parsed,
        QuizIntent,
        QuizIntentKind,
        RefusalReason,
        Refused,
        RoundConfig,
        RuleBasedIntentParser,
        SelectedTopics,
        SpeechCapabilities,
        SpeechPermission,
        SpeechRecognizer,
        speechLocaleTr,
        TopicSelection,
        Unclear,
        VoicePolicy;

export 'src/assistant/assistant_controller.dart' show intentParserProvider;
export 'src/assistant/speech_providers.dart' show speechRecognizerProvider;
export 'src/module/ui_feature_module.dart';
