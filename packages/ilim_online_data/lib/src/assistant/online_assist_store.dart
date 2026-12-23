/// Çevrimiçi anlama ayarları (B5; ADR 0023 §2).
///
/// Cihazda tek bir JSON dosyasında tutulur:
/// - profil başına açık/kapalı, onaylanan bilgilendirme sürümü ve onaylanan
///   sağlayıcının görünen adı (yönetici kararı 2026-12-20; ad yalnız
///   sağlayıcı etiketidir, kişisel veri değildir),
/// - kuruluma özel rastgele kimlik (`installId`; yalnız sunucu hız sınırı
///   için, ADR 0024 §4).
///
/// Dosyanın dizini dışarıdan verilir (uygulama destek dizini; testte geçici
/// dizin). Dosya bozuksa ya da okunamıyorsa her profil **kapalı** sayılır.
/// Kapatma her zaman tek adımdır ve kurulum kimliğini yeniler. Yazma
/// atomiktir (geçici dosya + yeniden adlandırma). Ad, yaş ve metin
/// saklanmaz.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Bir profilin ayarı.
final class OnlineAssistSettings {
  /// Bir ayar oluşturur.
  ///
  /// [acceptedProviderName] verilmezse (sağlayıcı adı saklanmamış eski kayıt)
  /// onay hiçbir sunucu sağlayıcısıyla eşleşmez: politika onu eskimiş sayar
  /// ve yeniden onay ister (`OnlineAssistPolicy.consentMatches`).
  const OnlineAssistSettings({
    required this.enabled,
    required this.acceptedDisclosureVersion,
    this.acceptedProviderName,
  });

  /// Kapalı ve onaysız (varsayılan).
  static const OnlineAssistSettings off = OnlineAssistSettings(
    enabled: false,
    acceptedDisclosureVersion: 0,
  );

  /// Kullanıcı açtı mı.
  final bool enabled;

  /// Onaylanan bilgilendirme sürümü (0: onay yok).
  final int acceptedDisclosureVersion;

  /// Onay diyaloğunda gösterilen ve onaylanan sağlayıcının görünen adı
  /// (sunucu `policy()` yanıtındaki ad). `null`: ad saklanmamış eski kayıt.
  final String? acceptedProviderName;

  /// Onay var mı.
  bool get hasConsent => acceptedDisclosureVersion > 0;

  @override
  bool operator ==(Object other) =>
      other is OnlineAssistSettings &&
      other.enabled == enabled &&
      other.acceptedDisclosureVersion == acceptedDisclosureVersion &&
      other.acceptedProviderName == acceptedProviderName;

  @override
  int get hashCode =>
      Object.hash(enabled, acceptedDisclosureVersion, acceptedProviderName);

  @override
  String toString() =>
      'OnlineAssistSettings(enabled: $enabled, '
      'disclosure: $acceptedDisclosureVersion, '
      'provider: $acceptedProviderName)';
}

/// Profil başına çevrimiçi anlama ayarı ve kurulum kimliği.
///
/// Uygulama [OnlineAssistStore] (dosya) kullanır; [MemoryOnlineAssistStore]
/// testler ve dosya sistemi olmayan önizlemeler içindir.
abstract interface class OnlineAssistSettingsStore {
  /// Profilin ayarı; kayıt yoksa kapalı.
  Future<OnlineAssistSettings> read(String profileKey);

  /// Bilgilendirme [disclosureVersion], onay diyaloğunda adı gösterilen
  /// [providerName] sağlayıcısı için onaylandı ve açıldı.
  Future<void> enable(
    String profileKey, {
    required int disclosureVersion,
    required String providerName,
  });

  /// Kapatır: onay silinir ve kurulum kimliği yenilenir (ADR 0023 §2).
  Future<void> disable(String profileKey);

  /// Kurulum kimliği; yoksa üretilir.
  Future<String> installId();
}

/// Bellekte tutan depo (testler). Kurallar [OnlineAssistStore] ile aynıdır.
final class MemoryOnlineAssistStore implements OnlineAssistSettingsStore {
  /// Bir depo oluşturur; [random] kimlik üretimi içindir.
  MemoryOnlineAssistStore({Random? random})
    : _random = random ?? Random.secure();

  final Random _random;
  final Map<String, OnlineAssistSettings> _profiles = {};
  String? _installId;

  /// Kapatma sayısı (testler).
  int disableCount = 0;

  @override
  Future<OnlineAssistSettings> read(String profileKey) async =>
      _profiles[profileKey] ?? OnlineAssistSettings.off;

  @override
  Future<void> enable(
    String profileKey, {
    required int disclosureVersion,
    required String providerName,
  }) async {
    _checkConsent(disclosureVersion, providerName);
    _profiles[profileKey] = OnlineAssistSettings(
      enabled: true,
      acceptedDisclosureVersion: disclosureVersion,
      acceptedProviderName: providerName,
    );
    _installId ??= _newInstallIdFor(_random);
  }

  @override
  Future<void> disable(String profileKey) async {
    disableCount++;
    _profiles.remove(profileKey);
    _installId = _newInstallIdFor(_random);
  }

  @override
  Future<String> installId() async => _installId ??= _newInstallIdFor(_random);
}

