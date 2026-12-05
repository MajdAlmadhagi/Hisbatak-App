import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../core/database/app_database.dart';
import '../../core/utils/id_generator.dart';
import '../../core/utils/validators.dart';
import '../../domain/entities/budget_summary.dart';
import '../../domain/entities/expense_split_entity.dart';
import '../models/app_models.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/accounting_report_entity.dart';

/// Contract class for Profile Data Source (ISP)
abstract class IProfileLocalDataSource {
  Future<UserProfileModel> getUserProfile();
  Future<void> saveUserProfile(UserProfileModel profile);
  Future<UserProfileModel> updateBudgetSettings({
    required double budgetLimit,
    required String budgetPeriod,
  });

  /// Clear all user data from device database.
  Future<void> clearAllData();
}

/// Computes UTC ISO-8601 [start, end) bounds for `'weekly'` (Saturday-Friday)
/// or `'monthly'` (1st of month - 1st of next month) in local calendar time.
(String, String) _budgetPeriodBoundsUtc(String period, [DateTime? reference]) {
  final target = reference ?? DateTime.now();
  if (period == 'weekly') {
    final daysSinceSaturday = (target.weekday - DateTime.saturday + 7) % 7;
    final startLocal =
        DateTime(target.year, target.month, target.day - daysSinceSaturday);
    final endLocal = startLocal.add(const Duration(days: 7));
    return (
      startLocal.toUtc().toIso8601String(),
      endLocal.toUtc().toIso8601String(),
    );
  }
  final startLocal = DateTime(target.year, target.month, 1);
  final endLocal = DateTime(target.year, target.month + 1, 1);
  return (
    startLocal.toUtc().toIso8601String(),
    endLocal.toUtc().toIso8601String(),
  );
}

/// Resolves the active local user id from `user_profile` (falls back to `'user_me'` before onboarding).
Future<String> resolveCurrentUserId(DatabaseExecutor db) async {
  final rows = await db.query('user_profile', columns: ['id'], limit: 1);
  if (rows.isNotEmpty) {
    final id = rows.first['id'] as String?;
    if (id != null && id.isNotEmpty) return id;
  }
  return 'user_me';
}

/// The current time as the database stores it: UTC ISO 8601.
String _nowUtc() => DateTime.now().toUtc().toIso8601String();

/// Stamped row payload for local-first writes that need cloud push.
Map<String, Object?> _editedLocally(
  Map<String, dynamic> row, {
  int? version,
  String? idempotencyKey,
}) =>
    {
      ...row,
      'updated_at': _nowUtc(),
      'deleted_at': null,
      'is_synced': 0,
      if (version != null) 'version': version,
      'idempotency_key': idempotencyKey ?? IdGenerator.uuidV4(),
    };

