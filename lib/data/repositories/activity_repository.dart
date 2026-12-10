import 'package:sqflite/sqflite.dart';

import '../models/activity_model.dart';
import '../services/local/database_service.dart';

class ActivityRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<void> addActivity(ActivityModel activity) async {
    final db = await _databaseService.database;

    await db.insert(
      'activities',
      activity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ActivityModel>> getActivities(String userId) async {
    final db = await _databaseService.database;

    final results = await db.query(
      'activities',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'activity_date DESC',
    );

    return results.map((map) => ActivityModel.fromMap(map)).toList();
  }

  Future<ActivityModel?> getActivityById(String id) async {
    final db = await _databaseService.database;

    final results = await db.query(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return ActivityModel.fromMap(results.first);
  }

  Future<void> updateActivity(ActivityModel activity) async {
    final db = await _databaseService.database;

    await db.update(
      'activities',
      activity.toMap(),
      where: 'id = ?',
      whereArgs: [activity.id],
    );
  }

  Future<void> deleteActivity(String id) async {
    final db = await _databaseService.database;

    await db.delete(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
