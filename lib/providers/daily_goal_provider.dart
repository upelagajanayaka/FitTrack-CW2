import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/daily_goal_model.dart';
import '../data/repositories/daily_goal_repository.dart';

final dailyGoalRepositoryProvider = Provider<DailyGoalRepository>((ref) {
  return DailyGoalRepository();
});

final dailyGoalsProvider =
FutureProvider.family<List<DailyGoalModel>, String>((ref, userId) async {
  final repository = ref.watch(dailyGoalRepositoryProvider);
  return repository.getGoals(userId);
});
