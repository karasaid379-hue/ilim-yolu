import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

/// Korumalardan önce metin normalleştirmesi (kod incelemesi küçük 2).
void main() {
  test('biçim karakterleri silinir (sıfır genişlikli boşluk, yumuşak tire, '
      'yön işareti, BOM)', () {
    expect(normalizeAssistantText('0500​000 00 01'), '0500000 00 01');
    expect(normalizeAssistantText('na­maz‍dan'), 'namazdan');
    expect(normalizeAssistantText('﻿soru‏ sor'), 'soru sor');
  });

  test('tam genişlikli ve Arapça-Hint rakamlar ASCII olur', () {
    expect(normalizeAssistantText('０５００ ０００ ００ ０１'), '0500 000 00 01');
    expect(normalizeAssistantText('٠٥٠٠ ۰۰۰'), '0500 000');
    expect(normalizeAssistantText('ａ＠ｅｘａｍｐｌｅ．ｃｏｍ'), 'a@example.com');
    expect(normalizeAssistantText('iki　kelime'), 'iki kelime');
  });

  test('birleşik yazılmış Türkçe harfler birleştirilir (NFD → NFC)', () {
    expect(normalizeAssistantText('şükrü ğün'), 'şükrü ğün');
    expect(normalizeAssistantText('İstanbul'), 'İstanbul');
    expect(normalizeAssistantText('rûkn'), 'rûkn');
    expect(normalizeAssistantText('ÇOCUK'), 'ÇOCUK');
  });

  test('sıradan metin değişmez', () {
    const text = 'Bana namazdan 20 kolay soru sor, lütfen.';
    expect(normalizeAssistantText(text), text);
    expect(normalizeAssistantText('çğıöşü ÇĞİÖŞÜ âîû'), 'çğıöşü ÇĞİÖŞÜ âîû');
  });
}
