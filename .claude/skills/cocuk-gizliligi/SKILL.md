---
name: cocuk-gizliligi
description: İlim Yolu'nda çocuk gizliliği, KVKK, Google Play Aileler politikası ve Apple Kids kategorisi kuralları; veri envanteri, ebeveyn kapısı, takma ad, reklam/analitik yasağı, yapay zekâ içeriği bildirme. Profil, kişisel veri, izin, sıralama, hesap, yapay zekâ özelliği, mağaza bildirimi veya gizlilik politikası işlerinde kullan.
---

# Çocuk gizliliği ve mağaza kuralları

Ayrıntı ve kaynaklar: `docs/09-gizlilik-ve-magaza.md`. Bu kurallar hukuki danışmanlık yerine geçmez; yayından önce güncel mağaza politikaları ve KVKK rehberleri yeniden kontrol edilmelidir.

## Dal 1 (çevrimdışı)

- Toplanan veri: ad (yalnızca cihazda), yaş (seviye/tema için), avatar seçimi, tur sonuçları. Hiçbiri cihazdan çıkmaz.
- Reklam, üçüncü taraf analitik, çökme raporlama SDK'sı yok. Reklam kimliği okunmaz.
- Uygulama içi dış bağlantı, satın alma veya ayarlar ekranındaki hassas işlemler **ebeveyn kapısı** arkasındadır (çocukların kolayca geçemeyeceği bir işlem, ör. yazıyla verilen çarpma sorusu).
- Profil işlemleri: ilk profil kapısız oluşturulur; yeni profil ekleme, profil silme, yaş düzenleme ve profil değiştirme (etkin profilden başka bir profile her geçiş) ebeveyn kapısından geçer, silme ayrıca onay ister. Kapısız: ad, avatar, tema/görünüm; açılışta son profilin açılması, yeni profil oluşturulunca o profile ve silme sonrası kalan profile geçiş (kapı zaten geçilmiş). Silme bütün verisini (ayarlar, turlar, rozetler, giden kutusu) kaldırır. Ebeveyn kapısı kimlik doğrulama değildir; yalnızca çocuğun yanlışlıkla geçmesini zorlaştırır.

## Dal 2 (çevrimiçi)

- Hesap anonimdir: cihazda üretilen kimlik + sunucuda rastgele kimlik. E-posta/telefon istenmez; gerekirse ebeveyn hesabı ayrı ve isteğe bağlıdır.
- Herkese açık sıralamada **yalnızca** otomatik takma ad ("Sabırlı Arı" gibi; sıfat + hayvan/bitki listesinden, birkaç kez yeniden üretilebilir), hazır avatar ve puan görünür. Serbest metin, sohbet, mesajlaşma yok.
- Küresel sıralamaya katılım ebeveyn kapısı arkasında, varsayılan **kapalı** (13 yaş altı) ve geri alınabilir.
- Sıralama yaş bandına göre ayrılır (yaş beyanına dayanır, doğum tarihi istenmez).
- Veri saklama süresi kısa tutulur (ör. haftalık tablolar 8 hafta, ham cevaplar 90 gün).
- Sunucu Türkiye'de veya KVKK yurt dışı aktarım şartları karşılanarak barındırılır; standart sözleşme kullanılırsa KVKK'ya bildirim süresi kontrol edilir.

## Yapay zekâ özellikleri

- Kullanıcıya bir yapay zekâ ile etkileşimde olduğu açıkça söylenir (Akıllı Rehber'in ilk kullanım bilgilendirmesi).
- Akıllı Rehber dini sorulara cevap vermez; fetva reddi yalnızca önceden belirlenmiş örneklerde garanti edilir, bu yüzden Rehber'de sabit kapsam notu ("yalnızca yarışma hazırlar; dini sorulara cevap vermez…") her zaman görünür.
- Yapay zekâ çıktısını **uygulama içinden bildirme** imkânı zorunludur (Google Play yapay zekâ içerik politikası): Rehber kartındaki "Yanlış anladı".
- Kişisel veri (ad, yaş, seviye, ses kaydı, cevap geçmişi) yapay zekâ servisine **hiç** gönderilmez; yalnızca `PiiScrubber`'dan geçmiş komut metni gider ve sunucuda saklanmaz.
- Akıllı Rehber'in çevrimiçi kullanımı için ebeveyn izni aranmaz (2026-12-13 kararı); ayarlardan kapatılabilir. Uygulama 13 yaş altını hedefleyen mağaza kategorilerinde yayınlanacaksa bu karar B7'de yeniden değerlendirilir.
- Avatar için fotoğraf yüklenmez; görüntü üretimi yerine hazır parçalardan seçim yapılır.

## İnceleme soruları

- [ ] Bu değişiklik yeni bir veri topluyor mu? Topluyorsa `docs/09-gizlilik-ve-magaza.md` veri envanterine eklendi mi?
- [ ] Veri cihazdan çıkıyor mu? Çıkıyorsa Dal 2'de mi ve ebeveyn onayı var mı?
- [ ] Herkese açık bir yerde serbest metin görünüyor mu? (Görünmemeli.)

## Sesli komut

ADR 0016: Dal 1'de sesli komut yayında yoktur; `INTERNET` ve `RECORD_AUDIO` izni ve konuşma tanıma paketi eklenmez (`sinir_kontrol.sh` izin beyaz listesi). Dal 2'de gömülü çevrimdışı motor gelir; her yaşta yalnızca cihaz üstü motor, yoksa mikrofon gizli (ayarla gevşetilemez). Gizlilik metninde iki ayrı madde: "Uygulama sesi kaydetmez, saklamaz, göndermez" ve işletim sistemi tanıyıcısının sesi cihaz dışına gönderebileceği, bu yüzden kullanılmadığı.
