import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  group('AppearancePrefs', () {
    test('varsayılanlar cihaza uyar, normal yazı, anahtarlar kapalı', () {
      const prefs = AppearancePrefs();
      expect(prefs.camAppearance, CamAppearance.system);
      expect(prefs.textScale, 1.0);
      expect(prefs.reduceMotion, isFalse);
      expect(prefs.reduceTransparency, isFalse);
      expect(prefs.highContrast, isFalse);
    });

    test('değer eşitliği ve copyWith', () {
      const base = AppearancePrefs();
      expect(base.copyWith(), base);
      expect(base.copyWith().hashCode, base.hashCode);
      final changed = base.copyWith(
        camAppearance: CamAppearance.day,
        textScale: 1.3,
        reduceMotion: true,
        reduceTransparency: true,
        highContrast: true,
      );
      expect(changed, isNot(base));
      expect(changed.highContrast, isTrue);
      expect(changed.hashCode, isNot(base.hashCode));
      expect(base.copyWith(highContrast: true), isNot(base));
      expect(changed.copyWith(highContrast: false).reduceMotion, isTrue);
      expect(changed.toString(), contains('contrast: true'));
      expect(changed.camAppearance, CamAppearance.day);
      expect(changed.textScale, 1.3);
      expect(changed.reduceMotion, isTrue);
      expect(changed.reduceTransparency, isTrue);
      expect(changed.copyWith(reduceMotion: false).reduceTransparency, isTrue);
      expect(changed.toString(), contains('day'));
    });
  });

  group('AppearanceRules', () {
    test('tercih 1.0–2.0 aralığına ve 0.1 adımına oturur', () {
      double n(double v) => AppearanceRules.normalizeTextScale(v);
      expect(n(1), 1.0);
      expect(n(1.3), 1.3);
      expect(n(1.0 + 0.1 + 0.1 + 0.1), 1.3);
      expect(n(1.34), 1.3);
      expect(n(1.36), 1.4);
      expect(n(0.5), 1.0);
      expect(n(3), 2.0);
      expect(n(double.nan), 1.0);
    });

    test('metin ölçeği: platform ile tercihin büyüğü, en çok 2.0', () {
      double scale(double platform, double preferred) =>
          AppearanceRules.textScale(platform: platform, preferred: preferred);
      expect(scale(1, 1), 1.0);
      expect(scale(1, 1.3), 1.3);
      // Tercih platformu küçültemez.
      expect(scale(1.5, 1), 1.5);
      expect(scale(1.5, 1.3), 1.5);
      expect(scale(1.5, 1.6), 1.6);
      expect(scale(1.2, 2), 2.0);
      expect(scale(3, 1), AppearanceRules.maxTextScale);
      expect(scale(1, 9), AppearanceRules.maxTextScale);
    });

    test('hareketi ve şeffaflığı azalt: platform VEYA uygulama', () {
      for (final platform in [false, true]) {
        for (final app in [false, true]) {
          expect(
            AppearanceRules.reduceMotion(platform: platform, app: app),
            platform || app,
          );
          expect(
            AppearanceRules.reduceTransparency(platform: platform, app: app),
            platform || app,
          );
        }
      }
    });

    test('yüksek kontrast: platform VEYA uygulama, şeffaflıktan bağımsız', () {
      for (final platform in [false, true]) {
        for (final app in [false, true]) {
          expect(
            AppearanceRules.highContrast(platform: platform, app: app),
            platform || app,
          );
        }
      }
      // Şeffaflığı azaltmak yüksek kontrastı açmaz ve tersi.
      const onlyTransparency = AppearancePrefs(reduceTransparency: true);
      expect(
        AppearanceRules.highContrast(
          platform: false,
          app: onlyTransparency.highContrast,
        ),
        isFalse,
      );
      const onlyContrast = AppearancePrefs(highContrast: true);
      expect(
        AppearanceRules.reduceTransparency(
          platform: false,
          app: onlyContrast.reduceTransparency,
        ),
        isFalse,
      );
    });
  });
}
