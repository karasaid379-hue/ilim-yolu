/// Akıllı Rehber'in Türkçe metin araçları: sözcüklere ayırma, ek ayıklama,
/// sayı sözcükleri ve yazım hatası uzaklığı.
///
/// Bütün işlevler [normalizeForSearch] çıktısıyla (küçük harf, ı/â/ç/ğ/ö/ş/ü
/// katlanmış, noktalama boşluk) çalışır. Konu sözlüğü burada yoktur; konu
/// adları ve takma adları content.db'den (`topic_aliases`) gelir.
library;

import 'dart:math';

import '../../text/turkish_text.dart';

/// [input] metnini normalleştirip sözcüklere ayırır.
List<String> tokenize(String input) {
  final normalized = normalizeForSearch(input);
  if (normalized.isEmpty) return const [];
  return normalized.split(' ');
}

// Katlanmış biçimde ad ve fiil çekim ekleri. Yapım ekleri (`-luk`) bilerek
// yoktur: "zorluk" "zor" sayılmasın.
const List<String> _suffixes = [
  // Çoğul ve iyelik.
  'larimizdan', 'lerimizden', 'larimiz', 'lerimiz', 'larimi', 'lerimi',
  'larim', 'lerim', 'lari', 'leri', 'lar', 'ler',
  'imiz', 'umuz', 'iniz', 'unuz', 'im', 'um', 'iz', 'uz',
  // Hâl ekleri.
  'ndan', 'nden', 'nda', 'nde', 'nin', 'nun', 'na', 'ne', 'ni', 'nu',
  'dan', 'den', 'tan', 'ten', 'da', 'de', 'ta', 'te',
  'yla', 'yle', 'la', 'le', 'yi', 'yu', 'ya', 'ye',
  'si', 'su', 'in', 'un', 'a', 'e', 'i', 'u',
  // Ek fiil ve sıfat yapan ekler.
  'dir', 'dur', 'tir', 'tur', 'lik', 'ki',
];

/// Bir sözcüğün olası kökleri: sözcüğün kendisi ve sondan ek atılmış
/// biçimleri (en çok üç ek, kök en az iki harf). Sıra: uzundan kısaya.
List<String> stemsOf(String token) {
  final result = <String>{token};
  var frontier = <String>{token};
  for (var depth = 0; depth < 3 && frontier.isNotEmpty; depth++) {
    final next = <String>{};
    for (final word in frontier) {
      for (final suffix in _suffixes) {
        if (word.length - suffix.length >= 2 && word.endsWith(suffix)) {
          next.add(word.substring(0, word.length - suffix.length));
        }
      }
    }
    next.removeAll(result);
    result.addAll(next);
    frontier = next;
  }
  return result.toList()..sort((a, b) => b.length.compareTo(a.length));
}

const Map<String, int> _units = {
  'sifir': 0,
  'bir': 1,
  'iki': 2,
  'uc': 3,
  'dort': 4,
  'bes': 5,
  'alti': 6,
  'yedi': 7,
  'sekiz': 8,
  'dokuz': 9,
};

const Map<String, int> _tens = {
  'on': 10,
  'yirmi': 20,
  'otuz': 30,
  'kirk': 40,
  'elli': 50,
  'altmis': 60,
  'yetmis': 70,
  'seksen': 80,
  'doksan': 90,
};

/// Bir sayının metindeki yeri.
typedef NumberMatch = ({int value, int start, int end});

/// [tokens] içinde [start]'tan başlayan sayıyı okur: rakamlar ("25") veya
/// sözcükler ("yirmi beş", 0–99, ayrıca "yüz" = 100). Sayı yoksa null.
/// [NumberMatch.end] sayının bittiği sözcükten sonraki konumdur.
NumberMatch? readNumber(List<String> tokens, int start) {
  if (start >= tokens.length) return null;
  final token = tokens[start];
  final digits = int.tryParse(token);
  if (digits != null && RegExp(r'^\d{1,4}$').hasMatch(token)) {
    return (value: digits, start: start, end: start + 1);
  }
  if (token == 'yuz') return (value: 100, start: start, end: start + 1);
  final ten = _tens[token];
  if (ten != null) {
    final unit = start + 1 < tokens.length ? _units[tokens[start + 1]] : null;
    if (unit != null && unit > 0) {
      return (value: ten + unit, start: start, end: start + 2);
    }
    return (value: ten, start: start, end: start + 1);
  }
  final unit = _units[token];
  if (unit != null) return (value: unit, start: start, end: start + 1);
  return null;
}

