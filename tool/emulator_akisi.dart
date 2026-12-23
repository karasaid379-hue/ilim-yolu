// Kurulu deneme APK'sının (release) emülatör akışı (A7 Parça 5, 16 KB ve
// API 24). Emülatörü tool/emulator_akisi.sh açar; bu araç yalnız adb ile
// ekranı okur (uiautomator) ve dokunur. Uygulamanın içine bir şey eklenmez.
//
//   dart tool/emulator_akisi.dart <adb> <seri> <apk>
//   dart tool/emulator_akisi.dart <adb> <seri> --dok      (ekran dökümü)
//
// Akış: temiz kurulum, açılış, profil, tur, sonuç kaydı, süreci öldürüp
// yeniden açma, kayıtlı verinin okunması, ses motoru.
import 'dart:convert';
import 'dart:io';

const _package = 'org.ilimyolu.ilim_yolu.deneme';
const _activity = '$_package/org.ilimyolu.ilim_yolu.MainActivity';
const _name = 'Kukla';

late final String _adb;
late final String _serial;

typedef _Node = ({String label, String kind, int x, int y, bool clickable});

Future<String> _run(List<String> args, {bool check = true}) async {
  // Takılan bir adb komutu akışı sonsuza dek bekletmesin.
  final result = await Process.run(
    _adb,
    ['-s', _serial, ...args],
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  ).timeout(const Duration(minutes: 4));
  if (check && result.exitCode != 0) {
    throw StateError('adb ${args.join(' ')}: ${result.stderr}');
  }
  return '${result.stdout}';
}

Future<String> _shell(String command, {bool check = true}) =>
    _run(['shell', command], check: check);

Future<void> _pause([int milliseconds = 700]) =>
    Future<void>.delayed(Duration(milliseconds: milliseconds));

String _unescape(String text) => text
    .replaceAll('&#10;', '\n')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

/// Türkçe büyük/küçük harfe duyarsız karşılaştırma biçimi.
String _fold(String text) =>
    text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

Future<List<_Node>> _screen() async {
  await _shell('rm -f /sdcard/ilim_ui.xml', check: false);
  await _shell('uiautomator dump /sdcard/ilim_ui.xml', check: false);
  final xml = await _run(['exec-out', 'cat /sdcard/ilim_ui.xml'], check: false);
  final nodes = <_Node>[];
  for (final match in RegExp('<node [^>]*>').allMatches(xml)) {
    final tag = match[0]!;
    String read(String name) =>
        _unescape(RegExp(' $name="([^"]*)"').firstMatch(tag)?[1] ?? '');
    final bounds = RegExp(r'\[(-?\d+),(-?\d+)\]\[(-?\d+),(-?\d+)\]')
        .firstMatch(read('bounds'));
    if (bounds == null) continue;
    final [left, top, right, bottom] = [
      for (var i = 1; i <= 4; i++) int.parse(bounds[i]!),
    ];
    final label = [
      read('text'),
      read('content-desc'),
      read('hint'),
    ].where((part) => part.isNotEmpty).join('\n');
    final kind = read('class');
    if (label.isEmpty && !kind.endsWith('EditText')) continue;
    nodes.add((
      label: label,
      kind: kind,
      x: (left + right) ~/ 2,
      y: (top + bottom) ~/ 2,
      clickable: read('clickable') == 'true',
    ));
  }
  return nodes;
}

String _describe(List<_Node> nodes) => [
  for (final n in nodes)
    '  ${n.kind.split('.').last}${n.clickable ? '*' : ''} (${n.x},${n.y}) '
        '${n.label.replaceAll('\n', ' | ')}',
].join('\n');

_Node? _find(List<_Node> nodes, Pattern pattern) {
  final matches = [
    for (final node in nodes)
      if (_fold(node.label).contains(pattern)) node,
  ];
  if (matches.isEmpty) return null;
  return matches.firstWhere((n) => n.clickable, orElse: () => matches.first);
}

Future<_Node> _waitFor(Pattern pattern, {int seconds = 60}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  var nodes = <_Node>[];
  while (DateTime.now().isBefore(end)) {
    nodes = await _screen();
    final node = _find(nodes, pattern);
    if (node != null) return node;
    await _pause();
  }
  throw StateError('ekranda bulunamadı: $pattern\n${_describe(nodes)}');
}

