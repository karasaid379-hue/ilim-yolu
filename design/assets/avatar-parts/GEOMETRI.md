# Avatar taban geometrisi (B6, onaylı küme)

Tuval 280 x 280. Koordinatlar tuval koordinatıdır. Parça SVG'lerinde ortak sarmalayıcı dönüşüm yoktur; her dosya son koordinatta çizilidir. Kaynak betikler `kaynak/` klasöründedir (bkz. `kaynak/OKUBENI.md`).

## Kişi türleri

Dört tür: `kadin`, `erkek`, `kiz`, `erkek_cocuk`. Taban (`body`, `head`) ve yüz her tür için ayrı çizilidir. Bir çizim kimliği kişi ekiyle bitiyorsa (`.kadin` gibi) yalnız o türde çizilir ve o türün ölçülerindedir.

### Yerleşim (`parcalar.json` `placements`)

Kişi eki olmayan (birden çok türde ortak) çizimler yetişkin ölçüsündedir; çocuklarda boyayıcı `p' = s·p + (dx, dy)` uygular:

| Grup (çapa) | Yetişkin | `kiz`, `erkek_cocuk` (s, dx, dy) |
|---|---|---|
| baş (`head_top`, `face_center`) | değişmez | 1 ; 0 ; 12 |
| gövde (`body`, `neck`, `hand_front`) | değişmez | 0,8 ; 28 ; 38 |

`canvas` çapalı çizimler (zemin, amblem) hiç taşınmaz.

## Sabitler (tuval koordinatı)

| Öğe | erkek | kadin | erkek_cocuk | kiz |
|---|---|---|---|---|
| Baş x | 90–190 | 94–186 | 89,5–190,5 | 93–187 |
| Baş tepe y | 46 | 46 | 58 | 58 |
| Çene y | 177,5 | 176 | 177 | 175 |
| Boyun x (üst) | 114–166 | 119–161 | 121–159 | 123–157 |
| Göz çizgisi y | 114 | 115 | 128 | 128 |
| Göz merkezleri x | 118,5 / 161,5 | 119 / 161 | 118 / 162 | 118,5 / 161,5 |
| Ağız y | 148 | 149 | 154,5 | 154,5 |

- Kıyafetler yetişkin erkek koordinatında çizilir; öteki türlere üretim sırasında `BODYMAP` (`kaynak/lib.mjs`) ile yerleştirilir ve kişi ekiyle ayrı dosya olur.
- Yetişkin yaka çizgisi y ≈ 200 (x 105–175), omuz dış ucu x 29 / 251.
- Gövde, kıyafet, başörtüsü eteği, el ve boyun aksesuarı ile bazı zeminler kutunun altına ya da yanlarına taşar. Bu bilinçlidir: çocuk yerleşiminde kenar boş kalmaz. Boyayıcı 280 x 280 kutusuna kırpar (SVG `viewBox` davranışı); baş, yüz, saç, sakal ve amblem katmanları taşmaz (`avatar_parts_test`).

## Katman sırası

background 0, headwear.back 10, hair.back 20, outfit.back 25, body 30, outfit 40, accessory.neck 45, head 50, face 60, facialHair 70, accessory.face 75, hair.front 80, headwear.front 90, accessory.head 95, accessory.hand 100. Amblem: frame 0, pattern 10, motif 20.

Onaylı kümede başörtüleri yalnız `headwear.front` katmanındadır; `headwear.back` katmanı tabloda kalır.

## Başlık ve saç

- Başörtüleri `covers: hair.front, hair.back, hair.underhat`: saç hiç çizilmez.
- Takke, bere, kasket, hasır `covers: hair.front`: ön saç yerine `<saç>.underhat[.kişi]` (`"when": "covered"`) çizilir; arka saç görünür.
- Bandana saçı kapatmaz.
- Kulaklık, kasket ve hasır şapka ile birlikte takılmaz (`incompatibleWith`).

## Renk yer tutucuları

`#FF00F1` ten, `F2` palet ana, `F3` ikincil, `F4` vurgu, `F5` saç, `F6` yüz ayrıntısı, `F7` zemin, `F8` zemin ikinci, `F9` göz beyazı. Zemin renkleri paletten gelir. Gölge, dudak, allık gibi sabit renkler SVG'ye yerleşiktir.

## Piksel sondaları

`avatar_parts_test.dart` her renk yuvası için belirli noktalarda tam yuva rengi arar. Bir çizim değiştirilirse sonda noktası yeni çizime göre yeniden seçilir.
