import 'package:sqflite/sqflite.dart';

import '../models/workout_model.dart';
import '../services/local/database_service.dart';
import '../services/supabase/supabase_service.dart';

class WorkoutRepository {
  final DatabaseService _databaseService = DatabaseService.instance;
  final SupabaseService _supabaseService = SupabaseService.instance;

  Future<void> addWorkout(WorkoutModel workout) async {
    final db = await _databaseService.database;

    final localWorkout = workout.copyWith(isSynced: false);

    await db.insert(
      'workouts',
      localWorkout.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    try {
      await _supabaseService.client
          .from('workouts')
          .upsert(workout.toSupabaseMap());

      await db.update(
        'workouts',
        {'is_synced': 1},
        where: 'id = ? AND user_id = ?',
        whereArgs: [workout.id, workout.userId],
      );
    } catch (_) {
      // Keep the workout locally for later synchronisation.
    }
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

    final localWorkout = workout.copyWith(isSynced: false);

    await db.update(
      'workouts',
      localWorkout.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [workout.id, workout.userId],
    );

    try {
      await _supabaseService.client
          .from('workouts')
          .upsert(workout.toSupabaseMap());

      await db.update(
        'workouts',
        {'is_synced': 1},
        where: 'id = ? AND user_id = ?',
        whereArgs: [workout.id, workout.userId],
      );
    } catch (_) {
      // Keep the updated workout pending for later synchronisation.
    }
  }

  Future<void> deleteWorkout(String id, String userId) async {
    await _supabaseService.client
        .from('workouts')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);

    final db = await _databaseService.database;

    await db.delete(
      'workouts',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
  Future<void> syncPendingWorkouts(String userId) async {
    final db = await _databaseService.database;

    final pendingRecords = await db.query(
      'workouts',
      where: 'user_id = ? AND is_synced = ?',
      whereArgs: [userId, 0],
    );

    for (final record in pendingRecords) {
      final workout = WorkoutModel.fromMap(record);

      try {
        await _supabaseService.client
            .from('workouts')
            .upsert(workout.toSupabaseMap());

        await db.update(
          'workouts',
          {'is_synced': 1},
          where: 'id = ? AND user_id = ?',
          whereArgs: [workout.id, userId],
        );
      } catch (_) {
        // Keep unsuccessful uploads pending.
      }
    }
  }
}
