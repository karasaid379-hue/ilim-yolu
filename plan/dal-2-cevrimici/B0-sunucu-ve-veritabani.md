# B0 · Sunucu ve veritabanı

**Amaç:** Çevrimiçi özelliklerin temeli olan Serverpod sunucusu, PostgreSQL ve ortak sözleşme paketi. Dal 1'e dokunmadan eklenir.

**Önkoşul:** Dal 1 tamam (A7) **veya** erken YZ hattı için A3 tamam (ADR 0008). Erken hatta yalnızca `backend/` ve `ilim_online_*` paketleri değişir.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-sonnet` (Sonnet · high). **Ultracode ve araştırma:** planlamadan önce /deep-research (barındırma ve KVKK) (istemler `.claude/asama-ayarlari.json`). **Erken YZ hattı:** A3 tamam olunca başlayabilir.

**İlgili skill'ler:** `cevrimdisi-sinir`, `cocuk-gizliligi`.

## Kapsam

1. `backend/ilim_server` (Serverpod 4.x; sürümü serverpod.dev'den doğrula) + Docker Compose ile yerel PostgreSQL. Ortamlar: `development`, `staging`, `production`; gizli bilgiler ortam değişkeninden, depoda yok.
2. `packages/ilim_online_contracts`: saf Dart DTO'lar (`RoundUploadDto`, `AnswerDto`, `LeaderboardPageDto`, `NicknameDto`, `PackManifestDto`) ve doğrulama yardımcıları. Puanlama için `ilim_core` bağımlılığı (sunucu aynı formülü kullanır).
3. Veritabanı şeması v1 (göçlerle): `accounts`, `devices`, `rounds_raw` (yalnızca eklenir), `round_answers_raw`, `weekly_scores` (hücre bazlı toplamlar), `fastest_runs`, `nicknames`, `consents`, `pack_releases`, `audit_log`. Skor tablolarında istemcinin yazabildiği senkron modları kullanılmaz.
4. Uç noktalar (iskelet + test): `health`, `version` (en düşük desteklenen uygulama sürümü).
5. Barındırma kararı (ADR): KVKK açısından Türkiye'de veya yurt dışı aktarım şartlarını karşılayan bir sağlayıcı; yedekleme ve geri yükleme planı.
6. CI: sunucu testleri (Docker'lı PostgreSQL ile) ve sözleşme testleri.

## Kapsam dışı

Hesaplar (B1), tur yükleme (B2), uygulama tarafı ekranlar.

## Kabul ölçütleri

- [ ] `docker compose up` + sunucu yerelde ayağa kalkıyor; `health` 200.
- [ ] Göçler boş veritabanında sıfırdan çalışıyor; geri alma (rollback) notu var.
- [ ] `ilim_online_contracts` testleri; `ilim_core` puan fonksiyonu sunucudan çağrılabiliyor (test).
- [ ] `bash tool/sinir_kontrol.sh` hâlâ yeşil (Dal 1 paketleri değişmedi).
- [ ] Çevrimdışı gerileme testi yeşil.

## Kapı

`bash tool/kapi.sh` + sunucu testleri.

## Claude Code istemi

```
/asama-yurut B0
Ek not: Serverpod'un güncel belgelerini kontrol et (proje oluşturma, göçler, test ortamı).
Gizli bilgileri .env dosyasına koy, .env'yi commit etme; örnek olarak .env.example oluştur.
```

## Riskler

- Serverpod sürüm farkları: oluşturulan proje şablonunu esas al.
- Öğrenci bütçesi: barındırma maliyetini `docs/11-kapasite-plani.md` ile karşılaştır.
