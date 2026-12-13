---
name: kod-inceleme
description: İlim Yolu'na özel kod incelemesi yapar; mevcut değişiklikleri (git diff) Dart/Flutter, Riverpod, drift, Serverpod, çevrimdışı/çevrimiçi sınırı, çocuk gizliliği, erişilebilirlik ve içerik kurallarına göre denetler ve bulguları önem sırasıyla raporlar. Birleştirme öncesi veya kullanıcı "kodu incele" dediğinde kullan.
argument-hint: "[isteğe bağlı: dal adı veya dosya yolu]"
disable-model-invocation: true
---

# Kod incelemesi

1. İncelenecek değişikliği belirle: argüman verildiyse o dal/dosya, yoksa `git diff --merge-base main` (yoksa `git diff HEAD`).
2. `docs/12-kod-inceleme-kontrol-listesi.md` dosyasını oku.
3. `kod-inceleyici` alt ajanına değişikliği ve kontrol listesini ver; içerik/hadis dosyası değiştiyse `icerik-denetcisi` alt ajanını da çalıştır.
4. Bulguları birleştir, tekrarları ayıkla ve şu biçimde raporla:

```
## Kod incelemesi: <kapsam>
Özet: <1-2 cümle>

### Kritik (birleştirme engeli)
- [dosya:satır] Sorun. Neden önemli. Önerilen düzeltme.

### Önemli
- ...

### Küçük / öneri
- ...

### İyi yapılmış
- ...
```

Kritik örnekleri: Dal 1'de ağ/analitik kodu, Dal 2 importu, istemcide gizli anahtar, puanı istemcinin belirlediği sunucu uç noktası, kaynaksız dini içerik, çocuk verisinin cihazdan çıkması, testsiz puanlama değişikliği.

Kullanıcı isterse kritik ve önemli bulguları düzelt, sonra `/kapi-kontrol` çalıştır.

## Büyük değişikliklerde

Değişen dosya sayısı 30'u geçiyorsa kullanıcıya bu hazır istemi öner (çalıştırmak onun kararı; Pro planda `/config` → Dynamic workflows açık olmalı):

`ultracode: bu daldaki değişen her dosyayı docs/12-kod-inceleme-kontrol-listesi.md'ye göre incele, her dosyanın bulgularını ikinci bir ajanla doğrulat, sonra tek ve önem sırasına göre dizilmiş bir özet ver. Kod değiştirme. Tarama ajanları sonnet, doğrulama ajanları opus olsun.`
