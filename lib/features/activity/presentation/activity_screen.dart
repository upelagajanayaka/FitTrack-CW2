import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'widgets/activity_summary_card.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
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

              // Daily activity summary
              const Text(
                'Today\'s Summary',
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
                children: const [
                  ActivitySummaryCard(
                    title: 'Steps',
                    value: '0',
                    unit: 'steps',
                    icon: Icons.directions_walk_rounded,
                    color: AppColors.primary,
                  ),
                  ActivitySummaryCard(
                    title: 'Calories',
                    value: '0',
                    unit: 'kcal',
                    icon: Icons.local_fire_department_rounded,
                    color: Color(0xFFF59E0B),
                  ),
                  ActivitySummaryCard(
                    title: 'Water',
                    value: '0',
                    unit: 'ml',
                    icon: Icons.water_drop_rounded,
                    color: AppColors.secondary,
                  ),
                  ActivitySummaryCard(
                    title: 'Workouts',
                    value: '0',
                    unit: 'sessions',
                    icon: Icons.fitness_center_rounded,
                    color: Color(0xFF8B5CF6),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Activity history
              const Text(
                'Recent Activities',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),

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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
