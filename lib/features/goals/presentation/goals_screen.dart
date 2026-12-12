import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/daily_goal_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/daily_goal_provider.dart';
import '../../../providers/activity_provider.dart';
import '../../../providers/workout_provider.dart';
import 'widgets/goal_progress_card.dart';
import 'add_goal_screen.dart';
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../data/services/connectivity_service.dart';
import '../../../providers/daily_goal_controller.dart';
import '../../../data/services/supabase/supabase_service.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncGoals();
    });

    _connectivitySubscription =
        ConnectivityService.instance.onConnectivityChanged.listen(
              (results) {
            if (results.any(
                  (result) => result != ConnectivityResult.none,
            )) {
              _syncGoals();
            }
          },
        );
  }

  Future<void> _syncGoals() async {
    final userId = SupabaseService.instance.currentUserId;

    if (userId == null) return;

    await ref
        .read(dailyGoalControllerProvider)
        .syncPendingGoals(userId);
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final goalsAsync = ref.watch(dailyGoalsProvider(user.id));
    final activitiesAsync = ref.watch(activitiesProvider(user.id));
    final workoutsAsync = ref.watch(workoutsProvider(user.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Daily Goals',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddGoalScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Set / Edit Goals'),
      ),

      body: goalsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Text('Unable to load goals: $error'),
        ),
        data: (goals) => activitiesAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Center(
            child: Text('Unable to load activities: $error'),
          ),
          data: (activities) => workoutsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, stack) => Center(
              child: Text('Unable to load workouts: $error'),
            ),
            data: (workouts) {
              final today = DateTime.now();

              final todayGoals = goals
                  .where((goal) => _isSameDay(goal.goalDate, today))
                  .toList();

              if (todayGoals.isEmpty) {
                return const Center(
                  child: Text(
                    'No goals set for today yet.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                );
              }


              final DailyGoalModel goal = todayGoals.first;

              Future<void> confirmDeleteGoal() async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Delete Daily Goal?'),
                    content: const Text(
                      'Are you sure you want to delete today\'s daily goal?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirmed == true && mounted) {
                  try {
                    await ref.read(dailyGoalControllerProvider).deleteGoal(
                      id: goal.id,
                      userId: user.id,
                    );

                    if (!mounted) return;

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Daily goal deleted successfully.'),
                      ),
                    );
                  }
                  catch (error) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('Unable to delete goal: $error')),
                    );
                  }
                }
              }


              final todayActivities = activities
                  .where((activity) =>
                  _isSameDay(activity.activityDate, today))
                  .toList();

              final todayWorkouts = workouts
                  .where((workout) =>
                  _isSameDay(workout.workoutDate, today))
                  .toList();

              int totalFor(String type) {
                return todayActivities
                    .where((activity) => activity.activityType == type)
                    .fold(0, (sum, activity) => sum + activity.value);
              }

              final steps = totalFor('steps');
              final calories = totalFor('calories');
              final water = totalFor('water');

              final workoutMinutes = todayWorkouts.fold(
                0,
                    (sum, workout) => sum + workout.durationMinutes,
              );

              double progress(int current, int target) {
                if (target <= 0) return 0;
                return (current / target).clamp(0.0, 1.0);
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your progress today',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Track your progress towards your daily targets.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),



                    GoalProgressCard(
                      title: 'Daily Steps',
                      currentValue: '$steps',
                      targetValue: '${goal.targetSteps}',
                      unit: 'steps',
                      icon: Icons.directions_walk_rounded,
                      progress: progress(steps, goal.targetSteps),
                      onDelete: confirmDeleteGoal,
                    ),
                    const SizedBox(height: 14),
                    GoalProgressCard(
                      title: 'Calories Burned',
                      currentValue: '$calories',
                      targetValue: '${goal.targetCalories}',
                      unit: 'kcal',
                      icon: Icons.local_fire_department_rounded,
                      progress: progress(calories, goal.targetCalories),

                    ),
                    const SizedBox(height: 14),
                    GoalProgressCard(
                      title: 'Water Intake',
                      currentValue: '$water',
                      targetValue: '${goal.targetWaterMl}',
                      unit: 'ml',
                      icon: Icons.water_drop_rounded,
                      progress: progress(water, goal.targetWaterMl),

                    ),
                    const SizedBox(height: 14),
                    GoalProgressCard(
                      title: 'Workout Duration',
                      currentValue: '$workoutMinutes',
                      targetValue: '${goal.targetWorkoutMinutes}',
                      unit: 'minutes',
                      icon: Icons.fitness_center_rounded,
                      progress: progress(
                        workoutMinutes,
                        goal.targetWorkoutMinutes,
                      ),

                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
