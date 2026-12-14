/// Uygulamanın yönlendiricisi.
library;

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_features/ilim_features.dart';

import 'dev/gallery_screen.dart';

/// `--dart-define=ILIM_GALERI=true` ile derlendiyse `true`.
///
/// Galeriyi profil yapısında (performans ölçümü) açmak ve uygulamayı doğrudan
/// galeride başlatmak içindir. Bkz. `docs/arastirma/a2-performans.md`.
const bool kGalleryDefine = bool.fromEnvironment('ILIM_GALERI');

/// Bu yapıda `/galeri` rotası kaydedilebilir mi.
///
/// Debug yapıda her zaman, profil yapısında yalnızca [kGalleryDefine] ile
/// açıktır. Yayın (release) yapısında `kDebugMode` ve `kProfileMode` sabit
/// `false` olduğundan bu değer de sabit `false` olur.
const bool kGalleryBuildAllowed =
    kDebugMode || (kProfileMode && kGalleryDefine);

/// Temel rotalar ile modül rotalarını birleştiren yönlendiriciyi kurar.
///
/// `/galeri` bileşen galerisi yalnızca `kGalleryBuildAllowed && enableGallery`
/// iken kaydedilir. [kGalleryBuildAllowed] derleme zamanı sabitidir; yayın
/// (AOT) yapısında koşul sabit `false` olur ve galeri ekranı ağaç sallamayla
/// koddan atılır. Varsayılan yapıda (tanımsız `ILIM_GALERI`) galeri yalnızca
/// debug'da vardır ve uygulama `/` ile açılır.
///
/// [enableGallery] debug yapıda galeriyi (ör. testte) kapatmak içindir.
/// [openGallery] `true` ise ve rota kayıtlıysa uygulama `/galeri` ile açılır;
/// varsayılanı [kGalleryDefine]'dır.
GoRouter buildIlimRouter({
  required List<UiFeatureModule> modules,
  bool enableGallery = true,
  bool openGallery = kGalleryDefine,
}) {
  const homePath = '/';
  return buildAppRouter(
    modules: modules,
    // Yayın yapısında koşul sabit `false` olur; galeri yolu da koda girmez.
    initialLocation: kGalleryBuildAllowed && enableGallery && openGallery
        ? galleryPath
        : homePath,
    baseRoutes: [
      GoRoute(
        path: homePath,
        builder: (context, state) => const PlaceholderHomeScreen(),
      ),
      if (kGalleryBuildAllowed && enableGallery)
        GoRoute(
          path: galleryPath,
          builder: (context, state) => const GalleryScreen(),
        ),
    ],
  );
}
