import 'package:sqflite/sqflite.dart';

import '../models/workout_model.dart';
import '../services/local/database_service.dart';

class WorkoutRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<void> addWorkout(WorkoutModel workout) async {
    final db = await _databaseService.database;

    await db.insert(
      'workouts',
      workout.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<WorkoutModel>> getWorkouts(String userId) async {
    final db = await _databaseService.database;

    final results = await db.query(
      'workouts',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'workout_date DESC',
    );

    return results.map((map) => WorkoutModel.fromMap(map)).toList();
  }

  Future<WorkoutModel?> getWorkoutById(
      String id,
      String userId,
      ) async {
    final db = await _databaseService.database;

    final results = await db.query(
      'workouts',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return WorkoutModel.fromMap(results.first);
  }

  Future<void> updateWorkout(WorkoutModel workout) async {
    final db = await _databaseService.database;

    await db.update(
      'workouts',
      workout.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [workout.id, workout.userId],
    );
  }

  Future<void> deleteWorkout(String id, String userId) async {
    final db = await _databaseService.database;

    await db.delete(
      'workouts',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
}
