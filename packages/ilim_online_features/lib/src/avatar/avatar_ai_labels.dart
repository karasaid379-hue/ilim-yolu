/// Avatar sekmesinin enum → metin eşlemeleri (B6-E3). Metinler bu paketin
/// ARB dosyasındadır.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_data/ilim_online_data.dart';

import '../../l10n/gen/online_localizations.dart';

/// Kişi türü adı. Katalogda yeni bir tür çıkarsa kimliği değil, "Kadın" gibi
/// bilinen bir ada eşlenmesi gerekir; test katalogdaki her türü denetler.
String figureLabel(OnlineLocalizations l10n, String figureId) =>
    switch (figureId) {
      'figure.kiz' => l10n.avatarAiFigureGirl,
      'figure.erkek_cocuk' => l10n.avatarAiFigureBoy,
      'figure.kadin' => l10n.avatarAiFigureWoman,
      'figure.erkek' => l10n.avatarAiFigureMan,
      _ => figureId,
    };

/// Uğraş adı.
String hobbyLabel(OnlineLocalizations l10n, AvatarHobby hobby) =>
    switch (hobby) {
      AvatarHobby.books => l10n.avatarAiHobbyBooks,
      AvatarHobby.garden => l10n.avatarAiHobbyGarden,
      AvatarHobby.sports => l10n.avatarAiHobbySports,
      AvatarHobby.music => l10n.avatarAiHobbyMusic,
      AvatarHobby.technology => l10n.avatarAiHobbyTechnology,
      AvatarHobby.art => l10n.avatarAiHobbyArt,
      AvatarHobby.cooking => l10n.avatarAiHobbyCooking,
      AvatarHobby.craft => l10n.avatarAiHobbyCraft,
      AvatarHobby.nature => l10n.avatarAiHobbyNature,
      AvatarHobby.animals => l10n.avatarAiHobbyAnimals,
    };

/// Renk adı.
String colorLabel(OnlineLocalizations l10n, AvatarColor color) =>
    switch (color) {
      AvatarColor.turquoise => l10n.avatarAiColorTurquoise,
      AvatarColor.navy => l10n.avatarAiColorNavy,
      AvatarColor.green => l10n.avatarAiColorGreen,
      AvatarColor.burgundy => l10n.avatarAiColorBurgundy,
      AvatarColor.purple => l10n.avatarAiColorPurple,
      AvatarColor.orange => l10n.avatarAiColorOrange,
      AvatarColor.yellow => l10n.avatarAiColorYellow,
      AvatarColor.gray => l10n.avatarAiColorGray,
    };

/// Tarz adı.
String styleLabel(OnlineLocalizations l10n, AvatarStyle style) =>
    switch (style) {
      AvatarStyle.casual => l10n.avatarAiStyleCasual,
      AvatarStyle.formal => l10n.avatarAiStyleFormal,
      AvatarStyle.sporty => l10n.avatarAiStyleSporty,
      AvatarStyle.cozy => l10n.avatarAiStyleCozy,
      AvatarStyle.workwear => l10n.avatarAiStyleWorkwear,
    };

/// Öneri kaynağı.
String sourceLabel(OnlineLocalizations l10n, AvatarSuggestionSource source) =>
    switch (source) {
      AvatarSuggestionSource.ai => l10n.avatarAiSourceAi,
      AvatarSuggestionSource.ruleBased => l10n.avatarAiSourceRules,
      AvatarSuggestionSource.localDefault => l10n.avatarAiSourceDefault,
    };

/// Kişisel bilgi sınıfının adı.
String piiLabel(OnlineLocalizations l10n, AvatarPiiCategory category) =>
    switch (category) {
      AvatarPiiCategory.phone => l10n.avatarAiPiiPhone,
      AvatarPiiCategory.email => l10n.avatarAiPiiEmail,
      AvatarPiiCategory.url => l10n.avatarAiPiiUrl,
      AvatarPiiCategory.handle => l10n.avatarAiPiiHandle,
      AvatarPiiCategory.birthDate => l10n.avatarAiPiiBirthDate,
      AvatarPiiCategory.age => l10n.avatarAiPiiAge,
      AvatarPiiCategory.address => l10n.avatarAiPiiAddress,
      AvatarPiiCategory.location => l10n.avatarAiPiiLocation,
      AvatarPiiCategory.personName => l10n.avatarAiPiiPersonName,
      AvatarPiiCategory.relationName => l10n.avatarAiPiiRelationName,
      AvatarPiiCategory.institutionName => l10n.avatarAiPiiInstitutionName,
      AvatarPiiCategory.health => l10n.avatarAiPiiHealth,
      AvatarPiiCategory.privateLife => l10n.avatarAiPiiPrivateLife,
    };

/// Sonuçla birlikte gösterilecek durum iletisi; yoksa `null`. Eşleşen metin
/// parçası hiçbir zaman gösterilmez.
String? outcomeMessage(OnlineLocalizations l10n, AvatarSuggestOutcome outcome) {
  final reason = outcome.result.reason;
  if (reason == null) return null;
  final why = switch (reason) {
    AvatarSuggestReason.pii => [
      l10n.avatarAiPiiWarning,
      if (outcome.piiCategories.isNotEmpty)
        l10n.avatarAiPiiCategories(
          [
            for (final category in AvatarPiiCategory.values)
              if (outcome.piiCategories.contains(category))
                piiLabel(l10n, category),
          ].join(', '),
        ),
    ].join(' '),
    AvatarSuggestReason.sensitive => l10n.avatarAiSensitiveWarning,
    AvatarSuggestReason.tooLong => l10n.avatarAiTooLong(kAvatarMaxTextChars),
    AvatarSuggestReason.figureRequired => l10n.avatarAiFigureRequired,
    AvatarSuggestReason.childSignal => l10n.avatarAiReasonChildSignal,
    AvatarSuggestReason.nothingToSend => l10n.avatarAiReasonNothingToSend,
    AvatarSuggestReason.inappropriate => l10n.avatarAiReasonInappropriate,
    AvatarSuggestReason.offTopic => l10n.avatarAiReasonOffTopic,
    AvatarSuggestReason.timeout => l10n.avatarAiReasonTimeout,
    AvatarSuggestReason.rateLimited ||
    AvatarSuggestReason.budgetExhausted => l10n.avatarAiReasonLimit,
    AvatarSuggestReason.unavailable ||
    AvatarSuggestReason.invalidOutput ||
    AvatarSuggestReason.catalogUnsupported ||
    AvatarSuggestReason.consentInvalid ||
    AvatarSuggestReason.consentRequired ||
    AvatarSuggestReason.disclosureOutdated ||
    AvatarSuggestReason.disabled => l10n.avatarAiReasonUnavailable,
  };
  return outcome.result.suggestions.isEmpty
      ? why
      : '$why ${l10n.avatarAiLocalFallback}';
}
