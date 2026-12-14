import 'package:material_ui/material_ui.dart';

final RegExp _token = RegExp(
  r'[MmLlHhVvCcSsZzAa]|-?(?:\d+\.?\d*|\.\d+)(?:[eE]-?\d+)?',
);

/// Tuvaldaki satır içi SVG yol verisini (`d`) [Path] olarak çözer.
///
/// Desteklenen komutlar: `M m L l H h V v C c S s Z z` (ve komuttan sonra
/// art arda gelen koordinat kümeleri). Yay komutu (`A`) bu uygulamada
/// kullanılmaz; gelirse hata verir.
Path parseSvgPath(String d) {
  final tokens = _token.allMatches(d).map((m) => m.group(0)!).toList();
  final path = Path();
  var i = 0;
  var cmd = '';
  var x = 0.0, y = 0.0;
  var startX = 0.0, startY = 0.0;
  var lastC2x = 0.0, lastC2y = 0.0;
  var lastWasCubic = false;

  double num_() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (_isCommand(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    switch (cmd.toUpperCase()) {
      case 'M':
        var nx = num_(), ny = num_();
        if (rel) {
          nx += x;
          ny += y;
        }
        path.moveTo(nx, ny);
        x = startX = nx;
        y = startY = ny;
        lastWasCubic = false;
        // Sonraki koordinat çiftleri örtük çizgidir.
        cmd = rel ? 'l' : 'L';
      case 'L':
        var nx = num_(), ny = num_();
        if (rel) {
          nx += x;
          ny += y;
        }
        path.lineTo(nx, ny);
        x = nx;
        y = ny;
        lastWasCubic = false;
      case 'H':
        final v = num_();
        x = rel ? x + v : v;
        path.lineTo(x, y);
        lastWasCubic = false;
      case 'V':
        final v = num_();
        y = rel ? y + v : v;
        path.lineTo(x, y);
        lastWasCubic = false;
      case 'C':
        var c1x = num_(), c1y = num_();
        var c2x = num_(), c2y = num_();
        var nx = num_(), ny = num_();
        if (rel) {
          c1x += x;
          c1y += y;
          c2x += x;
          c2y += y;
          nx += x;
          ny += y;
        }
        path.cubicTo(c1x, c1y, c2x, c2y, nx, ny);
        lastC2x = c2x;
        lastC2y = c2y;
        x = nx;
        y = ny;
        lastWasCubic = true;
      case 'S':
        var c2x = num_(), c2y = num_();
        var nx = num_(), ny = num_();
        if (rel) {
          c2x += x;
          c2y += y;
          nx += x;
          ny += y;
        }
        final c1x = lastWasCubic ? 2 * x - lastC2x : x;
        final c1y = lastWasCubic ? 2 * y - lastC2y : y;
        path.cubicTo(c1x, c1y, c2x, c2y, nx, ny);
        lastC2x = c2x;
        lastC2y = c2y;
        x = nx;
        y = ny;
        lastWasCubic = true;
      case 'Z':
        path.close();
        x = startX;
        y = startY;
        lastWasCubic = false;
      default:
        throw FormatException('Desteklenmeyen SVG komutu: $cmd');
    }
  }
  return path;
}

bool _isCommand(String token) => 'MmLlHhVvCcSsZzAa'.contains(token);