/// Enqueues an atomic change into `sync_outbox` within the active transaction.
/// Coalesces any un-pushed `'pending'` entry for the same `(entityType, entityId)`.
Future<void> _enqueueOutbox(
  DatabaseExecutor txn, {
  required String entityType,
  required String entityId,
  required String operation,
  required Map<String, dynamic> payload,
  required String idempotencyKey,
}) async {
  final now = _nowUtc();
  await txn.delete(
    'sync_outbox',
    where: 'entity_type = ? AND entity_id = ? AND status = ?',
    whereArgs: [entityType, entityId, 'pending'],
  );
  await txn.insert(
    'sync_outbox',
    {
      'id': IdGenerator.uuidV4(),
      'entity_type': entityType,
      'entity_id': entityId,
      'operation': operation,
      'payload_json': jsonEncode(payload),
      'idempotency_key': idempotencyKey,
      'retry_count': 0,
      'last_error': null,
      'status': 'pending',
      'created_at': now,
      'updated_at': now,
    },
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<int> _nextEntityVersion(
  DatabaseExecutor txn,
  String table,
  String id,
) async {
  final rows = await txn.query(
    table,
    columns: ['version'],
    where: 'id = ?',
    whereArgs: [id],
    limit: 1,
  );
  if (rows.isEmpty) return 1;
  return ((rows.first['version'] as int?) ?? 1) + 1;
}

/// Concrete SQLite implementation for Profile Data Source (DIP)
class ProfileLocalDataSourceImpl implements IProfileLocalDataSource {
  final AppDatabase appDatabase;
  String? _ephemeralGuestId;

  ProfileLocalDataSourceImpl(this.appDatabase);

  String _getOrCreateGuestUuid() => _ephemeralGuestId ??= IdGenerator.uuidV4();

  @override
  Future<UserProfileModel> getUserProfile() async {
    final db = await appDatabase.database;
    final results = await db.query('user_profile', limit: 1);
    if (results.isNotEmpty) {
      final profile = UserProfileModel.fromMap(results.first);
      if (profile.id != 'user_me' && profile.id.isNotEmpty) {
        _ephemeralGuestId = profile.id;
      }
      return profile;
    }
    // Fresh install: not configured yet, provide stable UUIDv4 for setup.
    return UserProfileModel(
      id: _getOrCreateGuestUuid(),
      fullName: '',
      email: '',
      currencyCode: 'YER',
      currencySymbol: 'ر.ي',
      monthlyBudgetLimit: 0.0,
      currentAvailable: 0.0,
      biometricEnabled: false,
      isDarkMode: false,
      isConfigured: false,
    );
  }

  @override
  Future<void> saveUserProfile(UserProfileModel profile) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      final existing = await txn.query('user_profile', limit: 1);
      final existingId =
          existing.isNotEmpty ? existing.first['id'] as String? : null;
      final existingVersion =
          existing.isNotEmpty ? ((existing.first['version'] as int?) ?? 1) : 0;

      final needsNewUuid = profile.id.isEmpty || profile.id == 'user_me';
      final resolvedId = !needsNewUuid
          ? profile.id
          : (existingId != null &&
                  existingId.isNotEmpty &&
                  existingId != 'user_me'
              ? existingId
              : _getOrCreateGuestUuid());
      _ephemeralGuestId = resolvedId;

      final normalizedPhone =
          Validators.tryNormalizePhoneE164(profile.phoneE164);
      final now = _nowUtc();
      final nextVersion = existingVersion + 1;
      final row = {
        ...profile.toMap(),
        'id': resolvedId,
        'phone_e164': normalizedPhone,
        'updated_at': now,
        'version': nextVersion,
      };

      // Migrate any legacy 'user_me' owner references created before UUID identity.
      if (existingId == 'user_me' || profile.id == 'user_me') {
        await txn.update(
          'group_expenses',
          {'payer_id': resolvedId},
          where: 'payer_id = ?',
          whereArgs: const ['user_me'],
        );
        await txn.update(
          'expense_splits',
          {'member_id': resolvedId},
          where: 'member_id = ?',
          whereArgs: const ['user_me'],
        );
      }

      await txn.delete('user_profile');
      await txn.insert(
        'user_profile',
        row,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await _enqueueOutbox(
        txn,
        entityType: 'user_profile',
        entityId: resolvedId,
        operation: 'upsert',
        payload: row,
        idempotencyKey: IdGenerator.uuidV4(),
      );
    });
  }

  @override
  Future<UserProfileModel> updateBudgetSettings({
    required double budgetLimit,
    required String budgetPeriod,
  }) async {
    final db = await appDatabase.database;
    final normalizedPeriod = budgetPeriod == 'weekly' ? 'weekly' : 'monthly';
    final (startUtc, endUtc) = _budgetPeriodBoundsUtc(normalizedPeriod);

    return await db.transaction((txn) async {
      final existing = await txn.query('user_profile', limit: 1);
      final totals = await txn.rawQuery(
        '''
        SELECT
          COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS spent,
          COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) AS income
        FROM transactions
        WHERE deleted_at IS NULL
          AND date_time >= ?
          AND date_time < ?
        ''',
        [startUtc, endUtc],
      );

      final spent = (totals.first['spent'] as num?)?.toDouble() ?? 0.0;
      final income = (totals.first['income'] as num?)?.toDouble() ?? 0.0;
      final newAvailable = budgetLimit - spent + income;
      final now = _nowUtc();

      if (existing.isEmpty) {
        final id = _getOrCreateGuestUuid();
        final model = UserProfileModel(
          id: id,
          fullName: '',
          email: '',
          currencyCode: 'YER',
          currencySymbol: 'ر.ي',
          monthlyBudgetLimit: budgetLimit,
          currentAvailable: newAvailable,
          budgetPeriod: normalizedPeriod,
          biometricEnabled: false,
          isDarkMode: false,
          isConfigured: false,
        );
        final row = {
          ...model.toMap(),
          'updated_at': now,
          'version': 1,
        };
        await txn.insert('user_profile', row);
        await _enqueueOutbox(
          txn,
          entityType: 'user_profile',
          entityId: id,
          operation: 'upsert',
          payload: row,
          idempotencyKey: IdGenerator.uuidV4(),
        );
        return model;
      }

      final current = UserProfileModel.fromMap(existing.first);
      final existingVersion = (existing.first['version'] as int?) ?? 1;
      final nextVersion = existingVersion + 1;
      final updated = UserProfileModel(
        id: current.id,
        fullName: current.fullName,
        email: current.email,
        phoneE164: current.phoneE164,
        currencyCode: current.currencyCode,
        currencySymbol: current.currencySymbol,
        monthlyBudgetLimit: budgetLimit,
        currentAvailable: newAvailable,
        budgetPeriod: normalizedPeriod,
        biometricEnabled: current.biometricEnabled,
        isDarkMode: current.isDarkMode,
        isConfigured: current.isConfigured,
      );

      final row = {
        ...updated.toMap(),
        'updated_at': now,
        'version': nextVersion,
      };
      await txn.update(
        'user_profile',
        row,
        where: 'id = ?',
        whereArgs: [current.id],
      );
      await _enqueueOutbox(
        txn,
        entityType: 'user_profile',
        entityId: current.id,
        operation: 'upsert',
        payload: row,
        idempotencyKey: IdGenerator.uuidV4(),
      );
      return updated;
    });
  }

  @override
  Future<void> clearAllData() async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('group_members');
      await txn.delete('groups');
      await txn.delete('group_expenses');
      await txn.delete('expense_splits');
      await txn.delete('settlements');
      await txn.delete('user_profile');
      await txn.delete('sync_outbox');
      await txn.delete('sync_state');
    });
    _ephemeralGuestId = null;
  }
}

/// Contract for Budget Data Source (ISP)
abstract class IBudgetLocalDataSource {
  Future<List<TransactionModel>> getTransactions({int? limit});
  Future<void> addTransaction(TransactionModel transaction);
  Future<void> updateTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String id);
  Future<double> getTotalExpenses();
  Future<double> getMonthlyExpensesTotal({
    DateTime? month,
    String period = 'monthly',
  });
  Future<double> getMonthlyIncomeTotal({
    DateTime? month,
    String period = 'monthly',
  });
  Future<List<CategoryExpense>> getMonthlyCategoryExpenses({
    DateTime? month,
    String period = 'monthly',
  });
}

/// Concrete SQLite implementation for Budget Data Source (DIP)
class BudgetLocalDataSourceImpl implements IBudgetLocalDataSource {
  final AppDatabase appDatabase;

  BudgetLocalDataSourceImpl(this.appDatabase);

  static const Map<String, int> _categoryColors = {
    'مطاعم ومقاهي': 0xFFEF4444,
    'مطاعم وكافيهات': 0xFFEF4444,
    'بقالة وتموين': 0xFF10B981,
    'تموين ومقاضي': 0xFF10B981,
    'فواتير ومسكن': 0xFF1E293B,
    'ترفيه وتسوق': 0xFF6366F1,
    'ترفية وتسوق': 0xFF6366F1,
    'نقل ومواصلات': 0xFFF59E0B,
    'بنزين وطاقة': 0xFFEA580C,
    'مياه وكهرباء': 0xFF06B6D4,
    'الأنترنت والهاتف': 0xFF3B82F6,
    'تعليم وجامعات': 0xFF8B5CF6,
    'تسوية مجموعة': 0xFF14B8A6,
  };

