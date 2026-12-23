/// Yapay zekâ avatarı onayının cihazdaki kaydı (B6-E2; plan §3.2).
///
/// `yz_avatar.json` dosyasında yalnız şunlar durur: profil başına onaylanan
/// bilgilendirme ve işleme politikası sürümü ile sağlayıcı (kimlik ve görünen
/// ad) ve kuruluma özel rastgele kimlik. Yetki, metin, yaş ve ad **yoktur**.
/// Dosya sunucu için kanıt değildir. Akıllı Rehber'in onay kaydından
/// (`cevrimici_anlama.json`) tamamen ayrıdır: B5 onayı avatar için geçmez.
///
/// Dosya bozuksa ya da okunamıyorsa hiçbir profilde onay yoktur. Yazma
/// atomiktir.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Bir profilin avatar onayı.
final class AvatarConsentRecord {
  /// Kayıt.
  const AvatarConsentRecord({
    required this.disclosureVersion,
    required this.processingPolicyVersion,
    required this.providerId,
    required this.providerDisplayName,
  });

  /// Onaylanan bilgilendirme sürümü.
  final int disclosureVersion;

  /// Onaylanan veri işleme politikası sürümü.
  final int processingPolicyVersion;

  /// Onaylanan sağlayıcının kimliği.
  final String providerId;

  /// Diyalogda gösterilen sağlayıcı adı.
  final String providerDisplayName;

  /// Kayıt geçerli değerlerden mi oluşuyor.
  bool get isWellFormed =>
      disclosureVersion > 0 &&
      processingPolicyVersion > 0 &&
      providerId.isNotEmpty &&
      providerId.length <= 100 &&
      providerDisplayName.isNotEmpty &&
      providerDisplayName.length <= 100;

  @override
  bool operator ==(Object other) =>
      other is AvatarConsentRecord &&
      other.disclosureVersion == disclosureVersion &&
      other.processingPolicyVersion == processingPolicyVersion &&
      other.providerId == providerId &&
      other.providerDisplayName == providerDisplayName;

  @override
  int get hashCode => Object.hash(
    disclosureVersion,
    processingPolicyVersion,
    providerId,
    providerDisplayName,
  );
}

/// Avatar onayı deposu.
abstract interface class AvatarConsentStore {
  /// Profilin kaydı; yoksa `null`.
  Future<AvatarConsentRecord?> read(String profileKey);

  /// Kaydı yazar.
  Future<void> save(String profileKey, AvatarConsentRecord record);

  /// Kaydı siler.
  Future<void> remove(String profileKey);

  /// Kaydı olan profil anahtarları.
  Future<Set<String>> profileKeys();

  /// Kurulum kimliği; yoksa üretilir.
  Future<String> installId();

  /// Kurulum kimliğini yeniler.
  Future<void> renewInstallId();
}

String _newId(Random random) {
  final bytes = List<int>.generate(24, (_) => random.nextInt(256));
  return base64Url.encode(bytes).replaceAll('=', '');
}

/// Bellekte tutan depo (testler).
final class MemoryAvatarConsentStore implements AvatarConsentStore {
  /// Depo.
  MemoryAvatarConsentStore({Random? random})
    : _random = random ?? Random.secure();

  final Random _random;
  final Map<String, AvatarConsentRecord> _records = {};
  String? _installId;

  @override
  Future<AvatarConsentRecord?> read(String profileKey) async =>
      _records[profileKey];

  @override
  Future<void> save(String profileKey, AvatarConsentRecord record) async {
    if (!record.isWellFormed) throw ArgumentError('geçersiz onay kaydı');
    _records[profileKey] = record;
  }

  @override
  Future<void> remove(String profileKey) async => _records.remove(profileKey);

  @override
  Future<Set<String>> profileKeys() async => {..._records.keys};

  @override
  Future<String> installId() async => _installId ??= _newId(_random);

  @override
  Future<void> renewInstallId() async => _installId = _newId(_random);
}

