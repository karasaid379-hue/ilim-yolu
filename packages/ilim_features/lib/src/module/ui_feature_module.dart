import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';

/// Ana ekrana kart ekleyen kurucu.
typedef HomeCardBuilder = Widget Function(BuildContext context);

/// Ayarlar ekranına bölüm ekleyen kurucu. Bölüm o profilde görünmeyecekse
/// boyutu sıfır bir widget (ör. `SizedBox.shrink()`) döndürür; profil
/// ekranı görünmeyen bölümün arkasına boşluk eklemez.
typedef SettingsSectionBuilder = Widget Function(BuildContext context);

/// [FeatureModule] çekirdeğine Flutter arayüz parçalarını ekler.
abstract interface class UiFeatureModule implements FeatureModule {
  /// Modülün eklediği rotalar.
  List<RouteBase> get routes;

  /// Modülün ana ekran kartları.
  List<HomeCardBuilder> get homeCards;

  /// Modülün ayarlar bölümleri.
  List<SettingsSectionBuilder> get settingsSections;
}
