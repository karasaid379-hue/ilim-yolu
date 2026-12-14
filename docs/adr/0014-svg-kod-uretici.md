# 0014 · SVG için kod üretici (`tools/svg_kod`)

- **Durum:** Kabul
- **Tarih:** 2026-12-14
- **Aşama:** A2

## Bağlam

Tasarımdaki 16 avatar ve motifler SVG olarak gelir. Planlanan `flutter_svg` paketi çalışma zamanında `http` paketine bağlıdır (ağdan SVG getirme kodu için). Dal 1 paketlerinde ağ yoktur ve geçişli bağımlılık denetimi (`tool/sinir_gecisli.dart`) `http` yüzünden kırılır. Dal 1'in ağ kodundan arınmış olması bir ürün ilkesidir; paketin ağ özelliğini kullanmamak yetmez.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| `flutter_svg` | Hazır, yaygın | `http` getirir, sınır kapısını kırar |
| Varlık olarak `.svg` + elle ayrıştırıcı | Bağımlılık yok | Ayrıştırıcıyı biz yazar ve sürdürürüz |
| SVG'den Dart çizici kodu üretmek (geliştirme sırasında) | Çalışma zamanında SVG paketi yok, ağ yok, çizim saf `Canvas` | Üretilen kod depoda durur; güncelliği denetlenmeli |

## Karar

- `tools/svg_kod` (workspace üyesi) SVG dosyalarından Dart çizici kodu üretir. `vector_graphics_compiler` yalnızca bu araçtadır; uygulamaya bağımlılık olarak girmez.
- Üretilen kod depoya girer: `packages/ilim_ui/lib/src/avatars/generated/*.g.dart` (16 avatar ve `index.g.dart`). Çıktı deterministiktir; başlıkta kaynak dosya ve atıf satırı bulunur.
- `tool/svg_kontrol.sh` üretilen kodun güncel olduğunu denetler ve `tool/kapi.sh` içindedir.
- Çalışma zamanında `flutter_svg` yoktur. CLAUDE.md ve `docs/01-mimari.md` bu doğrultuda güncellendi.
- Elle çizilen motifler (Nur yıldızı, faset yıldız, hatem, Oyun deseni, Modern filigranı) `CustomPainter` olarak yazılır ve geometri testleri vardır.

### Avatar uzantı yuvası (B6)

Çevrimdışı kullanıcı 16 yerleşik avatardan birini seçer. Çevrimiçinde avatar yapay zekâyla üretilebilir (B6); A2 yalnızca uzantı noktasını hazırlar:

- `IyAvatar` sealed bir `AvatarSource` alır: `BuiltInAvatar(AvatarId)` veya `ImageAvatar(ImageProvider)`.
- `IyAvatarPicker` isteğe bağlı `extraTabBuilder` yuvası taşır. Dal 1'de `null`, yani ek sekme gizlidir. B6 yuvayı `UiFeatureModule` üzerinden doldurur.
- Dal 1 üretim kodunda ağ çağrısı ve Dal 2 importu yoktur.

## Sonuçlar

- SVG kaynağı değişince `dart run tools/svg_kod/bin/svg_kod.dart` ile kod yeniden üretilir; unutulursa kapı kırmızı olur.
- Üretilen dosyalar `dart format` dışındadır (`// dart format off`) ve elle düzenlenmez.
- `vector_graphics_compiler` sürümü pub.dev'den doğrulandı (`^1.3.8`, `http` bağımlılığı yok).
