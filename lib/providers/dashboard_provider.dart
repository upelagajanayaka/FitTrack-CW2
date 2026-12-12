import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/activity_model.dart';
import '../data/models/workout_model.dart';
import '../data/repositories/activity_repository.dart';
import '../data/repositories/workout_repository.dart';

class DashboardStats {
  final int steps;
  final int calories;
  final int water;
  final int workouts;
  final int workoutMinutes;

  const DashboardStats({
    required this.steps,
    required this.calories,
    required this.water,
    required this.workouts,
    required this.workoutMinutes,
  });

  factory DashboardStats.fromRecords({
    required List<ActivityModel> activities,
    required List<WorkoutModel> workouts,
  }) {
    final now = DateTime.now();

    final todayActivities = activities.where((activity) {
      return activity.activityDate.year == now.year &&
          activity.activityDate.month == now.month &&
          activity.activityDate.day == now.day;
    });

    final todayWorkouts = workouts.where((workout) {
      return workout.workoutDate.year == now.year &&
          workout.workoutDate.month == now.month &&
          workout.workoutDate.day == now.day;
    }).toList();

    return DashboardStats(
      steps: todayActivities
          .where((activity) => activity.activityType == 'steps')
          .fold(0, (total, activity) => total + activity.value),
      calories: todayActivities
          .where((activity) => activity.activityType == 'calories')
          .fold(0, (total, activity) => total + activity.value) +
          todayWorkouts.fold(
            0,
                (total, workout) => total + workout.caloriesBurned,
          ),
      water: todayActivities
          .where((activity) => activity.activityType == 'water')
          .fold(0, (total, activity) => total + activity.value),
      workouts: todayWorkouts.length,
      workoutMinutes: todayWorkouts.fold(
        0,
            (total, workout) => total + workout.durationMinutes,
      ),
    );
  }
}

final dashboardStatsProvider =
FutureProvider.family<DashboardStats, String>((ref, userId) async {
  final activities = await ActivityRepository().getActivities(userId);
  final workouts = await WorkoutRepository().getWorkouts(userId);

  return DashboardStats.fromRecords(
    activities: activities,
    workouts: workouts,
  );
});
