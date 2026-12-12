import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/workout_model.dart';
import 'workout_provider.dart';

final workoutControllerProvider = Provider<WorkoutController>((ref) {
  return WorkoutController(ref);
});

class WorkoutController {
  final Ref _ref;

  WorkoutController(this._ref);

  Future<void> addWorkout(WorkoutModel workout) async {
    final repository = _ref.read(workoutRepositoryProvider);

    await repository.addWorkout(workout);

    _ref.invalidate(workoutsProvider(workout.userId));
  }

  Future<void> updateWorkout(WorkoutModel workout) async {
    final repository = _ref.read(workoutRepositoryProvider);

    await repository.updateWorkout(workout);

    _ref.invalidate(workoutsProvider(workout.userId));
  }

  Future<void> deleteWorkout({
    required String id,
    required String userId,
  }) async {
    final repository = _ref.read(workoutRepositoryProvider);

    await repository.deleteWorkout(id, userId);

    _ref.invalidate(workoutsProvider(userId));
  }
  Future<void> syncPendingWorkouts(String userId) async {
    final repository = _ref.read(workoutRepositoryProvider);

    await repository.syncPendingWorkouts(userId);

    _ref.invalidate(workoutsProvider(userId));
  }
}
