# A0 · İskelet, araçlar ve kurallar

**Amaç:** Çalışan, boş ama kurallı bir monorepo. Bundan sonraki her aşama bu iskeletin üzerine eklenir.

**Önkoşul:** yok.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-sonnet-orta` (Sonnet · medium).

**İlgili skill'ler:** `cevrimdisi-sinir`, `tasarim-sistemi` (yalnızca yazı tipi ve tema iskeleti için).

## Kapsam

1. Kök `pubspec.yaml` ile Dart pub workspace (`workspace:` listesi) ve isteğe bağlı Melos betikleri (`melos:` bölümü). Her paket `resolution: workspace` kullanır.
2. Uygulama: `apps/ilim_yolu` (`flutter create --org org.ilimyolu --platforms android,ios`). Giriş noktaları:
   - `lib/main_offline.dart` → `bootstrap(modules: const [])`
   - `lib/bootstrap.dart` → `ProviderScope`, `MaterialApp.router` (go_router), Türkçe yerel ayar, tema seçimi için yer tutucu.
   - `lib/main_online.dart` **bu aşamada oluşturulmaz** (B1'de gelir).
3. Paket iskeletleri (boş ama derlenen, birer örnek testle): `packages/ilim_core` (saf Dart), `packages/ilim_ui`, `packages/ilim_offline_data`, `packages/ilim_features`, `packages/ilim_audio`, `tools/icerik_cli` (Dart CLI).
4. `ilim_core` içinde arayüzler: `FeatureModule` (routes, homeCards, settingsSections, leaderboardSources), `OutboxReader`, `ContentPackSource`, `IntentParser`. Hepsine kısa belge yorumu.
5. `analysis_options.yaml` (kökte, paketler miras alır): katı tip kuralları, `flutter_lints` veya `very_good_analysis`.
6. Yerelleştirme: `apps/ilim_yolu/lib/l10n/app_tr.arb`, `flutter gen-l10n` yapılandırması; varsayılan ve tek dil Türkçe.
7. `tool/kapi.sh` ve `tool/sinir_kontrol.sh` çalışır hale gelir (paket yollarını kontrol et). Sınır betiği için kendi kendini sınayan bir test: geçici bir ihlal dosyası oluşturup betiğin yakaladığını doğrula, sonra sil.
8. `apps/ilim_yolu/integration_test/offline_smoke_test.dart` iskeleti (şimdilik uygulamanın açıldığını doğrular).
9. GitHub Actions (isteğe bağlı): her push'ta `bash tool/kapi.sh`. Gizli bilgi kullanılmaz.

## Kapsam dışı

Gerçek ekranlar, veritabanı tabloları, tema renkleri (A2), içerik (A1).

## Teslim edilecekler

Derlenen workspace, iki betik, örnek testler, yer tutucu ana ekran ("İlim Yolu" yazısı), `PROGRESS.md` güncellemesi.

## Kabul ölçütleri

- [ ] Kökte `dart pub get` hatasız.
- [ ] `bash tool/kapi.sh` yeşil (içerik ve gerileme adımları "atlandı" olabilir).
- [ ] `flutter run -t lib/main_offline.dart` Android emülatörde açılıyor.
- [ ] Sınır betiği bilinçli bir ihlali yakalıyor (test kanıtı).
- [ ] Uygulamanın Android manifestinde Dal 1 için `INTERNET` izni yok (debug flavor hariç; nedeni not edildi).

## Kapı

`bash tool/kapi.sh`

## Claude Code istemi

```
CLAUDE.md ve plan/dal-1-cevrimdisi/A0-iskelet.md dosyalarını oku. A0 aşamasını uygula:
Dart pub workspace ile monorepo iskeletini kur (apps/ilim_yolu Flutter uygulaması, packages/ilim_core,
ilim_ui, ilim_offline_data, ilim_features, ilim_audio ve tools/icerik_cli). ilim_core içine FeatureModule,
OutboxReader, ContentPackSource ve IntentParser arayüzlerini ekle. main_offline.dart + bootstrap.dart yaz;
main_online.dart yazma. Türkçe l10n, katı analiz kuralları, tool/kapi.sh ve tool/sinir_kontrol.sh'ı
çalışır hale getir ve sınır betiğini sınayan bir test ekle. Paket sürümlerini pub.dev'den doğrula.
Bitince /kapi-kontrol çalıştır, kod-inceleyici ile incele ve PROGRESS.md'yi güncelle.
```

## Riskler

- Flutter sürümüne göre Material bileşenlerinin paket konumu değişmiş olabilir; `flutter create` çıktısını esas al, ezberden yazma.
- Workspace'te Flutter uygulaması ve saf Dart paketleri birlikte: SDK kısıtlarını kökte tutarlı tut.
