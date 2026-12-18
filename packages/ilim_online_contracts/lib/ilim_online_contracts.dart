/// İlim Yolu çevrimiçi API sözleşmeleri (Dal 2).
///
/// Serverpod shared package: modeller `*.spy.yaml` dosyalarından üretilir
/// (`lib/src/generated/`), saf modüller (sürüm karşılaştırma, yapısal tur
/// doğrulaması) elle yazılır. Çalışma zamanı bağımlılığı yalnız
/// `serverpod_serialization`'dır.
library;

export 'src/generated/protocol.dart';
export 'src/validation/round_upload_rules.dart';
export 'src/version/api_version.dart';
export 'src/version/app_version.dart';
