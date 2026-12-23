// Dal 1 test kapsamı (A7). Testleri kapsamla koşar, lcov'ları birleştirir ve
// eşikleri denetler. Yöntem: docs/arastirma/a7-kapsam.md.
//
//   dart tool/kapsam.dart                     # hepsini koş ve değerlendir
//   dart tool/kapsam.dart --kos <paket yolu>  # tek paketin testleri + kapsam
//   dart tool/kapsam.dart --degerlendir       # üretilmiş lcov'ları değerlendir
//   dart tool/kapsam.dart --liste             # ölçülen paketler (tool/kapi.sh)
//
// Seçenekler: --golden-atla (golden etiketli testler koşmaz), --kok <yol>
// (öz test için depo kökü). Çıkış: 0 temiz, 1 eşik/test/veri hatası, 64 kullanım.
import 'dart:io';

/// Ölçülen Dal 1 paketleri. `esik` null ise paket muaftır (gerekçe: `muafiyet`).
const List<({String yol, bool flutter, int? esik, String muafiyet})> paketler =
    [
      (yol: 'packages/ilim_core', flutter: false, esik: 90, muafiyet: ''),
      (yol: 'packages/ilim_ui', flutter: true, esik: 70, muafiyet: ''),
      (
        yol: 'packages/ilim_offline_data',
        flutter: true,
        esik: 70,
        muafiyet: '',
      ),
      (yol: 'packages/ilim_features', flutter: true, esik: 70, muafiyet: ''),
      (yol: 'packages/ilim_audio', flutter: true, esik: 70, muafiyet: ''),
      (
        yol: 'packages/ilim_l10n',
        flutter: true,
        esik: null,
        muafiyet:
            'Elle yazılmış çalıştırılabilir kod yok: lib/ yalnız gen-l10n '
            'çıktısı ve dışa aktarımdır (çıktının güncelliği '
            'tool/l10n_kontrol.sh ile denetlenir)',
      ),
      (yol: 'tools/icerik_cli', flutter: false, esik: 70, muafiyet: ''),
      (yol: 'apps/ilim_yolu', flutter: true, esik: 70, muafiyet: ''),
    ];

/// Dal 2 kaynakları bu ölçüme girmez.
const List<String> dal2Disi = [
  'apps/ilim_yolu/lib/main_online.dart',
  'apps/ilim_yolu/lib/online/',
];

/// Ölçülmeyen Dal 2 paketleri (yalnız raporda adı geçer).
const List<String> dal2Paketleri = [
  'packages/ilim_online_client',
  'packages/ilim_online_contracts',
  'packages/ilim_online_data',
  'packages/ilim_online_features',
  'backend/ilim_server',
];

const int kritikSatirEsigi = 95;
const int kritikDalEsigi = 90;
const String kritikListe = 'tool/kapsam_kritik.txt';
const String yukleyiciAdi = '_kapsam_yukleyici_test.dart';

/// Net orandan düşülen üretilmiş kod (ham oranda sayılır).
final RegExp uretilen = RegExp(r'(\.g\.dart$|\.steps\.dart$|(^|/)l10n/gen/)');

/// Bir dosyanın satır ve dal isabetleri.
class Dosya {
  final Map<int, int> satirlar = {};
  final Map<String, int> dallar = {};

  int get satirToplam => satirlar.length;
  int get satirVurulan => satirlar.values.where((h) => h > 0).length;
  int get dalToplam => dallar.length;
  int get dalVurulan => dallar.values.where((h) => h > 0).length;
}

class Oran {
  int vurulan = 0;
  int toplam = 0;

  void ekle(int v, int t) {
    vurulan += v;
    toplam += t;
  }

  /// Payda boşsa %100 (denetlenecek bir şey yok).
  double get yuzde => toplam == 0 ? 100 : vurulan * 100 / toplam;

  String get yazi =>
      toplam == 0 ? '—' : '%${yuzde.toStringAsFixed(1)} ($vurulan/$toplam)';
}

