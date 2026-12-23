/// Deneme derlemesi (A7, `tool/yayin_derle.sh --deneme`).
library;

/// Yapay (`trial`) içerik paketi bu derlemede kabul edilir mi.
///
/// Derleme sabitidir: yalnız `--dart-define=ILIM_DENEME=true` ile `true` olur.
/// Gradle bu tanımı yalnız `.deneme` kimlikli deneme derlemesinde kabul eder;
/// gerçek yayında koşul sabit `false`'tur ve işaret metni ikiliye girmez
/// (`tool/yayin_denetle.sh` tarar).
const bool kTrialBuild = bool.fromEnvironment('ILIM_DENEME');

/// Deneme ikilisini tanıtan metin.
const String kTrialBuildMarker = 'ILIM_DENEME_YAPISI';
