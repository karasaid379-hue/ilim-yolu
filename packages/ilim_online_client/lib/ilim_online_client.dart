/// İlim Yolu çevrimiçi Serverpod istemcisi.
///
/// `Protocol` sınıfı hem sözleşme paketinde hem istemcide bulunduğu için
/// sözleşme paketinden `hide Protocol` ile alınır (aksi hâlde
/// `ambiguous_export`). `serverpod generate` bu dosyayı üretmez.
library;

export 'package:ilim_online_contracts/ilim_online_contracts.dart' hide Protocol;
export 'package:serverpod_client/serverpod_client.dart';

export 'src/protocol/protocol.dart';