/// Dosyada tutan depo.
final class FileAvatarConsentStore implements AvatarConsentStore {
  /// [directory] içinde [fileName] dosyasını kullanır.
  FileAvatarConsentStore(this.directory, {Random? random})
    : _random = random ?? Random.secure();

  /// Dosya adı.
  static const String fileName = 'yz_avatar.json';

  static const int _schema = 1;

  static final RegExp _installIdPattern = RegExp(r'^[A-Za-z0-9_-]{16,128}$');

  /// Dosya dizini.
  final Directory directory;

  final Random _random;
  Future<void> _queue = Future.value();

  File get _file => File('${directory.path}${Platform.pathSeparator}$fileName');

  @override
  Future<AvatarConsentRecord?> read(String profileKey) =>
      _locked(() async => (await _load()).records[profileKey]);

  @override
  Future<void> save(String profileKey, AvatarConsentRecord record) {
    if (!record.isWellFormed) throw ArgumentError('geçersiz onay kaydı');
    return _locked(() async {
      final state = await _load();
      state.records[profileKey] = record;
      state.installId ??= _newId(_random);
      await _save(state);
    });
  }

  @override
  Future<void> remove(String profileKey) => _locked(() async {
    final state = await _load();
    if (state.records.remove(profileKey) == null) return;
    await _save(state);
  });

  @override
  Future<Set<String>> profileKeys() =>
      _locked(() async => {...(await _load()).records.keys});

  @override
  Future<String> installId() => _locked(() async {
    final state = await _load();
    final existing = state.installId;
    if (existing != null) return existing;
    final created = state.installId = _newId(_random);
    await _save(state);
    return created;
  });

  @override
  Future<void> renewInstallId() => _locked(() async {
    final state = await _load();
    state.installId = _newId(_random);
    await _save(state);
  });

  Future<T> _locked<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<_State> _load() async {
    try {
      if (!_file.existsSync()) return _State();
      return _State.fromJson(jsonDecode(await _file.readAsString())) ??
          _State();
    } on Object {
      return _State();
    }
  }

  Future<void> _save(_State state) async {
    await directory.create(recursive: true);
    final temp = File('${_file.path}.tmp');
    await temp.writeAsString(jsonEncode(state.toJson()), flush: true);
    await temp.rename(_file.path);
  }
}

final class _State {
  _State({this.installId, Map<String, AvatarConsentRecord>? records})
    : records = records ?? {};

  String? installId;
  final Map<String, AvatarConsentRecord> records;

  static _State? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    if (json['schema'] != FileAvatarConsentStore._schema) return null;
    final id = json['installId'];
    if (id != null &&
        (id is! String ||
            !FileAvatarConsentStore._installIdPattern.hasMatch(id))) {
      return null;
    }
    final raw = json['profiles'];
    if (raw is! Map<String, Object?>) return null;
    final records = <String, AvatarConsentRecord>{};
    for (final entry in raw.entries) {
      final value = entry.value;
      if (value case {
        'disclosureVersion': final int disclosure,
        'processingPolicyVersion': final int processing,
        'providerId': final String providerId,
        'providerDisplayName': final String name,
      }) {
        final record = AvatarConsentRecord(
          disclosureVersion: disclosure,
          processingPolicyVersion: processing,
          providerId: providerId,
          providerDisplayName: name,
        );
        if (!record.isWellFormed) return null;
        records[entry.key] = record;
      } else {
        return null;
      }
    }
    return _State(installId: id as String?, records: records);
  }

  Map<String, Object?> toJson() => {
    'schema': FileAvatarConsentStore._schema,
    'installId': installId,
    'profiles': {
      for (final entry in records.entries)
        entry.key: {
          'disclosureVersion': entry.value.disclosureVersion,
          'processingPolicyVersion': entry.value.processingPolicyVersion,
          'providerId': entry.value.providerId,
          'providerDisplayName': entry.value.providerDisplayName,
        },
    },
  };
}
