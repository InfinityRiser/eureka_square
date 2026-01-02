import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

part 'app_database.g.dart';

/// Main application database
/// Uses Drift for type-safe database access and offline storage
@DriftDatabase(tables: [Users, CachedApiData, UserPreferences])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  /// Migration strategy for schema updates
  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        debugPrint('✅ Database created successfully');
      },
      onUpgrade: (Migrator m, int from, int to) async {
        debugPrint('📊 Migrating database from v$from to v$to');

        // Add migration logic here for future versions
        // Example:
        // if (from < 2) {
        //   await m.addColumn(users, users.phoneNumber);
        // }
      },
      beforeOpen: (details) async {
        debugPrint('📂 Opening database (version: ${details.versionNow})');

        // Enable foreign keys
        if (kDebugMode) {
          await customStatement('PRAGMA foreign_keys = ON');
        }
      },
    );
  }

  /// Open database connection
  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'eureka_square_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  // USER OPERATIONS
  // ═══════════════════════════════════════════════════════

  /// Get user by ID
  Future<User?> getUserById(String id) async {
    return await (select(users)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  /// Insert or update user
  Future<void> upsertUser(UsersCompanion user) async {
    await into(users).insertOnConflictUpdate(user);
  }

  /// Delete user
  Future<void> deleteUser(String id) async {
    await (delete(users)..where((tbl) => tbl.id.equals(id))).go();
  }

  // ═══════════════════════════════════════════════════════
  // CACHE OPERATIONS
  // ═══════════════════════════════════════════════════════

  /// Get cached data by key
  Future<CachedApiDatum?> getCachedData(String key) async {
    final result = await (select(
      cachedApiData,
    )..where((tbl) => tbl.key.equals(key))).getSingleOrNull();

    // Check if expired
    if (result != null && result.expiresAt != null) {
      if (result.expiresAt!.isBefore(DateTime.now())) {
        // Cache expired, delete it
        await deleteCachedData(key);
        return null;
      }
    }

    return result;
  }

  /// Save data to cache
  Future<void> saveToCache({
    required String key,
    required String value,
    DateTime? expiresAt,
  }) async {
    await into(cachedApiData).insertOnConflictUpdate(
      CachedApiDataCompanion.insert(
        key: key,
        value: value,
        timestamp: DateTime.now(),
        expiresAt: Value(expiresAt),
      ),
    );
  }

  /// Delete cached data
  Future<void> deleteCachedData(String key) async {
    await (delete(cachedApiData)..where((tbl) => tbl.key.equals(key))).go();
  }

  /// Clear all expired cache entries
  Future<int> clearExpiredCache() async {
    return await (delete(
      cachedApiData,
    )..where((tbl) => tbl.expiresAt.isSmallerThanValue(DateTime.now()))).go();
  }

  /// Clear all cache
  Future<void> clearAllCache() async {
    await delete(cachedApiData).go();
  }

  // ═══════════════════════════════════════════════════════
  // PREFERENCES OPERATIONS
  // ═══════════════════════════════════════════════════════

  /// Get preference value
  Future<String?> getPreference(String key) async {
    final result = await (select(
      userPreferences,
    )..where((tbl) => tbl.key.equals(key))).getSingleOrNull();
    return result?.value;
  }

  /// Set preference value
  Future<void> setPreference(String key, String value) async {
    await into(userPreferences).insertOnConflictUpdate(
      UserPreferencesCompanion.insert(key: key, value: value, updatedAt: DateTime.now()),
    );
  }

  /// Delete preference
  Future<void> deletePreference(String key) async {
    await (delete(userPreferences)..where((tbl) => tbl.key.equals(key))).go();
  }

  /// Clear all preferences
  Future<void> clearAllPreferences() async {
    await delete(userPreferences).go();
  }

  // ═══════════════════════════════════════════════════════
  // UTILITY OPERATIONS
  // ═══════════════════════════════════════════════════════

  /// Get database statistics
  Future<Map<String, int>> getDatabaseStats() async {
    final userCount = await (selectOnly(users)..addColumns([users.id.count()])).getSingle();
    final cacheCount = await (selectOnly(
      cachedApiData,
    )..addColumns([cachedApiData.key.count()])).getSingle();
    final prefCount = await (selectOnly(
      userPreferences,
    )..addColumns([userPreferences.key.count()])).getSingle();

    return {
      'users': userCount.read(users.id.count()) ?? 0,
      'cache_entries': cacheCount.read(cachedApiData.key.count()) ?? 0,
      'preferences': prefCount.read(userPreferences.key.count()) ?? 0,
    };
  }

  /// Clear entire database
  Future<void> clearDatabase() async {
    await delete(users).go();
    await delete(cachedApiData).go();
    await delete(userPreferences).go();
    debugPrint('🗑️ Database cleared');
  }
}

// ═══════════════════════════════════════════════════════
// TABLE DEFINITIONS
// ═══════════════════════════════════════════════════════

/// Users table
@DataClassName('User')
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get photoUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cached API data table
@DataClassName('CachedApiDatum')
class CachedApiData extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get timestamp => dateTime()();
  DateTimeColumn get expiresAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

/// User preferences table
@DataClassName('UserPreference')
class UserPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Usage Examples:
/// 
/// ```dart
/// // Initialize
/// final db = AppDatabase();
/// 
/// // Save user
/// await db.upsertUser(UsersCompanion.insert(
///   id: 'user123',
///   email: 'user@example.com',
///   createdAt: DateTime.now(),
/// ));
/// 
/// // Get user
/// final user = await db.getUserById('user123');
/// 
/// // Cache API data
/// await db.saveToCache(
///   key: 'posts_feed',
///   value: jsonEncode(posts),
///   expiresAt: DateTime.now().add(Duration(hours: 1)),
/// );
/// 
/// // Get cached data
/// final cached = await db.getCachedData('posts_feed');
/// if (cached != null) {
///   final posts = jsonDecode(cached.value);
/// }
/// 
/// // Save preference
/// await db.setPreference('theme', 'dark');
/// 
/// // Get preference
/// final theme = await db.getPreference('theme');
/// 
/// // Clear expired cache
/// await db.clearExpiredCache();
/// 
/// // Get stats
/// final stats = await db.getDatabaseStats();
/// print('Users: ${stats['users']}');
/// 
/// // Generate code
/// // flutter pub run build_runner build --delete-conflicting-outputs
/// ```