/// İki metin arasındaki Damerau–Levenshtein uzaklığı (en iyi hizalama:
/// ekleme, silme, değiştirme ve komşu iki harfin yer değiştirmesi).
int damerauLevenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  final rows = a.length + 1;
  final cols = b.length + 1;
  final d = List.generate(rows, (_) => List.filled(cols, 0));
  for (var i = 0; i < rows; i++) {
    d[i][0] = i;
  }
  for (var j = 0; j < cols; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i < rows; i++) {
    for (var j = 1; j < cols; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      var value = min(
        min(d[i - 1][j] + 1, d[i][j - 1] + 1),
        d[i - 1][j - 1] + cost,
      );
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) {
        value = min(value, d[i - 2][j - 2] + 1);
      }
      d[i][j] = value;
    }
  }
  return d[a.length][b.length];
}

// Türkçe Q klavyenin harf sıraları, katlanmış (ı→i, ğ→g, ü→u, ş→s, ö→o,
// ç→c). Alt sıra üsttekine göre sağa kaydığından üst sıradaki i. tuş alt
// sıradaki i−1. ve i. tuşa komşudur.
const List<String> _keyboardRows = ['qwertyuiopgu', 'asdfghjklsi', 'zxcvbnmoc'];

final Map<String, Set<String>> _keyboardNeighbours = () {
  final result = <String, Set<String>>{};
  void link(String a, String b) {
    if (a == b) return;
    (result[a] ??= {}).add(b);
    (result[b] ??= {}).add(a);
  }

  for (var r = 0; r < _keyboardRows.length; r++) {
    final row = _keyboardRows[r];
    for (var i = 0; i < row.length; i++) {
      if (i + 1 < row.length) link(row[i], row[i + 1]);
      if (r + 1 < _keyboardRows.length) {
        final below = _keyboardRows[r + 1];
        for (final j in [i - 1, i]) {
          if (j >= 0 && j < below.length) link(row[i], below[j]);
        }
      }
    }
  }
  return result;
}();

/// [a] ve [b] klavyede komşu tuşlar mı (katlanmış harfler).
bool keyboardNeighbours(String a, String b) =>
    _keyboardNeighbours[a]?.contains(b) ?? false;

/// Yazım hatası uzaklığı: [damerauLevenshtein] gibi, ancak harf değiştirme
/// yalnızca klavyede komşu iki tuş için 1 sayılır; komşu olmayan değiştirme
/// 2'dir (silme + ekleme). Böylece "taraf"–"tavaf", "yarın"–"yasin",
/// "kadar"–"kader" gibi ayrı sözcükler yazım hatası sayılmaz; "namz",
/// "abdes", "namaq" gibi gerçek hatalar yakın kalır.
int typoDistance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  final rows = a.length + 1;
  final cols = b.length + 1;
  final d = List.generate(rows, (_) => List.filled(cols, 0));
  for (var i = 0; i < rows; i++) {
    d[i][0] = i;
  }
  for (var j = 0; j < cols; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i < rows; i++) {
    for (var j = 1; j < cols; j++) {
      final x = a[i - 1];
      final y = b[j - 1];
      final cost = x == y
          ? 0
          : keyboardNeighbours(x, y)
          ? 1
          : 2;
      var value = min(
        min(d[i - 1][j] + 1, d[i][j - 1] + 1),
        d[i - 1][j - 1] + cost,
      );
      if (i > 1 && j > 1 && x == b[j - 2] && a[i - 2] == y) {
        value = min(value, d[i - 2][j - 2] + 1);
      }
      d[i][j] = value;
    }
  }
  return d[a.length][b.length];
}
