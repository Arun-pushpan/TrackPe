import 'package:uuid/uuid.dart';
import '../core/database/database_helper.dart';
import '../core/notifications/notification_manager.dart';
import '../data/api_client.dart';
import '../data/local_storage.dart';
import '../models/transaction.dart';

class TransactionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ApiClient _apiClient = ApiClient();
  final LocalStorage _localStorage = LocalStorage();
  final Uuid _uuid = const Uuid();
  final NotificationManager _notificationManager = NotificationManager();

  /// SQL CHALLENGE SOLUTION: Retrieve all active (undeleted) transactions.
  /// Uses an explicit SQL JOIN with categories table to fetch the category name.
  Future<List<Transaction>> getTransactions() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT 
        t.id, t.amount, t.note, t.type, t.category_id, t.is_synced, t.is_deleted, t.created_at,
        c.name AS category_name
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE t.is_deleted = 0
      ORDER BY t.created_at DESC
    ''');

    return results.map((map) => Transaction.fromMap(map)).toList();
  }

  /// SQL CHALLENGE SOLUTION: Fetch the 10 most recent transactions.
  Future<List<Transaction>> getRecentTransactions() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT 
        t.id, t.amount, t.note, t.type, t.category_id, t.is_synced, t.is_deleted, t.created_at,
        c.name AS category_name
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE t.is_deleted = 0
      ORDER BY t.created_at DESC
      LIMIT 10
    ''');

    return results.map((map) => Transaction.fromMap(map)).toList();
  }

  /// Get overall total income (credit)
  Future<double> getTotalIncome() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT SUM(amount) AS total 
      FROM transactions 
      WHERE type = 'credit' AND is_deleted = 0
    ''');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get overall total expense (debit)
  Future<double> getTotalExpense() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT SUM(amount) AS total 
      FROM transactions 
      WHERE type = 'debit' AND is_deleted = 0
    ''');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Calculates total debit transactions for the CURRENT calendar month
  Future<double> getCurrentMonthDebitTotal() async {
    final db = await _dbHelper.database;
    final DateTime now = DateTime.now();
    // Format start/end of the month in ISO8601 format
    final String startOfMonth = DateTime(
      now.year,
      now.month,
      1,
    ).toIso8601String();
    // Start of the next month
    final String endOfMonth = DateTime(
      now.year,
      now.month + 1,
      1,
    ).toIso8601String();

    final List<Map<String, dynamic>> result = await db.rawQuery(
      '''
      SELECT SUM(amount) AS total 
      FROM transactions 
      WHERE type = 'debit' 
        AND is_deleted = 0 
        AND created_at >= ? 
        AND created_at < ?
    ''',
      [startOfMonth, endOfMonth],
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Add a new transaction. Triggers local push notification if debit limit is crossed.
  Future<Transaction> createTransaction({
    required double amount,
    required String note,
    required String type,
    required String categoryId,
  }) async {
    final db = await _dbHelper.database;

    final Transaction newTx = Transaction(
      id: _uuid.v4(),
      amount: amount,
      note: note,
      type: type,
      categoryId: categoryId,
      isSynced: false,
      isDeleted: false,
      createdAt: DateTime.now(),
    );

    // Phase 4: Budget limit check
    if (type == 'debit') {
      final double currentMonthDebit = await getCurrentMonthDebitTotal();
      final double limit = _localStorage.budgetLimit;

      final double projectedDebit = currentMonthDebit + amount;

      // If we were below limit, but this transaction pushes us over
      if (currentMonthDebit <= limit && projectedDebit > limit) {
        // Trigger notification instantly!
        await _notificationManager.showLimitAlertNotification(
          currentExpense: projectedDebit,
          limit: limit,
        );
      }
    }

    await db.insert('transactions', newTx.toMap());
    return newTx;
  }

  /// Soft delete a transaction: mark as is_deleted = 1 and is_synced = 0 for cloud sync
  Future<void> deleteTransaction(String id) async {
    final db = await _dbHelper.database;
    await db.update(
      'transactions',
      {'is_deleted': 1, 'is_synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Synchronize offline transaction changes with remote REST API
  Future<void> syncWithCloud() async {
    final db = await _dbHelper.database;

    // 1. Fetch all local unsynced transactions
    final List<Map<String, dynamic>> unsyncedMaps = await db.query(
      'transactions',
      where: 'is_synced = 0',
    );

    if (unsyncedMaps.isEmpty) return;

    final List<Transaction> unsyncedTransactions = unsyncedMaps
        .map((map) => Transaction.fromMap(map))
        .toList();

    // 2. Push to cloud
    final List<Transaction> syncedTransactions = await _apiClient
        .syncTransactions(unsyncedTransactions);

    // 3. Mark synced locally or delete if soft-deleted
    final batch = db.batch();
    for (final tx in syncedTransactions) {
      if (tx.isDeleted) {
        batch.delete('transactions', where: 'id = ?', whereArgs: [tx.id]);
      } else {
        batch.update(
          'transactions',
          {'is_synced': 1},
          where: 'id = ?',
          whereArgs: [tx.id],
        );
      }
    }
    await batch.commit(noResult: true);
  }
}
