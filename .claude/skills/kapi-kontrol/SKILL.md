---
name: kapi-kontrol
description: İlim Yolu deposunda bütün kalite kapılarını çalıştırır (biçim, statik analiz, testler, Dal 1→Dal 2 import yasağı, içerik doğrulama, çevrimdışı gerileme) ve sonucu tek tabloda raporlar. Bir aşamayı bitirmeden, commit veya birleştirme öncesinde kullan.
disable-model-invocation: true
---

# Kapı kontrolü

Kapılar kırmızıyken aşama bitmiş sayılmaz. Kapıyı geçmek için testleri zayıflatma, atlama veya `// ignore` ile susturma.

## Çalıştır

```bash
bash tool/kapi.sh
```

Betik sırasıyla şunları yapar ve ilk hatada durmaz, hepsini raporlar:

1. **Biçim:** `dart format --output=none --set-exit-if-changed .`
2. **Analiz:** `dart analyze --fatal-infos`
3. **Testler:** her paket için `dart test` veya `flutter test` (golden testler dahil)
4. **Sınır:** `bash tool/sinir_kontrol.sh` (Dal 1 paketlerinde Dal 2 importu, `http`/`dio`/`firebase`/analitik paketleri yasak)
5. **İçerik:** `dart run tools/icerik_cli/bin/icerik_cli.dart validate` (A1'den sonra; şema, benzersiz kimlik, kaynak ve durum alanları)
6. **Çevrimdışı gerileme:** `apps/ilim_yolu` içinde `flutter test integration_test/offline_smoke_test.dart` (A3'ten sonra). Bu test ağ izinleri olmadan ana akışı (profil → tur → sonuç) dener.

Henüz yazılmamış bir adım (ör. A0'da içerik doğrulayıcı) "atlandı (aşama X'te gelecek)" olarak raporlanır; hata sayılmaz.

## Raporla

Sonucu şu tabloyla ver:

| Kapı | Sonuç | Ayrıntı |
|---|---|---|
| Biçim | ✅ / ❌ | değişmesi gereken dosya sayısı |
| Analiz | ✅ / ❌ | hata/uyarı sayısı ve ilk 5'i |
| Testler | ✅ / ❌ | geçen/kalan, başarısız testlerin adları |
| Sınır | ✅ / ❌ | ihlal eden import satırları |
| İçerik | ✅ / ❌ / atlandı | hatalı soru kimlikleri |
| Çevrimdışı gerileme | ✅ / ❌ / atlandı | |

Kırmızı kapı varsa en olası nedeni ve düzeltme adımını yaz; kullanıcı isterse düzelt.
