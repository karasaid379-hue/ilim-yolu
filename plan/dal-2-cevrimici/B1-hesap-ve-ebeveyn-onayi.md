# B1 · Anonim hesap ve ebeveyn onayı

**Amaç:** E-posta istemeden anonim hesap, takma ad ve ebeveyn onayıyla çevrimiçi özelliklere katılım; uygulamanın çevrimiçi giriş noktası.

**Önkoşul:** B0.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-opus` (Opus · high). **Ultracode ve araştırma:** uygulamadan sonra uç nokta güvenlik denetimi (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `cocuk-gizliligi`, `cevrimdisi-sinir`.

## Kapsam

1. `apps/ilim_yolu/lib/main_online.dart`: `bootstrap(modules: [OnlineModule()])`. Android/iOS flavor veya derleme hedefi ayrımı (çevrimiçi yapıda `INTERNET` izni).
2. `packages/ilim_online_data`: Serverpod istemcisi sarmalayıcısı, bağlantı durumu, önbellek. `packages/ilim_online_features`: `OnlineModule implements FeatureModule` (ayarlar bölümü, "Herkes" sıralama kaynağı, hesap ekranı).
3. Anonim hesap: cihazda üretilen kurulum kimliği + sunucuda rastgele hesap kimliği; cihaz başına profil eşlemesi (her aile profili ayrı çevrimiçi kimlik alabilir).
4. **Takma ad:** küratörlü Türkçe sıfat ve hayvan/bitki listelerinden ("Sabırlı Arı", "Neşeli Güvercin"); 3 yeniden üretme hakkı; serbest metin yok. Listeler `content/takma-ad/*.yaml` (içerik ekibi onaylı).
5. **Ebeveyn kapısı ve onay:** 13 yaş altında küresel sıralamaya katılım varsayılan kapalı; ebeveyn kapısından geçilerek açılır; onay kaydı (`consents`) ve geri alma.
6. **Hesap silme ve veri dışa aktarma** (uygulama içinden, ebeveyn kapısı arkasında).

## B0'dan devredilenler (ADR 0020, ADR 0021)

- **Tablo sahipliği:** B1, `accounts`, `devices`, `nicknames`, `consents` ve `audit_log` tablolarını kurar (B0'da yalnız `app_version_policy` vardır). `audit_log`'a **ilk yazan B1'dir**; saklama süresi ADR 0020'de danışman onayı bekliyor. `NicknameDto` B1'de eklenir (B0'da yok). Her yeni göçte `NOT.md` yazılır ve `app_version_policy` tohum satırı yeni göçün `definition.sql` ve `migration.sql` dosyalarına elle taşınır (`docs/14-sunucu-isletim.md`, ADR 0019).
- **Çevrimiçi profil ve `playerId` kararı:** sunucu hesap içinde profil başına bir `playerId` üretir; yerel `profile_id` ile eşleme **yalnız cihazda** tutulur (sunucuya gitmez). **Sıralamada hesabın mı, hesap içindeki profilin mi yarışacağı B1'de karara bağlanır** (ADR 0021 §9).
- **Garanti bandı:** sunucudaki oyuncu profili yaş yerine yalnız **yaş bandını / garanti bandını** tutar (tam doğum tarihi ve yaş yok). B2'de `guaranteePercent` bu bandla doğrulanır; `guarantee_percent = 80` yaşı dolaylı ele verdiğinden saklama ve loglama çocuk gizliliği denetiminde değerlendirilir.
- **Ayrıştırılmış rıza:** `consents` tek bir genel kabul değildir; her konu için ayrı satır: konu, metin sürümü, tarih, veren, geri alma. Hukuki dayanak ve 13 yaş altı veli rızası süreci ADR 0020'de **danışman onayı bekliyor**; uygulama tasarımı bu onaya göre kesinleşir.
- **Sorgu logu kararı:** Serverpod 4.2.0'da kalıcı sorgu logunu tek başına kapatan ayar yoktur; `persistentEnabled: true` ve 30 gün saklamayla bırakıldı. B1'de karar: (i) kalıcı logu kapat, (ii) açık bırak ve log satırına, sorgu metnine ve hata iletisine kişisel veri yazmama kuralını kod incelemede denetle, (iii) çalışma zamanı ayarını sıkılaştır. IP kaydı yapılıp yapılmadığı da doğrulanır.
- **Hesap silme:** ADR 0020 saklama ve silme tablosundaki her satırı ele alır; silinen hesapların **silme listesi** tutulur ve yedekten geri yüklemeden sonra yeniden uygulanır (runbook).

## Kabul ölçütleri

- [ ] `main_offline` yapısı değişmeden çalışıyor (çevrimdışı gerileme testi).
- [ ] Takma ad üretici testleri (benzersizlik, yasaklı kombinasyon listesi).
- [ ] Onay olmadan sunucuya tur yüklenmiyor (test).
- [ ] Hesap silme sunucudaki kişisel verileri siliyor veya anonimleştiriyor (test).
- [ ] ADR 0020 saklama ve silme tablosundaki her tablo hesap silmede ele alınıyor; silme listesi tutuluyor (test).
- [ ] `consents` ayrıştırılmış (konu, metin sürümü, tarih, veren, geri alma); tek genel kabul yok (test).
- [ ] `audit_log` ve diğer B1 tabloları göçle kuruldu; göç `NOT.md` ve tohum kuralı sağlandı (`sunucu_kontrol.sh`).

## Kapı

`bash tool/kapi.sh` + sunucu testleri.

## Claude Code istemi

```
/asama-yurut B1
Ek not: Dal 1 paketlerinde değişiklik gerekirse dur ve bana sor; Dal 2 yalnızca FeatureModule
ve ilim_core arayüzleri üzerinden bağlanmalı.
```

## Riskler

- B1 yalnız Dal 2 paketlerini ve `main_online.dart`'ı değiştirir; flavor / ayrı uygulama kararı (ADR 0019 §11) **B1'den önce** verilmelidir.
- ADR 0020 hukuki maddeleri danışman onayı bekliyor; rıza ve silme tasarımı o onaya göre revize edilebilir.
- Google Play takma adlı sıralamayı "sosyal özellik" sayabilir; güncel politikayı kontrol et ve Veri güvenliği formunu güncelle.
