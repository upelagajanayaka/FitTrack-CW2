import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/activity_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../data/models/activity_model.dart';
import 'widgets/activity_summary_card.dart';
import 'add_activity_screen.dart';
import '../../../providers/activity_controller.dart';
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../data/services/connectivity_service.dart';


class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  late StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;
  @override
  void initState() {
    super.initState();

    _connectivitySubscription =
        ConnectivityService.instance.onConnectivityChanged.listen(
              (results) {
            final hasConnection = results.any(
                  (result) => result != ConnectivityResult.none,
            );

            if (hasConnection) {
              final user = ref.read(currentUserProvider);

              if (user != null) {
                ref
                    .read(activityControllerProvider)
                    .syncPendingActivities(user.id);
              }
            }
          },
        );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);

      if (user != null) {
        ref
            .read(activityControllerProvider)
            .syncPendingActivities(user.id);
      }
    });
  }
  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  int _getTotal(List<ActivityModel> activities, String type) {
    return activities
        .where((activity) =>
    activity.activityType.toLowerCase() == type &&
        _isToday(activity.activityDate))
        .fold(0, (total, activity) => total + activity.value);
  }

  @override
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(

        body: Center(
          child: CircularProgressIndicator(),
        ),

      );

    }

    final activitiesAsync = ref.watch(activitiesProvider(user.id));

    return Scaffold(

      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddActivityScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: activitiesAsync.when(
          data: (activities) => _buildContent(context, ref, activities),
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Unable to load activities: $error',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.error,
                ),
              ),
            ),
          ),
        ),
      ),
    );


  }

  Widget _buildContent(
      BuildContext context,
      WidgetRef ref,
      List<ActivityModel> activities,
      ) {
    final steps = _getTotal(activities, 'steps');
    final calories = _getTotal(activities, 'calories');
    final water = _getTotal(activities, 'water');

    final workouts = activities.where((activity) {
      return activity.activityType.toLowerCase() == 'workout' &&
          _isToday(activity.activityDate);
    }).length;

    final recentActivities = [...activities]
      ..sort((a, b) => b.activityDate.compareTo(a.activityDate));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Activity',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Monitor your daily fitness performance.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 26),

          const Text(
            "Today's Summary",
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.95,
            children: [
              ActivitySummaryCard(
                title: 'Steps',
                value: steps.toString(),
                unit: 'steps',
                icon: Icons.directions_walk_rounded,
                color: AppColors.primary,
              ),
              ActivitySummaryCard(
                title: 'Calories',
                value: calories.toString(),
                unit: 'kcal',
                icon: Icons.local_fire_department_rounded,
                color: const Color(0xFFF59E0B),
              ),
              ActivitySummaryCard(
                title: 'Water',
                value: water.toString(),
                unit: 'ml',
                icon: Icons.water_drop_rounded,
                color: AppColors.secondary,
              ),
              ActivitySummaryCard(
                title: 'Workouts',
                value: workouts.toString(),
                unit: 'sessions',
                icon: Icons.fitness_center_rounded,
                color: const Color(0xFF8B5CF6),
              ),
            ],
          ),

          const SizedBox(height: 28),

          const Text(
            'Recent Activities',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          if (recentActivities.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.directions_run_rounded,
                    size: 42,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No activities recorded yet',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Your activity records will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            ...recentActivities.map(
                  (activity) => _buildActivityTile(context, ref, activity),
            ),
        ],
      ),
    );
  }

  Widget _buildActivityTile(
      BuildContext context,
      WidgetRef ref,
      ActivityModel activity,
      ) {
    final type = activity.activityType.toLowerCase();

    final IconData icon;
    switch (type) {
      case 'steps':
        icon = Icons.directions_walk_rounded;
        break;
      case 'calories':
        icon = Icons.local_fire_department_rounded;
        break;
      case 'water':
        icon = Icons.water_drop_rounded;
        break;
      case 'workout':
        icon = Icons.fitness_center_rounded;
        break;
      default:
        icon = Icons.monitor_heart_outlined;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.10),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          activity.activityType[0].toUpperCase() +
              activity.activityType.substring(1),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          '${activity.activityDate.day}/'
              '${activity.activityDate.month}/'
              '${activity.activityDate.year}',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${activity.value} ${activity.unit}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.edit_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddActivityScreen(
                      activity: activity,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.error,
                size: 20,
              ),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Delete Activity'),
                    content: const Text(
                      'Are you sure you want to delete this activity?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, false);
                        },
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, true);
                        },
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  try {
                    await ref
                        .read(activityControllerProvider)
                        .deleteActivity(
                      id: activity.id,
                      userId: activity.userId,
                    );

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Activity deleted successfully.'),
                      ),
                    );
                  } catch (error) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Unable to delete activity: $error'),
                      ),
                    );
                  }
                }
              },
            ),
          ],
        ),


      ),
    );
  }
}
