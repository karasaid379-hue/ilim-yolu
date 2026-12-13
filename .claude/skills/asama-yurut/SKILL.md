---
name: asama-yurut
description: İlim Yolu planındaki bir aşamayı (A0–A7 çevrimdışı, B0–B7 çevrimiçi) baştan sona yürütür. Aşamanın planını ve uygulamasını .claude/asama-ayarlari.json'da o aşamaya atanmış model ve efordaki alt ajanlara yaptırır, planı onaya sunar, kapıları çalıştırır, uygun yerlerde ultracode iş akışı önerir ve PROGRESS.md'yi günceller.
argument-hint: "[aşama kodu: A0–A7 veya B0–B7]"
disable-model-invocation: true
model: sonnet
effort: medium
---

# Aşama yürüt: $ARGUMENTS

Bu skill bir aşamayı **bitmiş, test edilmiş ve belgelenmiş** hâle getirir. Bu turda sen **yöneticisin**: planı ve kodu kendin yazmazsın; aşamaya atanmış alt ajanlara yaptırır, onayı kullanıcıdan alır, kapıları denetlersin. Kısayol yok: kapı yeşil olmadan aşama "tamam" sayılmaz.

## 1. Oku ve durumu anla

1. `CLAUDE.md`, `PROGRESS.md`, `plan/README.md` ve `.claude/asama-ayarlari.json` dosyalarını oku.
2. Aşama dosyasını bul: `plan/dal-1-cevrimdisi/$ARGUMENTS-*.md` veya `plan/dal-2-cevrimici/$ARGUMENTS-*.md`. Yoksa geçerli kodları listele ve dur.
3. Önkoşulları denetle:
   - A aşamaları: plandaki "Önkoşul" satırındaki aşamalar `PROGRESS.md` içinde `tamam`.
   - **Erken YZ hattı** (`erken_yz: true` olan B0, B5, B6; ADR 0008): B0 için A3 `tamam` yeterli; B5 için A3 ve B0; B6 için B0 (B1 yoksa yalnızca 13 yaş ve üstü profiller). Bu hatta yalnızca `backend/`, `ilim_online_*` paketleri ve `main_online.dart` değişir.
   - Diğer B aşamaları: "Dal 1 tamam mı? Evet" ve plandaki "Önkoşul" satırı. Değilse dur ve eksikleri söyle.
4. JSON'dan bu aşamanın `plan`, `uygulama`, `ozel`, `ultracode` ve `deep_research` kayıtlarını al. Kullanıcıya bir satırla söyle: "Plan: <ajan> (<model · efor>), uygulama: <ajan> (<model · efor>)".

## 2. Plan

1. `deep_research` varsa, planlamadan önce kullanıcıya bu hazır komutu göster; çalıştırıp çalıştırmamak onun kararı.
2. `ultracode.plan` varsa AskUserQuestion ile sor: "Tek planlayıcı (önerilen, daha az kullanım)" veya "Ultracode: çok açılı plan (daha sağlam, daha çok kullanım)".
3. **Tek planlayıcı:** Agent aracıyla `plan` alanındaki alt ajanı çağır. İsteme aşama kodunu, plan dosyasının yolunu, ilgili skill'leri ve "kod yazma, dosya değiştirme" kuralını yaz. Ajan hata verirse ya da modelin kullanılamadığını bildirirse `yedek_planlayici` eşlemesindeki ajanla tekrar dene ve kullanıcıya bir satırla söyle (Fable kullanım kredisi isteyebilir).
4. **Ultracode:** Workflow aracın varsa `ultracode.plan` istemini iş akışı olarak çalıştır; kullanıcının bu seçimi açık bir istektir. Araç yoksa istemi kullanıcıya göster (Pro planda `/config` → Dynamic workflows açılmalı) ve tek planlayıcıyla devam et.
5. Planı kullanıcıya 3–6 maddelik özet ve görev listesiyle sun. AskUserQuestion ile sor: "Onayla", "Değiştir" (kullanıcı neyin değişeceğini yazar), "Durdur". "Değiştir" gelirse aynı planlayıcıyı değişiklik notuyla yeniden çağır.

Plan moduna geçmek gerekmez: onay durağı bu adımdır.

## 3. Uygula

1. Onaylı planı `uygulama` alanındaki alt ajana ver. `ozel` kayıtlarındaki görevleri (ör. A2'de `CamZemin`, `IyScoreBar`, `IyStreakBadge`; A7'de performans işleri) oradaki ajana ver. Birbirine bağlı görevleri sırayla yürüt.
2. Büyük planları 3–6 görevlik parçalara böl; her parçadan sonra raporu oku, testler kırmızıysa aynı ajana düzelttir.
3. Ajan "SORU:" ile durursa soruyu AskUserQuestion ile kullanıcıya sor, cevabı ajana ilet.
4. Ajana şu kuralları da hatırlat: Dal 1'de ağ, analitik ve reklam yok; Dal 2 kodu Dal 1 paketlerine import edilmez; metinler ARB'de; yeni ekran için widget ve üç temada golden test; her kabul ölçütünün bir testi veya doğrulama adımı olur.

## 4. Kapı, inceleme ve ultracode denetimleri

1. `bash tool/kapi.sh` çalıştır. Kırmızıysa çıktıyı uygulayıcı ajana ver, düzelttir, tekrar çalıştır.
2. `kod-inceleyici` alt ajanına değişiklikleri (git diff) inceletir; "Kritik" ve "Önemli" bulguları uygulayıcıya düzelttir. İçerik veya hadis değiştiyse `icerik-denetcisi`, arayüz değiştiyse `tasarim-denetcisi` de çalışır.
3. `ultracode.denetim` doluysa, listedeki anahtarların istemlerini `ultracode_istemleri` içinden al ve AskUserQuestion (çoklu seçim) ile hangilerinin şimdi çalışacağını sor; "Hiçbiri" de geçerli. Seçilenleri Workflow aracıyla çalıştır; araç yoksa istemleri kullanıcıya ver. Bulguları uygulayıcıya düzelttir ve kapıyı tekrar çalıştır.
4. Bir iş akışı ilk kez işe yaradığında kullanıcıya `/workflows` ekranında `s` ile `.claude/workflows/` klasörüne kaydetmesini öner; sonraki aşamalarda `/<ad>` olarak çalışır.

## 5. Kayıt ve rapor

1. `PROGRESS.md` satırını güncelle: durum `tamam`, bugünün tarihi, bir cümlelik özet, kapı sonucu ve kullanılan ajanlar ("plan: planlayici-fable, uygulama: uygulayici-opus"). Aşama dışı işleri "Sonraya kalanlar"a, önemli kararları "Kararlar günlüğü"ne yaz.
2. Kullanıcıya kısa rapor ver: ne yapıldı, nasıl elle denenir (komut ve adımlar), açık kalanlar. Commit mesajı öner (`A3: profil ve ana ekran` gibi); push yapma.
