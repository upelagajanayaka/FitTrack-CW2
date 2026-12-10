
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/activity_model.dart';
import '../data/repositories/activity_repository.dart';

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository();
});

final activitiesProvider =
FutureProvider.family<List<ActivityModel>, String>((ref, userId) async {
  final repository = ref.watch(activityRepositoryProvider);
  return repository.getActivities(userId);
});
