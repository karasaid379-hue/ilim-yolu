import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:test/test.dart';

import 'support/avatar_fakes.dart';

/// Sızıntı testi (plan §5.1) ve istemci log sessizliği: cihazda kalan bütün
/// alan kombinasyonları üretilen istemciden geçirilir; gönderilen baytlarda
/// hiçbiri bulunmaz.
void main() {
  late List<http.Request> sent;

  http.Client mock() => MockClient((request) async {
    sent.add(request);
    final method = request.url.path.split('/').last;
    final body = jsonDecode(request.body) as Map<String, Object?>;
    // Serverpod istemcisi yöntem adını yola ya da gövdeye koyar.
    final name = body['method'] as String? ?? method;
    final reply = switch (name) {
      'policy' => avatarPolicy().toJson(),
      'grantConsent' => AvatarConsentGrant(
        status: AvatarApiStatus.ok,
        grant: 'gizli-yetki',
      ).toJson(),
      'revokeConsent' => AvatarApiStatus.ok.toJson(),
      _ => AvatarSuggestResponse(
        status: AvatarApiStatus.ok,
        drafts: threeDrafts,
      ).toJson(),
    };
    return http.Response.bytes(
      utf8.encode(jsonEncode(reply)),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });

  AvatarRig rig({String? devToken}) {
    final api = AvatarApi(
      ServerpodAvatarTransport.connect(
        'http://sunucu.test/',
        devToken: devToken,
        httpClient: mock(),
      ),
    );
    // Sahte taşıma yerine üretilen istemci kullanılır.
    return AvatarRig(api: api);
  }

  setUp(() => sent = []);

  test(
    'cihazda kalan bütün alan kombinasyonları: gönderilen baytlarda yok',
    () async {
      final catalog = AvatarCatalog.current;
      List<String> ids(AvatarSlot slot) => [
        for (final part in catalog.partsIn(slot)) part.id,
      ];
      final figures = ids(AvatarSlot.figure);
      final hairColors = ids(AvatarSlot.hairColor);
      final setup = rig();
      await setup.consented();
      var count = 0;
      final forbidden = RegExp(
        r'skin\.|hair\.|haircolor\.|headwear\.|beard\.|face\.|figure\.|'
        'skinToneId|hairId|hairColorId|headwearId|facialHairId|faceId|'
        'figureId',
      );
      final allowed = {...kAvatarSuggestRequestFields, '__className__'};
      for (final skin in ids(AvatarSlot.skinTone)) {
        for (final hair in ids(AvatarSlot.hair)) {
          for (final headwear in ids(AvatarSlot.headwear)) {
            for (final beard in ids(AvatarSlot.facialHair)) {
              for (final face in ids(AvatarSlot.face)) {
                final existing = CharacterSpec(
                  figureId: figures[count % figures.length],
                  hairColorId: hairColors[count % hairColors.length],
                  skinToneId: skin,
                  hairId: hair,
                  headwearId: headwear,
                  facialHairId: beard,
                  faceId: face,
                  outfitId: 'outfit.tisort',
                  backgroundId: 'bg.duz',
                  paletteId: 'pal.gri',
                );
                count++;
                sent.clear();
                await setup.service.suggest(
                  profileKey: 'p1-1',
                  age: 30,
                  kind: AvatarKind.character,
                  text: 'Kitap okumayı severim.',
                  existing: existing,
                );
                expect(sent, isNotEmpty);
                for (final request in sent) {
                  final bytes = utf8.decode(request.bodyBytes);
                  expect(forbidden.hasMatch(bytes), isFalse, reason: bytes);
                  expect(forbidden.hasMatch('${request.url}'), isFalse);
                  final body = jsonDecode(bytes) as Map<String, Object?>;
                  if (body['request'] case final Map<String, Object?> fields) {
                    expect(fields.keys.toSet(), allowed);
                  }
                }
              }
            }
          }
        }
      }
      expect(count, greaterThan(1000));
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test(
    'metinden yakalanan tercihler de gönderilmez; alan listesi sabit',
    () async {
      final setup = rig(devToken: 'x' * 40);
      await setup.consented();
      await setup.suggest(
        'Takkeli, sakallı, kızıl saçlı, esmer tenliyim; kitap okumayı severim.',
        figure: 'figure.erkek',
      );
      final request = sent.last;
      final fields =
          (jsonDecode(request.body) as Map<String, Object?>)['request']!
              as Map<String, Object?>;
      expect(fields.keys.toSet(), {
        ...kAvatarSuggestRequestFields,
        '__className__',
      });
      final text = (fields['text']! as String).toLowerCase();
      for (final word in ['takke', 'sakal', 'esmer', 'kızıl', 'tenli']) {
        expect(text, isNot(contains(word)));
      }
      expect(request.headers[kAssistantDevTokenHeader], 'x' * 40);
      // Metin ve yetki URL'de taşınmaz.
      expect(request.url.query, isEmpty);
      expect('${request.url}', isNot(contains('gizli-yetki')));
    },
  );

  test('sakal ve bıyık rengi gönderilmez', () async {
    final setup = rig();
    await setup.consented();
    for (final (phrase, color) in [
      ('Kızıl sakallıyım', 'kızıl'),
      ('Beyaz sakallı biriyim', 'beyaz'),
      ('Siyah bıyıklıyım', 'siyah'),
      ('Kır sakalım var', 'kır'),
      ('Sakal rengim gri', 'gri'),
    ]) {
      sent.clear();
      await setup.suggest(
        '$phrase; kitap okumayı severim.',
        figure: 'figure.erkek',
      );
      final fields =
          (jsonDecode(sent.last.body) as Map<String, Object?>)['request']!
              as Map<String, Object?>;
      final words = (fields['text']! as String).toLowerCase().split(
        RegExp('[ ,;.]+'),
      );
      expect(words, isNot(contains(color)), reason: phrase);
      expect(words, contains('kitap'), reason: phrase);
    }
  });

  test('hiçbir adımda metin ya da yetki yazdırılmaz', () async {
    final printed = <String>[];
    await runZoned(
      () async {
        final setup = rig();
        await setup.consented();
        await setup.suggest('Kitap okumayı severim.');
        await setup.suggest('Arkadaşım Ahmet ile kitap okuyorum.');
        await setup.consent.withdraw('p1-1');
      },
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) => printed.add(line),
      ),
    );
    expect(printed.join('\n'), isNot(contains('gizli-yetki')));
    expect(printed.join('\n'), isNot(contains('Kitap')));
    expect(printed.join('\n'), isNot(contains('Ahmet')));
  });

  test('sonuç türleri metin ve yetki yazmaz', () {
    const guard = AvatarInputGuard();
    expect(
      '${guard.check('Kitap okumayı severim.')}',
      isNot(contains('Kitap')),
    );
    expect('${guard.check('Ahmet ile gezerim.')}', isNot(contains('Ahmet')));
    expect(
      '${const AvatarGrantReady('gizli-yetki')}',
      isNot(contains('gizli')),
    );
  });
}
