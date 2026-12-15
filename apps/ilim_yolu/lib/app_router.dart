/// Uygulamanın yönlendiricisi.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
/// Dal 1 ekranlarının rotaları ve profil yönlendirmesi `ilim_features`'tan
/// gelir ([buildProfileAwareRouter]); galeri profil olmadan da açılır.
///
/// [enableGallery] debug yapıda galeriyi (ör. testte) kapatmak içindir.
/// [openGallery] `true` ise ve rota kayıtlıysa uygulama `/galeri` ile açılır;
/// varsayılanı [kGalleryDefine]'dır.
GoRouter buildIlimRouter({
  required Ref ref,
  required List<UiFeatureModule> modules,
  bool enableGallery = true,
  bool openGallery = kGalleryDefine,
}) {
  final gallery = kGalleryBuildAllowed && enableGallery;
  return buildProfileAwareRouter(
    ref: ref,
    modules: modules,
    // Yayın yapısında koşul sabit `false` olur; galeri yolu da koda girmez.
    initialLocation: gallery && openGallery ? galleryPath : homePath,
    unguarded: {if (gallery) galleryPath},
    extraRoutes: [
      if (gallery)
        GoRoute(
          path: galleryPath,
          builder: (context, state) => const GalleryScreen(),
        ),
    ],
  );
}
