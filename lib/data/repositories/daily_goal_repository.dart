import 'package:sqflite/sqflite.dart';

import '../models/daily_goal_model.dart';
import '../services/local/database_service.dart';

class DailyGoalRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<void> addGoal(DailyGoalModel goal) async {
    final db = await _databaseService.database;

    await db.insert(
      'daily_goals',
      goal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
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

    await db.update(
      'daily_goals',
      goal.toMap(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  Future<void> deleteGoal(String id) async {
    final db = await _databaseService.database;

    await db.delete(
      'daily_goals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
