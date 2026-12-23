/// Yapay zekâ avatarı sözleşmesinin sabitleri ve izin listeleri (B6; plan
/// §3, §5.1, §8).
///
/// Saf Dart; yalnız sözleşme modelleri kullanılır. `ilim_core` bu paketin
/// çalışma zamanı bağımlılığı olamaz; adlar `ilim_core` adlarıyla çakışmasın
/// diye `Api` ya da `Avatar...Request` biçimindedir. Metin uzunluğunun
/// Unicode karakter kümesiyle sayılması sunucunun işidir.
library;

/// İzinli kitle: yalnız 18 yaş ve üstü profiller (ADR 0023).
const String kAvatarAudienceAdults18 = 'adults18';

/// Kendini tanıtma metninin en çok karakter sayısı; aşan metin kırpılmaz,
/// reddedilir. `ilim_core` `kAvatarMaxTextChars` ile aynıdır (test).
const int kAvatarApiMaxTextChars = 200;

/// Bir yanıttaki en çok taslak sayısı.
const int kAvatarApiMaxDrafts = 3;

/// `AvatarSuggestRequest` için izin verilen alanlar.
///
/// Sözleşme testi `toJson` anahtarlarının bu kümeye tam eşit olduğunu
/// denetler; yeni alan gizlilik değerlendirmesi ister.
const Set<String> kAvatarSuggestRequestFields = {
  'text',
  'kind',
  'catalogVersion',
  'disclosureVersion',
  'processingPolicyVersion',
  'consentGrant',
  'installId',
};

/// `AvatarConsentAcceptance` için izin verilen alanlar.
const Set<String> kAvatarConsentAcceptanceFields = {
  'disclosureVersion',
  'processingPolicyVersion',
  'providerId',
  'installId',
};

/// `AvatarRevokeRequest` için izin verilen alanlar.
const Set<String> kAvatarRevokeRequestFields = {'consentGrant', 'installId'};
