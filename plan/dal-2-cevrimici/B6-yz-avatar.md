# B6 · Yapay zekâ avatarı

**Amaç:** Kullanıcının kendini birkaç cümleyle anlatmasından, ona uygun bir avatarın **hazır parçalardan** oluşturulması. Görüntü üretimi ve fotoğraf yok.

**Önkoşul:** B1; **veya** erken YZ hattında B0 (ADR 0008). Erken hatta yalnızca 13 yaş ve üstü profiller; 13 yaş altı B1'deki ebeveyn onayıyla açılır.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-sonnet` (Sonnet · high). **Erken YZ hattı:** A3 tamam olunca başlayabilir.

**İlgili skill'ler:** `yz-guvenligi`, `cocuk-gizliligi`, `tasarim-sistemi`.

## Kapsam

1. Avatar parça kütüphanesi (`ilim_ui`): karakter parçaları (yüz, ten rengi, saç/başörtüsü/takke, kıyafet, aksesuar) ve amblem parçaları (motif, renk, desen). Parçalar `design/assets/avatars/` stiline uygun vektörler; lisans kaydı.
2. Sunucu uç noktası `avatar.suggest`: metin → katı şemalı parametreler (`{"tur":"karakter","bas":"basortusu","renk":"turkuaz",...}`); 3 öneri döner. Şema dışı değer reddedilir.
3. Uygulama: "Kendini anlat" ekranı (en çok 200 karakter, kişisel bilgi uyarısı), önerilerden seçim, elle düzenleme; çevrimdışıyken yalnızca elle oluşturma.
4. Güvenlik: metin modele gönderilmeden önce kişisel bilgi (telefon, adres, okul adı) ayıklanır; çıktı yalnızca parametredir.

## Kabul ölçütleri

- [ ] Şema testleri; uygunsuz istekte varsayılan nötr öneriler.
- [ ] Avatar cihazda çiziliyor, ağ yokken mevcut avatar bozulmuyor.
- [ ] Kişisel bilgi ayıklama testleri.

## Kapı

`bash tool/kapi.sh` + sunucu testleri.

## Claude Code istemi

```
/asama-yurut B6
```
