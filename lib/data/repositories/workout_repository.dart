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

  Future<List<WorkoutModel>> getWorkouts() async {
    final db = await _databaseService.database;

    final results = await db.query(
      'workouts',
      orderBy: 'workout_date DESC',
    );

    return results.map((map) => WorkoutModel.fromMap(map)).toList();
  }

  Future<WorkoutModel?> getWorkoutById(String id) async {
    final db = await _databaseService.database;

    final results = await db.query(
      'workouts',
      where: 'id = ?',
      whereArgs: [id],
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
      where: 'id = ?',
      whereArgs: [workout.id],
    );
  }

  Future<void> deleteWorkout(String id) async {
    final db = await _databaseService.database;

    await db.delete(
      'workouts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
