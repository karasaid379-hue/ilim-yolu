/// İlim Yolu çevrimdışı veri katmanı: content.db ve user.db depoları.
library;

export 'src/content/content_database.dart'
    show ContentDatabase, ContentSchemaMismatch, PackMetaKeys, levelBit;
export 'src/content/drift_content_repository.dart';
export 'src/content/drift_question_repository.dart';
export 'src/offline_data_environment.dart';
export 'src/pack/content_pack_installer.dart';
export 'src/pack/installed_content_pack_source.dart';
export 'src/user/a5_backfill.dart';
export 'src/user/drift_badge_repository.dart';
export 'src/user/drift_device_settings_repository.dart';
export 'src/user/drift_mistake_repository.dart';
export 'src/user/drift_outbox_reader.dart';
export 'src/user/drift_profile_repository.dart';
export 'src/user/drift_round_repository.dart';
export 'src/user/file_parent_gate_store.dart';
export 'src/user/user_data_full_check.dart';
export 'src/user/user_data_suspicion.dart';
export 'src/user/user_data_vault.dart';
export 'src/user/user_database.dart' show UserDatabase;
export 'src/user/user_db_health.dart';

/// Paket adı.
const String ilimOfflineDataPackageName = 'ilim_offline_data';
