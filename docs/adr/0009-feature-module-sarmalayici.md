# 0009 · `FeatureModule` çekirdeği ve Flutter sarmalayıcısı

- **Durum:** Kabul
- **Tarih:** 2026-12-13
- **Aşama:** A0

## Bağlam

ADR 0006 genişleme noktalarının Dal 1'de baştan bulunmasını ister. `FeatureModule`; rota, ana ekran kartı ve ayar bölümü gibi Flutter türleri taşır, ancak `ilim_core` saf Dart'tır ve Flutter'a bağımlı olamaz.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| (a) Saf çekirdek `ilim_core`'da, Flutter sarmalayıcısı `ilim_features`'ta | Çekirdek saf kalır, tipler güvenli | Dal 2 arayüz paketi `ilim_features`'tan da bir şey import eder |
| (b) Her şey `ilim_core`'da, Flutter türleri yerine `Object` | Tek arayüz | Tip güvenliği kaybolur, her kullanımda dönüştürme gerekir |
| (c) Ayrı `ilim_module_api` paketi | Sınır paket düzeyinde görünür | Tek bir arayüz için fazladan paket |

## Karar

(a) seçildi.

- `ilim_core.FeatureModule`: `id`, `leaderboardSources`, `intentParser`, `init(ModuleContext)`.
- `ilim_features.UiFeatureModule implements FeatureModule`: `routes`, `homeCards`, `settingsSections`.
- `bootstrap` `List<UiFeatureModule>` alır.
- **Dal 2 istisnası:** `ilim_online_features`, `ilim_features` paketinden yalnızca `package:ilim_features/module_api.dart` dosyasını import eder. Bu kural B1'de `tool/sinir_kontrol.sh`'a eklenir.

ADR 0006'daki "Dal 2 yalnızca `ilim_core` arayüzlerine bağımlıdır" kuralı bu dar istisnayla birlikte okunur.

## Ek (B5, 2026-12-19): genişleyen `module_api.dart` yüzeyi

B5'te Akıllı Rehber'in çevrimiçi anlaması (ADR 0023, ADR 0024) profil bilgisine ve Dal 1'in tur ipucu kuralına ihtiyaç duydu. Yüzeye şu türler eklendi; hepsi salt okunurdur ve Dal 1 davranışını değiştirmez:

- **`ModuleProfile`** (`key`, `age`): etkin profilin modüllere açılan görünümü. Ad, avatar, tercih ve iç kimlik içermez; `toString` değer yazmaz. `key` profil başına ayar için kullanılır ve oluşturulma anını içerir (silinen profilin ayarı aynı yerel kimlikle açılan yeni profile geçmez).
- **`moduleProfileProvider`**, **`moduleDeviceProfileNamesProvider`**: widget tarafı için Riverpod sağlayıcıları. Profil adları yalnız cihazdaki kişisel bilgi temizleyicisinde kullanılır, cihazdan çıkmaz.
- **`moduleDeviceProfilesProvider`**: cihazdaki **bütün** profillerin `ModuleProfile` görünümü (`key`, `age`; ad yok). Dal 2, yaşı 18'in altına düşen ya da bilinmez olan profillerin (etkin olmasa da) çevrimiçi anlama onayını silmek için okur (ADR 0023 §1). Salt okunurdur; Dal 1 ekranları kullanmaz.
- **`ModuleProfileReader`**: widget dışında (ayrıştırıcıda) aynı bilgiyi okumak için arayüz (`activeProfile()`, `deviceProfileNames()`, `deviceProfiles()`). Uygulamanın Riverpod'dan okuyan gerçeklemesi (`ProviderModuleProfileReader`) Dal 2'ye açılmaz.
- **`ProfileAwareIntentParser implements IntentParser`**: profil bilgisine ihtiyaç duyan modül ayrıştırıcısı. Uygulama, modülün ayrıştırıcısını Rehber'e bağlarken `attachProfiles(reader)` çağırır. `IntentParser`, `QuizIntent` ve `IntentValidator` değişmedi.
- **`AssistantNote`**, **`NotedParseResult`**, **`NoteAwareIntentParser implements IntentParser`** (2026-12-20, ADR 0023 §9): isteğe bağlı not kanalı. Not ileten ayrıştırıcı `parseWithNotes` ile sonucun yanında sabit not türleri (şimdilik yalnız `childSignal`) döndürür; Rehber kartın altında Dal 1 ARB'sindeki metni gösterir. Modül metin göndermez; arayüzü uygulamayan ayrıştırıcıda ve modül yokken not yoktur.
- **`hasExplicitRoundCue`** (`ilim_core`): metinde açık bir tur isteği ("soru sor", "yarışma" vb.) olup olmadığı. Dal 1'in kural tabanlı ayrıştırıcısı ve Dal 2'nin alan düzeyinde birleştirme kuralı (ADR 0024 §8) aynı listeyi kullanır; liste tek yerde yaşar.

Ayar bölümü sözleşmesi de netleşti: `SettingsSectionBuilder`, o profilde görünmeyecek bölüm için **boyutu sıfır** bir widget döndürür (ör. 18 yaş altı profilde çevrimiçi anlama bölümü); profil ekranı görünmeyen bölümün arkasına boşluk eklemez. Bu davranış Dal 1 profil ekranı testinde ("bölüm var ama görünmez") sabitlenmiştir.

Bu türler değişirse Dal 2 etkilenir; `module_api.dart` dışa verdiği adları `show` listesiyle sınırlar.

## Ek (B6, 2026-12-22): `AvatarTabModule`

Avatar seçicisine sekme eklemek isteyen modül, `UiFeatureModule`'e ek olarak `AvatarTabModule` uygular. `UiFeatureModule` sözleşmesi değişmedi.

- `IyAvatarExtraTab? avatarTab(BuildContext, AvatarTabRequest)`: bu istekte sekme yoksa `null`.
- `AvatarTabRequest`: `age`, `profileId`, `profileKey` (`ModuleProfile.key` biçimi; yeni profilde `null`), `selected`, `onSelected`. Ad taşımaz. `onSelected` yalnız forma yazar; kayıt Kaydet ile olur.
- `module_api.dart` ayrıca `AvatarSource`, `BuiltInAvatar`, `ComposedAvatar` ve `IyAvatarExtraTab` türlerini dışa verir.
- Yaş koşulu modülün işidir; `OnlineAvatarModule` 18 altında, yaşı bilinmeyen ve kaydedilmemiş profilde `null` döndürür. Ayar bölümü de 18 altında boyutu sıfır döner. Dal 1'de bu arayüzü uygulayan yoktur; sekme görünmez.
- `String? avatarTabNote(BuildContext, AvatarTabRequest)`: sekme henüz gösterilemiyorsa yerine yazılacak açıklama. Yeni profil ekranı "Yakında" satırı yerine bunu gösterir; `OnlineAvatarModule` yalnız 18+ ve kaydedilmemiş profilde döndürür (onay profile bağlı olduğundan sekme kayıttan sonra açılır), ağ çağrısı yapmaz.

## Sonuçlar

- Çekirdek arayüz Flutter olmadan sınanabilir; sunucu tarafı da kullanabilir.
- `module_api.dart` dışa verdiği türlerle Dal 2'ye açık yüzeyi tanımlar; buradaki değişiklik Dal 2'yi etkiler.
- Gerekirse sarmalayıcı ileride ayrı pakete taşınabilir; yalnızca import yolu değişir.
