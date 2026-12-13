# A1 · İçerik şeması ve soru paketi hattı

**Amaç:** YAML ile yazılan soruları doğrulayıp uygulamanın okuduğu salt okunur `content.db` paketine dönüştürmek; kullanıcı verisi için `user.db` şemasını kurmak.

**Önkoşul:** A0.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-sonnet` (Sonnet · high). **Ultracode ve araştırma:** uygulamadan sonra soru dosyalarının toplu denetimi (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `icerik-yazimi`, `hadis-kurallari`, `cevrimdisi-sinir`.

## Kapsam

1. `ilim_core` modelleri: `Topic`, `TopicGroup`, `Question` (id, topicId, levels, difficulty, text, choices, answerIndex, explanation, sources, status, version), `SourceRef`, `HadithRef` (collection, number, numbering, grade, grader, translationSource). Değişmez (immutable) ve eşitlik testli.
2. `tools/icerik_cli` komutları:
   - `validate`: `content/schema/soru.schema.json` ve `konu-agaci.yaml` ile doğrulama; benzersiz id, geçerli konu, tek doğru cevap, 2–4 şık, seviye listesi, hadis alanlarının zorunluluğu, `onayli` için onaylayan + tarih. Ayrıca `content/yz-degerlendirme/*.jsonl` satırlarını `content/schema/niyet.schema.json` (şema v2) ve konu kimlikleriyle doğrular; grup ve alt konu anahtar kelimelerinde çakışmayı raporlar.
   - `build [--include-drafts]`: yalnızca `onayli` soruları `content.db`'ye yazar; `--include-drafts` yalnızca geliştirme içindir ve paketi `dev: true` olarak işaretler (yayın yapısı bu paketi reddeder).
   - `stats`: konu × seviye × zorluk dağılımı (eksik hücreleri gösterir).
   - Çıktı: `content.db`, `manifest.json` (`packVersion`, `schemaVersion`, `questionCount`, `sha256`, `createdAt`, `dev`). Aynı girdi → aynı sha256 (deterministik sıralama).
3. `ilim_offline_data` (drift):
   - **content.db** (salt okunur, assets'ten kopyalanır): `topics` (`min_level` dahil), `topic_aliases` (konu ağacındaki grup ve alt konu anahtar kelimeleri; Akıllı Rehber'in kural tabanlı ayrıştırıcısı için), `questions`, `sources`, `hadith_refs`; soru metni ve konu adı için FTS5 araması.
   - **user.db**: `profiles`, `profile_settings`, `rounds`, `round_answers`, `outbox`, `badges`, `app_meta` (alanlar: `docs/01-mimari.md`; `rounds`'ta `mode`, `source`, `raw_score`, `streak_bonus`, `score`, `bar_capacity`). Şema sürüm 1 ve göç testi altyapısı.
   - Depolar (`ilim_core` arayüzleriyle): `QuestionRepository` (konu/seviye/zorluk filtreli rastgele seçim, karışık zorlukta dengeli seçim, seçime uyan soru sayısı, son N turda sorulanları dışlama), `TopicCatalog` (konular, takma adlar, `min_level`), `ProfileRepository`, `RoundRepository` (turu, cevapları ve outbox kaydını **tek işlemde** yazar).
4. Uygulama ilk açılışta paketi assets'ten uygulama dizinine kopyalar, manifest sha256'sını doğrular.
5. `content/sorular/ornek-taslak.yaml` içindeki taslaklarla `--include-drafts` geliştirme paketi üretilir; uygulama geliştirme modunda bunu kullanabilir ve ekranda "Geliştirme paketi" etiketi gösterir.

## Kapsam dışı

Ekranlar, puanlama (A4), paket indirme (B4).

## Kabul ölçütleri

- [ ] `validate` en az 10 hatalı örnek dosyayı doğru hatayla yakalıyor (testler).
- [ ] `build` deterministik: iki çalıştırmada aynı sha256.
- [ ] Yayın yapısında `dev: true` paket yüklenmiyor (test).
- [ ] Filtreli seçim: "Karışık" tüm konulardan dengeli dağılıyor; seçili konularda yalnızca o konular geliyor; aynı tur içinde tekrar yok (testler).
- [ ] `RoundRepository.saveFinished` tur + cevaplar + outbox'ı tek işlemde yazıyor; hata olursa hiçbiri yazılmıyor (test).
- [ ] FTS5 araması Türkçe karakterlerle çalışıyor ("namaz", "oruç", "Risale").
- [ ] `topic_aliases` konu ağacındaki bütün anahtar kelimeleri içeriyor; `validate`, `content/yz-degerlendirme/ornek.jsonl`'u şema v2 ile hatasız doğruluyor ve bozuk bir satırı yakalıyor (test).

## Kapı

`bash tool/kapi.sh` (içerik adımı artık zorunlu).

## Claude Code istemi

```
/asama-yurut A1
Ek not: drift ve sqlite3 paketlerinin güncel sürümlerini pub.dev'den doğrula. FTS5 için drift'in
belgelenmiş yolunu kullan. icerik_cli'nin YAML okuması için yaml paketini, şema doğrulaması için
bir JSON Schema doğrulayıcı paketini seç ve ADR olarak docs/adr altına kısa bir not yaz.
```

## Riskler

- Türkçe büyük/küçük harf ve aksanlı harfler (â, î, û) aramada; FTS5 tokenizer ayarını test et.
- İçerik ekibinin yazdığı YAML hataları: `validate` mesajları Türkçe ve satır numaralı olmalı.
