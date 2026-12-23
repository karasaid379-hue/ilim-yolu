/// Uygulama sürümü (SemVer 2.0.0) ayrıştırma ve öncelik karşılaştırma.
///
/// Sunucu, istemcinin sürümünü `minimumSupportedAppVersion` ile bu sınıf
/// üzerinden karşılaştırır. Saf Dart; sunucu ve istemci paylaşır.
library;

/// SemVer 2.0.0 sürümü: `MAJOR.MINOR.PATCH[-önsürüm][+yapı]`.
///
/// Karşılaştırma SemVer öncelik kurallarına uyar: `+yapı` yok sayılır,
/// önsürümlü sürüm aynı çekirdekli kararlı sürümden küçüktür
/// (`1.0.0-rc.1 < 1.0.0`), sayısal önsürüm kimlikleri sayı olarak, diğerleri
/// ASCII sırasıyla karşılaştırılır, sayısal kimlik harfli kimlikten küçüktür.
/// Flutter'ın `1.2.3+4` biçimindeki yapı numarası bu yüzden öncelikte sayılmaz.
final class AppVersion implements Comparable<AppVersion> {
  const AppVersion._(
    this.major,
    this.minor,
    this.patch,
    this.preRelease,
    this.build,
  );

  /// Ana sürüm.
  final int major;

  /// Alt sürüm.
  final int minor;

  /// Yama sürümü.
  final int patch;

  /// Önsürüm kimlikleri (`rc.1` için `['rc', '1']`); kararlı sürümde boş.
  final List<String> preRelease;

  /// Yapı üstverisi kimlikleri; karşılaştırmada ve eşitlikte yok sayılır.
  final List<String> build;

  /// Kabul edilen en uzun metin (kötüye kullanıma karşı sınır).
  static const int maxLength = 128;

  // SemVer 2.0.0 resmî dilbilgisi (semver.org, önerilen düzenli ifade).
  static final RegExp _pattern = RegExp(
    r'^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)'
    r'(?:-((?:0|[1-9]\d*|\d*[a-zA-Z-][0-9a-zA-Z-]*)'
    r'(?:\.(?:0|[1-9]\d*|\d*[a-zA-Z-][0-9a-zA-Z-]*))*))?'
    r'(?:\+([0-9a-zA-Z-]+(?:\.[0-9a-zA-Z-]+)*))?$',
  );

  /// [text] geçerli bir SemVer ise ayrıştırır, değilse `null` döner.
  ///
  /// Baştaki ya da sondaki boşluk, `v` öneki, eksik parça (`1.2`), başında
  /// sıfır olan sayı (`01.2.3`) ve sayı taşması geçersizdir.
  static AppVersion? tryParse(String text) {
    if (text.isEmpty || text.length > maxLength) return null;
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    final major = int.tryParse(match.group(1)!);
    final minor = int.tryParse(match.group(2)!);
    final patch = int.tryParse(match.group(3)!);
    if (major == null || minor == null || patch == null) return null;
    return AppVersion._(
      major,
      minor,
      patch,
      List.unmodifiable(match.group(4)?.split('.') ?? const <String>[]),
      List.unmodifiable(match.group(5)?.split('.') ?? const <String>[]),
    );
  }

  /// [text]'i ayrıştırır; geçersizse [FormatException] atar.
  ///
  /// İstisna iletisi girdiyi içermez (günlüklere ve yanıtlara sızmasın).
  static AppVersion parse(String text) =>
      tryParse(text) ?? (throw const FormatException('Geçersiz sürüm metni'));

  /// [appVersion] en az [minimumSupported] kadar yeni mi?
  ///
  /// Geçersiz [appVersion] desteklenmeyen sayılır (`false`). Geçersiz
  /// [minimumSupported] bir yapılandırma hatasıdır: [FormatException] atar,
  /// sessizce "destekleniyor" denmez.
  static bool isSupported(
    String appVersion, {
    required String minimumSupported,
  }) {
    final minimum = parse(minimumSupported);
    final app = tryParse(appVersion);
    if (app == null) return false;
    return app >= minimum;
  }

  /// SemVer önceliğine göre karşılaştırır (`+yapı` yok sayılır).
  @override
  int compareTo(AppVersion other) {
    final core = _compareInts(major, other.major);
    if (core != 0) return core;
    final minorOrder = _compareInts(minor, other.minor);
    if (minorOrder != 0) return minorOrder;
    final patchOrder = _compareInts(patch, other.patch);
    if (patchOrder != 0) return patchOrder;
    return _comparePreRelease(preRelease, other.preRelease);
  }

  /// Küçüktür.
  bool operator <(AppVersion other) => compareTo(other) < 0;

  /// Küçük ya da eşit.
  bool operator <=(AppVersion other) => compareTo(other) <= 0;

  /// Büyüktür.
  bool operator >(AppVersion other) => compareTo(other) > 0;

  /// Büyük ya da eşit.
  bool operator >=(AppVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch, preRelease.join('.'));

  @override
  String toString() {
    final pre = preRelease.isEmpty ? '' : '-${preRelease.join('.')}';
    final meta = build.isEmpty ? '' : '+${build.join('.')}';
    return '$major.$minor.$patch$pre$meta';
  }

  static int _compareInts(int a, int b) => a.compareTo(b);

  static int _comparePreRelease(List<String> a, List<String> b) {
    // Önsürümü olmayan, olandan büyüktür.
    if (a.isEmpty && b.isEmpty) return 0;
    if (a.isEmpty) return 1;
    if (b.isEmpty) return -1;
    final shared = a.length < b.length ? a.length : b.length;
    for (var i = 0; i < shared; i++) {
      final order = _compareIdentifiers(a[i], b[i]);
      if (order != 0) return order;
    }
    // Ortak kimlikler eşitse alanı çok olan büyüktür.
    return a.length.compareTo(b.length);
  }

  static bool _isNumeric(String s) => RegExp(r'^\d+$').hasMatch(s);

  static int _compareIdentifiers(String a, String b) {
    final aNumeric = _isNumeric(a);
    final bNumeric = _isNumeric(b);
    if (aNumeric && bNumeric) {
      // Sayı taşmasını önlemek için uzunluk, sonra metin sırası (başında sıfır yok).
      final byLength = a.length.compareTo(b.length);
      return byLength != 0 ? byLength : a.compareTo(b);
    }
    // Sayısal kimlik harfli kimlikten küçüktür.
    if (aNumeric) return -1;
    if (bNumeric) return 1;
    return a.compareTo(b);
  }
}
