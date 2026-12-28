import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Menu snapshots cached for offline viewing. [payload] holds the raw JSON
/// returned by the API so cached data never depends on generated models.
class CachedMenus extends Table {
  TextColumn get id => text()();
  TextColumn get restaurantId => text()();
  TextColumn get name => text()();
  TextColumn get payload => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Unfinished local work (orders, edits) kept on the device until submitted.
class LocalDrafts extends Table {
  TextColumn get id => text()();
  TextColumn get draftType => text()();
  TextColumn get restaurantId => text().nullable()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [CachedMenus, LocalDrafts])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  // --- Menu cache -----------------------------------------------------------

  Future<void> upsertCachedMenu({
    required String id,
    required String restaurantId,
    required String name,
    required String payload,
    DateTime? cachedAt,
  }) {
    return into(cachedMenus).insertOnConflictUpdate(
      CachedMenusCompanion.insert(
        id: id,
        restaurantId: restaurantId,
        name: name,
        payload: payload,
        cachedAt: (cachedAt ?? DateTime.now()).toUtc(),
      ),
    );
  }

  Future<List<CachedMenusData>> cachedMenusForRestaurant(String restaurantId) {
    return (select(cachedMenus)
          ..where((t) => t.restaurantId.equals(restaurantId))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Stream<List<CachedMenusData>> watchCachedMenusForRestaurant(String restaurantId) {
    return (select(cachedMenus)
          ..where((t) => t.restaurantId.equals(restaurantId))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<int> deleteCachedMenusForRestaurant(String restaurantId) {
    return (delete(cachedMenus)
          ..where((t) => t.restaurantId.equals(restaurantId)))
        .go();
  }

  Future<int> clearCachedMenus() => delete(cachedMenus).go();

  // --- Local drafts ---------------------------------------------------------

  Future<LocalDraft> saveDraft({
    required String id,
    required String draftType,
    String? restaurantId,
    required String payload,
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).toUtc();
    // Single statement keeps hot edits (basket changes, print attempts) to one
    // round trip while preserving createdAt and a previously stored restaurant.
    final rows = await customSelect(
      'INSERT INTO local_drafts '
      '(id, draft_type, restaurant_id, payload, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?) '
      'ON CONFLICT(id) DO UPDATE SET '
      'draft_type = excluded.draft_type, '
      'restaurant_id = COALESCE(excluded.restaurant_id, local_drafts.restaurant_id), '
      'payload = excluded.payload, '
      'updated_at = excluded.updated_at '
      'RETURNING id, draft_type, restaurant_id, payload, created_at, updated_at',
      variables: [
        Variable<String>(id),
        Variable<String>(draftType),
        Variable<String>(restaurantId),
        Variable<String>(payload),
        Variable<DateTime>(timestamp),
        Variable<DateTime>(timestamp),
      ],
      readsFrom: {localDrafts},
    ).get();
    return localDrafts.map(rows.single.data);
  }

  Future<LocalDraft?> draftById(String id) {
    return (select(localDrafts)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<LocalDraft>> drafts({String? draftType}) {
    final query = select(localDrafts);
    if (draftType != null) {
      query.where((t) => t.draftType.equals(draftType));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.get();
  }

  Stream<List<LocalDraft>> watchDrafts({String? draftType}) {
    final query = select(localDrafts);
    if (draftType != null) {
      query.where((t) => t.draftType.equals(draftType));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch();
  }

  Future<int> deleteDraft(String id) {
    return (delete(localDrafts)..where((t) => t.id.equals(id))).go();
  }

  Future<int> clearDrafts() => delete(localDrafts).go();

  // --- Preferences (stored as local drafts with draftType = 'pref') ---------

  Future<String?> getPrefPayload(String key) async {
    final row = await draftById(key);
    if (row == null || row.draftType != 'pref') return null;
    return row.payload;
  }

  Future<void> setPrefPayload(String key, String payload) {
    return saveDraft(id: key, draftType: 'pref', payload: payload);
  }

  Future<void> removePref(String key) => deleteDraft(key);

  Future<List<LocalDraft>> draftsOfType(String draftType) => drafts(draftType: draftType);

}

/// Opens the on-device SQLite database used for menu caching and drafts.
AppDatabase openAppDatabase({String name = 'pos_local'}) =>
    AppDatabase(driftDatabase(name: name));
