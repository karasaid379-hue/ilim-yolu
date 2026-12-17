/// Modellerin ekran metinleri (ARB'den).
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Modern teması "siz" diliyle konuşur.
bool isFormal(BuildContext context) =>
    IyTheme.of(context).palette == IyPalette.modern;

/// Zorluk adı.
String difficultyLabel(AppLocalizations l10n, Difficulty value) =>
    switch (value) {
      Difficulty.easy => l10n.difficultyEasy,
      Difficulty.medium => l10n.difficultyMedium,
      Difficulty.hard => l10n.difficultyHard,
      Difficulty.mixed => l10n.difficultyMixed,
    };

/// Süre kipi adı.
String modeLabel(AppLocalizations l10n, QuizMode value) => switch (value) {
  QuizMode.classic => l10n.modeClassic,
  QuizMode.relaxed => l10n.modeRelaxed,
  QuizMode.untimed => l10n.modeUntimed,
};

/// Yaş bandı adı.
String bandLabel(AppLocalizations l10n, AgeBand band) => switch (band) {
  AgeBand.guided => l10n.ageBandGuided,
  AgeBand.fidan => l10n.ageBandFidan,
  AgeBand.filiz => l10n.ageBandFiliz,
  AgeBand.genc => l10n.ageBandGenc,
  AgeBand.yetiskin => l10n.ageBandYetiskin,
};

/// Yaş bandının ekran okuyucu biçimi: parantez, tire ve artı yerine
/// okunur sözcükler ("Yetişkin, 15 yaş ve üstü").
String bandSpokenLabel(AppLocalizations l10n, AgeBand band) => switch (band) {
  AgeBand.guided => l10n.ageBandGuidedSpoken,
  AgeBand.fidan => l10n.ageBandFidanSpoken,
  AgeBand.filiz => l10n.ageBandFilizSpoken,
  AgeBand.genc => l10n.ageBandGencSpoken,
  AgeBand.yetiskin => l10n.ageBandYetiskinSpoken,
};

/// Görünen metnin ekran okuyucu biçimi: "·" ayıracı virgül olur, yaş
/// bandı adları ("Yetişkin (15+)") okunur biçimleriyle değişir.
String spokenText(AppLocalizations l10n, String text) {
  var result = text.replaceAll(' · ', ', ').replaceAll('·', ',');
  for (final band in AgeBand.values) {
    result = result.replaceAll(
      bandLabel(l10n, band),
      bandSpokenLabel(l10n, band),
    );
  }
  return result;
}

/// Arka plan sesi seçeneğinin adı.
String backgroundSoundLabel(AppLocalizations l10n, BackgroundSound value) =>
    switch (value) {
      BackgroundSound.off => l10n.soundBackgroundOff,
      BackgroundSound.nature => l10n.soundBackgroundNature,
      BackgroundSound.softTone => l10n.soundBackgroundSoftTone,
    };

/// Tema adı.
String themeLabel(AppLocalizations l10n, AppTheme theme) => switch (theme) {
  AppTheme.oyun => l10n.themeNameOyun,
  AppTheme.cam => l10n.themeNameCam,
  AppTheme.modern => l10n.themeNameModern,
};

/// Grup ya da alt konu kimliğinin adı; katalogda yoksa `null`.
String? topicName(TopicCatalog catalog, String id) =>
    catalog.topicById(id)?.name ?? catalog.groupById(id)?.name;

/// Konu seçiminin kısa özeti: "Karışık", tek konunun adı ya da "3 konu".
String topicsSummary(
  AppLocalizations l10n,
  TopicSelection topics,
  TopicCatalog? catalog,
) {
  switch (topics) {
    case MixedTopics():
      return l10n.topicsMixed;
    case SelectedTopics(:final ids):
      if (ids.length == 1 && catalog != null) {
        final name = topicName(catalog, ids.single);
        if (name != null) return name;
      }
      return l10n.topicsCount(ids.length);
  }
}

/// "Karışık · Orta · 10 soru".
String settingsSummary(
  AppLocalizations l10n,
  ProfileSettings settings,
  TopicCatalog? catalog,
) => l10n.homeSettingsSummary(
  topicsSummary(l10n, settings.topics, catalog),
  difficultyLabel(l10n, settings.difficulty),
  settings.count,
);

/// Biten turun kurulumu: "Karışık · Orta · 10 soru"; tekrar turu kendi adıyla,
/// süresiz tur süre kipiyle.
String roundSetupSummary(
  AppLocalizations l10n,
  FinishedRound round,
  TopicCatalog? catalog,
) {
  final topics = round.source == RoundSource.review
      ? l10n.historyReviewRound
      : topicsSummary(
          l10n,
          round.topicIds.isEmpty
              ? TopicSelection.mixed
              : SelectedTopics(round.topicIds),
          catalog,
        );
  final setup = l10n.homeSettingsSummary(
    topics,
    difficultyLabel(l10n, round.difficulty),
    round.questionCount,
  );
  return round.mode == QuizMode.untimed
      ? l10n.resultSetupWithMode(setup, modeLabel(l10n, round.mode))
      : setup;
}

/// Rozet adı; [group] yalnız Konu Ustası'nda kullanılır.
String badgeName(AppLocalizations l10n, BadgeId id, {String group = ''}) =>
    switch (id) {
      BadgeId.firstStep => l10n.badgeFirstStepName,
      BadgeId.streakMaster => l10n.badgeStreakMasterName,
      BadgeId.streakChampion => l10n.badgeStreakChampionName,
      BadgeId.sevenDays => l10n.badgeSevenDaysName,
      BadgeId.topicMaster => l10n.badgeTopicMasterName(group),
      BadgeId.patientReader => l10n.badgePatientReaderName,
    };

