/// İlim Yolu içerik aracı.
library;

export 'package:ilim_core/json_schema_lite.dart';

export 'src/content_check.dart';
export 'src/diagnostic.dart';
export 'src/kaynak_kaydi.dart';
export 'src/konu_agaci.dart';
export 'src/pack/pack_builder.dart';
export 'src/pack/release_gate.dart';
export 'src/pack/trial_pack.dart';
export 'src/repo_root.dart';
export 'src/runner.dart';
export 'src/stats.dart';
export 'src/validate/benzerlik.dart';
export 'src/validate/metin_kurallari.dart';
export 'src/validate/niyet_jsonl.dart';
export 'src/validate/onay_kurallari.dart';
export 'src/validate/soru_kurallari.dart';
export 'src/verify/verify_pack.dart';
export 'src/verify/zip_reader.dart';

/// Aracın sürümü.
const String icerikCliVersion = '0.0.1';
