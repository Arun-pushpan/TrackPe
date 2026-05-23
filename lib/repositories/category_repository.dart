import 'package:uuid/uuid.dart';
import '../core/database/database_helper.dart';
import '../data/api_client.dart';
import '../models/category.dart';

class CategoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ApiClient _apiClient = ApiClient();
  final Uuid _uuid = const Uuid();

  /// Retrieve all categories from local SQLite that are not deleted.
  Future<List<Category>> getCategories() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'is_deleted = 0',
    );

    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  /// Create a new category locally using a generated UUID, marking is_synced = 0.
  Future<Category> createCategory(String name) async {
    final db = await _dbHelper.database;
    final Category newCategory = Category(
      id: _uuid.v4(),
      name: name,
      isSynced: false,
      isDeleted: false,
    );

    await db.insert('categories', newCategory.toMap());

    return newCategory;
  }

  /// Soft delete a category locally: set is_deleted = 1 and is_synced = 0 to trigger sync.
  Future<void> deleteCategory(String id) async {
    final db = await _dbHelper.database;
    await db.update(
      'categories',
      {'is_deleted': 1, 'is_synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Synchronize offline category changes with remote API.
  Future<void> syncWithCloud() async {
    final db = await _dbHelper.database;

    // 1. Fetch all unsynced local categories (added or deleted)
    final List<Map<String, dynamic>> unsyncedMaps = await db.query(
      'categories',
      where: 'is_synced = 0',
    );

    if (unsyncedMaps.isEmpty) return;

    final List<Category> unsyncedCategories = unsyncedMaps
        .map((map) => Category.fromMap(map))
        .toList();

    // 2. Call Cloud API client to batch sync
    final List<Category> syncedCategories = await _apiClient.syncCategories(
      unsyncedCategories,
    );

    // 3. Update sync statuses in local SQLite DB
    final batch = db.batch();
    for (final category in syncedCategories) {
      if (category.isDeleted) {
        // If it was soft-deleted and synced, we can now permanently delete it from local SQLite
        batch.delete('categories', where: 'id = ?', whereArgs: [category.id]);
      } else {
        // Otherwise, mark it as successfully synced
        batch.update(
          'categories',
          {'is_synced': 1},
          where: 'id = ?',
          whereArgs: [category.id],
        );
      }
    }
    await batch.commit(noResult: true);
  }
}
