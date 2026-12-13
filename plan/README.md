# Plan: iki ana dal, aşamalı ilerleme

İlim Yolu iki ana dalda geliştirilir. Dallar birbirini etkilemez; her dal kendi içinde aşamalarla ilerler ve her aşama sonunda uygulama çalışır durumdadır.

```mermaid
flowchart LR
  subgraph D1[Dal 1 – Çevrimdışı]
    A0[A0 İskelet] --> A1[A1 İçerik hattı]
    A0 --> A2[A2 Tasarım sistemi]
    A1 --> A3[A3 Profil + ana ekran + Akıllı Rehber]
    A2 --> A3
    A3 --> A4[A4 Yarışma motoru]
    A4 --> A5[A5 Sonuç + cihaz sıralaması]
    A4 --> A6[A6 Ses + erişilebilirlik]
    A5 --> A7[A7 Test + mağaza]
    A6 --> A7
  end
  subgraph D2[Dal 2 – Çevrimiçi]
    B0[B0 Sunucu + veritabanı] --> B1[B1 Hesap + ebeveyn onayı]
    B1 --> B2[B2 Tur yükleme + sunucu puanı]
    B2 --> B3[B3 Küresel sıralamalar]
    B0 --> B4[B4 Paket güncelleme]
    B0 --> B5[B5 Akıllı Rehber çevrimiçi + açıklamalar]
    B1 --> B6[B6 YZ avatar]
    B0 -.-> B6
    B3 --> B7[B7 İzleme + yayın]
    B4 --> B7
    B5 --> B7
    B6 --> B7
  end
  A7 ==> B0
  A3 -. erken YZ hattı .-> B0
```

## Kurallar

1. **Dal 2, Dal 1 bitmeden başlamaz.** A7 tamamlanınca Dal 1 tek başına yayınlanabilir bir uygulamadır. **İstisna, erken YZ hattı (ADR 0008):** hoca sunumu için B0, B5 ve isteğe bağlı B6 (13 yaş ve üstü), A3 tamamlanınca A4–A7 ile paralel yürüyebilir. Bu hat yalnızca `backend/`, `ilim_online_*` paketleri ve `main_online.dart`'a dokunur; Dal 1 yayını `main_offline` ile çıkar.
2. **Dal 2 yalnızca ekler.** Dal 1 paketlerine dokunan bir değişiklik gerekiyorsa bu bir Dal 1 hatası/eksiğidir: önce Dal 1'de ayrı bir düzeltme olarak yapılır, kapıdan geçer, sonra Dal 2 devam eder.
3. **Her aşama:** önkoşulları denetle → planı özetle → küçük adımlarla uygula → test yaz → `/kapi-kontrol` → `kod-inceleyici` → `PROGRESS.md` güncelle.
4. **Paralel çalışma:** A1 ile A2, A5 ile A6, B4 ile B1–B3 paralel yürüyebilir; erken YZ hattı A4–A7 ile paralel yürür. Aynı paketi değiştiren iki aşamayı aynı anda yapmayın.
5. **İçerik ekibi** kod aşamalarından bağımsız olarak `content/` altında soru yazar; A1'den sonra her gün `dart run tools/icerik_cli/bin/icerik_cli.dart validate` ile kontrol eder.

## Model, efor ve ultracode (otomatik)

`/asama-yurut <kod>` eşlemeyi `.claude/asama-ayarlari.json`'dan okur: planı ve uygulamayı aşağıdaki alt ajanlara yaptırır, planı onayınıza sunar, aşama sonunda uygun ultracode denetimlerini seçmeniz için sorar. Elle `/model` veya `/effort` değiştirmeniz ve plan moduna geçmeniz gerekmez. Yönetici tur Sonnet · medium çalışır; ağır iş alt ajanlarda.

| Aşama | Plan | Uygulama | Ultracode ve araştırma |
|---|---|---|---|
| A0 | Opus · high | Sonnet · medium | – |
| A1 | Opus · high | Sonnet · high | uygulamadan sonra soru dosyalarının toplu denetimi |
| A2 | Opus · high | Sonnet · medium; CamZemin, IyScoreBar, IyStreakBadge: Opus · high | uygulamadan sonra ekran–tasarım karşılaştırması, test düzeltme döngüsü |
| A3 | Fable · xhigh | Opus · high | isteğe bağlı çok açılı plan; ayrıştırıcı düzeltme döngüsü, ekran–tasarım karşılaştırması |
| A4 | Fable · xhigh | Opus · high | isteğe bağlı çok açılı plan; puanlama vektörleri döngüsü, ekran–tasarım karşılaştırması |
| A5 | Opus · medium | Sonnet · medium | – |
| A6 | Opus · medium | Sonnet · high | uygulamadan sonra erişilebilirlik denetimi |
| A7 | Opus · high | Sonnet · medium; performans: Opus · high | yayın öncesi hata taraması, kararsız test avı, test döngüsü |
| B0 (erken YZ) | Opus · high | Sonnet · high | planlamadan önce /deep-research (barındırma ve KVKK) |
| B1 | Opus · high | Opus · high | uygulamadan sonra uç nokta güvenlik denetimi |
| B2 | Fable · xhigh | Opus · high | isteğe bağlı çok açılı plan; güvenlik denetimi, puanlama vektörleri |
| B3 | Opus · high | Sonnet · medium | – |
| B4 | Opus · medium | Sonnet · medium | – |
| B5 (erken YZ) | Fable · xhigh | Opus · high | isteğe bağlı çok açılı plan; değerlendirme setini 300 örneğe çıkarma, YZ güvenlik denetimi |
| B6 (erken YZ) | Opus · high | Sonnet · high | – |
| B7 | Opus · medium | Sonnet · medium | yayın öncesi güvenlik taraması; /deep-research (mağaza çocuk kuralları) |

Fable kullanım kredisi isteyebilir; kullanılamazsa plan otomatik olarak Opus · xhigh ile yazılır. Ultracode iş akışları her seferinde size sorulur; Pro planda önce `/config` → Dynamic workflows açılmalıdır. Hazır istemler: `prompts/00-baslangic.md`.

## Aşama dosyalarının yapısı

Her dosyada: Amaç · Önkoşul · İlgili skill'ler · Kapsam · Kapsam dışı · Teslim edilecekler · Kabul ölçütleri · Kapı · Claude Code istemi · Riskler.

İstemi iki yoldan kullanabilirsiniz:
- `/asama-yurut A3` (önerilen: skill dosyayı okur, önkoşulları ve kapıları yönetir)
- veya aşama dosyasındaki "Claude Code istemi" bloğunu kopyalayıp yapıştırın.

## Bitti tanımı (her aşama için)

- Kabul ölçütlerinin her biri bir testle veya yazılı bir doğrulama adımıyla karşılanmış.
- `bash tool/kapi.sh` yeşil; çevrimdışı gerileme testi (A3'ten sonra) yeşil.
- Yeni metinler ARB'de, yeni ekranlar üç temada golden testli.
- `PROGRESS.md` güncel; kararlar günlüğe yazılmış.
