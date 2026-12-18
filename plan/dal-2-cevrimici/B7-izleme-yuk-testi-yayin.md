# B7 · İzleme, yük testi ve yayın

**Amaç:** Çevrimiçi sürümün güvenle yayına alınması.

**Önkoşul:** B3, B4, B5, B6.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus-orta` (Opus · medium) · Uygulama `uygulayici-sonnet-orta` (Sonnet · medium). **Ultracode ve araştırma:** yayın öncesi güvenlik taraması; /deep-research (mağaza çocuk kuralları) (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `cocuk-gizliligi`, `cevrimdisi-sinir`.

## Kapsam

1. **İzleme (yalnızca sunucu tarafı):** istek sayısı, hata oranı, gecikme, kuyruk uzunluğu; kişisel veri içermeyen loglar; uyarı eşikleri. İstemciye üçüncü taraf analitik eklenmez.
2. **Yük testi:** `docs/11-kapasite-plani.md` hedefleri (ör. aynı anda 2.000 aktif kullanıcı, dakikada 6.000 tur yükleme, sıralama sorgusu p95 < 200 ms). Araç: k6 veya Dart betiği; rapor.
3. **Yedekleme ve geri yükleme** tatbikatı; olay müdahale kısa el kitabı (`docs/` altında).
4. **Mağaza güncellemesi:** gizlilik politikası, Veri güvenliği formu, Apple gizlilik etiketi, yapay zekâ içerik bildirimi; yaş derecelendirmesi yeniden değerlendirme.
5. **Aşamalı açılış:** önce iç test, sonra küçük yüzde; çevrimiçi özellikler uzaktan kapatılabilir (sunucu bayrağı); kapalıyken uygulama Dal 1 gibi davranır.

## B0'dan devredilenler (ADR 0004, 0019, 0020; runbook `docs/14-sunucu-isletim.md`)

- **Serverpod Cloud'da path bağımlılığı:** `backend/` ayrı workspace kökü ve `ilim_server`, `ilim_core` ve `ilim_online_contracts`'a **path bağımlılığıyla** bağlıdır. Cloud dağıtımının bu yerleşimle çalışıp çalışmadığı B0'da denenmedi; dağıtım denemesi bu aşamada yapılır, çalışmazsa yerleşim değişikliği yeni bir ADR gerektirir.
- **`sunucu-pg17` zorunlu:** üretimde PostgreSQL 17 (ya da test edilenden farklı ana sürüm) kullanılacaksa dağıtımdan önce `sunucu-pg17` CI işi yeşil olmalıdır; işin ilk gerçek koşusu henüz yapılmadı.
- **`healthCheckSecrets`:** `/livez` `/readyz` `/startupz` gizli anahtar tanımlı değilken boş gövde döner; izleme kurulurken `SERVERPOD_HEALTH_CHECK_SECRETS` yapılandırılır.
- **Sorgu logu:** B1 kararı üretim yapılandırmasında doğrulanır; oturum logu saklaması 30 gün (öneri; ADR 0020).
- **Yedek ve geri yükleme tatbikatı:** yedek al, boş veritabanına geri yükle, silme listesini yeniden uygula, şemayı doğrula (runbook §7). Cloud'da yedeğin planı ve süresi bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]; B7'de Serverpod'a sorulur.
- **ADR 0020 kapısı:** danışman onayı ve `/deep-research` sonucu olmadan üretime dağıtım yapılmaz; yük testi sonrası barındırma boyutu ve maliyet yeniden hesaplanır (`docs/11`).
- Politika satırını (`app_version_policy`) üretimde güncelleme yolu bu aşamada kararlaştırılır.

## Kabul ölçütleri

- [ ] Yük testi raporu hedefleri karşılıyor.
- [ ] Sunucu kapalıyken uygulama çevrimdışı modda sorunsuz (test).
- [ ] Mağaza kontrol listesi güncellendi.
- [ ] Cloud'da path bağımlılığıyla dağıtım denendi; `sunucu-pg17` yeşil (PG 17 kullanılacaksa); geri yükleme tatbikatı yapıldı ve silme listesi yeniden uygulandı.
- [ ] ADR 0020 danışman onayı alındı ve "Kabul" oldu.

## Kapı

`bash tool/kapi.sh` + sunucu testleri + yük testi raporu.

## Claude Code istemi

```
/asama-yurut B7
```
