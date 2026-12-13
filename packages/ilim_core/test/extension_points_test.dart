import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

final class _FakeOutbox implements OutboxReader {
  _FakeOutbox(this._entries);

  final List<OutboxEntry> _entries;

  @override
  Future<List<OutboxEntry>> pending({int limit = 100}) async =>
      _entries.take(limit).toList();

  @override
  Future<void> markSent(List<int> ids) async =>
      _entries.removeWhere((e) => ids.contains(e.id));
}

final class _FakePacks implements ContentPackSource {
  @override
  String get id => 'sahte';

  @override
  Future<ContentPackManifest?> latest() async => ContentPackManifest(
    packVersion: '0.0.1',
    schemaVersion: 1,
    questionCount: 3,
    sha256: 'abc',
    createdAt: DateTime.utc(2026, 1, 1),
    dev: true,
  );
}

final class _FakeSource implements LeaderboardSource {
  @override
  String get id => 'cihaz';
}

final class _FakeModule implements FeatureModule {
  ModuleContext? received;

  @override
  String get id => 'sahte-modul';

  @override
  List<LeaderboardSource> get leaderboardSources => [_FakeSource()];

  @override
  IntentParser? get intentParser => null;

  @override
  Future<void> init(ModuleContext context) async => received = context;
}

void main() {
  final created = DateTime.utc(2026, 1, 1);

  test('OutboxEntry eşitliği ve hashCode', () {
    final a = OutboxEntry(
      id: 1,
      kind: 'round',
      payloadJson: '{}',
      createdAt: created,
    );
    final b = OutboxEntry(
      id: 1,
      kind: 'round',
      payloadJson: '{}',
      createdAt: created,
    );
    final c = OutboxEntry(
      id: 2,
      kind: 'round',
      payloadJson: '{}',
      createdAt: created,
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(c));
  });

  test('markSent sonrası pending boş', () async {
    final outbox = _FakeOutbox([
      OutboxEntry(id: 1, kind: 'k', payloadJson: '{}', createdAt: created),
      OutboxEntry(id: 2, kind: 'k', payloadJson: '{}', createdAt: created),
    ]);
    expect(await outbox.pending(), hasLength(2));
    expect(await outbox.pending(limit: 1), hasLength(1));
    await outbox.markSent([1, 2]);
    expect(await outbox.pending(), isEmpty);
  });

  test('FeatureModule sahte uygulaması init ile bağlam alır', () async {
    final module = _FakeModule();
    final context = ModuleContext(
      outbox: _FakeOutbox([]),
      contentPacks: _FakePacks(),
    );
    await module.init(context);
    expect(module.received, same(context));
    expect(module.leaderboardSources.single.id, 'cihaz');
    expect(module.intentParser, isNull);
    final manifest = await context.contentPacks.latest();
    expect(manifest?.questionCount, 3);
  });
}
