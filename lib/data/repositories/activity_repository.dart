import 'package:sqflite/sqflite.dart';

import '../models/activity_model.dart';
import '../services/local/database_service.dart';
import '../services/supabase/supabase_service.dart';

class ActivityRepository {
  final DatabaseService _databaseService = DatabaseService.instance;
  final SupabaseService _supabaseService = SupabaseService.instance;

  Future<void> addActivity(ActivityModel activity) async {
    final db = await _databaseService.database;

    // Save locally first.
    await db.insert(
      'activities',
      activity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Attempt cloud synchronisation.
    try {
      await _supabaseService.client
          .from('activities')
          .upsert(activity.toSupabaseMap());

      // Mark the local record as synchronised.
      await db.update(
        'activities',
        {'is_synced': 1},
        where: 'id = ? AND user_id = ?',
        whereArgs: [activity.id, activity.userId],
      );
    } catch (_) {
      // Keep the local record pending synchronisation.
    }
  }

  Future<void> syncPendingActivities(String userId) async {
    final db = await _databaseService.database;

    // Find activities that have not reached Supabase yet.
    final pendingRecords = await db.query(
      'activities',
      where: 'user_id = ? AND is_synced = ?',
      whereArgs: [userId, 0],
    );

    for (final record in pendingRecords) {
      final activity = ActivityModel.fromMap(record);

      try {
        await _supabaseService.client
            .from('activities')
            .upsert(activity.toSupabaseMap());

        // Mark as synchronised after a successful upload.
        await db.update(
          'activities',
          {'is_synced': 1},
          where: 'id = ? AND user_id = ?',
          whereArgs: [activity.id, userId],
        );
      } catch (_) {
        // Leave unsuccessful records pending.
      }
    }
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

    // Update locally first and mark as pending sync.
    await db.update(
      'activities',
      {
        ...activity.toMap(),
        'is_synced': 0,
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [activity.id, activity.userId],
    );

    // Attempt cloud synchronisation.
    try {
      await _supabaseService.client
          .from('activities')
          .upsert(activity.toSupabaseMap());

      await db.update(
        'activities',
        {'is_synced': 1},
        where: 'id = ? AND user_id = ?',
        whereArgs: [activity.id, activity.userId],
      );
    } catch (_) {
      // Keep the local update pending synchronisation.
    }
  }

  Future<void> deleteActivity(String id, String userId) async {
    final db = await _databaseService.database;

    // Delete from Supabase first.
    await _supabaseService.client
        .from('activities')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);

    // Delete locally only after cloud deletion succeeds.
    await db.delete(
      'activities',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
}
