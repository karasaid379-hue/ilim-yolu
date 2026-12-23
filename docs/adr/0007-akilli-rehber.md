# 0007 · Akıllı Rehber: niyet sözleşmesi ve değiştirilebilir yapay zekâ sağlayıcısı

- **Durum:** Kabul
- **Tarih:** 2026-12-13
- **Aşama:** A3 (çevrimdışı), B5 (çevrimiçi)
- **Güncelleme:** Niyet şeması v2'nin yerini v3 aldı (`intent: create_round`, `topics: null | "mixed" | dizi`, `time_mode`); bkz. [0015](0015-niyet-semasi-v3.md). Sesli komut kararı: [0016](0016-sesli-komut.md).
- **Güncelleme (2026-12-19):** Madde 5'in ("Ebeveyn izni yok") yerini [0023](0023-cevrimici-anlama-kapisi.md) aldı: çevrimiçi anlama yalnız 18 yaş ve üstü profillerde, varsayılan kapalı, açık onayla. Madde 6'daki sağlayıcı seçimi: [0022](0022-rehber-llm-saglayicisi.md). Çalışma kuralları (birleştirme dahil): [0024](0024-rehber-cevrimici-calisma-kurallari.md).

## Bağlam

Kullanıcılar yarışmayı doğal Türkçe komutlarla kurmak istiyor ("Bana namazdan 20 soru sor", "Geçmişte yanlış yaptığım konulardan tekrar sorular hazırla"). Kısıtlar: uygulama çevrimdışı da çalışmalı; yapay zekâ dini soru veya cevap üretmemeli; ad, yaş ve kişisel bilgiler yapay zekâ sağlayıcısına gitmemeli; API anahtarı uygulamada olmamalı; sağlayıcı değiştirilebilmeli; mevcut `IntentParser` arayüzü kullanılmalı.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| Serbest sohbet botu | Esnek | Model metni çocuğa ulaşır; dini bilgi üretme riski; doğrulanamaz |
| **Kapalı niyet şeması + onay kartı** | Çıktı sabit alanlarla sınırlı ve doğrulanabilir; ekranda model metni yok; çevrimdışı yedek aynı şemayı üretir | Rehber yalnızca yarışma kurar, soru cevaplamaz |
| Yalnızca cihazdaki kural tabanlı ayrıştırıcı | Tamamen çevrimdışı, ücretsiz | Dolaylı ve yazım hatalı ifadelerde zayıf |
| Doğrudan uygulamadan sağlayıcıya istek | Basit | API anahtarı uygulamaya girer; sağlayıcı değişimi sürüm gerektirir |

## Karar

1. **Niyet sözleşmesi (şema v2):** `intent`, `topics`, `question_count`, `difficulty`, `mode`, `refusal_reason`; İngilizce anahtarlar (koddaki adlandırma kuralıyla uyumlu); belirtilmeyen alan `null`. Şema: `content/schema/niyet.schema.json`. Hem sunucu hem uygulama `ilim_core`'daki `IntentValidator` ile doğrular.
2. **`IntentParser` iki uygulamayla:** Dal 1'de `RuleBasedIntentParser` (cihazda); Dal 2'de `FeatureModule.intentParser` üzerinden `LlmIntentParser` (Serverpod → `LlmProvider`), içinde kural tabanlı yedek. Dal 1 kodu Dal 2 için değişmez.
3. **Onay zorunlu:** sonuç her zaman "Yarışman Hazır!" kartında gösterilir; tur yalnızca [Başla] ile ve mevcut yarışma motoruyla başlar. Kart ve reddetme metinleri uygulamanındır.
4. **Gizlilik:** cihazda `PiiScrubber`; sağlayıcıya yalnızca temizlenmiş komut metni ve konu kataloğu gider. Kullanıcı metni sunucuda saklanmaz ve loglanmaz.
5. **Ebeveyn izni yok** (ürün sahibinin kararı): ilk kullanımda bilgilendirme ve ayarlarda "Çevrimiçi anlama" aç/kapa.
6. **Sağlayıcı bağımsızlığı:** `LlmProvider` arayüzü; sağlayıcı ve model yapılandırmadan seçilir. Hangi sağlayıcının kullanılacağı B5'te değerlendirme seti sonuçlarıyla ayrı bir ADR'de seçilir (Türkçe başarı, şema destekli çıktı, gecikme, maliyet, veri saklama/eğitim ayarları, KVKK yurt dışı aktarım).

## Sonuçlar

- Rehber soru cevaplamaz; bilgi sorularında o konuda yarışma önerir, fetva sorularında yönlendirme yapar.
- Çevrimiçi anlama kapalıyken, internet yokken veya sağlayıcı hata verdiğinde kullanıcı aynı akışı kural tabanlı sonuçla yaşar.
- Değerlendirme seti (`content/yz-degerlendirme/`) iki ayrıştırıcının da kalite ölçüsüdür.
- Mağaza riski: 13 yaş altını hedefleyen kategorilerde yayın kararı B7'de bu karar kaydıyla birlikte gözden geçirilir.
