# İlim Yolu: Claude Code proje hafızası

Bu dosyayı her oturumun başında oku. Kısa tutulmuştur; ayrıntılar `docs/` ve `plan/` altındadır.

## Ürün tek cümlede

İlim Yolu; Kur'an, ilmihal, fıkıh, hadis, siyer ve Risale-i Nur konularında, 4 yaştan yetişkine herkes için hazırlanmış, **önce tamamen çevrimdışı çalışan**, sonra çevrimiçi özellikler eklenen bir Flutter bilgi yarışması uygulamasıdır.

## Değişmez ilkeler (bunları hiçbir aşamada çiğneme)

1. **İki ana dal birbirini etkilemez.** Dal 1 (çevrimdışı) kendi başına eksiksiz ve yayınlanabilir olmalıdır. Dal 2 (çevrimiçi) yalnızca ekleme yapar; Dal 1 paketleri Dal 2 paketlerini asla import etmez. Ayrıntı: `.claude/skills/cevrimdisi-sinir/SKILL.md`, kontrol: `bash tool/sinir_kontrol.sh`.
2. **Dini içerik uydurulmaz.** Soru, cevap, açıklama ve hadis metni yalnızca onaylı kaynaktan gelir. Yapay zekâ veya Claude yeni dini bilgi üretmez; taslak üretirse `durum: taslak` olarak işaretler ve insan onayı bekler. Hadis için: `.claude/skills/hadis-kurallari/SKILL.md`.
3. **Çocuk gizliliği varsayılandır.** Gerçek isim herkese açık görünmez, reklam ve üçüncü taraf analitik SDK yok, kişisel veri cihazdan çıkmaz (Dal 1). Ayrıntı: `.claude/skills/cocuk-gizliligi/SKILL.md`.
4. **Erişilebilirlik pazarlık konusu değildir.** Metin kontrastı en az 4.5:1, dokunma hedefi en az 44×44 dp, "hareketi azalt" ve "şeffaflığı azalt" ayarlarına uyum, süre sınırı kapatılabilir/uzatılabilir.
5. **Puan hesabı tek yerde yaşar.** Formül `packages/ilim_core` içindedir; uygulama ve (Dal 2'de) sunucu aynı kodu kullanır. Bkz. `docs/03-puanlama-ve-siralama.md`.

## Mimari özet

Dart pub workspace ile monorepo. Ayrıntı ve diyagram: `docs/01-mimari.md`.

| Yol | Dal | Ne içerir |
|---|---|---|
| `apps/ilim_yolu` | 1 (+2 giriş noktası) | Flutter uygulaması. `main_offline.dart` (Dal 1), `main_online.dart` (Dal 2) |
| `packages/ilim_core` | 1 | Saf Dart: modeller, puanlama, yaş→seviye→tema eşlemesi, cihaz sıralaması, `FeatureModule` arayüzü, alan olayları |
| `packages/ilim_ui` | 1 | Tasarım sistemi: 3 tema (Cam, Oyun, Modern), bileşenler, cam zemin, animasyonlar |
| `packages/ilim_offline_data` | 1 | drift: `content.db` (salt okunur soru paketi, FTS5) + `user.db` (profiller, ayarlar, turlar, outbox) |
| `packages/ilim_features` | 1 | Ekranlar ve Riverpod sağlayıcıları |
| `packages/ilim_audio` | 1 | Ses ve titreşim servisi (flutter_soloud + HapticFeedback) |
| `packages/ilim_l10n` | 1 | Türkçe ARB ve üretilen AppLocalizations |
| `tools/icerik_cli` | 1 | YAML soru kaynağı → şema doğrulama → SQLite paket + manifest |
| `packages/ilim_online_data` | 2 | Sunucu istemcisi, outbox gönderici, önbellek |
| `packages/ilim_online_features` | 2 | Küresel sıralama, hesap/ebeveyn onayı, Akıllı Rehber'in çevrimiçi anlaması (`LlmIntentParser`)
| `packages/ilim_online_contracts` | 2 | Serverpod shared package (çalışma zamanı bağımlılığı yalnız `serverpod_serialization`): API veri sözleşmeleri, SemVer ve yükleme doğrulaması |
| `packages/ilim_online_client` | 2 | Serverpod'un ürettiği istemci. Ad `ilim_online_*` kalıbında olmalı; `ilim_client` adı Dal 1 sınırını bozar |
| `backend/ilim_server` | 2 | Serverpod 4.2.0 sunucusu; geliştirme ve testte gömülü PostgreSQL, staging/production harici PG ≥16. Ayrı pub kökü ve kilit (ADR 0019) |

Teknoloji: Flutter (güncel kararlı), Riverpod 3, go_router, drift, flutter_soloud, `tools/svg_kod` ile üretilen çiziciler (SVG için çalışma zamanı paketi yok, ADR 0014); Dal 2'de Serverpod 4.2.0 (tam sabit; yükseltme ayrı ve kontrollü, ADR 0019) ve PostgreSQL ≥16 (geliştirme/test: gömülü, Compose isteğe bağlı). Sürüm eklemeden önce `pub.dev` üzerindeki güncel sürümü ve Flutter sürüm notlarını kontrol et; tahmin etme.

## Çalışma biçimi

- İş **aşamalarla** ilerler: Dal 1 = A0…A7, Dal 2 = B0…B7. Her aşamanın planı `plan/` altındadır ve içinde kopyalanabilir bir Claude Code istemi vardır.
- Bir aşamayı yürütmek için: `/asama-yurut A3`. Bitirmeden önce: `/kapi-kontrol`. Kod incelemesi için: `/kod-inceleme`.
- **Dal 2'ye geçiş şartı:** `PROGRESS.md` içinde A0–A7'nin hepsi "tamam" ve son kapı yeşil. **İstisna, erken YZ hattı:** B0, B5 ve isteğe bağlı B6 (13 yaş ve üstü), A3 tamam olunca A4–A7 ile paralel yürüyebilir; yalnızca `backend/`, `ilim_online_*` paketleri ve `main_online.dart` değişir (ADR 0008).
- **Model ve efor:** `/asama-yurut` her aşamanın planını ve uygulamasını `.claude/asama-ayarlari.json`'daki alt ajanlara (`planlayici-*`, `uygulayici-*`; model ve efor ajan dosyasında sabit) yaptırır. Elle `/model` değiştirmek gerekmez.
- Her aşamanın sonunda `PROGRESS.md` güncellenir (tarih, ne yapıldı, kapı sonucu, açık konular).
- Bir aşamanın kapsamı dışındaki işe girme; gerekirse `PROGRESS.md` içindeki "Sonraya kalanlar" listesine yaz.
- Belirsizlikte önce `docs/` dosyalarına bak; hâlâ belirsizse varsayımını açıkça yaz ve kullanıcıya sor.

## Komutlar

```bash
dart pub get                      # kökte, tüm workspace için
dart format .                     # biçimlendirme
dart analyze                      # statik analiz (uyarı = hata kabul edilir)
bash tool/kapi.sh                 # tüm kapılar: yerelleştirme, drift üretimi, format, analyze, test, sınır, içerik
bash tool/sinir_kontrol.sh        # Dal 1 → Dal 2 import yasağı
cd apps/ilim_yolu && flutter run -t lib/main_offline.dart
dart run tools/icerik_cli/bin/icerik_cli.dart validate   # içerik doğrulama (stats: dağılım)
dart run tools/icerik_cli/bin/icerik_cli.dart build      # content/ → yayın paketi (yalnızca onaylı)
dart run tools/icerik_cli/bin/icerik_cli.dart build --include-drafts --out apps/ilim_yolu/assets/content   # geliştirme paketi
bash tool/icerik_kontrol.sh       # doğrulama + deterministik paket
bash tool/drift_kontrol.sh        # drift'in ürettiği kod güncel mi
cd packages/ilim_offline_data && dart run build_runner build   # drift kod üretimi
bash tool/sunucu_kontrol.sh       # sunucu kapısı: sürüm, üretim, test, göç ×2, sağlık uçları (~2 dk)
bash tool/sunucu_test.sh [arg]    # sunucu testlerini koştur, gömülü PG'yi açık bırakma
```

Windows kullanıcı adında `İ` gibi bir harf varsa sqlite3 build hook'u düşer: `PUB_CACHE` ASCII bir klasör olmalı (ör. `C:\pub-cache`); gömülü PostgreSQL için `SERVERPOD_PG_CACHE_DIR` de ASCII bir klasör olmalı (ör. `C:\serverpod-pg`). Depo yolu da ASCII olmalı.

## Kod kuralları

- Kod tanımlayıcıları İngilizce; kullanıcıya görünen bütün metinler Türkçe ve ARB dosyalarında (`packages/ilim_l10n/lib/l10n`). Türkçe büyük/küçük harf için `toUpperCase()` değil `tr` yerel ayarlı dönüşüm kullan (i/İ, ı/I).
- `analysis_options.yaml`: `strict-casts`, `strict-raw-types`, `strict-inference` açık; `very_good_analysis` veya `flutter_lints` + ek kurallar.
- Saf mantık (`ilim_core`) Flutter'a bağımlı olmaz ve %90+ birim test kapsamı hedefler.
- Widget'lar küçük ve test edilebilir; iş mantığı Riverpod sağlayıcılarında/servislerde.
- Zaman ölçümü monotonik saatle (`Stopwatch`) yapılır; cihaz saati puan hesabına girmez.
- Her yeni ekran: widget testi + golden test (3 tema × açık metin ölçeği 1.0 ve 1.6).

## Sözlük (Türkçe ↔ kod)

| Türkçe | Kod | Not |
|---|---|---|
| Tur | `Round` | Bir yarışma oturumu (10–50 soru) |
| Soru | `Question` | Tek doğru şıklı, 2–4 şık |
| Seri | `Streak` | Art arda doğru sayısı; ekranda x2–x6 rozeti, yüzde yok |
| Ham puan / Seri bonusu / Toplam | `rawScore` / `streakBonus` / `totalScore` | Bkz. `docs/03-puanlama-ve-siralama.md` (v2) |
| Bar kapasitesi | `barCapacity` | Soru sayısı × 100; aşılırsa bar taşar. "Tam puan" ekranda gösterilmez |
| Konu, Konu grubu | `Topic`, `TopicGroup` | İlmihal, İman, Risale-i Nur, Kur'an-Hadis, Siyer-Ahlak |
| Zorluk | `Difficulty` | `easy`, `medium`, `hard`, `mixed` (kolay, orta, zor, karışık) |
| Mod | `QuizMode` | `classic` (10 sn), `relaxed` (20 sn), `untimed` (süresiz) |
| Akıllı Rehber / Niyet | `Assistant` / `QuizIntent` | Doğal Türkçe komutu yarışma ayarına çeviren özellik; bkz. `docs/08-yapay-zeka.md` |
| Seviye | `AgeLevel` | fidan (4–6), filiz (7–10), genc (11–14), yetiskin (15+); içerik seviyesidir, dört değerli kalır. 1–3 yaş ayrı yaş bandıdır (`AgeBand.guided`, "Ebeveyn Eşliğinde") ve fidan içeriğini kullanır; yaş kuralları `AgeRules.forAge` |
| Tema | `AppTheme` | oyun (0–14 yaş), cam (15–29), modern (30+); kullanıcı değiştirebilir |
| Okuma süresi | `ReadingTimePolicy` / `RoundPhase.reading` | Cevap süresinden önce; `clamp(karakter × 100 ms, 3–20 sn)`; 10 yaş ve altında her modda, 11+ yalnız sesli okuma açıkken; "Hazırım" ile geçilir (ADR 0017) |
| Giden kutusu | `Outbox` | Dal 1'de dolar, Dal 2'de gönderilir |

## Tasarım

Görsel kaynak: tasarım tuvali (https://claude.ai/artifact/A5dmtd7btkwGaGbtwEcRuE), ekran görüntüleri `design/onizleme/*.png` (390 × 844, birebir boyut; görünümü bunlarla karşılaştır) ve `design/canvas-kaynak/*.dc.html` (ölçüler, renkler ve animasyonlar bu dosyalardan okunur; görsel adresleri `varlik-eslemesi.json` ile çözülür). Tokenlar: `design/tokens/ilim-yolu.tokens.json`. Kurallar: `.claude/skills/tasarim-sistemi/SKILL.md`.

## Yapma listesi

- Dal 1 koduna ağ çağrısı, Firebase, analitik veya reklam SDK'sı ekleme.
- Peygamberleri veya sahabeyi tasvir eden görsel, Kur'an ayetini süs olarak kullanma, ezan veya Kur'an tilavetini arayüz sesi yapma.
- Hadis metnini kaynak, derece ve künye olmadan yazma; "uydurma" olduğu bilinen sözleri hadis diye kullanma.
- API anahtarını veya gizli bilgiyi istemci koduna, depoya ya da loglara koyma (`.env` dosyaları okunamaz ve commit edilmez).
- Testleri geçirmek için testi zayıflatma veya atlama.
