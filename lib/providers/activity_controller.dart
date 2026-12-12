import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/activity_model.dart';
import 'activity_provider.dart';
import 'dashboard_provider.dart';

final activityControllerProvider =
Provider<ActivityController>((ref) {
  return ActivityController(ref);
});

class ActivityController {
  final Ref _ref;

  ActivityController(this._ref);

  Future<void> syncPendingActivities(String userId) async {
    final repository = _ref.read(activityRepositoryProvider);

    await repository.syncPendingActivities(userId);

    _ref.invalidate(activitiesProvider(userId));
    _ref.invalidate(dashboardStatsProvider(userId));
  }

  Future<void> addActivity(ActivityModel activity) async {
    final repository = _ref.read(activityRepositoryProvider);

    await repository.addActivity(activity);

    _ref.invalidate(activitiesProvider(activity.userId));
    _ref.invalidate(dashboardStatsProvider(activity.userId));
  }

  Future<void> updateActivity(ActivityModel activity) async {
    final repository = _ref.read(activityRepositoryProvider);

    await repository.updateActivity(activity);

    _ref.invalidate(activitiesProvider(activity.userId));
    _ref.invalidate(dashboardStatsProvider(activity.userId));
  }

  Future<void> deleteActivity({
    required String id,
    required String userId,
  }) async {
    final repository = _ref.read(activityRepositoryProvider);

    await repository.deleteActivity(id, userId);

    _ref.invalidate(activitiesProvider(userId));
    _ref.invalidate(dashboardStatsProvider(userId));
  }
}
