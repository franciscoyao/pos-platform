import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_core/pos_core.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('menu cache', () {
    test('upserts and sorts menus per restaurant', () async {
      await db.upsertCachedMenu(
        id: 'm2',
        restaurantId: 'r1',
        name: 'Jantar',
        payload: '{"name":"Jantar"}',
        cachedAt: DateTime.utc(2026, 12, 27, 10),
      );
      await db.upsertCachedMenu(
        id: 'm1',
        restaurantId: 'r1',
        name: 'Almoço',
        payload: '{"name":"Almoço"}',
      );
      await db.upsertCachedMenu(
        id: 'm3',
        restaurantId: 'r2',
        name: 'Outro',
        payload: '{}',
      );

      final menus = await db.cachedMenusForRestaurant('r1');
      expect(menus.map((m) => m.id), ['m1', 'm2']);
      expect(menus.first.payload, '{"name":"Almoço"}');

      // Same id replaces the payload instead of duplicating the row.
      await db.upsertCachedMenu(
        id: 'm2',
        restaurantId: 'r1',
        name: 'Jantar',
        payload: '{"name":"Jantar","v":2}',
      );
      final updated = await db.cachedMenusForRestaurant('r1');
      expect(updated.length, 2);
      expect(updated.last.payload, contains('"v":2'));
    });

    test('watch emits current and updated menus', () async {
      final emissions = <List<String>>[];
      final sub = db.watchCachedMenusForRestaurant('r1').listen((rows) {
        emissions.add(rows.map((r) => r.name).toList());
      });
      addTearDown(sub.cancel);

      await db.upsertCachedMenu(
        id: 'm1',
        restaurantId: 'r1',
        name: 'Almoço',
        payload: '{}',
      );
      await pumpEventQueue();
      await db.upsertCachedMenu(
        id: 'm2',
        restaurantId: 'r1',
        name: 'Jantar',
        payload: '{}',
      );
      await pumpEventQueue();
      expect(emissions.last, ['Almoço', 'Jantar']);
    });

    test('deletes menus for one restaurant or all', () async {
      await db.upsertCachedMenu(
        id: 'm1',
        restaurantId: 'r1',
        name: 'A',
        payload: '{}',
      );
      await db.upsertCachedMenu(
        id: 'm2',
        restaurantId: 'r2',
        name: 'B',
        payload: '{}',
      );

      expect(await db.deleteCachedMenusForRestaurant('r1'), 1);
      expect(await db.cachedMenusForRestaurant('r1'), isEmpty);
      expect((await db.cachedMenusForRestaurant('r2')).length, 1);

      expect(await db.clearCachedMenus(), 1);
      expect(await db.cachedMenusForRestaurant('r2'), isEmpty);
    });
  });

  group('local drafts', () {
    test('saveDraft preserves createdAt and restaurantId when updating', () async {
      final first = await db.saveDraft(
        id: 'draft-1',
        draftType: 'order',
        restaurantId: 'r1',
        payload: '{"step":1}',
        now: DateTime.utc(2026, 12, 27, 10),
      );
      expect(first.createdAt.toUtc(), DateTime.utc(2026, 12, 27, 10));
      expect(first.updatedAt.toUtc(), DateTime.utc(2026, 12, 27, 10));
      expect(first.restaurantId, 'r1');

      final second = await db.saveDraft(
        id: 'draft-1',
        draftType: 'order',
        payload: '{"step":2}',
        now: DateTime.utc(2026, 12, 27, 10, 5),
      );
      expect(second.payload, '{"step":2}');
      expect(second.createdAt.toUtc(), DateTime.utc(2026, 12, 27, 10));
      expect(second.updatedAt.toUtc(), DateTime.utc(2026, 12, 27, 10, 5));
      expect(second.restaurantId, 'r1');

      final fetched = await db.draftById('draft-1');
      expect(fetched!.payload, '{"step":2}');
      expect(await db.draftById('missing'), isNull);
    });

    test('drafts filter by type and sort newest first', () async {
      await db.saveDraft(
        id: 'a',
        draftType: 'order',
        payload: '{}',
        now: DateTime.utc(2026, 12, 27, 9),
      );
      await db.saveDraft(
        id: 'b',
        draftType: 'pref',
        payload: '{}',
        now: DateTime.utc(2026, 12, 27, 11),
      );
      await db.saveDraft(
        id: 'c',
        draftType: 'order',
        payload: '{}',
        now: DateTime.utc(2026, 12, 27, 10),
      );

      expect((await db.drafts()).map((d) => d.id), ['b', 'c', 'a']);
      expect((await db.drafts(draftType: 'order')).map((d) => d.id), [
        'c',
        'a',
      ]);
      expect((await db.draftsOfType('pref')).map((d) => d.id), ['b']);
    });

    test('watchDrafts emits updates and deletes', () async {
      final ids = <List<String>>[];
      final sub = db.watchDrafts(draftType: 'order').listen((rows) {
        ids.add(rows.map((r) => r.id).toList());
      });
      addTearDown(sub.cancel);

      await db.saveDraft(id: 'a', draftType: 'order', payload: '{}');
      await pumpEventQueue();
      await db.saveDraft(id: 'b', draftType: 'other', payload: '{}');
      await pumpEventQueue();
      await db.deleteDraft('a');
      await pumpEventQueue();

      expect(ids.last, isEmpty);
      expect(ids.any((e) => e.length == 1 && e.first == 'a'), isTrue);
    });

    test('deleteDraft and clearDrafts', () async {
      await db.saveDraft(id: 'a', draftType: 'order', payload: '{}');
      await db.saveDraft(id: 'b', draftType: 'order', payload: '{}');
      expect(await db.deleteDraft('a'), 1);
      expect(await db.deleteDraft('a'), 0);
      expect((await db.drafts()).map((d) => d.id), ['b']);
      expect(await db.clearDrafts(), 1);
      expect(await db.drafts(), isEmpty);
    });

    test('preferences use reserved draft type', () async {
      await db.setPrefPayload('printer-ip', '127.0.0.1');
      expect(await db.getPrefPayload('printer-ip'), '127.0.0.1');
      expect(await db.getPrefPayload('missing'), isNull);
      expect((await db.draftsOfType('pref')).map((d) => d.id), [
        'printer-ip',
      ]);

      await db.saveDraft(id: 'order-1', draftType: 'order', payload: '{}');
      expect(await db.getPrefPayload('order-1'), isNull);

      await db.removePref('printer-ip');
      expect(await db.getPrefPayload('printer-ip'), isNull);
      expect(await db.draftsOfType('pref'), isEmpty);
    });

    test('timestamps are stored in UTC', () async {
      final local = DateTime(2026, 12, 27, 12, 30);
      final saved = await db.saveDraft(
        id: 'tz',
        draftType: 'order',
        payload: '{}',
        now: local,
      );
      expect(saved.createdAt.toUtc(), local.toUtc());

      await db.upsertCachedMenu(
        id: 'tz-menu',
        restaurantId: 'r1',
        name: 'M',
        payload: '{}',
        cachedAt: local,
      );
      final menu = (await db.cachedMenusForRestaurant('r1')).single;
      expect(menu.cachedAt.toUtc(), local.toUtc());
    });
  });
}
