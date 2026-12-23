# Mimari karar kayıtları (ADR)

Önemli bir teknik karar verildiğinde buraya kısa bir kayıt eklenir. Dosya adı: `NNNN-kisa-baslik.md`. Bir karar değişirse eski kayıt silinmez; durumu "Yerini aldı: NNNN" yapılır.

| No | Karar | Durum |
|---|---|---|
| [0001](0001-monorepo-pub-workspace.md) | Tek depo, Dart pub workspace | Kabul |
| [0002](0002-riverpod-ve-go-router.md) | Riverpod 3 ve go_router | Kabul |
| [0003](0003-yerel-veritabani-drift.md) | drift + sqlite3; ayrı içerik ve kullanıcı veritabanları | Kabul |
| [0004](0004-sunucu-serverpod-postgresql.md) | Dal 2 sunucusu: Serverpod 4.2.0 + PostgreSQL (gömülü PG ile geliştirme, harici PG ile staging/üretim) | Kabul (barındırma ve KVKK: 0020) |
| [0005](0005-ses-flutter-soloud.md) | Ses motoru: flutter_soloud | Kabul |
| [0006](0006-dal-siniri-ve-genisleme-noktalari.md) | İki dalın ayrılması ve genişleme noktaları | Kabul |
| [0007](0007-akilli-rehber.md) | Akıllı Rehber: niyet sözleşmesi ve değiştirilebilir yapay zekâ sağlayıcısı | Kabul (şema maddesi: 0015) |
| [0008](0008-erken-yz-hatti.md) | Erken YZ hattı: B0, B5 ve isteğe bağlı B6, A3'ten sonra | Kabul |
| [0009](0009-feature-module-sarmalayici.md) | `FeatureModule` çekirdeği ve Flutter sarmalayıcısı | Kabul |
| [0010](0010-yerellestirme-paketi.md) | Yerelleştirme ayrı pakette: `ilim_l10n` | Kabul |
| [0011](0011-material-ui.md) | Material bileşenleri `material_ui` paketinden | Kabul |
| [0012](0012-yaml-ve-yerlesik-json-schema.md) | YAML soru kaynağı ve yerleşik JSON Schema doğrulayıcı | Kabul |
| [0013](0013-content-db-sozlesmesi.md) | content.db paket sözleşmesi | Kabul |
| [0014](0014-svg-kod-uretici.md) | SVG için kod üretici (`tools/svg_kod`); avatar uzantı yuvası | Kabul |
| [0015](0015-niyet-semasi-v3.md) | Akıllı Rehber niyet şeması v3 | Kabul |
| [0016](0016-sesli-komut.md) | Sesli komut: Dal 1'de paket yok, Dal 2'de gömülü motor | Kabul |
| [0017](0017-okuma-suresi-ve-sesli-okuma.md) | Okuma süresi (uzunluğa bağlı, 3–20 sn) ve sesli okuma | Kabul |
| [0018](0018-ses-eklentileri.md) | Ses, ses oturumu ve metin okuma eklentileri; `flutter_soloud > http` dar istisnası | Kabul |
| [0019](0019-dal-2-bagimlilik-cozumlemesi-ve-paket-yerlesimi.md) | Dal 2 bağımlılık çözümlemesi ve paket yerleşimi (`backend/` ayrı kök, `ilim_online_client`, sürüm sabitleme) | Kabul |
| [0020](0020-barindirma-kvkk-ve-veri-yasam-dongusu.md) | Barındırma, KVKK ve veri yaşam döngüsü | Önerildi (danışman onayı bekliyor; üretime dağıtım kapalı) |
| [0021](0021-sunucu-hakemligi-puan-guvenligi-ve-turev-tablolar.md) | Sunucu hakemliği, puan güvenliği ve türev sıralama tabloları | Kabul (B2 öncesi zorunlu tasarım) |
| [0022](0022-rehber-llm-saglayicisi.md) | Akıllı Rehber için yapay zekâ sağlayıcısı: Gemini 4 Hydrogen (generateContent; ücretsiz katman yalnız geliştirme) | Kabul (geliştirme); canlı kullanım yayın engelli; ölçüm ve ana yolda yerini 0026 aldı |
| [0023](0023-cevrimici-anlama-kapisi.md) | Çevrimiçi anlama kapısı: yalnız 18 yaş ve üstü (2026-12-13 "ebeveyn izni yok" kararının yerini alır) | Kabul |
| [0024](0024-rehber-cevrimici-calisma-kurallari.md) | Akıllı Rehber çevrimiçi anlama: çalışma kuralları (sözleşme, durum kodları, sınırlar, harcama, birleştirme) | Kabul |
| [0025](0025-kendi-sunucumuzda-acik-model.md) | Akıllı Rehber canlı sağlayıcısı: kendi sunucumuzda açık model (Qwen 3.8 27B, OpenAI uyumlu uç; bilgilendirme sürüm 2) | Önerildi (production kilitli); ölçüm ve ana yolda yerini 0026 aldı |
| [0026](0026-rehber-saglayici-claude-haiku.md) | Akıllı Rehber çevrimiçi anlama sağlayıcısı: Claude Haiku 5.5 (Anthropic Messages API; bilgilendirme sürüm 3) | Kabul (geliştirme ve ölçüm); staging ve production kilitli |
| [0027](0027-yapay-zeka-avatari.md) | Yapay zekâ avatarı: parçalar ve hassas tercihler cihazda, sunucuda yalnız kimlik önerisi; imzalı onay | Kabul (geliştirme); gerçek trafik kilitli |
| [0028](0028-icerik-kapisi-ve-manifest-v2.md) | İçerik kapısı: kaynak kaydı, onay ve benzerlik kuralları, yayın eşikleri, manifest v2, `verify-pack` | Kabul |
| [0029](0029-karma-kitle-yas-derecelendirme-ve-kids.md) | Karma kitle ve Families denetimi, yaş derecelendirme taslağı, Kids Category karşılaştırması | Önerildi (Kids kararı B7) |

ADR 0020 kesinleşince (danışman onayı ve araştırma sonrası) durumu "Kabul" olarak güncellenir. B5 denetim listesi: [`docs/denetim/b5-cevrimici-anlama-kapisi.md`](../denetim/b5-cevrimici-anlama-kapisi.md).

## Şablon

```markdown
# NNNN · Başlık

- **Durum:** Önerildi | Kabul | Reddedildi | Yerini aldı: NNNN
- **Tarih:** YYYY-AA-GG
- **Aşama:** A0 … B7

## Bağlam
Hangi sorun, hangi kısıtlar?

## Seçenekler
| Seçenek | Artı | Eksi |

## Karar
Ne seçildi ve neden?

## Sonuçlar
Kolaylaşanlar, zorlaşanlar, geri dönüş yolu.
```