/// Rozetin kazanılma koşulu, hitaba göre ([formal]).
String badgeDescription(
  AppLocalizations l10n,
  BadgeId id, {
  required bool formal,
  String group = '',
}) => switch (id) {
  BadgeId.firstStep =>
    formal
        ? l10n.badgeFirstStepDescriptionFormal
        : l10n.badgeFirstStepDescription,
  BadgeId.streakMaster =>
    formal
        ? l10n.badgeStreakMasterDescriptionFormal
        : l10n.badgeStreakMasterDescription,
  BadgeId.streakChampion =>
    formal
        ? l10n.badgeStreakChampionDescriptionFormal
        : l10n.badgeStreakChampionDescription,
  BadgeId.sevenDays =>
    formal
        ? l10n.badgeSevenDaysDescriptionFormal
        : l10n.badgeSevenDaysDescription,
  BadgeId.topicMaster => l10n.badgeTopicMasterDescription(group),
  BadgeId.patientReader =>
    formal
        ? l10n.badgePatientReaderDescriptionFormal
        : l10n.badgePatientReaderDescription,
};

/// Rozetin madalya simgesi; [group] yalnız Konu Ustası'nda konu grubu
/// kimliğidir.
IyMedalIcon badgeMedal(BadgeId id, {String group = ''}) => switch (id) {
  BadgeId.firstStep => IyMedalIcon.firstStep,
  BadgeId.streakMaster => IyMedalIcon.streakMaster,
  BadgeId.streakChampion => IyMedalIcon.streakChampion,
  BadgeId.sevenDays => IyMedalIcon.sevenDays,
  BadgeId.patientReader => IyMedalIcon.patientReader,
  BadgeId.topicMaster => switch (group) {
    'iman' => IyMedalIcon.iman,
    'risale' => IyMedalIcon.risale,
    'kuran_hadis' => IyMedalIcon.kuran,
    'siyer_ahlak' => IyMedalIcon.siyer,
    _ => IyMedalIcon.ilmihal,
  },
};

/// Hadis derecesinin adı.
String hadithGradeLabel(AppLocalizations l10n, HadithGrade grade) =>
    switch (grade) {
      HadithGrade.sahih => l10n.hadithGradeSahih,
      HadithGrade.hasen => l10n.hadithGradeHasen,
      HadithGrade.zayif => l10n.hadithGradeZayif,
      HadithGrade.mevzu => l10n.hadithGradeMevzu,
    };

/// Tema tercihinin adı ("Otomatik (yaşa göre)", "Oyun"...).
String themeChoiceLabel(AppLocalizations l10n, ThemeChoice choice) =>
    switch (choice) {
      ThemeChoice.auto => l10n.themeAuto,
      ThemeChoice.oyun => l10n.themeNameOyun,
      ThemeChoice.cam => l10n.themeNameCam,
      ThemeChoice.modern => l10n.themeNameModern,
    };

/// Cam görünümü adı.
String camAppearanceLabel(AppLocalizations l10n, CamAppearance value) =>
    switch (value) {
      CamAppearance.system => l10n.camAppearanceSystem,
      CamAppearance.night => l10n.camAppearanceNight,
      CamAppearance.day => l10n.camAppearanceDay,
    };

/// Görsel kalite kademesinin adı.
String qualityLabel(AppLocalizations l10n, VisualQuality quality) =>
    switch (quality) {
      VisualQuality.high => l10n.qualityHigh,
      VisualQuality.balanced => l10n.qualityBalanced,
      VisualQuality.batterySaver => l10n.qualityBatterySaver,
    };

/// Görsel kalite tercihinin adı ("Otomatik" ya da kademe).
String qualityPreferenceLabel(
  AppLocalizations l10n,
  VisualQualityPreference preference,
) => switch (preference.fixed) {
  null => l10n.qualityAuto,
  final quality => qualityLabel(l10n, quality),
};

/// Görsel kalite tercihinin bir satırlık açıklaması
/// (`docs/06-tasarim-sistemi.md` §5). Otomatik'te o anki kademe ([now])
/// söylenir; Yüksek'in notu hitaba göre ([formal]) değişir.
String qualityNote(
  AppLocalizations l10n,
  VisualQualityPreference preference, {
  required VisualQuality now,
  bool formal = false,
}) => switch (preference) {
  VisualQualityPreference.auto => l10n.qualityAutoNote(qualityLabel(l10n, now)),
  VisualQualityPreference.high =>
    formal ? l10n.qualityHighNoteFormal : l10n.qualityHighNote,
  VisualQualityPreference.balanced => l10n.qualityBalancedNote,
  VisualQualityPreference.batterySaver => l10n.qualityBatterySaverNote,
};

/// 0–99 arası sayının yazıyla Türkçesi ("on yedi"); metinler ARB'dedir.
String spellNumber(AppLocalizations l10n, int value) {
  if (value < 0 || value > 99) {
    throw RangeError.range(value, 0, 99, 'value');
  }
  final words = [
    l10n.parentGateNumberTens('${value ~/ 10}'),
    l10n.parentGateNumberOnes('${value % 10}'),
  ].where((w) => w.isNotEmpty);
  return words.join(' ');
}
