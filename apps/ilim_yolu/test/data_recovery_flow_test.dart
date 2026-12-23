// Uygulama düzeyinde veri dayanıklılığı: açılamayan veride doğru ekran,
// kurtarma işlemleri gerçek klasörlerde, soru paketi yeniden denemesi.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:ilim_yolu/data/device_data.dart';
import 'package:ilim_yolu/data_error_app.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Dosya işlemleri sahte zaman dışında ilerler.
Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
  expect(finder, findsWidgets);
}

/// Sahte zaman dışındaki ve içindeki bekleyen işler bitsin.
Future<void> _idle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Bağlantısı testin sahte zamanında açılmış [work] bitene kadar ilerletir.
Future<void> _finish(WidgetTester tester, Future<void> Function() work) async {
  var done = false;
  unawaited(work().whenComplete(() => done = true));
  for (var i = 0; i < 100 && !done; i++) {
    await _idle(tester);
  }
  expect(done, isTrue);
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

/// Kapıyı doğru cevaplayıp onaylar.
Future<void> _passAndConfirm(WidgetTester tester) async {
  final question = ProviderScope.containerOf(
    tester.element(find.byType(ParentGateDialog)),
  ).read(parentGateLogicProvider).question!;
  await tester.enterText(find.byKey(parentGateAnswerKey), '${question.answer}');
  await tester.pump();
  await _tap(tester, parentGateConfirmKey);
  await tester.tap(find.byKey(confirmAcceptKey));
}

void main() {
  late Directory support;
  late UserDataVault vault;

  setUp(() {
    support = Directory.systemTemp.createTempSync('ilim_yolu_kurtarma');
    addTearDown(() => support.deleteSync(recursive: true));
    vault = UserDataVault(support);
    vault.userDirectory.createSync();
  });

  File live() => File.fromUri(vault.userDirectory.uri.resolve(userDbFileName));
  File old() => File.fromUri(vault.oldDirectory.uri.resolve(userDbFileName));

  /// `bozuk` yazan dosya varken bozukluk bildiren açılış.
  Future<OfflineDataEnvironment> openFake() async {
    if (live().existsSync() && live().readAsStringSync() == 'bozuk') {
      throw const UserDataException(UserDataProblem.corrupt);
    }
    return memoryEnvironment();
  }

  Future<void> start(WidgetTester tester, {OfflineDataFactory? data}) async {
    reduceMotion(tester);
    await tester.pumpWidget(const SizedBox());
    await bootstrap(
      modules: const [],
      data: data ?? openFake,
      audio: silentAudio,
      vault: () async => vault,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('bozuk veride kurtarma açılır; kendiliğinden hiçbir şey '
      'değişmez; yeniden dene dosyaya dokunmaz', (tester) async {
    live().writeAsStringSync('bozuk');

    await start(tester);

    expect(find.byType(DataRecoveryScreen), findsOneWidget);
    expect(find.byType(IlimYoluApp), findsNothing);
    await _tap(tester, recoveryRetryKey);
    expect(find.byType(DataRecoveryScreen), findsOneWidget);
    expect(live().readAsStringSync(), 'bozuk');
    expect(vault.hasOldCopy, isFalse);
  });

  testWidgets('yeni başla: eski dosya kenara alınır, uygulama boş açılır, '
      'profilden kaldırılabilir', (tester) async {
    live().writeAsStringSync('bozuk');
    await start(
      tester,
      data: () async {
        final environment = await openFake();
        // Profil sekmesine ulaşmak için yeni kayıtta bir profil.
        await environment.profiles.create(
          name: 'Kukla',
          age: 19,
          avatarId: 'a',
        );
        return environment;
      },
    );

    await _tap(tester, recoveryStartFreshKey);
    await _passAndConfirm(tester);
    await _until(tester, find.byType(IlimYoluApp));

    expect(old().readAsStringSync(), 'bozuk');
    expect(live().existsSync(), isFalse);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Navigator).first),
    );
    container.read(appRouterProvider).go(profilePath);
    await _until(tester, find.byKey(oldDataCopyKey));

    await _tap(tester, oldDataCopyKey);
    await _passAndConfirm(tester);
    for (var i = 0; i < 20 && old().existsSync(); i++) {
      await _idle(tester);
    }
    await tester.pumpAndSettle();

    expect(vault.oldDirectory.existsSync(), isFalse);
    expect(vault.hasRemovableData, isFalse);
    expect(find.byKey(oldDataCopyKey), findsNothing);
  });

  testWidgets('ikinci bozulmada eski kopya onayla değiştirilir', (
    tester,
  ) async {
    vault.oldDirectory.createSync();
    old().writeAsStringSync('daha eski');
    live().writeAsStringSync('bozuk');
    await start(tester);
    expect(find.textContaining('saklanan eski kopya'), findsNothing);
    await _tap(tester, recoveryStartFreshKey);
    final question = ProviderScope.containerOf(
      tester.element(find.byType(ParentGateDialog)),
    ).read(parentGateLogicProvider).question!;
    await tester.enterText(
      find.byKey(parentGateAnswerKey),
      '${question.answer}',
    );
    await tester.pump();
    await _tap(tester, parentGateConfirmKey);
    expect(find.textContaining('saklanan eski kopya'), findsOneWidget);
    await tester.tap(find.byKey(confirmAcceptKey));
    await _until(tester, find.byType(IlimYoluApp));

    expect(old().readAsStringSync(), 'bozuk');
    expect(
      support.listSync().map((e) => e.uri.pathSegments.reversed.elementAt(1)),
      ['user_old'],
    );
  });

  testWidgets('kaldır: okunamayan dosya ve eski kopya gider', (tester) async {
    vault.oldDirectory.createSync();
    old().writeAsStringSync('daha eski');
    live().writeAsStringSync('bozuk');
    await start(tester);

    await _tap(tester, recoveryRemoveKey);
    await _passAndConfirm(tester);
    await _until(tester, find.byType(IlimYoluApp));

    expect(support.listSync(), isEmpty);
  });

  group('açılışta tamamı denetlenmeyen büyük dosya', () {
    late List<OfflineDataEnvironment> opened;

    Future<OfflineDataEnvironment> openReal() async {
      final environment = await OfflineDataEnvironment.open(
        contentDirectory: Directory.fromUri(support.uri.resolve('content/')),
        userDirectory: vault.userDirectory,
        readAsset: (name) async => null,
        allowDev: true,
      );
      opened.add(environment);
      return environment;
    }

    /// Tek profilli, boş sayfalarla sınırın üstüne çıkarılmış dosya. [broken]
    /// ise boş sayfa listesi dolu bir sayfayı (profil tablosu) boş gösterir;
    /// kısmi denetim bunu görmez.
    Future<void> writeLarge({required bool broken}) async {
      final environment = await openReal();
      await environment.profiles.create(name: 'Kukla', age: 19, avatarId: 'a');
      final database = (environment.rounds as DriftRoundRepository).database;
      Future<int> number(String sql) async =>
          (await database.customSelect(sql).getSingle()).data.values.single!
              as int;
      await database.customStatement('PRAGMA secure_delete = OFF');
      await database.customStatement(
        'INSERT INTO outbox (profile_id, kind, payload_json, created_at) '
        "VALUES (1, 'kukla', zeroblob($fullCheckLimitBytes), 0)",
      );
      await database.customStatement('DELETE FROM outbox');
      // Rozeti verilmemiş bir tur: doldurma bu işareti kaldırır.
      await database.customStatement(
        'INSERT INTO app_meta (key, value) '
        "VALUES ('$badgesPendingKey', 'kukla')",
      );
      final root = await number(
        "SELECT rootpage FROM sqlite_master WHERE name = 'profiles'",
      );
      final size = await number('PRAGMA page_size');
      await environment.close();
      opened.clear();
      expect(live().lengthSync(), greaterThan(fullCheckLimitBytes));
      if (!broken) return;
      final bytes = live().readAsBytesSync();
      final data = ByteData.sublistView(bytes);
      final trunk = (data.getUint32(32) - 1) * size;
      for (var i = 0; i < data.getUint32(trunk + 4); i++) {
        data.setUint32(trunk + 8 + i * 4, root);
      }
      live().writeAsBytesSync(bytes, flush: true);
    }

    setUp(() => opened = []);

    /// Gerçek veritabanı ayrı bir isolate'tedir: açılış beklenmez, [screen]
    /// gelene kadar ilerletilir.
    Future<void> launch(
      WidgetTester tester,
      Finder screen, {
      OfflineDataFactory? data,
    }) async {
      reduceMotion(tester);
      await tester.pumpWidget(const SizedBox());
      final launching = bootstrap(
        modules: const [],
        data: data ?? openReal,
        audio: silentAudio,
        vault: () async => vault,
      );
      await _until(tester, screen);
      await launching;
    }

    testWidgets('bozuksa kurtarmaya geçer, hiçbir şey yazılmaz; yeniden dene '
        've yeni açılış uygulamayı açmaz', (tester) async {
      await tester.runAsync(() => writeLarge(broken: true));
      final bytes = live().readAsBytesSync();
      final marked = <Object?>[];
      var written = false;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        backupChannel,
        (call) async {
          marked.addAll(call.arguments as List<Object?>);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          backupChannel,
          null,
        ),
      );
      await launch(
        tester,
        find.byType(DataRecoveryScreen),
        data: () async {
          final environment = await openReal();
          // Denetim bitmeden gelen yazma.
          unawaited(
            environment.profiles
                .markUsed(1)
                .then((_) => written = true, onError: (Object _) {}),
          );
          return environment;
        },
      );

      expect(written, isFalse);
      expect(opened, hasLength(1));
      expect(find.byType(IlimYoluApp), findsNothing);
      await _idle(tester);
      expect(live().readAsBytesSync(), bytes);
      expect(vault.suspicion.isSet, isTrue);
      expect(
        marked.cast<String>(),
        contains(contains(UserDataSuspicion.directoryName)),
        reason: 'işaret iOS yedeğine girmez',
      );

      // Yeniden dene: bu kez açılmadan önce tamamı denetlenir.
      await _tap(tester, recoveryRetryKey);
      for (var i = 0; i < 20; i++) {
        await _idle(tester);
        expect(find.byType(IlimYoluApp), findsNothing);
      }
      expect(find.byType(DataRecoveryScreen), findsOneWidget);
      expect(opened, hasLength(1), reason: 'veri ortamı hiç açılmadı');
      expect(live().readAsBytesSync(), bytes);
      expect(vault.hasOldCopy, isFalse);

      // Yeni başla: işaret de kalkar.
      await _tap(tester, recoveryStartFreshKey);
      await _passAndConfirm(tester);
      await _until(tester, find.byType(IlimYoluApp));
      expect(old().readAsBytesSync(), bytes);
      expect(vault.suspicion.isSet, isFalse);
      await tester.pumpWidget(const SizedBox());
      await _finish(tester, opened.last.close);
    });

    testWidgets('temizse uygulama hemen açılır; doldurma ve yazmalar '
        'denetimden sonra çalışır', (tester) async {
      await tester.runAsync(() => writeLarge(broken: false));

      await launch(tester, find.byType(IlimYoluApp));
      final environment = opened.single;
      for (var i = 0; i < 100 && environment.awaitsFullCheck; i++) {
        await _idle(tester);
      }

      expect(environment.awaitsFullCheck, isFalse);
      expect(find.byType(DataRecoveryScreen), findsNothing);
      var pending = 1;
      for (var i = 0; i < 20 && pending > 0; i++) {
        await _finish(tester, () async {
          final rows = await (environment.rounds as DriftRoundRepository)
              .database
              .customSelect(
                "SELECT 1 FROM app_meta WHERE key = '$badgesPendingKey'",
              )
              .get();
          pending = rows.length;
        });
      }
      expect(pending, 0, reason: 'doldurma denetimden sonra çalıştı');
      await _finish(tester, () => environment.profiles.markUsed(1));
      await tester.pumpWidget(const SizedBox());
      await _finish(tester, environment.close);
    });
  });

  testWidgets('kapı bekleme durumu veritabanı olmadan kalıcıdır', (
    tester,
  ) async {
    live().writeAsStringSync('bozuk');
    final gate = File.fromUri(support.uri.resolve(recoveryGateFileName))
      ..writeAsStringSync('{"failures":3,"locked":true}');
    await start(tester);

    await _tap(tester, recoveryStartFreshKey);
    await _until(tester, find.textContaining('saniye bekleyin'));

    expect(find.byKey(parentGateAnswerKey), findsNothing);
    expect(live().readAsStringSync(), 'bozuk');
    expect(gate.existsSync(), isTrue);
    await _tap(tester, parentGateCancelKey);
  });

  for (final (problem, title) in [
    (UserDataProblem.unavailable, 'Veriler açılamadı'),
    (UserDataProblem.newerVersion, 'Uygulamayı güncelleyin'),
  ]) {
    testWidgets('${problem.name}: kurtarma sunulmaz; yeniden dene açar', (
      tester,
    ) async {
      live().writeAsStringSync('sağlam');
      var fail = true;
      var attempts = 0;

      await start(
        tester,
        data: () async {
          attempts++;
          if (fail) throw UserDataException(problem);
          return memoryEnvironment();
        },
      );

      expect(find.text(title), findsOneWidget);
      expect(find.byType(DataRecoveryScreen), findsNothing);
      expect(find.text('Yeni başla'), findsNothing);
      // Yine açılamıyorsa aynı ekran kalır.
      await tester.tap(find.byType(IyButton));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text(title), findsOneWidget);
      // Önceki deneme sahte zaman dışında da bitsin.
      await _idle(tester);

      fail = false;
      await tester.tap(find.byType(IyButton));
      await _until(tester, find.byType(IlimYoluApp));
      expect(attempts, 3);
      expect(live().readAsStringSync(), 'sağlam');
      expect(vault.hasOldCopy, isFalse);
    });
  }

  testWidgets('kurtarma klasörü açılamazsa hata ekranı kalır', (tester) async {
    reduceMotion(tester);
    await tester.pumpWidget(const SizedBox());

    await bootstrap(
      modules: const [],
      data: () async => throw const UserDataException(UserDataProblem.corrupt),
      vault: () async => throw const FileSystemException('kukla'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DataErrorApp), findsOneWidget);
    expect(find.byType(DataRecoveryScreen), findsNothing);
  });

  testWidgets('soru paketi yeniden denenir; uygulama çökmez, profil durur', (
    tester,
  ) async {
    var reads = 0;
    final environment = (await tester.runAsync(() async {
      final environment = await OfflineDataEnvironment.open(
        contentDirectory: Directory.fromUri(support.uri.resolve('content/')),
        userDirectory: vault.userDirectory,
        readAsset: (name) async {
          reads++;
          return null;
        },
        allowDev: true,
      );
      await environment.profiles.create(name: 'Kukla', age: 19, avatarId: 'a');
      return environment;
    }))!;

    // Gerçek veritabanı ayrı bir isolate'tedir: açılış beklenmez, ekran
    // gelene kadar ilerletilir.
    reduceMotion(tester);
    await tester.pumpWidget(const SizedBox());
    final launching = bootstrap(
      modules: const [],
      data: () async => environment,
      audio: silentAudio,
      vault: () async => vault,
    );
    await _until(tester, find.byKey(contentRetryKey));
    await launching;
    expect(find.byKey(homeStartKey), findsNothing);
    expect(find.text('Yine açılamadı.'), findsNothing);
    final before = reads;
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );

    await tester.tap(find.byKey(contentRetryKey));
    for (var i = 0; i < 100 && reads == before; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Yeni sağlayıcı kabı kurulur; paket hâlâ yoksa aynı bölüm kalır.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();

    expect(reads, greaterThan(before));
    expect(find.byKey(contentRetryKey), findsOneWidget);
    expect(find.text('Yine açılamadı.'), findsOneWidget);
    expect(find.text('Kukla'), findsWidgets);
    expect(
      ProviderScope.containerOf(tester.element(find.byType(HomeScreen))),
      isNot(same(container)),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(environment.close);
  });
}
