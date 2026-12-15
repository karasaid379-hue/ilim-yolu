# A7 · Test, performans ve mağaza hazırlığı

**Amaç:** Dal 1'i yayınlanabilir hale getirmek: test kapsamı, performans, içerik paketi, gizlilik metni ve mağaza hazırlığı.

**Önkoşul:** A5, A6.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-sonnet-orta` (Sonnet · medium); performans görevleri `uygulayici-opus` (Opus · high). **Ultracode ve araştırma:** yayın öncesi hata taraması, kararsız test avı, test döngüsü (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `cocuk-gizliligi`, `tasarim-sistemi`, `icerik-yazimi`, `cevrimdisi-sinir`.

## Kapsam

1. **Test:** `ilim_core` ≥ %90, diğer paketler ≥ %70 satır kapsamı; tüm ekranlar golden; `offline_smoke_test` gerçek cihazda; uçak modunda elle tam tur.
2. **Performans** (orta segment Android, profil modu): soğuk açılış < 2 sn, soru ekranında kare süresi bütçesi (16 ms) aşımı < %1, Cam temasında "dengeli" kalite varsayılanı; APK boyutu ölçümü ve yazı tipi alt kümeleri.
3. **İçerik paketi:** en az 300 `onayli` soru (her ana konu grubunda en az 40; her seviye için uygun dağılım). Bu iş içerik ekibinindir; kod tarafı paket üretimini ve yayın yapısında `dev` paketi reddini doğrular.
4. **Gizlilik ve mağaza:**
   - Türkçe gizlilik politikası (veri envanteri: ad ve yaş yalnızca cihazda; reklam/analitik yok).
   - Google Play: Aileler politikası uyumu, Veri güvenliği formu yanıtları, hedef yaş grubu, içerik derecelendirmesi.
   - Apple: Gizlilik "beslenme etiketi", Kids kategorisi değerlendirmesi (ebeveyn kapısı, üçüncü taraf analitik yok).
   - Uygulama içi "Künye ve lisanslar": yazı tipleri (OFL), avatarlar (Avataaars, Pablo Stanley; DiceBear), sesler (CC0/CC BY), içerik kaynakları.
   - Mikrofon ve konuşma tanıma: Dal 1'de sesli komut yok (ADR 0016). Android manifestinde `INTERNET` ve `RECORD_AUDIO` bulunmaz, iOS'ta mikrofon/konuşma tanıma izin metinleri eklenmez; veri beyanında ses ve konuşma tanıma yoktur. İzin beyaz listesi `tool/sinir_kontrol.sh` ile denetlenir (A3'te eklendi). Yedekler: Android `allowBackup=false` (A3), iOS'ta veritabanının yedekten hariç tutulması burada yapılır (`docs/09-gizlilik-ve-magaza.md`).
5. **Yayın:** uygulama ikonu ve açılış ekranı; sürümleme; imzalama anahtarı depo dışında; Play iç test kanalı / TestFlight.
6. **Dal 1 kapanışı:** `PROGRESS.md` → "Dal 1 tamam mı? Evet".

## Kabul ölçütleri

- [ ] Kapsam hedefleri sağlandı (rapor `docs/` altında).
- [ ] Performans ölçümleri hedefte (rapor).
- [ ] Uçak modunda yeni kurulumda tam akış çalışıyor (video/not).
- [ ] Mağaza kontrol listesi (`docs/09-gizlilik-ve-magaza.md`) tamamlandı.
- [ ] Yayın yapısında ağ izni yok, analitik/reklam paketi yok (`sinir_kontrol.sh` + manifest kontrolü). Birleştirilmiş (merged) yayın manifestinde de izin beyaz listesi dışında izin yok; özellikle `INTERNET` ve `RECORD_AUDIO` yok.

## Kapı

`bash tool/kapi.sh` + elle uçak modu testi.

## Claude Code istemi

```
/asama-yurut A7
Ek not: Mağaza formları ve gizlilik metni için taslak yaz ama kesin hukuki ifade yerine
"ekip/danışman tarafından kontrol edilecek" notu bırak. Güncel Google Play ve Apple politikalarını
web'den kontrol et; tarihleri belgeye yaz.
```

## Riskler

- İçerik onayı darboğaz olabilir: yayın tarihini onaylı soru sayısına göre planlayın (`docs/11-kapasite-plani.md`).
