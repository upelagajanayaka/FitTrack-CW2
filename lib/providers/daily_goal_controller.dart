import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/daily_goal_model.dart';
import 'daily_goal_provider.dart';

final dailyGoalControllerProvider =
Provider<DailyGoalController>((ref) {
  return DailyGoalController(ref);
});

class DailyGoalController {
  final Ref _ref;

  DailyGoalController(this._ref);

  Future<void> addGoal(DailyGoalModel goal) async {
    final repository = _ref.read(dailyGoalRepositoryProvider);
    await repository.addGoal(goal);
    _ref.invalidate(dailyGoalsProvider(goal.userId));
  }

  Future<void> updateGoal(DailyGoalModel goal) async {
    final repository = _ref.read(dailyGoalRepositoryProvider);
    await repository.updateGoal(goal);
    _ref.invalidate(dailyGoalsProvider(goal.userId));
  }

  Future<void> deleteGoal({
    required String id,
    required String userId,
  }) async {
    final repository = _ref.read(dailyGoalRepositoryProvider);
    await repository.deleteGoal(id);
    _ref.invalidate(dailyGoalsProvider(userId));
  }
  Future<void> syncPendingGoals(String userId) async {
    final repository = _ref.read(dailyGoalRepositoryProvider);

    await repository.syncPendingGoals(userId);

    _ref.invalidate(dailyGoalsProvider(userId));
  }
}
