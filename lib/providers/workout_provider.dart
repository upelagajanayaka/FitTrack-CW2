import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/workout_model.dart';
import '../data/repositories/workout_repository.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  return WorkoutRepository();
});

final workoutsProvider =
FutureProvider.family<List<WorkoutModel>, String>((ref, userId) async {
  final repository = ref.watch(workoutRepositoryProvider);
  return repository.getWorkouts(userId);
});
