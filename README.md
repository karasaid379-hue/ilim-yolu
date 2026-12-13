# İlim Yolu: Claude Code başlangıç paketi

Bu klasör, İlim Yolu bilgi yarışması uygulamasını **Claude Code ile aşama aşama** geliştirmeniz için hazırlanmış proje iskeletidir. İçinde henüz uygulama kodu yoktur; kodu, plandaki istemlerle Claude Code yazacaktır. Paket şunları içerir:

- `CLAUDE.md`: Claude Code'un her oturumda okuduğu proje hafızası (ilkeler, mimari, komutlar, sözlük).
- `plan/`: İki ana dal ve aşamaları. **Dal 1 – Çevrimdışı** (A0–A7) ve **Dal 2 – Çevrimiçi** (B0–B7). Her aşama dosyasında amaç, kapsam, kabul ölçütleri, kapı komutları ve kopyalanabilir Claude Code istemi vardır.
- `.claude/`: Proje skill'leri (`/asama-yurut`, `/kapi-kontrol`, `/kod-inceleme` ve bilgi skill'leri), alt ajanlar ve izin/hook ayarları.
- `docs/`: Mimari, oyun akışı, puanlama ve sıralama matematiği, içerik ve hadis rehberi, tasarım sistemi, ses, yapay zekâ, gizlilik ve mağaza, test stratejisi, kapasite planı, kod inceleme listesi, yapay zekâ sunum rehberi, ADR'ler ve araştırma raporu.
- `content/`: Soru şeması (JSON Schema), konu ağacı, Akıllı Rehber niyet şeması ve değerlendirme örnekleri, **taslak** örnek sorular (hepsi editör onayı bekler).
- `design/`: Üç temanın tokenları, theme-factory tema kartları, 23 ekranın ve durumlarının görüntüleri (`design/onizleme/`), avatarlar, desenler, zemin görselleri ve tasarım tuvalinin kaynak dosyaları.
- `tool/`: Kapı betikleri (`kapi.sh`, `sinir_kontrol.sh`).

## Gerekenler

- Flutter (güncel kararlı sürüm) ve Dart, Android Studio veya Xcode
- Git
- Claude Code (terminal, VS Code veya masaüstü)
- Dal 2 için: Docker (PostgreSQL ve Serverpod için)
- Windows: deponun ve pub önbelleğinin yolunda ASCII dışı büyük harf (ör. `İ`) olmamalı; `sqlite3` derleme adımı başarısız olur. Kullanıcı adınızda varsa depoyu `C:\ilim_yolu` gibi bir yola koyun ve `PUB_CACHE` değişkenini `C:\pub-cache` yapın.

## Başlarken

1. Bu klasörü bir Git deposu yapın:
   ```bash
   cd ilim_yolu && git init && git add . && git commit -m "Başlangıç paketi"
   ```
2. Claude Code'u bu klasörde açın (`claude`).
3. İlk istem olarak `prompts/00-baslangic.md` içindekini yapıştırın. Claude Code planı okuyup A0 aşamasını önerecek.
4. Her aşama için `/asama-yurut A0`, `/asama-yurut A1` … şeklinde ilerleyin. Aşama bitince `/kapi-kontrol` çalıştırın ve değişiklikleri commit edin.
5. A7 bitip `PROGRESS.md` içinde Dal 1 "tamam" olunca Dal 2'ye (`/asama-yurut B0`) geçin. **İstisna:** hoca sunumu için yapay zekâ kısmı erkenden yapılabilir: A3 bitince B0 ve B5 (isteğe bağlı B6) A4–A7 ile paralel yürür (`plan/README.md`, `docs/13-yapay-zeka-sunumu.md`).

## Model ve efor otomatik

`/asama-yurut A4` yazdığınızda Claude Code planı ve uygulamayı o aşamaya atanmış alt ajanlara yaptırır (ör. A4: plan Fable · xhigh, uygulama Opus · high). Eşleme `.claude/asama-ayarlari.json` dosyasında, modeller ve eforlar `.claude/agents/planlayici-*.md` ve `uygulayici-*.md` başlıklarındadır. Planı onayınıza sunar; plan moduna geçmeniz ve `/model` değiştirmeniz gerekmez. Aşama sonunda uygun ultracode denetimlerini (ekran–tasarım karşılaştırması, güvenlik taraması gibi) çalıştırıp çalıştırmayacağınızı sorar. Pro planda ultracode için önce `/config` → Dynamic workflows açın. Fable kullanım kredisi isterse plan otomatik olarak Opus · xhigh ile yazılır. Tam tablo: `plan/README.md`.

