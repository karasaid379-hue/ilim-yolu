---
name: cevrimdisi-sinir
description: İlim Yolu'nun iki ana dalı (Dal 1 çevrimdışı, Dal 2 çevrimiçi) arasındaki sınır kuralları; hangi paketin neyi import edebileceği, FeatureModule eklenti noktası, outbox ve iki giriş noktası. Paket ekleme, import, bağımlılık, ağ erişimi, senkron, main_offline/main_online veya Dal 2 özelliği yazarken mutlaka kullan.
---

# Çevrimdışı / çevrimiçi sınırı

Amaç: Dal 1 tek başına eksiksiz bir uygulama olarak yayınlanabilsin; Dal 2 eklendiğinde Dal 1'in tek satırı bile değişmek zorunda kalmasın.

## Paket grupları

- **Dal 1:** `ilim_core`, `ilim_ui`, `ilim_offline_data`, `ilim_features`, `ilim_l10n`, `ilim_audio`, `tools/icerik_cli`
- **Dal 2:** `ilim_online_contracts`, `ilim_online_client`, `ilim_online_data`, `ilim_online_features`, `backend/ilim_server`
- **Adlandırma kuralı:** bütün Dal 2 paketleri `ilim_online_` ile başlar (sunucu `ilim_server`). Sınır denetimleri Dal 2 paketlerini bu ad kalıbıyla tanır; `ilim_client` gibi kalıba uymayan bir ad sınırı sessizce bozar (ADR 0019).
- **`backend/` ayrı pub workspace kökü ve ayrı kilittir** (`serverpod_database` ile `drift_dev` arasındaki `sqlparser` çakışması; ADR 0019): `cd backend && dart pub get`. `ilim_online_contracts` ve `ilim_online_client` ise ana workspace üyesidir. Contracts'ın çalışma zamanı bağımlılığı yalnız `serverpod_serialization`'dır; `ilim_core` yalnız dev bağımlılığıdır. Sunucu kapısı: `bash tool/sunucu_kontrol.sh`.

## Kurallar

1. Dal 1 paketlerinin `pubspec.yaml` ve `import` satırlarında Dal 2 paketi geçemez.
2. Dal 1'de ağ istemcisi paketi yok: `http`, `dio`, `web_socket_channel`, `serverpod_client`, `firebase_*`, `supabase*`, analitik ve reklam SDK'ları yasak. Android `INTERNET` izni Dal 1 yapısında (`main_offline`) gerekmez; gerekirse yalnızca Dal 2 flavor'ında eklenir. Yasaklı paketlerin tam listesi `tool/yasak_paketler.txt` dosyasındadır.
3. Dal 2, Dal 1'e **yalnızca** `ilim_core` içindeki arayüzler (ve `package:ilim_features/module_api.dart`, ADR 0009) üzerinden bağlanır:
   - `FeatureModule` (`ilim_core`, saf Dart): `id`, `leaderboardSources`, `intentParser`, `init`.
   - `UiFeatureModule` (`ilim_features`, Flutter): `FeatureModule`'e ek sekme/ekran/ayar kaydı (`routes`, `homeCards`, `settingsSections`).
   - `OutboxReader`: Dal 1'in doldurduğu giden kutusunu okumak ve "gönderildi" işaretlemek.
   - `ContentPackSource`: yeni soru paketini indirip doğrulamak için.
4. İki giriş noktası vardır: `apps/ilim_yolu/lib/main_offline.dart` hiçbir modül kaydetmez; `main_online.dart` Dal 2 modüllerini `FeatureModule` listesine ekler. Ortak başlatma `bootstrap(modules)` fonksiyonundadır.
5. Veritabanı: Dal 1 `user.db` şemasında `outbox` tablosu baştan vardır ve her biten tur buraya yazılır. Dal 2 bu tabloyu okur; Dal 1 tablolarını değiştiren göç (migration) yazmaz. Dal 2'nin kendi verisi ayrı tablolarda (`online_*`) veya ayrı dosyadadır.
6. Puan ve skor tablolarında Serverpod `database: sync` gibi istemcinin yazabildiği senkron modları kullanma; sunucu hakemdir (bkz. `docs/03-puanlama-ve-siralama.md`).

## Kontrol

```bash
bash tool/sinir_kontrol.sh
dart pub deps --json | dart tool/sinir_gecisli.dart   # geçişli bağımlılık grafiği
```

İhlalde betik dosya ve satırı yazar ve sıfırdan farklı kodla çıkar. Yeni bir Dal 2 paketi eklediğinde betikteki listeye de ekle (ad `ilim_online_*` kalıbına uyuyorsa kalıp yeterlidir). Contracts ve client paketleri sunucu paketlerini (`serverpod`, `serverpod_database`, `serverpod_test`, `postgres`, `relic`) alamaz; client yalnız `serverpod_client` ve `serverpod_serialization` alabilir.

## Çevrimdışı gerileme testi

Her A ve B aşaması sonunda `integration_test/offline_smoke_test.dart` geçmelidir: profil oluştur → ayarları değiştir → 10 soruluk tur → sonuç → cihaz sıralaması. Bu test ağ olmadan çalışır.