Future<void> _tap(_Node node) async {
  await _shell('input tap ${node.x} ${node.y}');
  await _pause();
}

void _step(String text) => stdout.writeln('ok   $text');

Future<void> _launch() async {
  await _shell('am start -W -n $_activity');
  await _pause(1500);
}

Future<String> _pid() async =>
    (await _shell('pidof $_package', check: false)).trim();

Future<void> _createProfile() async {
  // Klavye açıkken uiautomator alan değerini bildirmeyebilir; doğrulama
  // "Başla"nın ana ekranı açmasıyla yapılır. İlk klavye açılışı yavaştır.
  // API 24 alanlara etiket vermez: ad, ekrandaki en üstteki metin alanıdır.
  await _waitFor(RegExp(r'^başla$'));
  final fields = [
    for (final n in await _screen())
      if (n.kind.endsWith('EditText')) n,
  ]..sort((a, b) => a.y.compareTo(b.y));
  if (fields.isEmpty) throw StateError('ad alanı yok');
  await _tap(fields.first);
  await _pause(4000);
  await _shell('input text $_name');
  await _pause(1500);
  // Ad alanının "ileri" eylemi yaş alanına geçer.
  await _shell('input keyevent KEYCODE_ENTER');
  await _pause(1500);
  await _shell('input text 19');
  await _pause(1500);
  // Klavye hâlâ açıksa indir; kapalıyken geri tuşu uygulamadan çıkar.
  final keyboard = await _shell('dumpsys input_method', check: false);
  if (keyboard.contains('mInputShown=true')) {
    await _shell('input keyevent KEYCODE_BACK');
    await _pause(1500);
  }
  await _tap(await _waitFor(RegExp(r'^başla$')));
}

/// Açık turu bitirir: deneme sorusunun toplamını okuyup doğru şıkka dokunur.
/// Çözülen soru sayısını döndürür.
Future<int> _playRound() async {
  final sum = RegExp(r'deneme sorusu: (\d+) \+ (\d+)');
  final answered = <String>{};
  final end = DateTime.now().add(const Duration(minutes: 12));
  while (DateTime.now().isBefore(end)) {
    final nodes = await _screen();
    final result = _find(nodes, 'sonucu gör');
    if (result != null) {
      await _tap(result);
      return answered.length;
    }
    final ready = _find(nodes, 'hazırım');
    if (ready != null) {
      await _tap(ready);
      continue;
    }
    final question = _find(nodes, sum);
    if (question != null) {
      final match = sum.firstMatch(_fold(question.label))!;
      final answer = '${int.parse(match[1]!) + int.parse(match[2]!)}';
      // Şık etiketi "A şıkkı: 23" biçimindedir.
      final choice = RegExp(': $answer\$');
      final tiles = [
        for (final n in nodes)
          if (n.clickable && choice.hasMatch(n.label)) n,
      ];
      if (tiles.isNotEmpty && answered.add(match[0]!)) {
        await _tap(tiles.first);
        continue;
      }
    }
    final next = _find(nodes, 'sonraki soru') ?? _find(nodes, 'turu bitir');
    if (next != null) {
      await _tap(next);
      continue;
    }
    await _pause();
  }
  throw StateError('tur bitmedi\n${_describe(await _screen())}');
}

