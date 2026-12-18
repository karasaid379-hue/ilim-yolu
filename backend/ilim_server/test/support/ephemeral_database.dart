import 'package:serverpod/serverpod.dart' show Session;
import 'package:test/test.dart';

/// `withServerpod` her grup için `sp_test_<pid>_<belirteç>` adlı geçici bir
/// veritabanı açar (serverpod_test 4.2.0, `TestDatabaseManager.generateDatabaseName`).
/// Yapılandırmadaki kalıcı test veritabanı `ilim_test`'tir (config/test.yaml).
final RegExp _ephemeralName = RegExp(r'^sp_test_\d+_\w+$');
const _configuredTestDatabase = 'ilim_test';

/// Bu test dosyasında (aynı izolatta) şimdiye kadar görülen geçici veritabanı
/// adları. Gruplar birbirine bağlı değildir: her grup yalnız kendi adını
/// ekler ve kendinden öncekilerle karşılaştırır. Tek grup (ör. `--name`) koşunca
/// de iddialar geçerlidir; birden çok grup koşunca ek olarak "farklı veritabanı"
/// iddiası da işler.
final Set<String> _seenDatabases = <String>{};

Future<String> currentDatabase(Session session) async {
  final result = await session.db.unsafeQuery('SELECT current_database()');
  return result.first.first! as String;
}

/// Grubun veritabanı: geçici (yapılandırmadaki kalıcı veritabanı değil), adı
/// beklenen biçimde ve bu dosyada daha önce başka bir grup tarafından kullanılmamış.
void expectOwnEphemeralDatabase(String name) {
  expect(
    name,
    isNot(_configuredTestDatabase),
    reason: 'grup kalıcı test veritabanında koşuyor',
  );
  expect(name, matches(_ephemeralName));
  expect(
    _seenDatabases,
    isNot(contains(name)),
    reason: 'bu grup başka bir grupla aynı veritabanını kullanıyor',
  );
  _seenDatabases.add(name);
}
