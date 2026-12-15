# İlk oturum istemi

Claude Code'u proje klasöründe açtıktan sonra aşağıdakini yapıştırın:

```
Merhaba. Bu depo İlim Yolu adlı Flutter bilgi yarışması uygulamasının başlangıç paketi.
Lütfen sırasıyla şunları oku: CLAUDE.md, README.md, plan/README.md, PROGRESS.md,
docs/00-genel-bakis.md ve docs/01-mimari.md. Sonra:

1. Projeyi kendi cümlelerinle 5 maddede özetle (iki ana dal ve aralarındaki sınır dahil).
2. Bilgisayarımdaki araçları kontrol et: flutter --version, dart --version, git --version.
   Eksik veya eski bir şey varsa söyle.
3. A0 aşamasının planını (plan/dal-1-cevrimdisi/A0-iskelet.md) özetle ve başlamak için onayımı iste.
Kod yazmaya onaydan sonra /asama-yurut A0 ile başla.
```

# Sık kullanılan kısa istemler

**Kaldığın yerden devam et**
```
PROGRESS.md ve git log'a bakarak kaldığımız yeri bul. Sıradaki aşamayı ve önkoşullarını söyle.
```

**Hata ayıklama**
```
Şu hata oluşuyor: <hata metni / adımlar>. Önce hatayı yeniden üreten bir test yaz, sonra kök nedeni
bul ve düzelt. Düzeltme Dal 1/Dal 2 sınırını etkiliyorsa önce bana sor. Sonunda /kapi-kontrol çalıştır.
```

**Soru ekleme (içerik ekibi)**
```
content/sorular/<konu>.yaml dosyasına şu soruları taslak olarak ekle: <sorular, cevaplar, kaynaklar>.
icerik-yazimi ve hadis-kurallari skill'lerine uy, kaynağı olmayanı ekleme, eksik bilgiyi bana sor.
Sonra icerik_cli validate çalıştır ve icerik-denetcisi ile kontrol ettir.
```

**Tasarımı uygulama**
```
<Ekran adı> ekranını design/canvas-kaynak/<Dosya>.dc.html ve design/onizleme/<tema>-<n>-<ekran>.png
ile birebir karşılaştır; ölçü, renk, yazı tipi ve animasyon farklarını listele ve tasarim-sistemi
kurallarına uyarak düzelt.
tasarim-denetcisi ile kontrol ettir, golden testleri güncelle.
```

**Kod incelemesi**
```
/kod-inceleme
```

# Ultracode istemleri

`/asama-yurut` bunları aşama sonunda zaten önerir; aşama dışında da yapıştırıp kullanabilirsiniz. Her iş akışı çalışmadan önce aşamalarını gösterip onayınızı ister; ilerlemeyi `/workflows` ile izlersiniz. İşe yarayanı `/workflows` ekranında `s` ile `.claude/workflows/` klasörüne kaydedin; sonra `/<ad>` olarak çalışır. Pro planda önce `/config` → Dynamic workflows açın. Önce küçük bir parçada (tek paket) deneyin.

**Ekran–tasarım karşılaştırması (A2–A5)**
```
ultracode: her bileşeni ve ekranı design/canvas-kaynak ile design/onizleme'ye karşı karşılaştır (Cam zemini, bar ve seri madalyonu için docs/06-tasarim-sistemi.md v3); farkları ikinci bir ajanla doğrulat ve tek özet ver. Tarama ajanları sonnet, doğrulama ajanları opus olsun.
```

**Testler geçene kadar düzeltme**
```
ultracode: testleri çalıştır ve kırmızıları düzelt; testleri zayıflatma veya atlama; iki tur üst üste ilerleme olmazsa dur.
```

**Akıllı Rehber ayrıştırıcı döngüsü (A3)**
```
ultracode: RuleBasedIntentParser tablo testlerini ve geliştirme seti content/yz-degerlendirme/ornek.jsonl karşılaştırmasını çalıştır; tam eşleşme %95'in altındaysa veya fetva_sabit satırlarında ret eksikse hataları sınıflandırıp geliştirme setinde düzelt; kabul setine (kabul-*.jsonl) bakma; iki tur üst üste ilerleme olmazsa dur.
```

**Puanlama vektörleri (A4, B2)**
```
ultracode: ilim_core puanlama ve durum makinesi testlerini çalıştır; docs/03-puanlama-ve-siralama.md'deki bütün vektörleri (715, 768, 1.105, en yüksek toplam 115n − 45) test olarak doğrula, eksik uç durum testlerini ekle ve kırmızıları düzelt; testleri zayıflatma.
```

**Erişilebilirlik denetimi (A6)**
```
ultracode: her ekranı Semantics etiketi, kontrast (≥ 4.5:1), 44 dp dokunma hedefi ve 1.6 metin ölçeğinde taşma açısından denetle; bulguları ikinci bir ajanla doğrulat ve öncelik sırasıyla raporla. Tarama ajanları sonnet, doğrulama ajanları opus olsun.
```

**Soru dosyalarının toplu denetimi (içerik)**
```
ultracode: content/sorular altındaki her soru dosyasını icerik-yazimi ve hadis-kurallari skill'lerine göre denetle; her bulguyu bağımsız bir ajana doğrulat, tek raporda topla. Dosyaları değiştirme. Tarama ajanları sonnet, doğrulama ajanları opus olsun.
```

**Yayın öncesi hata taraması (A7)**
```
ultracode: tüm paketlerde hata taraması yap; her bulguyu bağımsız bir ajana çürütmeye çalıştır, kalanları önem sırasıyla raporla. Kod değiştirme. Tarama ajanları sonnet, doğrulama ajanları opus olsun.
```

**Sunucu güvenlik denetimi (B1, B2)**
```
ultracode: backend/ilim_server altındaki her uç noktayı kimlik doğrulama, yetki, girdi doğrulama, tekrar gönderim ve kişisel veri sızıntısı açısından denetle; her bulguyu ayrı bir ajanla doğrulat ve önem sırasıyla raporla. Tarama ajanları sonnet, doğrulama ajanları opus olsun.
```

**Değerlendirme setini büyütme (B5)**
```
ultracode: content/yz-degerlendirme setini 300 örneğe çıkar: bir grup ajan farklı yaş ve üsluplarda yeni Türkçe komutlar yazsın, başka ajanlar beklenen niyeti bağımsız etiketlesin; anlaşmazlıkları bana listele, uyuşanları niyet şemasına göre doğrulayıp ekle.
```

**Yapay zekâ güvenlik denetimi (B5)**
```
ultracode: AssistantEndpoint ve LlmIntentParser'ı fetva, bilgi sorusu, kişisel veri, istem enjeksiyonu, bozuk JSON ve zaman aşımı senaryolarıyla denetle; her bulguyu ayrı bir ajanla doğrulat. Tarama ajanları sonnet, doğrulama ajanları opus olsun.
```
