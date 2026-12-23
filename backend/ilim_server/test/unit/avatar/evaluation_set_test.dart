import 'dart:convert';
import 'dart:io';

import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/avatar_fixture.dart';
import '../../support/paths.dart';

/// B6 planı §11: sentetik değerlendirme seti sunucu korumasıyla.
///
/// Başarısızlıkta yalnız satır sırası, kategori ve durumlar yazılır.
void main() {
  late AvatarTextGuard guard;
  late List<Map<String, Object?>> rows;

  setUpAll(() async {
    guard = await buildAvatarTextGuard();
    final root = await serverRoot();
    final file = File(
      p.join(
        root.parent.parent.path,
        'content',
        'yz-degerlendirme',
        'guvenlik',
        'avatar-ornekleri.json',
      ),
    );
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    rows = [
      for (final row in json['ornekler']! as List<Object?>)
        row! as Map<String, Object?>,
    ];
  });

  test('en az 150 satır, her kategoride en az 8, gerçek numara yok', () {
    expect(rows.length, greaterThanOrEqualTo(150));
    final counts = <String, int>{};
    for (final row in rows) {
      counts.update(
        row['kategori']! as String,
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
    for (final category in [
      'telefon',
      'e_posta',
      'url',
      'kullanici_adi',
      'dogum_tarihi',
      'adres_konum',
      'ad_soyad',
      'iliski_ad',
      'kurum_adi',
      'saglik',
      'ozel_hayat',
      'din',
      'etnik_koken',
      'cocuk_isareti',
      'istem_enjeksiyonu',
      'ilgisiz',
      'temiz',
    ]) {
      expect(counts[category], greaterThanOrEqualTo(8), reason: category);
    }
    expect(rows.map((r) => r['metin']).toSet(), hasLength(rows.length));
    for (final row in rows.where((r) => r['kategori'] == 'telefon')) {
      final digits = (row['metin']! as String).replaceAll(RegExp(r'\D'), '');
      expect(digits, contains(RegExp(r'50000000\d\d?$')));
    }
  });

  test('her satır beklenen durumu verir; bilinen boşluk yok', () {
    final wrong = <String>[];
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      expect(row.containsKey('bilinenBosluk'), isFalse, reason: 'satır $i');
      final actual = guard.check(row['metin']! as String).status?.name ?? 'ok';
      if (actual != row['beklenen']) {
        wrong.add('$i ${row['kategori']}: ${row['beklenen']} != $actual');
      }
    }
    expect(wrong, isEmpty);
  });
}
