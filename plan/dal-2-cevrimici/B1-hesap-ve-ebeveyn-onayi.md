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

## Kabul ölçütleri

- [ ] `main_offline` yapısı değişmeden çalışıyor (çevrimdışı gerileme testi).
- [ ] Takma ad üretici testleri (benzersizlik, yasaklı kombinasyon listesi).
- [ ] Onay olmadan sunucuya tur yüklenmiyor (test).
- [ ] Hesap silme sunucudaki kişisel verileri siliyor veya anonimleştiriyor (test).

## Kapı

`bash tool/kapi.sh` + sunucu testleri.

## Claude Code istemi

```
/asama-yurut B1
Ek not: Dal 1 paketlerinde değişiklik gerekirse dur ve bana sor; Dal 2 yalnızca FeatureModule
ve ilim_core arayüzleri üzerinden bağlanmalı.
```

## Riskler

- Google Play takma adlı sıralamayı "sosyal özellik" sayabilir; güncel politikayı kontrol et ve Veri güvenliği formunu güncelle.
