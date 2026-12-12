import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../providers/auth_provider.dart';
import '../../activity/presentation/activity_screen.dart';
import 'widgets/activity_progress_card.dart';
import 'widgets/weekly_activity_chart.dart';
import 'widgets/fittrack_bottom_navigation.dart';
import '../../workouts/presentation/workouts_screen.dart';
import '../../goals/presentation/goals_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../data/models/daily_goal_model.dart';
import '../../../providers/daily_goal_provider.dart';


class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _currentIndex = 0;

  Future<void> _logout() async {
    try {
      await ref.read(authRepositoryProvider).signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged out successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildDashboard(),
      const ActivityScreen(),
      const WorkoutsScreen(),
      const GoalsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: FitTrackBottomNavigation(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildDashboard() {
    final user = ref.watch(currentUserProvider);
    final dashboardStats = user == null
        ? const AsyncValue<DashboardStats>.loading()
        : ref.watch(dashboardStatsProvider(user.id));

    final goalsAsync = user == null
        ? const AsyncValue<List<DailyGoalModel>>.data([])
        : ref.watch(dailyGoalsProvider(user.id));

    final today = DateTime.now();

    final todayGoals = goalsAsync.asData?.value.where((goal) {
      return goal.goalDate.year == today.year &&
          goal.goalDate.month == today.month &&
          goal.goalDate.day == today.day;
    }).toList() ?? [];

    final todayGoal = todayGoals.isNotEmpty ? todayGoals.first : null;

    final displayName =
        user?.userMetadata?['full_name']?.toString() ?? 'FitTrack User';

    final avatarUrl =
    user?.userMetadata?['avatar_url']?.toString();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'YOUR FITNESS COMPANION',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _currentIndex = 4;
                  });
                },
                child: CircleAvatar(
                  radius: 23,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                      ? NetworkImage(avatarUrl)
                      : null,
                  child: avatarUrl == null || avatarUrl.isEmpty
                      ? const Icon(
                    Icons.person_rounded,
                    color: AppColors.primary,
                  )
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: IconButton(
                  tooltip: 'Logout',
                  onPressed: _logout,
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            'Hello, $displayName!',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Small steps today. Stronger you tomorrow.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF2563EB),
                  Color(0xFF1746A2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MAKE TODAY COUNT',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Your health is your\nbest investment.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Stay active, stay consistent and keep moving.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Daily Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Track your daily fitness goals.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75,


            children: [
              dashboardStats.when(
                data: (stats) => ActivityProgressCard(
                  title: 'Steps',
                  value: stats.steps.toString(),
                  unit: 'steps',
                  targetLabel: todayGoal == null
                      ? 'Goal: Not set'
                      : 'Goal: ${todayGoal.targetSteps} steps',
                  progress: todayGoal == null || todayGoal.targetSteps <= 0
                      ? 0
                      : (stats.steps / todayGoal.targetSteps).clamp(0.0, 1.0),
                  icon: Icons.directions_walk_rounded,
                  color: AppColors.primary,
                ),
                loading: () => const ActivityProgressCard(
                  title: 'Steps',
                  value: '...',
                  unit: 'steps',
                  targetLabel: 'Loading...',
                  progress: 0,
                  icon: Icons.directions_walk_rounded,
                  color: AppColors.primary,
                ),
                error: (_, _) => const ActivityProgressCard(
                  title: 'Steps',
                  value: '0',
                  unit: 'steps',
                  targetLabel: 'Unable to load',
                  progress: 0,
                  icon: Icons.directions_walk_rounded,
                  color: AppColors.primary,
                ),
              ),
              dashboardStats.when(
                data: (stats) => ActivityProgressCard(
                  title: 'Calories',
                  value: stats.calories.toString(),
                  unit: 'kcal',
                  targetLabel: todayGoal == null
                      ? 'Goal: Not set'
                      : 'Goal: ${todayGoal.targetCalories} kcal',
                  progress: todayGoal == null || todayGoal.targetCalories <= 0
                      ? 0
                      : (stats.calories / todayGoal.targetCalories).clamp(0.0, 1.0),
                  icon: Icons.local_fire_department_rounded,
                  color: const Color(0xFFF59E0B),
                ),
                loading: () => const ActivityProgressCard(
                  title: 'Calories',
                  value: '...',
                  unit: 'kcal',
                  targetLabel: 'Loading...',
                  progress: 0,
                  icon: Icons.local_fire_department_rounded,
                  color: Color(0xFFF59E0B),
                ),
                error: (_, _) => const ActivityProgressCard(
                  title: 'Calories',
                  value: '0',
                  unit: 'kcal',
                  targetLabel: 'Unable to load',
                  progress: 0,
                  icon: Icons.local_fire_department_rounded,
                  color: Color(0xFFF59E0B),
                ),
              ),
              dashboardStats.when(
                data: (stats) => ActivityProgressCard(
                  title: 'Water',
                  value: stats.water.toString(),
                  unit: 'ml',
                  targetLabel: todayGoal == null
                      ? 'Goal: Not set'
                      : 'Goal: ${todayGoal.targetWaterMl} ml',
                  progress: todayGoal == null || todayGoal.targetWaterMl <= 0
                      ? 0
                      : (stats.water / todayGoal.targetWaterMl).clamp(0.0, 1.0),
                  icon: Icons.water_drop_rounded,
                  color: AppColors.secondary,
                ),
                loading: () => const ActivityProgressCard(
                  title: 'Water',
                  value: '...',
                  unit: 'ml',
                  targetLabel: 'Loading...',
                  progress: 0,
                  icon: Icons.water_drop_rounded,
                  color: AppColors.secondary,
                ),
                error: (_, _) => const ActivityProgressCard(
                  title: 'Water',
                  value: '0',
                  unit: 'ml',
                  targetLabel: 'Unable to load',
                  progress: 0,
                  icon: Icons.water_drop_rounded,
                  color: AppColors.secondary,
                ),
              ),
              dashboardStats.when(
                data: (stats) => ActivityProgressCard(
                  title: 'Workouts',
                  value: stats.workoutMinutes.toString(),
                  unit: 'minutes',
                  targetLabel: todayGoal == null
                      ? 'Goal: Not set'
                      : 'Goal: ${todayGoal.targetWorkoutMinutes} minutes',
                  progress: todayGoal == null || todayGoal.targetWorkoutMinutes <= 0
                      ? 0
                      : (stats.workoutMinutes / todayGoal.targetWorkoutMinutes)
                      .clamp(0.0, 1.0),
                  icon: Icons.fitness_center_rounded,
                  color: const Color(0xFF8B5CF6),
                ),
                loading: () => const ActivityProgressCard(
                  title: 'Workouts',
                  value: '...',
                  unit: 'minutes',
                  targetLabel: 'Loading...',
                  progress: 0,
                  icon: Icons.fitness_center_rounded,
                  color: Color(0xFF8B5CF6),
                ),
                error: (_, _) => const ActivityProgressCard(
                  title: 'Workouts',
                  value: '0',
                  unit: 'minutes',
                  targetLabel: 'Unable to load',
                  progress: 0,
                  icon: Icons.fitness_center_rounded,
                  color: Color(0xFF8B5CF6),
                ),
              ),
            ],

          ),
          const SizedBox(height: 28),
          const WeeklyActivityChart(),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.tips_and_updates_outlined,
                  color: AppColors.secondary,
                  size: 30,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stay consistent',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Every healthy choice brings you closer '
                            'to your fitness goals.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