## Skill'ler ve alt ajanlar

| Ad | Tür | Ne zaman |
|---|---|---|
| `/asama-yurut <A0…B7>` | Komut skill'i | Bir aşamayı plan dosyasına göre baştan sona yürütür |
| `/kapi-kontrol` | Komut skill'i | Aşama sonunda format, analiz, test, sınır ve içerik denetimi |
| `/kod-inceleme` | Komut skill'i | Birleştirmeden önce `docs/12-kod-inceleme-kontrol-listesi.md` ile inceleme |
| `cevrimdisi-sinir`, `puanlama-motoru`, `tasarim-sistemi`, `icerik-yazimi`, `hadis-kurallari`, `cocuk-gizliligi`, `ses-tasarimi`, `yz-guvenligi` | Bilgi skill'leri | Claude Code ilgili işte kendiliğinden yükler |
| `kod-inceleyici`, `test-yazari`, `icerik-denetcisi`, `tasarim-denetcisi` | Alt ajanlar | `/asama-yurut` ve `/kod-inceleme` içinden çağrılır |
| `planlayici-fable`, `planlayici-opus-derin`, `planlayici-opus`, `planlayici-opus-orta`, `uygulayici-opus`, `uygulayici-sonnet`, `uygulayici-sonnet-orta` | Alt ajanlar (model ve efor sabit) | `/asama-yurut` aşamanın planı ve uygulaması için `.claude/asama-ayarlari.json`'a göre çağırır |

Üç komut skill'i Claude Code'a özgü `argument-hint` ve `disable-model-invocation` alanlarını, `/asama-yurut` ayrıca `model` ve `effort` alanlarını kullanır. Bu alanlar Claude Code'da geçerlidir; claude.ai'ye skill olarak yüklenecekse bu satırlar silinmelidir. Bilgi skill'leri her iki ortamda da geçerlidir.

### İstediğiniz skill'ler pakette nerede?

| İstenen | Pakette karşılığı |
|---|---|
| /brainstorming | Üç tema yönü ve yapay zekâ fikirleri (`docs/00-genel-bakis.md`, `docs/08-yapay-zeka.md`) |
| /deep-research | Kaynaklı araştırma raporu (`docs/arastirma/`), puanlama/sıralama/ses/yapay zekâ kararları |
| /design:design-system | `docs/06-tasarim-sistemi.md`, `design/tokens/` ve `tasarim-sistemi` skill'i |
| /theme-factory | `design/theme-factory/` altındaki üç tema kartı |
| /algorithmic-art | `design/uretken-sanat/` (Nur Örgüsü) ve Cam zemini |
| /code-reviewer | `/kod-inceleme`, `kod-inceleyici` alt ajanı, `docs/12-kod-inceleme-kontrol-listesi.md` |
| /skill-creator | `.claude/skills/` altındaki 11 proje skill'i (doğrulayıcıdan geçirildi) |
| /operations:capacity-plan | `docs/11-kapasite-plani.md` |

## Ekip için öneri

- Her aşamayı ayrı bir Git dalında yapın (`asama/A3-profil`), kapı yeşilse ana dala birleştirin.
- Aynı anda iki kişi farklı aşamalarda çalışacaksa, plandaki bağımlılıklara bakın (`plan/README.md`).
- İçerik (sorular) kod işinden bağımsız ilerleyebilir: `content/README.md` sürecine göre bir ekip üyesi soru yazıp hoca/editör onayına sunabilir.

## Önemli

- Örnek sorular ve hadis künyeleri **taslaktır**; yayından önce ehil bir editör tarafından doğrulanmalıdır.
- Tasarım tuvali: https://claude.ai/artifact/A5dmtd7btkwGaGbtwEcRuE
- Araştırma raporu: `docs/arastirma/Puanlama sıralama yapay zekâ ve ses.md`