Future<void> _flow(String apk) async {
  for (final scale in ['window', 'transition']) {
    await _shell('settings put global ${scale}_animation_scale 0');
  }
  // Uygulama bunu "hareketi azalt" olarak okur; döngüsel animasyonlar durur.
  await _shell('settings put global animator_duration_scale 0');

  await _run(['uninstall', _package], check: false);
  // Akışlı kurulum API 24 emülatöründe bir kez takıldı: push + pm install.
  await _run(['install', '--no-streaming', apk]);
  _step('temiz kurulum');
  await _run(['logcat', '-c']);
  await _launch();
  await _waitFor(RegExp(r'^başla$'), seconds: 120);
  _step('açılış: profil oluşturma ekranı');

  await _createProfile();
  await _waitFor('başlat');
  _step('profil oluşturuldu, ana ekran');

  // Süreli turda ekran hiç boşta kalmaz ve uiautomator sorudan yavaştır:
  // tur süresiz kipte oynanır.
  await _tap(await _waitFor('yarışma ayarları'));
  await _tap(await _waitFor('süresiz'));
  await _tap(await _waitFor('kaydet'));
  await _tap(await _waitFor('başlat'));
  final count = await _playRound();
  _step('tur oynandı: $count soru doğru şıkla cevaplandı');
  final summary = await _waitFor('sorudan');
  final score = RegExp(r'(\d+) sorudan (\d+) doğru').firstMatch(summary.label);
  if (score == null || score[1] != score[2] || count < 1) {
    throw StateError('sonuç beklenen gibi değil: ${summary.label}');
  }
  _step('sonuç ekranı: ${summary.label.replaceAll('\n', ' ')}');

  // Ses motoru: uygulamanın süreci bir ses çalar açmış olmalı.
  final pid = await _pid();
  final audio = await _shell('dumpsys audio', check: false);
  final flinger = await _shell('dumpsys media.audio_flinger', check: false);
  final players = [
    for (final line in const LineSplitter().convert(audio))
      if (RegExp('pid[:=]\\s*$pid\\b|/$pid\\b').hasMatch(line)) line.trim(),
  ];
  final tracked = RegExp(
    '(^|\\s)$pid(\\s|\$)',
    multiLine: true,
  ).hasMatch(flinger);
  if (pid.isEmpty || (players.isEmpty && !tracked)) {
    throw StateError('sesi sistemde görünmüyor (pid $pid)');
  }
  _step('ses motoru: süreç $pid sistem ses dökümünde');
  for (final line in players.take(3)) {
    stdout.writeln('     $line');
  }

  // Sonuç ekranından ana ekrana, sonra süreci öldür.
  await _shell('input keyevent KEYCODE_BACK');
  await _pause(1200);
  await _shell('am force-stop $_package');
  if ((await _pid()).isNotEmpty) throw StateError('süreç durmadı');
  await _launch();
  final relaunched = await _pid();
  await _waitFor('profil: ${_fold(_name)}', seconds: 90);
  _step('kapat/aç: profil korunmuş, ana ekran');
  // Günlük tur sayısı user.db'deki tur kayıtlarından okunur.
  final daily = await _waitFor('bugün 1/');
  _step('veritabanından okuma: ${daily.label.replaceAll('\n', ' ')}');

  final log = await _run(['logcat', '-d']);
  if (!log.contains('ILIM_DENEME_YAPISI')) {
    throw StateError('deneme işareti günlükte yok');
  }
  // Yalnız uygulamanın iki sürecinin (ya da paket adını anan) satırları:
  // başka süreçlerin hataları (ör. Play Hizmetleri) bizim hatamız değil.
  final ours = RegExp(
    '^\\S+\\s+\\S+\\s+($pid|$relaunched)\\s|${RegExp.escape(_package)}',
  );
  final bad = [
    for (final line in const LineSplitter().convert(log))
      if (ours.hasMatch(line) &&
          RegExp(
            'FATAL EXCEPTION|Fatal signal|UnsatisfiedLinkError|Ses kurulamadı|'
            'Sesler yüklenemedi|ses dosyası yüklenemedi|arka plan sesi yüklenemedi|'
            'Veri açılamadı|'
            'Unhandled Exception',
          ).hasMatch(line))
        line,
  ];
  if (bad.isNotEmpty) throw StateError('günlükte hata:\n${bad.join('\n')}');
  _step('günlükte çökme, bağlama ya da ses hatası yok');
}

Future<void> main(List<String> args) async {
  if (args.length != 3) {
    stderr.writeln('kullanım: emulator_akisi.dart <adb> <seri> <apk|--dok>');
    exitCode = 64;
    return;
  }
  _adb = args[0];
  _serial = args[1];
  try {
    if (args[2] == '--dok') {
      stdout.writeln(_describe(await _screen()));
      return;
    }
    await _flow(args[2]);
    stdout.writeln('Emülatör akışı: geçti');
  } on StateError catch (e) {
    stdout.writeln('HATA: ${e.message}');
    exitCode = 1;
  }
}