Future<void> main(List<String> args) async {
  var kok = Directory.fromUri(Platform.script.resolve('..')).path;
  var goldenAtla = false;
  var degerlendirYalniz = false;
  String? tekPaket;
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--golden-atla':
        goldenAtla = true;
      case '--liste':
        for (final p in paketler) {
          stdout.writeln(p.yol);
        }
        return;
      case '--degerlendir':
        degerlendirYalniz = true;
      case '--kos' when i + 1 < args.length:
        tekPaket = args[++i];
      case '--kok' when i + 1 < args.length:
        kok = args[++i];
      default:
        stderr.writeln('Bilinmeyen seçenek: ${args[i]}');
        exit(64);
    }
  }
  kok = kok.replaceAll(r'\', '/');
  if (!kok.endsWith('/')) kok = '$kok/';

  if (degerlendirYalniz) {
    exit(degerlendir(kok));
  }
  if (tekPaket != null) {
    final yol = tekPaket.replaceAll(r'\', '/').replaceAll(RegExp(r'/+$'), '');
    if (!paketler.any((p) => p.yol == yol)) {
      stderr.writeln('Ölçüm listesinde olmayan paket: $yol');
      exit(64);
    }
    exit(await kos(kok, yol, goldenAtla: goldenAtla));
  }
  var sonuc = 0;
  for (final p in paketler) {
    stdout.writeln('== Kapsam: ${p.yol}');
    if (await kos(kok, p.yol, goldenAtla: goldenAtla) != 0) sonuc = 1;
  }
  if (degerlendir(kok) != 0) sonuc = 1;
  exit(sonuc);
}

/// Paketin testlerini kapsamla koşar; hiç yüklenmeyen dosyalar için ayrıca
/// yükleyici testi çalıştırır.
Future<int> kos(String kok, String yol, {required bool goldenAtla}) async {
  final p = paketler.firstWhere((p) => p.yol == yol);
  final dizin = '$kok$yol';
  final ana = File('$dizin/coverage/lcov.info');
  final yukleyiciVeri = File('$dizin/coverage/yukleyici.info');
  final yukleyici = File('$dizin/test/$yukleyiciAdi');
  for (final f in [ana, yukleyiciVeri, yukleyici]) {
    if (f.existsSync()) f.deleteSync();
  }

  Future<int> calistir(List<String> ek, String cikti) async {
    final komut = p.flutter ? 'flutter' : Platform.resolvedExecutable;
    final surec = await Process.start(
      komut,
      [
        'test',
        if (p.flutter) '--coverage',
        '--branch-coverage',
        // Saf Dart paketlerinde eşzamanlı takımlar kapsam toplarken VM servis
        // bağlantısını düşürüyor ("Connection closed before full header");
        // tek tek koşmak kararlı ve yeterince hızlı.
        if (!p.flutter) '--concurrency=1',
        '--coverage-path=coverage/$cikti',
        ...ek,
      ],
      workingDirectory: dizin,
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
    );
    return surec.exitCode;
  }

  final durum = await calistir([
    if (goldenAtla && p.flutter) ...['--exclude-tags', 'golden'],
  ], 'lcov.info');
  if (!ana.existsSync()) {
    stderr.writeln('HATA: $yol için lcov üretilmedi');
    return 1;
  }

  final yuklenen = lcovOku(ana, yol).keys.toSet();
  final eksik = [
    for (final f in kaynaklar(kok, yol))
      if (!yuklenen.contains(f) && !parcaMi(File('$dizin/$f'))) f,
  ];
  if (eksik.isNotEmpty) {
    final ad = RegExp(
      r'^name:\s*(\S+)',
      multiLine: true,
    ).firstMatch(File('$dizin/pubspec.yaml').readAsStringSync())!.group(1)!;
    final cerceve = p.flutter
        ? 'package:flutter_test/flutter_test.dart'
        : 'package:test/test.dart';
    yukleyici.writeAsStringSync(
      [
        '// Geçici dosya (tool/kapsam.dart üretir ve siler).',
        '// ignore_for_file: type=lint, unused_import',
        for (final (i, f) in eksik.indexed)
          "import 'package:$ad/${f.substring(4)}' as k$i;",
        "import '$cerceve';",
        '',
        "void main() => test('hiç yüklenmeyen dosyaları yükler', () {});",
        '',
      ].join('\n'),
    );
    try {
      final d = await calistir(['test/$yukleyiciAdi'], 'yukleyici.info');
      if (d != 0 || !yukleyiciVeri.existsSync()) {
        stderr.writeln('HATA: $yol yükleyici testi koşmadı');
        return 1;
      }
    } finally {
      if (yukleyici.existsSync()) yukleyici.deleteSync();
    }
  }
  return durum;
}

/// Paketin ölçüme giren `lib/` dosyaları (paket köküne göre yol).
List<String> kaynaklar(String kok, String yol) {
  final lib = Directory('$kok$yol/lib');
  if (!lib.existsSync()) return const [];
  final on = '$kok$yol/'.length;
  return [
    for (final f in lib.listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.dart')) f.path.replaceAll(r'\', '/').substring(on),
  ].where((f) => !dal2Mi('$yol/$f')).toList()..sort();
}

bool dal2Mi(String tamYol) => dal2Disi.any(tamYol.startsWith);

/// `part of` dosyası tek başına import edilemez; kitaplığıyla birlikte yüklenir.
bool parcaMi(File f) =>
    f.readAsLinesSync().any((s) => s.startsWith('part of '));

/// lcov dosyasını paket köküne göre `lib/...` anahtarlarıyla okur.
Map<String, Dosya> lcovOku(File f, String yol) {
  final sonuc = <String, Dosya>{};
  Dosya? d;
  for (final satir in f.readAsLinesSync()) {
    if (satir.startsWith('SF:')) {
      var s = satir.substring(3).replaceAll(r'\', '/');
      final i = s.indexOf('/$yol/lib/');
      if (i >= 0) s = s.substring(i + yol.length + 2);
      d = s.startsWith('lib/') && !dal2Mi('$yol/$s')
          ? sonuc.putIfAbsent(s, Dosya.new)
          : null;
    } else if (d != null && satir.startsWith('DA:')) {
      final a = satir.substring(3).split(',');
      final no = int.parse(a[0]);
      d.satirlar[no] = (d.satirlar[no] ?? 0) + int.parse(a[1]);
    } else if (d != null && satir.startsWith('BRDA:')) {
      final a = satir.substring(5).split(',');
      final anahtar = '${a[0]},${a[1]},${a[2]}';
      d.dallar[anahtar] = (d.dallar[anahtar] ?? 0) + (int.tryParse(a[3]) ?? 0);
    }
  }
  return sonuc;
}

int degerlendir(String kok) {
  final hatalar = <String>[];
  final tum = <String, Dosya>{};
  final paketSatirlari = <String>[];
  var satirsiz = 0;

  for (final p in paketler) {
    if (!Directory('$kok${p.yol}').existsSync()) {
      hatalar.add('paket klasörü yok: ${p.yol}');
      continue;
    }
    final ana = File('$kok${p.yol}/coverage/lcov.info');
    if (!ana.existsSync()) {
      hatalar.add('${p.yol}: coverage/lcov.info yok (testler koşmadı)');
      continue;
    }
    final veri = lcovOku(ana, p.yol);
    final yukleyici = File('$kok${p.yol}/coverage/yukleyici.info');
    final ek = yukleyici.existsSync()
        ? lcovOku(yukleyici, p.yol)
        : <String, Dosya>{};
    var hicYuklenmeyen = 0;
    for (final f in kaynaklar(kok, p.yol)) {
      if (File('$kok${p.yol}/$f')
          .readAsStringSync()
          .contains('coverage:ignore')) {
        hatalar.add('${p.yol}/$f: coverage:ignore yorumu yasak');
      }
      if (veri.containsKey(f)) continue;
      final y = ek[f];
      if (y == null) {
        satirsiz++;
        continue;
      }
      // Yalnız satır/dal listesi alınır: yükleme kapsam sayılmaz.
      veri[f] = Dosya()
        ..satirlar.addAll({for (final k in y.satirlar.keys) k: 0})
        ..dallar.addAll({for (final k in y.dallar.keys) k: 0});
      hicYuklenmeyen++;
    }
    if (veri.values.every((d) => d.dalToplam == 0) && p.esik != null) {
      hatalar.add('${p.yol}: dal verisi yok (--branch-coverage çalışmadı)');
    }

    final ham = Oran();
    final net = Oran();
    final netDal = Oran();
    for (final MapEntry(key: f, value: d) in veri.entries) {
      tum['${p.yol}/$f'] = d;
      ham.ekle(d.satirVurulan, d.satirToplam);
      if (uretilen.hasMatch(f)) continue;
      net.ekle(d.satirVurulan, d.satirToplam);
      netDal.ekle(d.dalVurulan, d.dalToplam);
    }
    final String durum;
    if (p.esik == null) {
      durum = 'muaf';
    } else if (net.toplam == 0) {
      durum = 'HATA';
      hatalar.add('${p.yol}: ölçülecek satır yok');
    } else if (net.yuzde < p.esik!) {
      durum = 'HATA';
      hatalar.add('${p.yol}: net satır ${net.yazi}, eşik %${p.esik} altında');
    } else {
      durum = 'geçti';
    }
    paketSatirlari.add(
      '| `${p.yol}` | ${ham.yazi} | ${net.yazi} | ${netDal.yazi} | '
      '$hicYuklenmeyen | ${p.esik == null ? '—' : '%${p.esik}'} | $durum |',
    );
  }

  final kritikSatirlari = <String>[];
  final liste = File('$kok$kritikListe');
  final kritik = liste.existsSync()
      ? [
          for (final s in liste.readAsLinesSync())
            if (s.trim().isNotEmpty && !s.trim().startsWith('#')) s.trim(),
        ]
      : <String>[];
  if (kritik.isEmpty) hatalar.add('$kritikListe yok ya da boş');
  for (final yol in kritik) {
    if (!File('$kok$yol').existsSync()) {
      hatalar.add('kritik dosya bulunamadı: $yol');
      continue;
    }
    final d = tum[yol];
    if (d == null || d.satirToplam == 0) {
      hatalar.add('kritik dosyanın kapsam verisi yok: $yol');
      continue;
    }
    final satir = Oran()..ekle(d.satirVurulan, d.satirToplam);
    final dal = Oran()..ekle(d.dalVurulan, d.dalToplam);
    final gecti =
        satir.yuzde >= kritikSatirEsigi && dal.yuzde >= kritikDalEsigi;
    kritikSatirlari.add(
      '| `$yol` | ${satir.yazi} | ${dal.yazi} | '
      '${gecti ? 'geçti' : 'HATA'} |',
    );
    if (!gecti) {
      final eksikSatir = [
        for (final e in d.satirlar.entries)
          if (e.value == 0) e.key,
      ]..sort();
      final eksikDal = [
        for (final e in d.dallar.entries)
          if (e.value == 0) int.parse(e.key.split(',').first),
      ]..sort();
      hatalar.add(
        '$yol: satır ${satir.yazi} (≥ %$kritikSatirEsigi), dal ${dal.yazi} '
        '(≥ %$kritikDalEsigi)\n    eksik satırlar: ${eksikSatir.join(' ')}'
        '\n    eksik dal satırları: ${eksikDal.join(' ')}',
      );
    }
  }

  final ozet = [
    '| Paket | Ham satır | Net satır | Net dal | Hiç yüklenmeyen dosya | Eşik | '
        'Durum |',
    '|---|---|---|---|---|---|---|',
    ...paketSatirlari,
    '',
    '| Kritik dosya | Satır (≥ %$kritikSatirEsigi) | '
        'Dal (≥ %$kritikDalEsigi) | Durum |',
    '|---|---|---|---|',
    ...kritikSatirlari,
    '',
    'Çalıştırılabilir satırı olmayan dosya (yalnız dışa aktarım, soyut arayüz, '
        'sabit): $satirsiz',
    'Muaf: ${[for (final p in paketler)
      if (p.esik == null) '${p.yol} (${p.muafiyet})'].join('; ')}',
    'Ölçüme girmeyen Dal 2: ${[...dal2Paketleri, ...dal2Disi].join(', ')}',
    '',
  ].join('\n');

  Directory('${kok}coverage').createSync(recursive: true);
  File('${kok}coverage/kapsam-ozet.md').writeAsStringSync(ozet);
  File('${kok}coverage/lcov.info').writeAsStringSync(
    [
      for (final yol in tum.keys.toList()..sort()) ...[
        'SF:$yol',
        for (final e in tum[yol]!.satirlar.entries) 'DA:${e.key},${e.value}',
        for (final e in tum[yol]!.dallar.entries) 'BRDA:${e.key},${e.value}',
        'end_of_record',
      ],
      '',
    ].join('\n'),
  );
  stdout.writeln(ozet);
  if (hatalar.isEmpty) {
    stdout.writeln('Kapsam: eşikler sağlandı');
    return 0;
  }
  for (final h in hatalar) {
    stdout.writeln('KAPSAM HATASI: $h');
  }
  return 1;
}