  static const List<int> _fallbackPalette = [
    0xFF10B981,
    0xFF6366F1,
    0xFFF59E0B,
    0xFFEF4444,
    0xFF06B6D4,
    0xFFEC4899,
    0xFF8B5CF6,
  ];

  @override
  Future<List<TransactionModel>> getTransactions({int? limit}) async {
    final db = await appDatabase.database;
    final currentUserId = await resolveCurrentUserId(db);
    final limitClause = limit != null ? 'LIMIT $limit' : '';
    final results = await db.rawQuery('''
      SELECT 
        t.*,
        g.name AS group_name,
        (
          SELECT GROUP_CONCAT(m.name, ', ')
          FROM expense_splits s
          JOIN group_members m ON m.id = s.member_id AND m.group_id = s.group_id
          WHERE s.expense_id = t.expense_id 
            AND s.deleted_at IS NULL 
            AND m.deleted_at IS NULL
            AND s.member_id != ?
        ) AS member_names
      FROM transactions t
      LEFT JOIN groups g ON g.id = t.group_id AND g.deleted_at IS NULL
      WHERE t.deleted_at IS NULL
      ORDER BY t.date_time DESC
      $limitClause
    ''', [currentUserId]);
    return results.map((m) => TransactionModel.fromMap(m)).toList();
  }

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      final idemKey = IdGenerator.uuidV4();
      final row = _editedLocally(
        transaction.toMap(),
        version: 1,
        idempotencyKey: idemKey,
      );
      await txn.insert(
        'transactions',
        row,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _enqueueOutbox(
        txn,
        entityType: 'transaction',
        entityId: transaction.id,
        operation: 'upsert',
        payload: row,
        idempotencyKey: idemKey,
      );

      final userId = await resolveCurrentUserId(txn);
      final profileRes = await txn.query(
        'user_profile',
        where: 'id = ?',
        whereArgs: [userId],
      );
      if (profileRes.isNotEmpty) {
        double current =
            (profileRes.first['current_available'] as num).toDouble();
        if (transaction.type.name == 'expense') {
          current -= transaction.amount;
        } else {
          current += transaction.amount;
        }
        await txn.update(
          'user_profile',
          {
            'current_available': current,
            'updated_at': _nowUtc(),
          },
          where: 'id = ?',
          whereArgs: [userId],
        );
      }
    });
  }

  @override
  Future<void> updateTransaction(TransactionModel transaction) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      final oldTxRes = await txn.query(
        'transactions',
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [transaction.id],
      );
      int nextVersion = 1;
      if (oldTxRes.isNotEmpty) {
        final oldTx = oldTxRes.first;
        nextVersion = ((oldTx['version'] as int?) ?? 1) + 1;
        final oldAmount = (oldTx['amount'] as num).toDouble();
        final oldType = oldTx['type'] as String;

        final userId = await resolveCurrentUserId(txn);
        final profileRes = await txn.query(
          'user_profile',
          where: 'id = ?',
          whereArgs: [userId],
        );
        if (profileRes.isNotEmpty) {
          double current =
              (profileRes.first['current_available'] as num).toDouble();
          if (oldType == 'expense') {
            current += oldAmount;
          } else {
            current -= oldAmount;
          }
          if (transaction.type.name == 'expense') {
            current -= transaction.amount;
          } else {
            current += transaction.amount;
          }
          await txn.update(
            'user_profile',
            {
              'current_available': current,
              'updated_at': _nowUtc(),
            },
            where: 'id = ?',
            whereArgs: [userId],
          );
        }
      }

      final now = _nowUtc();
      final idemKey = IdGenerator.uuidV4();
      final updatedRow = _editedLocally(
        transaction.toMap(),
        version: nextVersion,
        idempotencyKey: idemKey,
      );
      await txn.update(
        'transactions',
        updatedRow,
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [transaction.id],
      );
      await _enqueueOutbox(
        txn,
        entityType: 'transaction',
        entityId: transaction.id,
        operation: 'upsert',
        payload: updatedRow,
        idempotencyKey: idemKey,
      );

      if (transaction.expenseId != null && transaction.expenseId!.isNotEmpty) {
        final nextExpVersion = await _nextEntityVersion(
            txn, 'group_expenses', transaction.expenseId!);
        final expIdemKey = IdGenerator.uuidV4();
        await txn.update(
          'group_expenses',
          {
            'title': transaction.title,
            'category': transaction.category,
            'updated_at': now,
            'is_synced': 0,
            'version': nextExpVersion,
            'idempotency_key': expIdemKey,
          },
          where: 'id = ? AND deleted_at IS NULL',
          whereArgs: [transaction.expenseId],
        );
        final expRows = await txn.query(
          'group_expenses',
          where: 'id = ?',
          whereArgs: [transaction.expenseId],
          limit: 1,
        );
        if (expRows.isNotEmpty) {
          await _enqueueOutbox(
            txn,
            entityType: 'group_expense',
            entityId: transaction.expenseId!,
            operation: 'upsert',
            payload: expRows.first,
            idempotencyKey: expIdemKey,
          );
        }
      }
    });
  }

  @override
  Future<void> deleteTransaction(String id) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      final oldTxRes = await txn.query(
        'transactions',
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [id],
      );
      if (oldTxRes.isNotEmpty) {
        final oldTx = oldTxRes.first;
        final nextVersion = ((oldTx['version'] as int?) ?? 1) + 1;
        final oldAmount = (oldTx['amount'] as num).toDouble();
        final oldType = oldTx['type'] as String;
        final expenseId = oldTx['expense_id'] as String?;

        final userId = await resolveCurrentUserId(txn);
        final profileRes = await txn.query(
          'user_profile',
          where: 'id = ?',
          whereArgs: [userId],
        );
        if (profileRes.isNotEmpty) {
          double current =
              (profileRes.first['current_available'] as num).toDouble();
          if (oldType == 'expense') {
            current += oldAmount;
          } else {
            current -= oldAmount;
          }
          await txn.update(
            'user_profile',
            {
              'current_available': current,
              'updated_at': _nowUtc(),
            },
            where: 'id = ?',
            whereArgs: [userId],
          );
        }

        final now = _nowUtc();
        final txIdemKey = IdGenerator.uuidV4();
        await txn.update(
          'transactions',
          {
            'deleted_at': now,
            'updated_at': now,
            'is_synced': 0,
            'version': nextVersion,
            'idempotency_key': txIdemKey,
          },
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueueOutbox(
          txn,
          entityType: 'transaction',
          entityId: id,
          operation: 'delete',
          payload: {
            'id': id,
            'deleted_at': now,
            'updated_at': now,
            'version': nextVersion,
          },
          idempotencyKey: txIdemKey,
        );

        if (expenseId != null && expenseId.isNotEmpty) {
          final nextExpVersion =
              await _nextEntityVersion(txn, 'group_expenses', expenseId);
          final expIdemKey = IdGenerator.uuidV4();
          await txn.update(
            'group_expenses',
            {
              'deleted_at': now,
              'updated_at': now,
              'is_synced': 0,
              'version': nextExpVersion,
              'idempotency_key': expIdemKey,
            },
            where: 'id = ?',
            whereArgs: [expenseId],
          );
          await _enqueueOutbox(
            txn,
            entityType: 'group_expense',
            entityId: expenseId,
            operation: 'delete',
            payload: {
              'id': expenseId,
              'deleted_at': now,
              'updated_at': now,
              'version': nextExpVersion,
            },
            idempotencyKey: expIdemKey,
          );

          final splitRows = await txn.query(
            'expense_splits',
            columns: ['id', 'version'],
            where: 'expense_id = ?',
            whereArgs: [expenseId],
          );
          for (final s in splitRows) {
            final splitId = s['id'] as String;
            final splitVer = ((s['version'] as int?) ?? 1) + 1;
            final splitIdem = IdGenerator.uuidV4();
            await txn.update(
              'expense_splits',
              {
                'deleted_at': now,
                'updated_at': now,
                'is_synced': 0,
                'version': splitVer,
                'idempotency_key': splitIdem,
              },
              where: 'id = ?',
              whereArgs: [splitId],
            );
            await _enqueueOutbox(
              txn,
              entityType: 'expense_split',
              entityId: splitId,
              operation: 'delete',
              payload: {
                'id': splitId,
                'expense_id': expenseId,
                'deleted_at': now,
                'updated_at': now,
                'version': splitVer,
              },
              idempotencyKey: splitIdem,
            );
          }
        }
      }
    });
  }

  @override
  Future<double> getTotalExpenses() async {
    final db = await appDatabase.database;
    final results = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'expense' AND deleted_at IS NULL",
    );
    if (results.isNotEmpty && results.first['total'] != null) {
      return (results.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  @override
  Future<double> getMonthlyExpensesTotal({
    DateTime? month,
    String period = 'monthly',
  }) async {
    final db = await appDatabase.database;
    final (startUtc, endUtc) = _budgetPeriodBoundsUtc(period, month);
    final results = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) AS total
      FROM transactions
      WHERE type = 'expense'
        AND deleted_at IS NULL
        AND date_time >= ?
        AND date_time < ?
      ''',
      [startUtc, endUtc],
    );
    if (results.isNotEmpty && results.first['total'] != null) {
      return (results.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  @override
  Future<double> getMonthlyIncomeTotal({
    DateTime? month,
    String period = 'monthly',
  }) async {
    final db = await appDatabase.database;
    final (startUtc, endUtc) = _budgetPeriodBoundsUtc(period, month);
    final results = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) AS total
      FROM transactions
      WHERE type = 'income'
        AND deleted_at IS NULL
        AND date_time >= ?
        AND date_time < ?
      ''',
      [startUtc, endUtc],
    );
    if (results.isNotEmpty && results.first['total'] != null) {
      return (results.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  @override
  Future<List<CategoryExpense>> getMonthlyCategoryExpenses({
    DateTime? month,
    String period = 'monthly',
  }) async {
    final db = await appDatabase.database;
    final userId = await resolveCurrentUserId(db);
    final (startUtc, endUtc) = _budgetPeriodBoundsUtc(period, month);

    final rows = await db.rawQuery(
      '''
      SELECT 
        t.category AS category_name,
        SUM(
          CASE
            WHEN t.expense_id IS NOT NULL AND EXISTS (
              SELECT 1 FROM expense_splits s0
              WHERE s0.expense_id = t.expense_id AND s0.deleted_at IS NULL
            ) THEN COALESCE((
              SELECT s.amount FROM expense_splits s
              WHERE s.expense_id = t.expense_id
                AND s.member_id = ?
                AND s.deleted_at IS NULL
              LIMIT 1
            ), 0)
            ELSE t.amount
          END
        ) AS total_amount
      FROM transactions t
      WHERE t.type = 'expense'
        AND t.deleted_at IS NULL
        AND t.date_time >= ?
        AND t.date_time < ?
      GROUP BY t.category
      HAVING total_amount > 0
      ORDER BY total_amount DESC
      ''',
      [userId, startUtc, endUtc],
    );

    if (rows.isEmpty) return const [];

    final grandTotal = rows.fold<double>(
      0.0,
      (sum, row) => sum + ((row['total_amount'] as num?)?.toDouble() ?? 0.0),
    );
    if (grandTotal <= 0) return const [];

    final List<CategoryExpense> categories = [];
    for (int i = 0; i < rows.length; i++) {
      final row = rows[i];
      final name = (row['category_name'] as String?) ?? 'مصروفات أخرى';
      final amount = (row['total_amount'] as num).toDouble();
      final pct = (amount / grandTotal) * 100.0;
      final colorValue = _categoryColors[name] ??
          _fallbackPalette[i % _fallbackPalette.length];
      categories.add(
        CategoryExpense(
          categoryName: name,
          amount: double.parse(amount.toStringAsFixed(2)),
          percentage: double.parse(pct.toStringAsFixed(1)),
          colorValue: colorValue,
        ),
      );
    }
    return categories;
  }
}

/// Contract for Group Data Source (ISP)
abstract class IGroupLocalDataSource {
  Future<List<GroupModel>> getGroups();
  Future<GroupModel?> getGroupById(String groupId);
  Future<List<GroupMemberModel>> getGroupMembers(String groupId);
  Future<void> addGroup(GroupModel group);
  Future<void> addGroupMember(GroupMemberModel member);
  Future<void> addGroupExpense(GroupExpense expense);
  Future<void> settleMemberBalance(String memberId, String groupId);
  Future<List<GroupMemberWithGroupModel>> getAllGroupMembers();
  Future<GroupAccountingReport> getGroupAccountingReport(String groupId);
  Future<MemberAccountingReport> getMemberAccountingReport(
      {required String memberName, String? groupId});
}

/// Parameterized balance calculation for member `m` relative to current user (`?`, `?`).
String buildMemberBalanceSql() => '''
  ROUND(
      COALESCE((SELECT SUM(s.amount) FROM expense_splits s
                JOIN group_expenses e ON e.id = s.expense_id
                WHERE s.member_id = m.id AND s.group_id = m.group_id AND s.is_payer = 0
                  AND e.payer_id = ?
                  AND s.deleted_at IS NULL AND e.deleted_at IS NULL), 0)
    - COALESCE((SELECT SUM(s.amount) FROM expense_splits s
                JOIN group_expenses e ON e.id = s.expense_id
                WHERE s.member_id = ? AND s.group_id = m.group_id AND s.is_payer = 0
                  AND e.payer_id = m.id
                  AND s.deleted_at IS NULL AND e.deleted_at IS NULL), 0)
    - COALESCE((SELECT SUM(t.amount) FROM settlements t
                WHERE t.member_id = m.id AND t.group_id = m.group_id
                  AND t.deleted_at IS NULL), 0),
    2)
''';

/// Groups with their live member count; deleted groups are skipped.
const _groupsWithMemberCountSql = '''
  SELECT g.*,
         (SELECT COUNT(*) FROM group_members m
          WHERE m.group_id = g.id AND m.deleted_at IS NULL) AS member_count
  FROM groups g
  WHERE g.deleted_at IS NULL
''';

/// Concrete SQLite implementation for Group Data Source (DIP)
class GroupLocalDataSourceImpl implements IGroupLocalDataSource {
  final AppDatabase appDatabase;

  GroupLocalDataSourceImpl(this.appDatabase);

  @override
  Future<List<GroupModel>> getGroups() async {
    final db = await appDatabase.database;
    final results = await db
        .rawQuery('$_groupsWithMemberCountSql ORDER BY g.created_at ASC');
    return results.map((m) => GroupModel.fromMap(m)).toList();
  }

  @override
  Future<GroupModel?> getGroupById(String groupId) async {
    final db = await appDatabase.database;
    final results =
        await db.rawQuery('$_groupsWithMemberCountSql AND g.id = ?', [groupId]);
    if (results.isNotEmpty) {
      return GroupModel.fromMap(results.first);
    }
    return null;
  }

  @override
  Future<List<GroupMemberModel>> getGroupMembers(String groupId) async {
    final db = await appDatabase.database;
    final userId = await resolveCurrentUserId(db);
    final balanceExpr = buildMemberBalanceSql();
    final results = await db.rawQuery('''
      SELECT m.*, $balanceExpr AS balance
      FROM group_members m
      WHERE m.group_id = ? AND m.deleted_at IS NULL
    ''', [userId, userId, groupId]);
    return results.map((m) => GroupMemberModel.fromMap(m)).toList();
  }

  @override
  Future<List<GroupMemberWithGroupModel>> getAllGroupMembers() async {
    final db = await appDatabase.database;
    final userId = await resolveCurrentUserId(db);
    final balanceExpr = buildMemberBalanceSql();
    final results = await db.rawQuery('''
      SELECT m.*, g.name AS group_name, g.type AS group_type, g.icon_name AS group_icon, $balanceExpr AS balance
      FROM group_members m
      JOIN groups g ON g.id = m.group_id
      WHERE m.deleted_at IS NULL AND g.deleted_at IS NULL
      ORDER BY m.name COLLATE NOCASE ASC, g.created_at ASC
    ''', [userId, userId]);
    return results.map((m) => GroupMemberWithGroupModel.fromMap(m)).toList();
  }

  @override
  Future<void> addGroup(GroupModel group) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      final idemKey = IdGenerator.uuidV4();
      final row = _editedLocally(
        group.toMap(),
        version: 1,
        idempotencyKey: idemKey,
      );
      await txn.insert(
        'groups',
        row,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _enqueueOutbox(
        txn,
        entityType: 'group',
        entityId: group.id,
        operation: 'upsert',
        payload: row,
        idempotencyKey: idemKey,
      );
    });
  }

  @override
  Future<void> addGroupMember(GroupMemberModel member) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      final normalizedPhone =
          Validators.tryNormalizePhoneE164(member.phoneE164);
      String? linkedUserId = member.linkedUserId;
      if (linkedUserId == null && normalizedPhone != null) {
        final existingLink = await txn.query(
          'group_members',
          columns: ['linked_user_id'],
          where:
              'phone_e164 = ? AND linked_user_id IS NOT NULL AND deleted_at IS NULL',
          whereArgs: [normalizedPhone],
          limit: 1,
        );
        if (existingLink.isNotEmpty) {
          linkedUserId = existingLink.first['linked_user_id'] as String?;
        }
      }

      final idemKey = IdGenerator.uuidV4();
      final row = _editedLocally(
        {
          ...member.toMap(),
          'phone_e164': normalizedPhone,
          'linked_user_id': linkedUserId,
        },
        version: 1,
        idempotencyKey: idemKey,
      );
      await txn.insert(
        'group_members',
        row,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _enqueueOutbox(
        txn,
        entityType: 'group_member',
        entityId: member.id,
        operation: 'upsert',
        payload: row,
        idempotencyKey: idemKey,
      );
    });
  }

  Future<void> _updateMemberAndEnqueue(
    DatabaseExecutor txn, {
    required String memberId,
    required String groupId,
    required String note,
    required String lastActivity,
  }) async {
    final nextVersion =
        await _nextEntityVersion(txn, 'group_members', memberId);
    final idemKey = IdGenerator.uuidV4();
    await txn.update(
      'group_members',
      _editedLocally(
        {'note': note, 'last_activity': lastActivity},
        version: nextVersion,
        idempotencyKey: idemKey,
      ),
      where: 'id = ? AND group_id = ? AND deleted_at IS NULL',
      whereArgs: [memberId, groupId],
    );
    final updated = await txn.query(
      'group_members',
      where: 'id = ? AND group_id = ? AND deleted_at IS NULL',
      whereArgs: [memberId, groupId],
      limit: 1,
    );
    if (updated.isNotEmpty) {
      await _enqueueOutbox(
        txn,
        entityType: 'group_member',
        entityId: memberId,
        operation: 'upsert',
        payload: updated.first,
        idempotencyKey: idemKey,
      );
    }
  }

  @override
  Future<void> addGroupExpense(GroupExpense expense) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      final expIdemKey = IdGenerator.uuidV4();
      final expRow = _editedLocally(
        {
          'id': expense.id,
          'group_id': expense.groupId,
          'title': expense.title,
          'total_amount': expense.totalAmount,
          'payer_id': expense.payerId,
          'payer_name': expense.payerName,
          'category': expense.category,
          'split_method': expense.splitMethod.name,
          'date_time': expense.dateTime.toUtc().toIso8601String(),
        },
        version: 1,
        idempotencyKey: expIdemKey,
      );
      await txn.insert('group_expenses', expRow);
      await _enqueueOutbox(
        txn,
        entityType: 'group_expense',
        entityId: expense.id,
        operation: 'upsert',
        payload: expRow,
        idempotencyKey: expIdemKey,
      );

      for (final split in expense.splits) {
        final splitId = '${expense.id}:${split.memberId}';
        final splitIdemKey = IdGenerator.uuidV4();
        final splitRow = _editedLocally(
          {
            'id': splitId,
            'expense_id': expense.id,
            'group_id': expense.groupId,
            'member_id': split.memberId,
            'amount': split.amount,
            'percentage': split.percentage,
            'is_payer': split.isPayer ? 1 : 0,
          },
          version: 1,
          idempotencyKey: splitIdemKey,
        );
        await txn.insert('expense_splits', splitRow);
        await _enqueueOutbox(
          txn,
          entityType: 'expense_split',
          entityId: splitId,
          operation: 'upsert',
          payload: splitRow,
          idempotencyKey: splitIdemKey,
        );

        if (!split.isPayer) {
          await _updateMemberAndEnqueue(
            txn,
            memberId: split.memberId,
            groupId: expense.groupId,
            note: expense.title,
            lastActivity: 'اليوم',
          );
        }
      }
    });
  }

  @override
  Future<void> settleMemberBalance(String memberId, String groupId) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      final userId = await resolveCurrentUserId(txn);
      final balanceExpr = buildMemberBalanceSql();
      final result = await txn.rawQuery('''
        SELECT m.name AS member_name, $balanceExpr AS balance
        FROM group_members m
        WHERE m.id = ? AND m.group_id = ?
      ''', [userId, userId, memberId, groupId]);
      if (result.isEmpty) return;

      final balance = (result.first['balance'] as num).toDouble();
      final memberName = (result.first['member_name'] as String?) ?? 'عضو';

      if (balance != 0) {
        final now = _nowUtc();
        final settlementId = IdGenerator.prefixed('stl');
        final stlIdemKey = IdGenerator.uuidV4();
        final stlRow = _editedLocally(
          {
            'id': settlementId,
            'group_id': groupId,
            'member_id': memberId,
            'amount': balance,
            'date_time': now,
          },
          version: 1,
          idempotencyKey: stlIdemKey,
        );
        await txn.insert('settlements', stlRow);
        await _enqueueOutbox(
          txn,
          entityType: 'settlement',
          entityId: settlementId,
          operation: 'upsert',
          payload: stlRow,
          idempotencyKey: stlIdemKey,
        );

        // Update wallet available cash and record settlement transaction
        final profileRes = await txn.query(
          'user_profile',
          where: 'id = ?',
          whereArgs: [userId],
        );
        if (profileRes.isNotEmpty) {
          final currentAvailable =
              (profileRes.first['current_available'] as num).toDouble();
          await txn.update(
            'user_profile',
            {
              'current_available': currentAvailable + balance,
              'updated_at': now,
            },
            where: 'id = ?',
            whereArgs: [userId],
          );
        }

        final isIncoming = balance > 0;
        final txId = IdGenerator.prefixed('tx_stl');
        final txIdemKey = IdGenerator.uuidV4();
        final txRow = _editedLocally(
          {
            'id': txId,
            'title': isIncoming
                ? 'تحصيل تسوية من $memberName'
                : 'سداد تسوية إلى $memberName',
            'amount': balance.abs(),
            'category': 'تسوية مجموعة',
            'category_icon': 'account_balance',
            'payment_method': 'تسوية مجموعة',
            'date_time': now,
            'type': isIncoming ? 'income' : 'expense',
            'group_id': groupId,
            'expense_id': null,
          },
          version: 1,
          idempotencyKey: txIdemKey,
        );
        await txn.insert('transactions', txRow);
        await _enqueueOutbox(
          txn,
          entityType: 'transaction',
          entityId: txId,
          operation: 'upsert',
          payload: txRow,
          idempotencyKey: txIdemKey,
        );
      }

      await _updateMemberAndEnqueue(
        txn,
        memberId: memberId,
        groupId: groupId,
        note: 'تمت التسوية بنجاح',
        lastActivity: 'اليوم',
      );
    });
  }

  @override
  Future<GroupAccountingReport> getGroupAccountingReport(String groupId) async {
    final db = await appDatabase.database;
    final group = await getGroupById(groupId);
    if (group == null) {
      throw Exception('المجموعة غير موجودة');
    }
    final members = await getGroupMembers(groupId);

    // 1. Fetch group expenses
    final expensesRows = await db.query(
      'group_expenses',
      where: 'group_id = ? AND deleted_at IS NULL',
      whereArgs: [groupId],
      orderBy: 'date_time DESC',
    );

    final List<GroupExpense> expenses = [];
    double totalExpensesAmount = 0.0;
    double userPaidTotal = 0.0;
    double othersPaidTotal = 0.0;

    for (final expRow in expensesRows) {
      final expId = expRow['id'] as String;
      final amount = (expRow['total_amount'] as num).toDouble();
      totalExpensesAmount += amount;
      final payerId = expRow['payer_id'] as String;
      if (payerId == 'user_me') {
        userPaidTotal += amount;
      } else {
        othersPaidTotal += amount;
      }

      // Fetch splits for this expense
      final splitsRows = await db.rawQuery('''
        SELECT s.*, 
               CASE WHEN s.member_id = 'user_me' THEN 'أنت' ELSE m.name END AS member_name
        FROM expense_splits s
        LEFT JOIN group_members m ON m.id = s.member_id AND m.group_id = s.group_id
        WHERE s.expense_id = ? AND s.deleted_at IS NULL
      ''', [expId]);

      final splits = splitsRows.map((s) {
        return ParticipantSplit(
          memberId: s['member_id'] as String,
          memberName: (s['member_name'] as String?) ?? 'عضو',
          amount: (s['amount'] as num).toDouble(),
          percentage: (s['percentage'] as num).toDouble(),
          isPayer: (s['is_payer'] as int) == 1,
        );
      }).toList();

      final splitMethodStr = expRow['split_method'] as String? ?? 'equal';
      final splitMethod = SplitMethod.values.firstWhere(
        (m) => m.name == splitMethodStr,
        orElse: () => SplitMethod.equal,
      );

      expenses.add(GroupExpense(
        id: expId,
        groupId: groupId,
        title: expRow['title'] as String,
        totalAmount: amount,
        payerId: payerId,
        payerName: expRow['payer_name'] as String,
        category: expRow['category'] as String,
        splitMethod: splitMethod,
        splits: splits,
        dateTime: DateTime.parse(expRow['date_time'] as String).toLocal(),
      ));
    }

    // 2. Fetch settlements
    final settlementsRows = await db.rawQuery('''
      SELECT t.*, COALESCE(m.name, 'عضو') AS member_name
      FROM settlements t
      LEFT JOIN group_members m ON m.id = t.member_id AND m.group_id = t.group_id
      WHERE t.group_id = ? AND t.deleted_at IS NULL
      ORDER BY t.date_time DESC
    ''', [groupId]);

    final settlements = settlementsRows.map((t) {
      return GroupSettlementItem(
        id: t['id'] as String,
        groupId: groupId,
        memberId: t['member_id'] as String,
        memberName: t['member_name'] as String,
        amount: (t['amount'] as num).toDouble(),
        dateTime: DateTime.parse(t['date_time'] as String).toLocal(),
      );
    }).toList();

    // 3. Compute group debt summary
    double totalOwedToUser = 0.0;
    int personsOwing = 0;
    double totalUserOwes = 0.0;
    int personsOwed = 0;

    for (final m in members) {
      if (m.balance > 0.01) {
        totalOwedToUser += m.balance;
        personsOwing++;
      } else if (m.balance < -0.01) {
        totalUserOwes += m.balance.abs();
        personsOwed++;
      }
    }

    final debtSummary = DebtSummary(
      totalOwedToUser: totalOwedToUser,
      personsOwingUser: personsOwing,
      totalUserOwes: totalUserOwes,
      personsUserOwes: personsOwed,
      netPosition: totalOwedToUser - totalUserOwes,
    );

    return GroupAccountingReport(
      group: group,
      members: members,
      expenses: expenses,
      settlements: settlements,
      debtSummary: debtSummary,
      totalExpensesAmount: totalExpensesAmount,
      totalExpensesCount: expenses.length,
      userPaidTotal: userPaidTotal,
      othersPaidTotal: othersPaidTotal,
      generatedAt: DateTime.now(),
    );
  }

  @override
  Future<MemberAccountingReport> getMemberAccountingReport({
    required String memberName,
    String? groupId,
  }) async {
    final db = await appDatabase.database;
    final userId = await resolveCurrentUserId(db);
    final balanceExpr = buildMemberBalanceSql();

    final groupClause = groupId != null ? 'AND m.group_id = ?' : '';
    final groupArgs = groupId != null
        ? [userId, userId, memberName, groupId]
        : [userId, userId, memberName];

    final memberRows = await db.rawQuery('''
      SELECT m.*, g.name AS group_name, g.type AS group_type, g.icon_name AS group_icon, $balanceExpr AS balance
      FROM group_members m
      JOIN groups g ON g.id = m.group_id
      WHERE m.name = ? AND m.deleted_at IS NULL AND g.deleted_at IS NULL
      $groupClause
      ORDER BY g.created_at ASC
    ''', groupArgs);

    if (memberRows.isEmpty) {
      throw Exception('لم يتم العثور على بيانات العضو');
    }

    final memberships = memberRows.map((item) {
      return MemberGroupMembership(
        memberId: item['id'] as String,
        groupId: item['group_id'] as String,
        groupName: item['group_name'] as String,
        groupType: item['group_type'] as String,
        groupIcon: item['group_icon'] as String,
        balance: (item['balance'] as num).toDouble(),
        note: item['note'] as String?,
        lastActivity: item['last_activity'] as String?,
      );
    }).toList();

    final memberIds = memberRows.map((r) => r['id'] as String).toList();
    final placeholders = List.filled(memberIds.length, '?').join(',');

    // 1. Expenses where user paid, and member has a split (DEBIT for member)
    final userPaidRows = await db.rawQuery('''
      SELECT 
        e.id AS expense_id,
        e.group_id,
        g.name AS group_name,
        e.title,
        e.category,
        e.total_amount,
        e.payer_id,
        e.payer_name,
        e.date_time,
        s.amount AS split_amount
      FROM group_expenses e
      JOIN expense_splits s ON s.expense_id = e.id AND s.deleted_at IS NULL
      JOIN groups g ON g.id = e.group_id AND g.deleted_at IS NULL
      WHERE e.deleted_at IS NULL
        AND e.payer_id = 'user_me'
        AND s.is_payer = 0
        AND s.member_id IN ($placeholders)
    ''', memberIds);

    // 2. Expenses where member paid, and user has a split (CREDIT for member)
    final memberPaidRows = await db.rawQuery('''
      SELECT 
        e.id AS expense_id,
        e.group_id,
        g.name AS group_name,
        e.title,
        e.category,
        e.total_amount,
        e.payer_id,
        e.payer_name,
        e.date_time,
        s.amount AS split_amount
      FROM group_expenses e
      JOIN expense_splits s ON s.expense_id = e.id AND s.deleted_at IS NULL
      JOIN groups g ON g.id = e.group_id AND g.deleted_at IS NULL
      WHERE e.deleted_at IS NULL
        AND s.member_id = 'user_me'
        AND s.is_payer = 0
        AND e.payer_id IN ($placeholders)
    ''', memberIds);

    // 3. Settlements involving this member
    final settlementRows = await db.rawQuery('''
      SELECT 
        t.id,
        t.group_id,
        g.name AS group_name,
        t.member_id,
        t.amount,
        t.date_time
      FROM settlements t
      JOIN groups g ON g.id = t.group_id AND g.deleted_at IS NULL
      WHERE t.deleted_at IS NULL
        AND t.member_id IN ($placeholders)
    ''', memberIds);

    final List<_RawLedgerRecord> rawItems = [];

    for (final r in userPaidRows) {
      final split = (r['split_amount'] as num).toDouble();
      rawItems.add(_RawLedgerRecord(
        id: r['expense_id'] as String,
        dateTime: DateTime.parse(r['date_time'] as String).toLocal(),
        title: r['title'] as String,
        category: r['category'] as String,
        groupName: r['group_name'] as String,
        payerName: 'أنت',
        isUserPayer: true,
        totalExpenseAmount: (r['total_amount'] as num).toDouble(),
        memberShare: split,
        debit: split,
        credit: 0.0,
        isSettlement: false,
        note: 'دفعتَ عنه حصته في المصروف',
      ));
    }

    for (final r in memberPaidRows) {
      final split = (r['split_amount'] as num).toDouble();
      rawItems.add(_RawLedgerRecord(
        id: r['expense_id'] as String,
        dateTime: DateTime.parse(r['date_time'] as String).toLocal(),
        title: r['title'] as String,
        category: r['category'] as String,
        groupName: r['group_name'] as String,
        payerName: r['payer_name'] as String,
        isUserPayer: false,
        totalExpenseAmount: (r['total_amount'] as num).toDouble(),
        memberShare: split,
        debit: 0.0,
        credit: split,
        isSettlement: false,
        note: 'دفع عنك حصتك في المصروف',
      ));
    }

    for (final r in settlementRows) {
      final amount = (r['amount'] as num).toDouble();
      final isMemberPaidUser = amount > 0;
      final settledAmount = amount.abs();

      rawItems.add(_RawLedgerRecord(
        id: r['id'] as String,
        dateTime: DateTime.parse(r['date_time'] as String).toLocal(),
        title: 'تسوية حساب مالي',
        category: 'تسوية',
        groupName: r['group_name'] as String,
        payerName: isMemberPaidUser ? memberName : 'أنت',
        isUserPayer: !isMemberPaidUser,
        totalExpenseAmount: settledAmount,
        memberShare: settledAmount,
        debit: isMemberPaidUser ? 0.0 : settledAmount,
        credit: isMemberPaidUser ? settledAmount : 0.0,
        isSettlement: true,
        note: isMemberPaidUser ? 'العضو سدد حسابه لك' : 'أنت سددت حسابك للعضو',
      ));
    }

    // Sort chronologically ascending to compute running balance correctly
    rawItems.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    double runningBalance = 0.0;
    double totalDebit = 0.0;
    double totalCredit = 0.0;
    double totalSettled = 0.0;

    final List<MemberLedgerEntry> ledgerEntries = [];
    for (final item in rawItems) {
      runningBalance += (item.debit - item.credit);
      totalDebit += item.debit;
      totalCredit += item.credit;
      if (item.isSettlement) {
        totalSettled += (item.debit > 0 ? item.debit : item.credit);
      }

      ledgerEntries.add(MemberLedgerEntry(
        id: item.id,
        dateTime: item.dateTime,
        title: item.title,
        category: item.category,
        groupName: item.groupName,
        payerName: item.payerName,
        isUserPayer: item.isUserPayer,
        totalExpenseAmount: item.totalExpenseAmount,
        memberShare: item.memberShare,
        debit: item.debit,
        credit: item.credit,
        runningBalance: runningBalance,
        isSettlement: item.isSettlement,
        note: item.note,
      ));
    }

    final specificGroupName = groupId != null && memberships.isNotEmpty
        ? memberships.first.groupName
        : null;

    return MemberAccountingReport(
      memberName: memberName,
      avatarUrl: memberRows.first['avatar_url'] as String?,
      specificGroupName: specificGroupName,
      memberships: memberships,
      ledgerEntries: ledgerEntries,
      totalDebit: totalDebit,
      totalCredit: totalCredit,
      totalSettled: totalSettled,
      netBalance: runningBalance,
      generatedAt: DateTime.now(),
    );
  }
}

class _RawLedgerRecord {
  final String id;
  final DateTime dateTime;
  final String title;
  final String category;
  final String groupName;
  final String payerName;
  final bool isUserPayer;
  final double totalExpenseAmount;
  final double memberShare;
  final double debit;
  final double credit;
  final bool isSettlement;
  final String? note;

  _RawLedgerRecord({
    required this.id,
    required this.dateTime,
    required this.title,
    required this.category,
    required this.groupName,
    required this.payerName,
    required this.isUserPayer,
    required this.totalExpenseAmount,
    required this.memberShare,
    required this.debit,
    required this.credit,
    required this.isSettlement,
    this.note,
  });
}
