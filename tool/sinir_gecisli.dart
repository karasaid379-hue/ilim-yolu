// Dal 1 yayın (geçişli, dev hariç) bağımlılık grafiğini denetler.
//
// Kullanım: dart pub deps --json | dart tool/sinir_gecisli.dart
//
// Kökler, workspace üyesi Dal 1 paketleri ve uygulamadır. Uygulama Dal 2
// paketlerine bağımlı olabildiği için onun grafiğinde Dal 2 alt ağacına
// girilmez; Dal 1 paketlerinden Dal 2'ye ulaşmak ise ihlaldir.
import 'dart:convert';
import 'dart:io';

const _app = 'ilim_yolu';
final _dal2 = RegExp(r'^(ilim_online_[a-z0-9_]+|ilim_server[a-z0-9_]*)$');

/// Gerekçeli, DAR kenar istisnaları ("üst > alt"). Yalnız bu tam kenar, yasaklı
/// paket kuralının dışında tutulur; aynı paket başka bir yoldan gelirse
/// (başka bir üst paket ya da doğrudan bağımlılık) hata sürer.
///
/// flutter_soloud > http (ADR 0018): flutter_soloud 5.6.0 `http`'i yalnız ağdan
/// ses yükleyen bir API (`SoLoud.loadUrl`) için kullanır. İlim Yolu o API'yi
/// çağırmaz (`packages/ilim_audio/test/dependency_rules_test.dart` denetler);
/// Android arm64 release AOT çıktısında `package:http` bulunmadığı ve birleşik
/// release manifestinde INTERNET izni olmadığı doğrulandı. flutter_soloud
/// sürümü yükseltilirken bu denetimler ADR 0018'deki adımla yinelenir.
const _allowedEdges = <String>{'flutter_soloud>http'};

Future<void> main() async {
  final listFile = File.fromUri(Platform.script.resolve('yasak_paketler.txt'));
  final patterns = listFile
      .readAsLinesSync()
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && !line.startsWith('#'));
  final forbidden = RegExp('^(${patterns.join('|')})\$');

  final input = await stdin.transform(utf8.decoder).join();
  final start = input.indexOf('{');
  if (start < 0) {
    stderr.writeln('HATA: `dart pub deps --json` çıktısı okunamadı');
    exitCode = 1;
    return;
  }
  final json = jsonDecode(input.substring(start)) as Map<String, Object?>;

  final dependencies = <String, List<String>>{};
  final members = <String>[];
  for (final entry in json['packages']! as List<Object?>) {
    final package = entry! as Map<String, Object?>;
    final name = package['name']! as String;
    // directDependencies dev bağımlılıklarını içermez.
    dependencies[name] = (package['directDependencies']! as List<Object?>)
        .cast<String>();
    if (package['kind'] == 'root' && !_dal2.hasMatch(name)) {
      members.add(name);
    }
  }
  if (!members.contains(_app)) {
    stderr.writeln('HATA: bağımlılık grafiğinde $_app bulunamadı');
    exitCode = 1;
    return;
  }

  final violations = <String>{};
  final usedExceptions = <String>{};
  for (final member in members) {
    final paths = <String, String>{member: member};
    final queue = <String>[member];
    while (queue.isNotEmpty) {
      final current = queue.removeLast();
      for (final next in dependencies[current] ?? const <String>[]) {
        if (paths.containsKey(next)) continue;
        final isDal2 = _dal2.hasMatch(next);
        if (isDal2 && member == _app) continue;
        if (_allowedEdges.contains('$current>$next')) {
          // `next` ziyaret edilmiş sayılmaz: başka bir yoldan gelirse yine
          // ihlaldir. Alt ağacı ise denetlenir.
          usedExceptions.add('$current > $next');
          for (final child in dependencies[next] ?? const <String>[]) {
            if (paths.containsKey(child)) continue;
            paths[child] = '${paths[current]} > $next > $child';
            if (forbidden.hasMatch(child) || _dal2.hasMatch(child)) {
              violations.add(paths[child]!);
            } else {
              queue.add(child);
            }
          }
          continue;
        }
        paths[next] = '${paths[current]} > $next';
        if (isDal2 || forbidden.hasMatch(next)) {
          violations.add(paths[next]!);
        } else {
          queue.add(next);
        }
      }
    }
  }

  if (violations.isEmpty) {
    for (final edge in usedExceptions) {
      stdout.writeln(
        'NOT: gerekçeli kenar istisnası kullanıldı: $edge (ADR 0018)',
      );
    }
    stdout.writeln('Geçişli sınır kontrolü: temiz');
    return;
  }
  for (final violation in violations) {
    stdout.writeln('HATA: yayın grafiğinde yasaklı bağımlılık: $violation');
  }
  exitCode = 1;
}