/// Sağlayıcı adının en çok uzunluğu (dosya doğrulaması ve [enable]).
const int _maxProviderNameLength = 100;

bool _validProviderName(String name) =>
    name.trim().isNotEmpty && name.length <= _maxProviderNameLength;

void _checkConsent(int disclosureVersion, String providerName) {
  if (disclosureVersion < 1) {
    throw ArgumentError.value(disclosureVersion, 'disclosureVersion');
  }
  if (!_validProviderName(providerName)) {
    throw ArgumentError.value(providerName, 'providerName');
  }
}

String _newInstallIdFor(Random random) {
  final bytes = List<int>.generate(24, (_) => random.nextInt(256));
  return base64Url.encode(bytes).replaceAll('=', '');
}

/// Dosyada tutan ayar deposu.
final class OnlineAssistStore implements OnlineAssistSettingsStore {
  /// [directory] içinde [fileName] dosyasını kullanır. [random] kimlik
  /// üretimi içindir (varsayılan: güvenli rastgele).
  OnlineAssistStore(
    this.directory, {
    this.fileName = defaultFileName,
    Random? random,
  }) : _random = random ?? Random.secure();

  /// Varsayılan dosya adı.
  static const String defaultFileName = 'cevrimici_anlama.json';

  static const int _schema = 1;

  /// Dosya dizini.
  final Directory directory;

  /// Dosya adı.
  final String fileName;

  final Random _random;
  Future<void> _queue = Future.value();

  static final RegExp _installIdPattern = RegExp(r'^[A-Za-z0-9_-]{16,128}$');

  File get _file => File('${directory.path}${Platform.pathSeparator}$fileName');

  /// Profilin ayarı; dosya yoksa ya da bozuksa kapalı.
  @override
  Future<OnlineAssistSettings> read(String profileKey) => _locked(
    () async =>
        (await _load()).profiles[profileKey] ?? OnlineAssistSettings.off,
  );

  /// Bilgilendirme [disclosureVersion], [providerName] için onaylandı ve
  /// açıldı.
  @override
  Future<void> enable(
    String profileKey, {
    required int disclosureVersion,
    required String providerName,
  }) {
    _checkConsent(disclosureVersion, providerName);
    return _locked(() async {
      final state = await _load();
      state.profiles[profileKey] = OnlineAssistSettings(
        enabled: true,
        acceptedDisclosureVersion: disclosureVersion,
        acceptedProviderName: providerName,
      );
      state.installId ??= _newInstallId();
      await _save(state);
    });
  }

  /// Kapatır: onay silinir ve kurulum kimliği yenilenir (ADR 0023 §2).
  @override
  Future<void> disable(String profileKey) => _locked(() async {
    final state = await _load();
    state.profiles.remove(profileKey);
    state.installId = _newInstallId();
    await _save(state);
  });

  /// Kurulum kimliği; yoksa üretilip saklanır.
  @override
  Future<String> installId() => _locked(() async {
    final state = await _load();
    final existing = state.installId;
    if (existing != null) return existing;
    final created = state.installId = _newInstallId();
    await _save(state);
    return created;
  });

  String _newInstallId() => _newInstallIdFor(_random);

  Future<T> _locked<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<_State> _load() async {
    try {
      if (!_file.existsSync()) return _State();
      final json = jsonDecode(await _file.readAsString());
      return _State.fromJson(json) ?? _State();
    } on Object {
      // Bozuk ya da okunamayan dosya: her profil kapalı.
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
  _State({this.installId, Map<String, OnlineAssistSettings>? profiles})
    : profiles = profiles ?? {};

  String? installId;
  final Map<String, OnlineAssistSettings> profiles;

  static _State? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    if (json['schema'] != OnlineAssistStore._schema) return null;
    final id = json['installId'];
    if (id != null &&
        (id is! String || !OnlineAssistStore._installIdPattern.hasMatch(id))) {
      return null;
    }
    final rawProfiles = json['profiles'];
    if (rawProfiles is! Map<String, Object?>) return null;
    final profiles = <String, OnlineAssistSettings>{};
    for (final entry in rawProfiles.entries) {
      final value = entry.value;
      if (value is! Map<String, Object?>) return null;
      final enabled = value['enabled'];
      final version = value['disclosureVersion'];
      if (enabled is! bool || version is! int || version < 0) return null;
      // Sağlayıcı adı 2026-12-20'de eklendi: eski kayıtta yoktur (null;
      // politika yeniden onay ister). Varsa geçerli bir ad olmalıdır.
      final provider = value['providerName'];
      if (provider != null &&
          (provider is! String || !_validProviderName(provider))) {
        return null;
      }
      profiles[entry.key] = OnlineAssistSettings(
        enabled: enabled,
        acceptedDisclosureVersion: version,
        acceptedProviderName: provider as String?,
      );
    }
    return _State(installId: id as String?, profiles: profiles);
  }

  Map<String, Object?> toJson() => {
    'schema': OnlineAssistStore._schema,
    'installId': installId,
    'profiles': {
      for (final entry in profiles.entries)
        entry.key: {
          'enabled': entry.value.enabled,
          'disclosureVersion': entry.value.acceptedDisclosureVersion,
          'providerName': ?entry.value.acceptedProviderName,
        },
    },
  };
}
