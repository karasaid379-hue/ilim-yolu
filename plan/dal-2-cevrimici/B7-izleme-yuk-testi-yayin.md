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

## Kabul ölçütleri

- [ ] Yük testi raporu hedefleri karşılıyor.
- [ ] Sunucu kapalıyken uygulama çevrimdışı modda sorunsuz (test).
- [ ] Mağaza kontrol listesi güncellendi.

## Kapı

`bash tool/kapi.sh` + sunucu testleri + yük testi raporu.

## Claude Code istemi

```
/asama-yurut B7
```
