import 'dart:io';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/prompt/prompt_builder.dart';
import 'package:ilim_server/src/avatar/pipeline/pre_send_check.dart';
import 'package:test/test.dart';

import '../../support/avatar_fixture.dart';

void main() {
  late PreSendCheck check;
  setUpAll(() async {
    check = PreSendCheck(await buildAvatarTextGuard());
  });

  // `PromptBuilder.build` ile aynı biçim.
  String block(String text, {String id = '0123456789abcdef'}) =>
      '<<<VERI-$id>>>\n${PromptBuilder.sanitize(text)}\n<<<SON-$id>>>';

  test('biçim PromptBuilder kaynağıyla aynıdır', () async {
    final source = await File(
      'lib/src/assistant/prompt/prompt_builder.dart',
    ).readAsString();
    expect(
      source,
      contains(r"'<<<VERI-$id>>>\n${sanitize(cleanText)}\n<<<SON-$id>>>'"),
    );
  });

  test('temiz metin gider; rakamlı ayraç kimliği kişisel bilgi sayılmaz', () {
    expect(
      check.check(block('Kitap okurum, bahçe severim', id: '0500000000012345')),
      isNull,
    );
  });

  test('istem temizliğinin ortaya çıkardığı kalıp yakalanır', () {
    // Metnin kendisinde kalıp görünmez; ayraç karakterleri boşluğa döner.
    final sneaky = 'kitap okurum, adım«Kurgu';
    expect(
      check.check(block(sneaky)),
      AvatarApiStatus.rejectedPii,
    );
  });

  test('her koruma reddi rejectedPii döner', () {
    for (final text in [
      'telefonum 0500 000 00 01',
      '12 yaşındayım',
      'imamım ve bahçe severim',
      'siktir git buradan',
    ]) {
      expect(check.check(block(text)), AvatarApiStatus.rejectedPii);
    }
  });

  test('beklenmeyen blok biçimi gönderilmez', () {
    for (final bad in [
      'kitap okurum, bahçe severim',
      '<<<VERI-aa>>>\nkitap okurum\n<<<SON-bb>>>',
      '<<<VERI-aa>>>\nkitap okurum\nbahçe severim\n<<<SON-aa>>>',
      '${block('kitap okurum, bahçe severim')}\nfazladan',
    ]) {
      expect(check.check(bad), AvatarApiStatus.rejectedPii);
    }
  });
}
