import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

/// Example: Cached user data table
class CachedUsers extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get name => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  DateTimeColumn get lastSynced => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Example: Offline queue for pending actions
class OfflineQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get actionType => text()(); // 'create', 'update', 'delete'
  TextColumn get entityType => text()(); // 'user', 'post', etc.
  TextColumn get payload => text()(); // JSON payload
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get syncedAt => dateTime().nullable()();
}

/// App database with offline-first capabilities
@DriftDatabase(tables: [CachedUsers, OfflineQueue])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Add migrations here as schema evolves
      // Example:
      // if (from < 2) {
      //   await m.addColumn(cachedUsers, cachedUsers.newColumn);
      // }
    },
  );

  // ═══════════════════════════════════════════════════════════
  // CACHED USERS OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Get all cached users
  Future<List<CachedUser>> getAllCachedUsers() {
    return select(cachedUsers).get();
  }

  /// Get user by ID
  Future<CachedUser?> getCachedUser(String userId) {
    return (select(cachedUsers)..where((u) => u.id.equals(userId))).getSingleOrNull();
  }

  /// Upsert (insert or update) cached user
  Future<void> upsertCachedUser(CachedUsersCompanion user) {
    return into(cachedUsers).insertOnConflictUpdate(user);
  }

  /// Delete cached user
  Future<void> deleteCachedUser(String userId) {
    return (delete(cachedUsers)..where((u) => u.id.equals(userId))).go();
  }

  /// Clear all cached users
  Future<void> clearCachedUsers() {
    return delete(cachedUsers).go();
  }

  // ═══════════════════════════════════════════════════════════
  // OFFLINE QUEUE OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Add action to offline queue
  Future<int> addToOfflineQueue({
    required String actionType,
    required String entityType,
    required String payload,
  }) {
    return into(offlineQueue).insert(
      OfflineQueueCompanion.insert(
        actionType: actionType,
        entityType: entityType,
        payload: payload,
        createdAt: DateTime.now(),
      ),
    );
  }

  /// Get all pending (unsynced) actions
  Future<List<OfflineQueueData>> getPendingActions() {
    return (select(offlineQueue)..where((q) => q.synced.equals(false))).get();
  }

  /// Mark action as synced
  Future<void> markActionSynced(int actionId) {
    return (update(offlineQueue)..where((q) => q.id.equals(actionId))).write(
      OfflineQueueCompanion(synced: const Value(true), syncedAt: Value(DateTime.now())),
    );
  }

  /// Delete synced actions older than specified duration
  Future<void> cleanupSyncedActions({Duration olderThan = const Duration(days: 7)}) {
    final cutoffDate = DateTime.now().subtract(olderThan);
    return (delete(
      offlineQueue,
    )..where((q) => q.synced.equals(true) & q.syncedAt.isSmallerThanValue(cutoffDate))).go();
  }

  /// Clear all offline queue
  Future<void> clearOfflineQueue() {
    return delete(offlineQueue).go();
  }
}

/// Open database connection
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app_database.sqlite'));
    return NativeDatabase(file);
  });
}

/// Provider for AppDatabase
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase();
  ref.onDispose(() => database.close());
  return database;
}
