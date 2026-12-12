
import 'package:sqflite/sqflite.dart';

import '../models/daily_goal_model.dart';
import '../services/local/database_service.dart';
import '../services/supabase/supabase_service.dart';

class DailyGoalRepository {
  final DatabaseService _databaseService = DatabaseService.instance;
  final SupabaseService _supabaseService = SupabaseService.instance;

  Future<void> addGoal(DailyGoalModel goal) async {
    final db = await _databaseService.database;

    await db.insert(
      'daily_goals',
      goal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    try {
      await _supabaseService.client
          .from('daily_goals')
          .upsert(goal.toSupabaseMap());

      await db.update(
        'daily_goals',
        {'is_synced': 1},
        where: 'id = ? AND user_id = ?',
        whereArgs: [goal.id, goal.userId],
      );
    } catch (_) {
      // Keep the goal locally for later synchronisation.
    }
  }

  Future<List<DailyGoalModel>> getGoals(String userId) async {
    final db = await _databaseService.database;

    final results = await db.query(
      'daily_goals',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'goal_date DESC',
    );

    return results.map((map) => DailyGoalModel.fromMap(map)).toList();
  }

  Future<DailyGoalModel?> getGoalById(String id) async {
    final db = await _databaseService.database;

    final results = await db.query(
      'daily_goals',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return DailyGoalModel.fromMap(results.first);
  }

  Future<void> updateGoal(DailyGoalModel goal) async {
    final db = await _databaseService.database;

    final localGoal = DailyGoalModel(
      id: goal.id,
      userId: goal.userId,
      targetSteps: goal.targetSteps,
      targetCalories: goal.targetCalories,
      targetWaterMl: goal.targetWaterMl,
      targetWorkoutMinutes: goal.targetWorkoutMinutes,
      goalDate: goal.goalDate,
      createdAt: goal.createdAt,
      updatedAt: goal.updatedAt,
      isSynced: false,
    );

    await db.update(
      'daily_goals',
      localGoal.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [goal.id, goal.userId],
    );

    try {
      await _supabaseService.client
          .from('daily_goals')
          .upsert(goal.toSupabaseMap());

      await db.update(
        'daily_goals',
        {'is_synced': 1},
        where: 'id = ? AND user_id = ?',
        whereArgs: [goal.id, goal.userId],
      );
    } catch (_) {
      // Keep the updated goal pending for later synchronisation.
    }
  }

  Future<void> deleteGoal(String id) async {
    final db = await _databaseService.database;

    final results = await db.query(
      'daily_goals',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) return;

    final userId = results.first['user_id'] as String;

    await _supabaseService.client
        .from('daily_goals')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);

    await db.delete(
      'daily_goals',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
  Future<void> syncPendingGoals(String userId) async {
    final db = await _databaseService.database;

    final pendingRecords = await db.query(
      'daily_goals',
      where: 'user_id = ? AND is_synced = ?',
      whereArgs: [userId, 0],
    );

    for (final record in pendingRecords) {
      final goal = DailyGoalModel.fromMap(record);

      try {
        await _supabaseService.client
            .from('daily_goals')
            .upsert(goal.toSupabaseMap());

        await db.update(
          'daily_goals',
          {'is_synced': 1},
          where: 'id = ? AND user_id = ?',
          whereArgs: [goal.id, userId],
        );
      } catch (_) {
        // Keep unsuccessful uploads pending.
      }
    }
  }
}
