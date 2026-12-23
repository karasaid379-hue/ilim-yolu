import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

Set<AvatarPiiCategory> pii(String text) => AvatarPiiRules.findCategories(text);

/// [text] kişisel bilgi olarak yakalanmalı ([category] dahil).
void expectPii(String text, AvatarPiiCategory category) {
  expect(
    pii(text),
    contains(category),
    reason:
        'beklenen ${category.name}, bulunan ${pii(text).map((e) => e.name)}',
  );
}

/// [text] hiçbir kişisel bilgi kategorisine takılmamalı.
void expectNoPii(String text) {
  expect(
    pii(text),
    isEmpty,
    reason: 'beklenmeyen ${pii(text).map((e) => e.name)}',
  );
}

/// [text] hassas (din, etnik köken, avatar tercihi) olarak yakalanmalı.
void expectSensitive(String text, AvatarSensitiveCategory category) {
  expect(
    findSensitiveCategories(text),
    contains(category),
    reason: 'beklenen ${category.name}',
  );
}

void expectNotSensitive(String text) {
  expect(findSensitiveCategories(text), isEmpty);
}

/// Aynı sözcüğü İ/I/ı/i büyük-küçük varyasyonlarıyla üretir.
List<String> caseVariants(String text) => {
  text,
  trLower(text),
  trUpper(text),
  text.replaceAll('ı', 'I').replaceAll('i', 'İ'),
  text.replaceAll('I', 'ı').replaceAll('İ', 'i'),
}.toList();
